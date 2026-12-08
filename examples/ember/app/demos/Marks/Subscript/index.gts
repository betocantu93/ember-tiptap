// Port of demos/src/Marks/Subscript (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Subscript from '@tiptap/extension-subscript';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class SubscriptDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Subscript],
    content: `
        <p>This is regular text.</p>
        <p><sub>This is subscript.</sub></p>
        <p><span style="vertical-align: sub">And this.</span></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isSubscript: ctx.editor.isActive('subscript') ?? false,
    }),
  });

  get isSubscript() {
    return this.editorState.current.isSubscript;
  }

  toggle = () => this.editor.chain().focus().toggleSubscript().run();
  set = () => this.editor.chain().focus().setSubscript().run();
  unset = () => this.editor.chain().focus().unsetSubscript().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isSubscript "is-active"}}>
          Toggle subscript
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isSubscript}}>
          Set subscript
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isSubscript false true}}>
          Unset subscript
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
