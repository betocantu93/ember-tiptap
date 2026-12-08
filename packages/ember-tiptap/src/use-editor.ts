import { registerDestructor } from '@ember/destroyable';
import { getOwner, setOwner } from '@ember/owner';
import type { EditorOptions } from '@tiptap/core';

import {
  CALLBACK_KEYS,
  registerOptionsSource,
} from './-private/editor-options.ts';
import type { OptionsInput } from './-private/editor-options.ts';
import { Editor } from './editor.ts';

/**
 * The options for `useEditor`.
 */
export type UseEditorOptions = Partial<EditorOptions> & {
  /**
   * Whether to create the editor's view right away. Set it to `false` when the component may
   * render on the server (FastBoot, prerendering): the editor is created without a view, and
   * `<EditorContent>` mounts it on the client. Always `false` when there is no `window`.
   * @default true
   */
  immediatelyRender?: boolean;
  /**
   * Accepted for compatibility with `@tiptap/react` and ignored: ember-tiptap's `Editor` is
   * autotracked, so templates that read its state always update. Use `useEditorState` for
   * fine-grained updates.
   */
  shouldRerenderOnTransaction?: boolean;
};

const isSSR = typeof window === 'undefined';

/**
 * Creates an editor bound to `owner`'s lifetime: it is destroyed with `owner`.
 *
 * `options` is an object, or a function returning one. With a function, tracked state it reads
 * is watched while the editor is rendered by `<EditorContent>`, and changed options are applied
 * with `editor.setOptions()` (the equivalent of re-rendering `useEditor` with new options in
 * React). Callbacks (`onUpdate`, …) always call the latest version.
 *
 * Mirrors `useEditor` from `@tiptap/react` / `@tiptap/vue-3`. The returned editor is stable for
 * the owner's lifetime; there is no `deps` array (render a new component to get a new editor).
 *
 * @example
 * class MyEditor extends Component {
 *   editor = useEditor(this, {
 *     extensions: [StarterKit],
 *     content: '<p>Hello World!</p>',
 *   });
 *
 *   <template><EditorContent @editor={{this.editor}} /></template>
 * }
 */
export function useEditor(
  owner: object,
  options: OptionsInput<UseEditorOptions> = {},
): Editor {
  const read = typeof options === 'function' ? options : () => options;
  const initial = read();
  let latest: UseEditorOptions = initial;

  const callbacks: Record<string, unknown> = {};

  for (const key of CALLBACK_KEYS) {
    // Always call the most recent version of the callback function.
    callbacks[key] = (...args: unknown[]) =>
      (latest[key] as ((...a: unknown[]) => unknown) | undefined)?.(...args);
  }

  const {
    immediatelyRender,
    shouldRerenderOnTransaction: _ignored,
    ...editorOptions
  } = initial;
  const renderNow = (immediatelyRender ?? true) && !isSSR;

  const optionsToApply: Partial<EditorOptions> = {
    ...editorOptions,
    ...(callbacks as Partial<EditorOptions>),
  };

  if (!renderNow) {
    optionsToApply.element = null;
  }

  const editor = new Editor(optionsToApply);
  const appOwner = getOwner(owner);

  if (appOwner) {
    setOwner(editor, appOwner);
  }

  registerOptionsSource(
    editor,
    () => {
      latest = read();

      return latest;
    },
    initial,
  );

  registerDestructor(owner, () => {
    editor.destroy();
  });

  return editor;
}
