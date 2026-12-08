// Port of demos/src/Experiments/GlobalDragHandle (tiptap v3.35.2, Vue only upstream).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import DragHandle from './drag-handle.ts';
import './styles.scss';

export default class GlobalDragHandle extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, DragHandle],
    content: `
      <p>Paragraph 1</p>
      <p>Paragraph 2</p>
      <p>Paragraph 3</p>
      <ul>
        <li>List item 1</li>
        <li>List item 2</li>
      </ul>
      <pre>Code</pre>
    `,
    onUpdate: ({ editor }) => {
      // oxlint-disable-next-line
      console.log(editor.getHTML());
    },
  });

  <template>
    <div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
