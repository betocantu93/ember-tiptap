// Port of demos/src/Extensions/Dropcursor (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Image from '@tiptap/extension-image';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Dropcursor as DropcursorExtension } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Dropcursor extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Image, DropcursorExtension],
    content: `
        <p>Try to drag around the image. While you drag, the editor should show a decoration under your cursor. The so called dropcursor.</p>
        <img src="https://placehold.co/800x400" />
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
