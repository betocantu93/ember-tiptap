// Port of demos/src/Extensions/CollaborationWithMenus (tiptap v3.35.2).
// Difference: upstream syncs one editor with other browsers through y-webrtc (public signaling
// servers). Here two editors (each with its bubble and floating menu) on two Y.Docs are kept in
// sync in the page (./local-sync.ts).
import Component from '@glimmer/component';

import { createLocalPeers } from './local-sync.ts';
import PeerEditor from './peer-editor.gts';
import './styles.scss';

export default class CollaborationWithMenus extends Component {
  peers = createLocalPeers(this);

  <template>
    <div class="collab-peer">
      <p class="collab-peer-label">Peer A</p>
      <PeerEditor @document={{this.peers.0.doc}} />
    </div>
    <div class="collab-peer">
      <p class="collab-peer-label">Peer B (a second Y.Doc, synced in this page)</p>
      <PeerEditor @document={{this.peers.1.doc}} />
    </div>
  </template>
}
