import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import VueComponent from './extension.ts';
import { note } from './note.ts';

// Creates its own editor, destroyed with the component: every time it is shown, a new editor.
export default class ParentComponent extends Component {
  editor = useEditor(this, {
    content: note.content,
    editorProps: {
      attributes: {
        class: 'textarea',
      },
    },
    extensions: [StarterKit, VueComponent],
  });

  <template>
    <div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
