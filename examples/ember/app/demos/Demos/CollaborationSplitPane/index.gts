// Port of demos/src/Demos/CollaborationSplitPane (tiptap v3.35.2).
// Difference: upstream connects both panes to Tiptap Cloud (TiptapCollabProvider, one room per
// day). Here the two panes' Y.Docs and Awareness instances are synced in the page
// (./local-sync.ts), so the status is always "connected" and the room exists only in this page.
// Upstream's provider `synced` handler (fill an empty document with the default content) runs
// when each editor is created.
import Component from '@glimmer/component';

import Editor from './editor.gts';
import { createLocalPeers } from './local-sync.ts';
import './styles.scss';

const room = `room.${new Date()
  .getFullYear()
  .toString()
  .slice(-2)}${new Date().getMonth() + 1}${new Date().getDate()}-ok`;

export default class CollaborationSplitPane extends Component {
  peers = createLocalPeers(this);

  <template>
    <div class="col-group">
      <Editor @peer={{this.peers.[0]}} @room={{room}} />
      <Editor @peer={{this.peers.[1]}} @room={{room}} />
    </div>
  </template>
}
