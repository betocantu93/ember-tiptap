// Port of demos/src/GuideNodeViews/JavaScriptContent (tiptap v3.35.2).
// Vue-only upstream; the node view is plain JavaScript (no framework), only the host is Ember.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import NodeView from './extension.ts';
import './styles.scss';

export default class JavaScriptContentDemo extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, NodeView],
    content: `
        <p>
          This is still the text editor you’re used to, but enriched with node views.
        </p>
        <node-view>
          <p>This is editable.</p>
        </node-view>
        <p>
          Did you see that? That’s a JavaScript node view. We are really living in the future.
        </p>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
