// Port of demos/src/Examples/ResizableImages (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Image from '@tiptap/extension-image';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Dropcursor } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class ResizableImages extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Image.configure({
        resize: {
          enabled: true,
          alwaysPreserveAspectRatio: true,
        },
      }),
      Dropcursor,
    ],
    content: `
        <p>This is a basic example of implementing images. Drag to re-order.</p>
        <img src="https://placehold.co/600x400" />
        <img src="https://placehold.co/800x400" />
      `,
  });

  addImage = () => {
    const url = window.prompt('URL');

    if (url) {
      this.editor.chain().focus().setImage({ src: url }).run();
    }
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.addImage}}>Set image</button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
