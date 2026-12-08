import type { EditorOptions } from '@tiptap/core';

import type { AnyEditor } from '../editor.ts';
import { scheduleMicrotask } from './schedule.ts';

export type OptionsInput<T> = T | (() => T);

interface OptionsSource {
  read: () => Partial<EditorOptions>;
  last: Partial<EditorOptions>;
}

const sources = new WeakMap<AnyEditor, OptionsSource>();

/**
 * Option keys that are callbacks: `useEditor` registers them once and always calls the latest
 * version, so they never cause a `setOptions` (same list as `EditorInstanceManager.compareOptions`
 * in `@tiptap/react`).
 */
export const CALLBACK_KEYS = [
  'onBeforeCreate',
  'onBlur',
  'onCreate',
  'onDestroy',
  'onFocus',
  'onSelectionUpdate',
  'onTransaction',
  'onUpdate',
  'onContentError',
  'onDrop',
  'onPaste',
  'onDelete',
  'onMount',
  'onUnmount',
] as const;

const IGNORED_KEYS = new Set<string>([
  ...CALLBACK_KEYS,
  'immediatelyRender',
  'shouldRerenderOnTransaction',
  'element',
]);

export function registerOptionsSource(
  editor: AnyEditor,
  read: () => Partial<EditorOptions>,
  initial: Partial<EditorOptions>,
): void {
  sources.set(editor, { read, last: initial });
}

/**
 * Returns the keys whose values differ. Extensions are compared item by item, since they are
 * usually declared inline (same rule as `EditorInstanceManager.compareOptions`).
 */
export function changedOptions(
  previous: Partial<EditorOptions>,
  next: Partial<EditorOptions>,
): Partial<EditorOptions> {
  const changed: Record<string, unknown> = {};

  for (const key of Object.keys(next) as (keyof EditorOptions)[]) {
    if (IGNORED_KEYS.has(key)) {
      continue;
    }

    if (key === 'extensions' && previous.extensions && next.extensions) {
      const a = previous.extensions;
      const b = next.extensions;

      if (a.length !== b.length || a.some((extension, index) => extension !== b[index])) {
        changed[key] = next[key];
      }

      continue;
    }

    if (previous[key] !== next[key]) {
      changed[key] = next[key];
    }
  }

  return changed as Partial<EditorOptions>;
}

/**
 * Re-reads the options of an editor created by `useEditor(this, () => options)` and applies what
 * changed with `editor.setOptions`. Called from an autotracked context (`<EditorContent>`'s
 * modifier), so it re-runs when tracked state read by the thunk changes.
 */
export function syncEditorOptions(editor: AnyEditor): void {
  const source = sources.get(editor);

  if (!source) {
    return;
  }

  const next = source.read();
  const changed = changedOptions(source.last, next);

  source.last = next;

  if (Object.keys(changed).length === 0) {
    return;
  }

  // Deferred: setOptions updates the view, which notifies tracked state this render may have read.
  scheduleMicrotask(() => {
    if (!editor.isDestroyed) {
      editor.setOptions(changed);
    }
  });
}
