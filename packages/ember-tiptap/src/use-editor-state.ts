import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import type { Editor } from '@tiptap/core';
import { circularDeepEqual } from 'fast-equals';

import type { OptionsInput } from './-private/editor-options.ts';
import { scheduleMicrotask } from './-private/schedule.ts';
import { untrackedEditorRead } from './editor.ts';

export type EditorStateSnapshot<TEditor extends Editor | null = Editor | null> =
  {
    editor: TEditor;
    transactionNumber: number;
  };

export type UseEditorStateOptions<
  TSelectorResult,
  TEditor extends Editor | null = Editor | null,
> = {
  /**
   * The editor instance, or a function returning it (read lazily and reactively, so a getter
   * over `this.args.editor` follows the arg).
   */
  editor: OptionsInput<TEditor>;
  /**
   * A selector function to determine the value to compare for re-rendering.
   */
  selector: (context: EditorStateSnapshot<TEditor>) => TSelectorResult;
  /**
   * A custom equality function to determine if the value changed.
   * @default `circularDeepEqual` from `fast-equals`
   */
  equalityFn?: (a: TSelectorResult, b: TSelectorResult | null) => boolean;
};

/**
 * The reactive box `useEditorState` returns: `current` is the selected value.
 */
export interface EditorStateBox<T> {
  readonly current: T;
}

/**
 * Keeps the selected value in sync with the editor, outside of rendering.
 * Port of `EditorStateManager` from `@tiptap/react`.
 */
class EditorStateManager<
  TSelectorResult,
  TEditor extends Editor | null,
> implements EditorStateBox<TSelectorResult> {
  /**
   * Bumped when the selected value changes; the only tracked state, so readers of `current`
   * re-render exactly when the value they read changes.
   */
  @tracked private version = 0;

  private transactionNumber = 0;

  private selected!: TSelectorResult;

  private watchedEditor: TEditor | undefined;

  private unwatch: (() => void) | undefined;

  private hasSelected = false;

  private notifyQueued = false;

  private destroyed = false;

  private options: UseEditorStateOptions<TSelectorResult, TEditor>;

  constructor(options: UseEditorStateOptions<TSelectorResult, TEditor>) {
    this.options = options;
  }

  get current(): TSelectorResult {
    const editor = this.resolveEditor();

    if (!this.hasSelected || editor !== this.watchedEditor) {
      this.watch(editor);
    }

    void this.version;

    return this.selected;
  }

  private resolveEditor(): TEditor {
    const { editor } = this.options;

    return typeof editor === 'function' ? editor() : editor;
  }

  private select(editor: TEditor): TSelectorResult {
    const snapshot = { editor, transactionNumber: this.transactionNumber };
    const run = () => this.options.selector(snapshot);

    return editor ? untrackedEditorRead(editor, run) : run();
  }

  /**
   * Watch the editor instance for changes.
   */
  private watch(nextEditor: TEditor): void {
    this.unwatch?.();
    this.unwatch = undefined;
    this.watchedEditor = nextEditor;
    this.selected = this.select(nextEditor);
    this.hasSelected = true;

    if (!nextEditor || this.destroyed) {
      return;
    }

    // Changes can emit both events, so notify only once
    let lastTransaction: unknown;

    const fn = (props?: { transaction?: unknown }) => {
      if (
        props?.transaction !== undefined &&
        props.transaction === lastTransaction
      ) {
        return;
      }

      lastTransaction = props?.transaction;
      this.transactionNumber += 1;
      this.update();
    };

    const currentEditor = nextEditor;

    currentEditor.on('transaction', fn);
    currentEditor.on('update', fn);

    this.unwatch = () => {
      currentEditor.off('transaction', fn);
      currentEditor.off('update', fn);
    };
  }

  private update(): void {
    const next = this.select(this.watchedEditor as TEditor);
    const equalityFn = this.options.equalityFn ?? circularDeepEqual;

    if (equalityFn(next, this.selected)) {
      return;
    }

    this.selected = next;

    if (this.notifyQueued) {
      return;
    }

    this.notifyQueued = true;

    // Deferred: transactions can run during a render that already read `current`.
    scheduleMicrotask(() => {
      this.notifyQueued = false;

      if (!this.destroyed) {
        this.version += 1;
      }
    });
  }

  destroy(): void {
    this.destroyed = true;
    this.unwatch?.();
    this.unwatch = undefined;
  }
}

/**
 * Selects a part of the editor state. Components that read `.current` re-render only when the
 * selected value changes (deep equality by default), not on every transaction.
 *
 * Port of `useEditorState` from `@tiptap/react`. Bound to `owner`'s lifetime.
 *
 * @example
 * class MenuBar extends Component<{ Args: { editor: Editor } }> {
 *   state = useEditorState(this, {
 *     editor: () => this.args.editor,
 *     selector: ({ editor }) => ({
 *       isBold: editor.isActive('bold'),
 *       canUndo: editor.can().undo(),
 *     }),
 *   });
 *
 *   <template>
 *     <button class={{if this.state.current.isBold "is-active"}}>Bold</button>
 *   </template>
 * }
 */
export function useEditorState<TSelectorResult>(
  owner: object,
  options: UseEditorStateOptions<TSelectorResult, Editor>,
): EditorStateBox<TSelectorResult>;
export function useEditorState<TSelectorResult>(
  owner: object,
  options: UseEditorStateOptions<TSelectorResult, Editor | null>,
): EditorStateBox<TSelectorResult | null>;
export function useEditorState<TSelectorResult>(
  owner: object,
  options:
    | UseEditorStateOptions<TSelectorResult, Editor>
    | UseEditorStateOptions<TSelectorResult, Editor | null>,
): EditorStateBox<TSelectorResult | null> {
  const manager = new EditorStateManager(
    options as UseEditorStateOptions<TSelectorResult, Editor | null>,
  );

  registerDestructor(owner, () => manager.destroy());

  return manager;
}
