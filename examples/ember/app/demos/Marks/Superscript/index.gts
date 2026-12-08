// Port of demos/src/Marks/Superscript (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Superscript from '@tiptap/extension-superscript';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class SuperscriptDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Superscript],
    content: `
        <p>This is regular text.</p>
        <p><sup>This is superscript.</sup></p>
        <p><span style="vertical-align: super">And this.</span></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isSuperscript: ctx.editor.isActive('superscript') ?? false,
    }),
  });

  get isSuperscript() {
    return this.editorState.current.isSuperscript;
  }

  toggle = () => this.editor.chain().focus().toggleSuperscript().run();
  set = () => this.editor.chain().focus().setSuperscript().run();
  unset = () => this.editor.chain().focus().unsetSuperscript().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isSuperscript "is-active"}}>
          Toggle superscript
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isSuperscript}}>
          Set superscript
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isSuperscript false true}}>
          Unset superscript
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
