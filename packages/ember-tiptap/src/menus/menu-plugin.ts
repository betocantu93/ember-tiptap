import type { Editor } from '@tiptap/core';
import type { Plugin, PluginKey } from '@tiptap/pm/state';

import { untrackedEditorRead } from '../editor.ts';

/**
 * The parts of `<BubbleMenu>` and `<FloatingMenu>` that are the same: the menu element the
 * plugin positions, registration, and option updates through an `updateOptions` meta
 * transaction. Port of the two effects in `@tiptap/react`'s `BubbleMenu` / `FloatingMenu`.
 */
export class MenuPluginController<TOptions extends object> {
  /**
   * The element the plugin shows, hides and positions. Created here (not rendered by Glimmer),
   * because the plugin re-parents it.
   */
  readonly element: HTMLDivElement;

  readonly pluginKey: PluginKey | string;

  private registeredEditor: Editor | null = null;

  constructor(pluginKey: PluginKey | string) {
    this.pluginKey = pluginKey;
    this.element = document.createElement('div');
  }

  register(
    editor: Editor | null | undefined,
    name: string,
    createPlugin: (element: HTMLDivElement) => Plugin,
  ): (() => void) | undefined {
    if (editor?.isDestroyed) {
      return;
    }

    if (!editor) {
      console.warn(`${name} component does not have an @editor.`);

      return;
    }

    const element = this.element;

    element.style.visibility = 'hidden';
    element.style.position = 'absolute';

    // Untracked: this runs in a modifier, which must not re-run on every transaction.
    untrackedEditorRead(editor, () =>
      editor.registerPlugin(createPlugin(element)),
    );
    this.registeredEditor = editor;

    const pluginKey = this.pluginKey;

    return () => {
      this.registeredEditor = null;

      if (!editor.isDestroyed) {
        untrackedEditorRead(editor, () => editor.unregisterPlugin(pluginKey));
      }

      window.requestAnimationFrame(() => {
        if (element.parentNode) {
          element.parentNode.removeChild(element);
        }
      });
    };
  }

  /**
   * Sends changed options to the registered plugin (nothing before registration: the plugin is
   * created with the latest options).
   */
  update(options: TOptions): void {
    const editor = this.registeredEditor;

    if (!editor || editor.isDestroyed) {
      return;
    }

    untrackedEditorRead(editor, () =>
      editor.view.dispatch(
        editor.state.tr.setMeta(this.pluginKey, {
          type: 'updateOptions',
          options,
        }),
      ),
    );
  }
}
