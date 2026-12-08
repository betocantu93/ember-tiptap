// Port of demos/src/Examples/CustomParagraph (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { Paragraph } from './paragraph.gts';
import './styles.scss';

export default class CustomParagraph extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit.configure({
        paragraph: false,
      }),
      Paragraph,
    ],
    content: `
    <p>
      Each line shows the number of characters in the paragraph.
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
