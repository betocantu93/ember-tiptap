// Port of demos/src/Experiments/DestroyingEditor (tiptap v3.35.2, Vue only upstream).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class DestroyingEditor extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
      <p>Try destroying the editor</p>
    `,
  });

  makeBold = () => this.editor.chain().toggleBold().focus().run();

  destroyEditor = () => this.editor.destroy();

  <template>
    <div class="container">
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.makeBold}}>Make bold</button>
          <button type="button" {{on "click" this.destroyEditor}}>Destroy editor</button>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
