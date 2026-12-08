// Port of demos/src/GuideNodeViews/Decorations (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import DecorationsExtension from './extension.ts';
import './styles.scss';

export default class Decorations extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, DecorationsExtension],
    content: `
    <p>
      This demo shows that ProseMirror decorations update visually without Ember re-renders.
    </p>
    <decorations>
      Click the button below to toggle decorations. The render counter in the label
      stays the same — but the decorations (highlights) update immediately.
    </decorations>
    <p>
      ProseMirror manages the contentDOM natively. The Ember component only
      re-renders when the node reference or position actually changes.
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
