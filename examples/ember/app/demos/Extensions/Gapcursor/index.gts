// Port of demos/src/Extensions/Gapcursor (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Image from '@tiptap/extension-image';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Gapcursor as GapcursorExtension } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Gapcursor extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Image, GapcursorExtension],
    content: `
        <p>Try to move the cursor after the image with your arrow keys! You should see a horizontal blinking cursor below the image. This is the gapcursor.</p>
        <img src="https://placehold.co/800x400" />
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
