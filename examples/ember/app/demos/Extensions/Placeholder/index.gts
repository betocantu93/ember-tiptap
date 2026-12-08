// Port of demos/src/Extensions/Placeholder (tiptap v3.35.2).
import Component from '@glimmer/component';
import { Placeholder as PlaceholderExtension } from '@tiptap/extensions';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Placeholder extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      PlaceholderExtension.configure({
        // Use a placeholder:
        placeholder: 'Write something …',
        // Use different placeholders depending on the node type:
        // placeholder: ({ node }) => {
        //   if (node.type.name === 'heading') {
        //     return 'What’s the title?'
        //   }

        //   return 'Can you add some further context?'
        // },
      }),
    ],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
