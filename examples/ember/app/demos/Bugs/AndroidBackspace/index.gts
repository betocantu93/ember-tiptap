// Port of demos/src/Bugs/AndroidBackspace (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

export default class AndroidBackspace extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: '<p>First paragraph</p><p>Second paragraph</p>',
  });

  <template>
    <div class="output-group">
      On Android, focus a paragraph and immediately press Backspace. The last character should
      disappear and typing should continue normally.
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
