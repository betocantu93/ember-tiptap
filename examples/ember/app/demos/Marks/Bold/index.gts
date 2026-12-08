// Port of demos/src/Marks/Bold (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Bold from '@tiptap/extension-bold';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class BoldDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Bold],
    content: `
        <p>This isn’t bold.</p>
        <p><strong>This is bold.</strong></p>
        <p><b>And this.</b></p>
        <p style="font-weight: bold">This as well.</p>
        <p style="font-weight: bolder">Oh, and this!</p>
        <p style="font-weight: 500">Cool, isn’t it!?</p>
        <p style="font-weight: 999">Up to font weight 999!!!</p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
    }),
  });

  get isBold() {
    return this.editorState.current.isBold;
  }

  toggle = () => this.editor.chain().focus().toggleBold().run();
  set = () => this.editor.chain().focus().setBold().run();
  unset = () => this.editor.chain().focus().unsetBold().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isBold "is-active"}}>
          Toggle bold
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isBold}}>
          Set bold
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isBold false true}}>
          Unset bold
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
