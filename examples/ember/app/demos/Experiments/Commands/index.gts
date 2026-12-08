// Port of demos/src/Experiments/Commands (tiptap v3.35.2, Vue only upstream): the slash-commands
// example. The command list is a Glimmer component rendered with `EmberRenderer` (Vue's
// `VueRenderer`).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import Commands from './commands.ts';
import suggestion from './suggestion.ts';
import './styles.scss';

export default class CommandsDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      Commands.configure({
        suggestion,
      }),
    ],
    content: `
      <p>Type a slash</p>
      <p></p>
      <p></p>
    `,
  });

  <template>
    <div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
