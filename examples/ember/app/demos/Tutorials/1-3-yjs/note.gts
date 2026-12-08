import Component from '@glimmer/component';
import { Collaboration } from '@tiptap/extension-collaboration';
import { StarterKit } from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';
import * as Y from 'yjs';

import type { TNote } from './types.ts';

export default class Note extends Component<{ Args: { note: TNote } }> {
  doc = new Y.Doc();

  editor = useEditor(this, {
    content: this.args.note.defaultContent,
    editorProps: {
      attributes: {
        class: 'textarea',
      },
    },
    extensions: [
      StarterKit.configure({
        undoRedo: false, // important because history will now be handled by Y.js
      }),
      Collaboration.configure({
        document: this.doc,
      }),
    ],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
