// Port of demos/src/GuideNodeViews/ReactComponentContent (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import EmberComponent from './extension.ts';
import './styles.scss';

export default class ReactComponentContentDemo extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, EmberComponent],
    content: `
    <p>
      This is still the text editor you’re used to, but enriched with node views.
    </p>
    <react-component>This is editable. Press Enter to split the content, Shift+Enter for a line break, or Mod+Enter for a new component.</react-component>
    <p>
      Did you see that? That’s an Ember component. We are really living in the future.
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
