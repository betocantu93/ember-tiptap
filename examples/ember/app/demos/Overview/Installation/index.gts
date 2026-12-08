// Port of demos/src/Overview/Installation (tiptap v3.35.2). Vue-only upstream.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Installation extends Component {
  editor = useEditor(this, {
    content: '<p>Hello World! 🌎️</p>',
    extensions: [StarterKit],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
