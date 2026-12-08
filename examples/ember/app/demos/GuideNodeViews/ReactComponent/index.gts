// Port of demos/src/GuideNodeViews/ReactComponent (tiptap v3.35.2).
// Upstream passes React's `ref` to the label; Glimmer node views have no `ref` arg, so it is dropped.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import EmberComponent from './extension.ts';
import './styles.scss';

export default class ReactComponentDemo extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, EmberComponent],
    content: `
    <p>
      This is still the text editor you’re used to, but enriched with node views.
    </p>
    <react-component count="0"></react-component>
    <p>
      Did you see that? That’s an Ember component. We are really living in the future.
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
