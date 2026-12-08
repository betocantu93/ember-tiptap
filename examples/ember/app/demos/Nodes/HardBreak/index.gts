// Port of demos/src/Nodes/HardBreak (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import HardBreak from '@tiptap/extension-hard-break';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class HardBreakDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, HardBreak],
    content: `
        <p>
          This<br>
          is<br>
          a<br>
          single<br>
          paragraph<br>
          with<br>
          line<br>
          breaks.
        </p>
      `,
  });

  setHardBreak = () => this.editor.chain().focus().setHardBreak().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.setHardBreak}}>
          Set hard break
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
