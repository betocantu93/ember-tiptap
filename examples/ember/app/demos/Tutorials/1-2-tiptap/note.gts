import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { StarterKit } from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import type { TNote } from './types.ts';

export default class Note extends Component<{ Args: { note: TNote } }> {
  @tracked modelValue = this.args.note.content;

  editor = useEditor(this, {
    content: this.modelValue,
    editorProps: {
      attributes: {
        class: 'textarea',
      },
    },
    onUpdate: () => {
      this.modelValue = this.editor.getText();
    },
    extensions: [StarterKit],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
