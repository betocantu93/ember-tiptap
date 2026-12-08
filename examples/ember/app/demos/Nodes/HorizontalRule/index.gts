// Port of demos/src/Nodes/HorizontalRule (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import HorizontalRule from '@tiptap/extension-horizontal-rule';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class HorizontalRuleDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, HorizontalRule],
    content: `
        <p>This is a paragraph.</p>
        <hr>
        <p>And this is another paragraph.</p>
        <hr>
        <p>But between those paragraphs are horizontal rules.</p>
      `,
  });

  setHorizontalRule = () => this.editor.chain().focus().setHorizontalRule().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.setHorizontalRule}}>
          Set horizontal rule
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
