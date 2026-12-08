// Port of demos/src/Experiments/OnDelete (tiptap v3.35.2).
// Difference: reads the delete event's `newFrom` (upstream's `newPos` is undefined and throws),
// and only reports node deletions (mark deletions have no `node`).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class OnDelete extends Component {
  @tracked mostRecentDeletion: string | null = null;

  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
      <p>
        Try to delete this text.
      </p>
      `,
    onDelete: (props) => {
      // Upstream destructures `newPos`, which tiptap 3's delete event doesn't have (so its
      // `nodeAt(undefined)` throws): `newFrom` is the node's new position.
      if (props.type !== 'node') {
        return;
      }

      const { node, transaction, newFrom } = props;
      const newNode = transaction.doc.nodeAt(newFrom);
      this.mostRecentDeletion = `${node.toString()} -> ${newNode?.toString()}`;
    },
  });

  <template>
    <div class="control-group">
      <div class="hint">Most recent deletion: {{this.mostRecentDeletion}}</div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
