// Port of demos/src/Experiments/Figure (tiptap v3.35.2, Vue only upstream).
import Component from '@glimmer/component';
import Image from '@tiptap/extension-image';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { Figure } from './figure.ts';
import './styles.scss';

export default class FigureDemo extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, Figure, Image],
    content: `
      <p>Figure + Figcaption</p>
      <figure>
        <img src="https://placehold.co/800x400/orange/white" alt="Random photo of something" title="Who’s dat?">
        <figcaption>
          <p>Amazing caption</p>
        </figcaption>
      </figure>
      <img src="https://placehold.co/800x400/green/white">
      <img src="https://placehold.co/800x400/blue/white">
      <img src="https://placehold.co/800x400/black/white">
      <p>That’s it.</p>
    `,
  });

  get canImageToFigure() {
    return this.editor.can().imageToFigure();
  }

  get canFigureToImage() {
    return this.editor.can().figureToImage();
  }

  get html() {
    return this.editor.getHTML();
  }

  addFigure = () => {
    const url = window.prompt('URL');
    const caption = window.prompt('caption');

    if (url) {
      this.editor
        .chain()
        .focus()
        .setFigure({ src: url, caption: caption ?? undefined })
        .run();
    }
  };

  imageToFigure = () => this.editor.chain().focus().imageToFigure().run();

  figureToImage = () => this.editor.chain().focus().figureToImage().run();

  <template>
    <div class="container">
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.addFigure}}>Add image with caption</button>
          <button type="button" {{on "click" this.imageToFigure}} disabled={{if this.canImageToFigure false true}}>
            Add caption to image
          </button>
          <button type="button" {{on "click" this.figureToImage}} disabled={{if this.canFigureToImage false true}}>
            Remove caption from image
          </button>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} />

      <div class="output-group">
        <label>HTML</label>
        <code>{{this.html}}</code>
      </div>
    </div>
  </template>
}
