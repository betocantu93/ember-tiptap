// Port of demos/src/Examples/Drawing (tiptap v3.35.2), which upstream only has in Vue.
// The Vue component's `v-model`s become tracked fields with `input` listeners, and `mounted()`
// becomes a modifier on the canvas. `uuid` (not a dependency here) is `crypto.randomUUID()`.
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import Paper from './paper.ts';
import './styles.scss';

export default class Drawing extends Component {
  editor = useEditor(this, {
    extensions: [
      Document.extend({
        content: 'paper',
      }),
      Text,
      Paper,
    ],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
