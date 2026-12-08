import { tracked } from '@glimmer/tracking';
import { Editor as CoreEditor } from '@tiptap/core';
import type { EditorOptions, Storage } from '@tiptap/core';
import type {
  EditorState,
  Plugin,
  PluginKey,
  Transaction,
} from '@tiptap/pm/state';

import type { ContentComponent } from './-private/content-component.ts';
import {
  type DocHistory,
  rebaseTransaction,
  recordTransactions,
} from './-private/rebase-transaction.ts';
import { scheduleMicrotask } from './-private/schedule.ts';

/**
 * A change signal. Reads of the editor's state, storage and editability consume it, so getters
 * and templates that read them re-run after a transaction (Vue's `Editor` does the same with a
 * `customRef`). The value is never returned: reads always see the live editor.
 */
class Signal {
  @tracked revision = 0;

  scheduled = false;
}

// Outside the instance, so reads made by the base constructor (before class fields exist) work.
const signals = new WeakMap<object, Signal>();

function signalFor(editor: object): Signal {
  let signal = signals.get(editor);

  if (!signal) {
    signal = new Signal();
    signals.set(editor, signal);
  }

  return signal;
}

const untrackedDepth = new WeakMap<object, number>();

// Kept outside the class so it has no private members (see `contentComponent`).
const docHistories = new WeakMap<object, DocHistory>();

/**
 * Runs `callback` without entangling reads of `editor`'s state with the current tracking frame.
 * `useEditorState` runs selectors through this, so a component that reads a selected value only
 * re-renders when that value changes, not on every transaction.
 */
export function untrackedEditorRead<T>(editor: object, callback: () => T): T {
  untrackedDepth.set(editor, (untrackedDepth.get(editor) ?? 0) + 1);

  try {
    return callback();
  } finally {
    untrackedDepth.set(editor, (untrackedDepth.get(editor) ?? 1) - 1);
  }
}

const disposed = new WeakSet<object>();

/**
 * Whether `editor.destroy()` was called. Core's `isDestroyed` is also `true` for an editor that
 * was never mounted (`immediatelyRender: false`), which `<EditorContent>` must still mount.
 */
export function isEditorDisposed(editor: CoreEditor): boolean {
  if (disposed.has(editor)) {
    return true;
  }

  if (editor instanceof Editor) {
    return false;
  }

  // A plain core editor: never mounted if it was created without an element.
  return editor.isDestroyed && editor.options.element !== null;
}

function entangle(editor: object): void {
  if (!untrackedDepth.get(editor)) {
    void signalFor(editor).revision;
  }
}

function notify(editor: CoreEditor): void {
  const signal = signalFor(editor);

  if (signal.scheduled) {
    return;
  }

  signal.scheduled = true;

  // Deferred: a transaction can run while Glimmer renders, and Glimmer forbids writing tracked
  // state that the current render already read.
  scheduleMicrotask(() => {
    signal.scheduled = false;
    signal.revision += 1;
  });
}

/**
 * The Tiptap editor, with autotracked state: getters and templates that read `editor.state`,
 * `editor.storage`, `editor.isEditable` or anything derived from them (`editor.isActive('bold')`,
 * `editor.can().undo()`, `editor.getHTML()`) update after every transaction.
 *
 * This is the coarse, Vue-style reactivity. For components that should only re-render when the
 * value they show changes (toolbars, counters), use `useEditorState`.
 *
 * Mirrors `Editor` from `@tiptap/vue-3`.
 */
export class Editor extends CoreEditor {
  /**
   * The `<EditorContent>` that renders this editor's node and mark views, if any.
   * Mirrors `EditorWithContentComponent.contentComponent` in `@tiptap/react`.
   */
  // Optional (`?`) and no private members: a plain `@tiptap/core` Editor is assignable to this type,
  // so code typed with either `Editor` works with both.
  declare contentComponent?: ContentComponent | null;

  /**
   * Whether an `<EditorContent>` has mounted this editor.
   */
  declare isEditorContentInitialized?: boolean;

  constructor(options: Partial<EditorOptions> = {}) {
    super(options);

    const onChange = () => notify(this);

    this.on('transaction', onChange);
    this.on('update', onChange);
    this.on('mount', onChange);
    this.on('unmount', onChange);
    this.on('destroy', () => disposed.add(this));

    const history: DocHistory = { entries: [] };

    docHistories.set(this, history);
    this.on('transaction', ({ transaction, appendedTransactions }) =>
      recordTransactions(history, [transaction, ...appendedTransactions]),
    );
  }

  override get state(): EditorState {
    entangle(this);

    return super.state;
  }

  override get storage(): Storage {
    entangle(this);

    return super.storage;
  }

  override get isEditable(): boolean {
    entangle(this);

    return super.isEditable;
  }

  override setOptions(options: Partial<EditorOptions> = {}): void {
    super.setOptions(options);

    if (signals.has(this)) {
      notify(this);
    }
  }

  /**
   * Register a ProseMirror plugin.
   */
  override registerPlugin(
    plugin: Plugin,
    handlePlugins?: (newPlugin: Plugin, plugins: Plugin[]) => Plugin[],
  ): EditorState {
    const nextState = super.registerPlugin(plugin, handlePlugins);

    notify(this);

    return nextState;
  }

  /**
   * Unregister a ProseMirror plugin.
   */
  override unregisterPlugin(
    nameOrPluginKeyToRemove: string | PluginKey | (string | PluginKey)[],
  ): EditorState | undefined {
    const nextState = super.unregisterPlugin(nameOrPluginKeyToRemove);

    notify(this);

    return nextState;
  }
}

// Core's `dispatchTransaction` is private in its typings, so it's wrapped here rather than
// overridden in the class. The view binds `this.dispatchTransaction` when it's created, which
// picks this up. See `rebaseTransaction` for why a transaction can arrive out of date.
const coreDispatchTransaction = (
  CoreEditor.prototype as unknown as {
    dispatchTransaction: (tr: Transaction) => void;
  }
).dispatchTransaction;

Object.defineProperty(Editor.prototype, 'dispatchTransaction', {
  configurable: true,
  writable: true,
  value: function dispatchTransaction(
    this: Editor,
    transaction: Transaction,
  ): void {
    const history = docHistories.get(this);
    const rebased =
      history && !this.view.isDestroyed
        ? rebaseTransaction(history, this.view.state, transaction)
        : null;

    coreDispatchTransaction.call(this, rebased ?? transaction);
  },
});

/**
 * Any Tiptap editor: ember-tiptap's `Editor` or a plain `@tiptap/core` one.
 * Node views and menus accept both; only ember-tiptap's is autotracked.
 */
export type AnyEditor = CoreEditor & {
  contentComponent?: ContentComponent | null;
  isEditorContentInitialized?: boolean;
};
