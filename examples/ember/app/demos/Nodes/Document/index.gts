// Port of demos/src/Nodes/Document (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class DocumentDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text],
    content: `
        <p>The Document extension is required. Though, you can write your own implementation, e. g. to give it custom name.</p>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
