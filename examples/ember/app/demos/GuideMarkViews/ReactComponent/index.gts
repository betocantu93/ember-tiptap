// Port of demos/src/GuideMarkViews/ReactComponent (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import ReactComponent from './extension.ts';
import './styles.scss';

export default class ReactComponentDemo extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, ReactComponent],
    content: `
    <p>
      This is still the text editor you’re used to, but enriched with node views.
    </p>
    <react-component>Sub-text</react-component>
    <p>
      Did you see that? That’s an Ember component. We are really living in the future.
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
