// Port of demos/src/Marks/Strike (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Strike from '@tiptap/extension-strike';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class StrikeDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Strike],
    content: `
          <p>This isn’t striked through.</s></p>
          <p><s>But that’s striked through.</s></p>
          <p><del>And this.</del></p>
          <p><strike>This too.</strike></p>
          <p style="text-decoration: line-through">This as well.</p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isStrike: ctx.editor.isActive('strike') ?? false,
    }),
  });

  get isStrike() {
    return this.editorState.current.isStrike;
  }

  toggle = () => this.editor.chain().focus().toggleStrike().run();
  set = () => this.editor.chain().focus().setStrike().run();
  unset = () => this.editor.chain().focus().unsetStrike().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.isStrike "is-active"}}>
          Toggle strike
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.isStrike}}>
          Set strike
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.isStrike false true}}>
          Unset strike
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
