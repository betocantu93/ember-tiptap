// Port of demos/src/Extensions/Collaboration (tiptap v3.35.2).
// Difference: upstream syncs one editor with other browsers through y-webrtc (public signaling
// servers). Here two editors on two Y.Docs are kept in sync in the page (./local-sync.ts), so
// typing in one shows up in the other.
import Component from '@glimmer/component';
import CollaborationExtension from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Placeholder } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';
import type * as Y from 'yjs';

import { createLocalPeers } from './local-sync.ts';
import './styles.scss';

const extensions = (document: Y.Doc) => [
  Document,
  Paragraph,
  Text,
  CollaborationExtension.configure({
    document,
  }),
  Placeholder.configure({
    placeholder: 'Write something … It’ll be shared with everyone else looking at this example.',
  }),
];

export default class Collaboration extends Component {
  peers = createLocalPeers(this);

  editorA = useEditor(this, { extensions: extensions(this.peers[0].doc) });

  editorB = useEditor(this, { extensions: extensions(this.peers[1].doc) });

  <template>
    <div class="collab-peer">
      <p class="collab-peer-label">Peer A</p>
      <EditorContent @editor={{this.editorA}} />
    </div>
    <div class="collab-peer">
      <p class="collab-peer-label">Peer B (a second Y.Doc, synced in this page)</p>
      <EditorContent @editor={{this.editorB}} />
    </div>
  </template>
}
