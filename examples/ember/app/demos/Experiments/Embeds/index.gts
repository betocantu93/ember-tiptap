// Port of demos/src/Experiments/Embeds (tiptap v3.35.2, Vue only upstream).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import Iframe from './iframe.ts';
import './styles.scss';

export default class Embeds extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, Iframe],
    content: `
      <p>Here is an exciting video:</p>
      <iframe src="https://www.youtube.com/embed/XIMLoLxmTDw" frameborder="0" allowfullscreen></iframe>
    `,
  });

  addIframe = () => {
    const url = window.prompt('URL');

    if (url) {
      this.editor.chain().focus().setIframe({ src: url }).run();
    }
  };

  <template>
    <div class="container">
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.addIframe}}>Add iFrame</button>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
