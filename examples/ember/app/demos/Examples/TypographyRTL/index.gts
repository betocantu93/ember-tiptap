// Port of demos/src/Examples/TypographyRTL (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Typography from '@tiptap/extension-typography';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class TypographyRTL extends Component {
  // Demonstrating automatic RTL detection via textDirection option
  editorAuto = useEditor(this, {
    extensions: [Document, Paragraph, Text, Typography],
    textDirection: 'rtl',
    content: `
        <p>اقتباس "مرحبا بالعالم" باللغة العربية</p>
        <p>Automatic RTL detection: </p>
      `,
  });

  // Demonstrating explicit RTL configuration
  editorExplicit = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Typography.configure({
        doubleQuotes: {
          rtl: { open: '”', close: '“' },
        },
        singleQuotes: {
          rtl: { open: '’', close: '‘' },
        },
      }),
    ],
    content: `
        <p dir="rtl">اقتباس "مرحبا بالعالم" باللغة العربية</p>
        <p dir="rtl">Explicit RTL config: </p>
      `,
  });

  <template>
    <div>
      <h3>Automatic RTL Detection (textDirection: 'rtl')</h3>
      <div class="editor-auto">
        <EditorContent @editor={{this.editorAuto}} />
      </div>

      <h3>Explicit RTL Configuration</h3>
      <div class="editor-explicit">
        <EditorContent @editor={{this.editorExplicit}} />
      </div>
    </div>
  </template>
}
