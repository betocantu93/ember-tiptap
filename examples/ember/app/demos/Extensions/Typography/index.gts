// Port of demos/src/Extensions/Typography (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import TypographyExtension from '@tiptap/extension-typography';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Typography extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, TypographyExtension],
    content: `
        <p>“I have been suffering from Typomania all my life, a sickness that is incurable but not lethal.”</p>
        <p>— Erik Spiekermann, December 2008</p>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
