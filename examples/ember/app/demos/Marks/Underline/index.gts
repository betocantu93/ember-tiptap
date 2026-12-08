// Port of demos/src/Marks/Underline (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Underline from '@tiptap/extension-underline';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class UnderlineDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Underline],
    content: `
        <p>There is no underline here.</p>
        <p><u>This is underlined though.</u></p>
        <p style="text-decoration: underline">And this as well.</p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isUnderline: ctx.editor.isActive('underline') ?? false,
    }),
  });

  get isUnderline() {
    return this.editorState.current.isUnderline;
  }

  toggle = () => this.editor.chain().focus().toggleUnderline().run();
  set = () => this.editor.chain().focus().setUnderline().run();
  unset = () => this.editor.chain().focus().unsetUnderline().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isUnderline "is-active"}}>
          Toggle underline
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isUnderline}}>
          Set underline
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isUnderline false true}}>
          Unset underline
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
