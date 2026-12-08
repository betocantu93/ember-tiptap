// Port of demos/src/Nodes/Blockquote (tiptap v3.35.2).
import Component from '@glimmer/component';
import Blockquote from '@tiptap/extension-blockquote';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class BlockquoteDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Blockquote],
    content: `
      <blockquote>
        Nothing is impossible, the word itself says “I’m possible!”
      </blockquote>
      <p>Audrey Hepburn</p>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBlockquote: ctx.editor.isActive('blockquote') ?? false,
      canSetBlockquote: ctx.editor.can().setBlockquote() ?? false,
      canUnsetBlockquote: ctx.editor.can().unsetBlockquote() ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggle = () => this.editor.chain().focus().toggleBlockquote().run();
  set = () => this.editor.chain().focus().setBlockquote().run();
  unset = () => this.editor.chain().focus().unsetBlockquote().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.state.isBlockquote "is-active"}}>
          Toggle blockquote
        </button>
        <button type="button" {{on "click" this.set}} disabled={{if this.state.canSetBlockquote false true}}>
          Set blockquote
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.state.canUnsetBlockquote false true}}>
          Unset blockquote
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
