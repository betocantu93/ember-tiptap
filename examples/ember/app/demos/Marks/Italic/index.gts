// Port of demos/src/Marks/Italic (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Italic from '@tiptap/extension-italic';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class ItalicDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Italic],
    content: `
        <p>This isn’t italic.</p>
        <p><em>This is italic.</em></p>
        <p><i>And this.</i></p>
        <p style="font-style: italic">This as well.</p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isItalic: ctx.editor.isActive('italic') ?? false,
    }),
  });

  get isItalic() {
    return this.editorState.current.isItalic;
  }

  toggle = () => this.editor.chain().focus().toggleItalic().run();
  set = () => this.editor.chain().focus().setItalic().run();
  unset = () => this.editor.chain().focus().unsetItalic().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isItalic "is-active"}}>
          Toggle italic
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isItalic}}>
          Set italic
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isItalic false true}}>
          Unset italic
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
