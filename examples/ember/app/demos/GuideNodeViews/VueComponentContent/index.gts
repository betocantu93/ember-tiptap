// Port of demos/src/GuideNodeViews/VueComponentContent (tiptap v3.35.2).
// Vue-only upstream; the Vue SFC becomes a Glimmer component rendered with EmberNodeViewRenderer.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import EmberComponent from './extension.ts';
import './styles.scss';

export default class VueComponentContentDemo extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, EmberComponent],
    content: `
        <p>
          This is still the text editor you’re used to, but enriched with node views.
        </p>
        <vue-component>
          This is editable.
        </vue-component>
        <p>
          Did you see that? That’s an Ember component. We are really living in the future.
        </p>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
