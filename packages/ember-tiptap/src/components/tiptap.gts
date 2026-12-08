import Component from '@glimmer/component';
import { hash } from '@ember/helper';
import type { WithBoundArgs } from '@glint/template';

import type { AnyEditor } from '../editor.ts';
import EditorContent from './editor-content.gts';

export interface TiptapSignature {
  Args: {
    /**
     * The editor instance to provide to the block. Use `useEditor()` to create it.
     */
    editor: AnyEditor;
  };
  Blocks: {
    default: [
      {
        /** The editor passed as `@editor`. */
        editor: AnyEditor;
        /** `<EditorContent>` bound to the editor. */
        Content: WithBoundArgs<typeof EditorContent, 'editor'>;
      },
    ];
  };
}

/**
 * Makes the editor available to everything in its block, with `<tiptap.Content>` already bound
 * to it. The Ember form of `<Tiptap>` from `@tiptap/react`: Ember has no context API, so the
 * editor is yielded instead of read with `useTiptap()`.
 *
 * @example
 * <Tiptap @editor={{this.editor}} as |tiptap|>
 *   <Toolbar @editor={{tiptap.editor}} />
 *   <tiptap.Content class="editor" />
 * </Tiptap>
 */
export default class Tiptap extends Component<TiptapSignature> {
  get editor(): AnyEditor {
    const { editor } = this.args;

    if (!editor) {
      throw new Error(
        'Tiptap: An editor instance is required. Pass a non-null `editor` prop.',
      );
    }

    return editor;
  }

  <template>
    {{yield
      (hash
        editor=this.editor Content=(component EditorContent editor=this.editor)
      )
    }}
  </template>
}
