// Port of demos/src/GuideContent/ReadOnly (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class ReadOnly extends Component {
  @tracked editable = false;

  // Options as a function: when `editable` changes, ember-tiptap applies it with
  // `editor.setOptions()` (upstream: `useEffect(() => editor.setEditable(editable))`).
  editor = useEditor(this, () => ({
    shouldRerenderOnTransaction: false,
    editable: this.editable,
    content: `
        <p>
          This text is <strong>read-only</strong>. No matter what you try, you are not able to edit something. Okay, if you toggle the checkbox above you’ll be able to edit the text.
        </p>
        <p>
          If you want to check the state, you can call <code>editor.isEditable()</code>.
        </p>
      `,
    extensions: [StarterKit],
  }));

  onChange = (event: Event) => {
    this.editable = (event.target as HTMLInputElement).checked;
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <input type="checkbox" id="editable" checked={{this.editable}} {{on "change" this.onChange}} />
        <label for="editable">Editable</label>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
