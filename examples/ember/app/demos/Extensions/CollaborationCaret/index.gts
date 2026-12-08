// Port of demos/src/Extensions/CollaborationCaret (tiptap v3.35.2).
// Difference: upstream syncs with other browsers through y-webrtc (public signaling servers). Here
// two editors on two Y.Docs, each with its own Awareness, are kept in sync in the page
// (./local-sync.ts), so each editor shows the other one's caret. Upstream's React.StrictMode
// wrapper has no Ember equivalent.
import Component from '@glimmer/component';
import Collaboration from '@tiptap/extension-collaboration';
import CollaborationCaretExtension from '@tiptap/extension-collaboration-caret';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Placeholder } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import { createLocalPeers, type LocalPeer } from './local-sync.ts';
import './styles.scss';

const extensions = (peer: LocalPeer, user: { name: string; color: string }) => [
  Document,
  Paragraph,
  Text,
  Collaboration.configure({
    document: peer.doc,
  }),
  CollaborationCaretExtension.configure({
    provider: peer.provider,
    user,
  }),
  Placeholder.configure({
    placeholder: 'Write something … It’ll be shared with everyone else looking at this example.',
  }),
];

export default class CollaborationCaret extends Component {
  peers = createLocalPeers(this);

  editorA = useEditor(this, {
    extensions: extensions(this.peers[0], { name: 'Cyndi Lauper', color: '#f783ac' }),
  });

  editorB = useEditor(this, {
    extensions: extensions(this.peers[1], { name: 'Tyler Daniel', color: '#94FADB' }),
  });

  <template>
    <div class="collab-peer">
      <p class="collab-peer-label">Cyndi Lauper</p>
      <EditorContent @editor={{this.editorA}} />
    </div>
    <div class="collab-peer">
      <p class="collab-peer-label">Tyler Daniel (a second Y.Doc, synced in this page)</p>
      <EditorContent @editor={{this.editorB}} />
    </div>
  </template>
}
