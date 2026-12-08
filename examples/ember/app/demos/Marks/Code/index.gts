// Port of demos/src/Marks/Code (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Code from '@tiptap/extension-code';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class CodeDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Code],
    content: `
        <p>This isn’t code.</p>
        <p><code>This is code.</code></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isCode: ctx.editor.isActive('code') ?? false,
    }),
  });

  get isCode() {
    return this.editorState.current.isCode;
  }

  toggle = () => this.editor.chain().focus().toggleCode().run();
  set = () => this.editor.chain().focus().setCode().run();
  unset = () => this.editor.chain().focus().unsetCode().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isCode "is-active"}}>
          Toggle code
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isCode}}>
          Set code
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isCode false true}}>
          Unset code
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
