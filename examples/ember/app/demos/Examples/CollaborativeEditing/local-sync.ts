// Copied from Extensions/CollaborationCaret/local-sync.ts (an ember-tiptap port helper).
// Local stand-in for upstream's y-webrtc provider: two Y.Docs (two "peers") in the page, kept in
// sync with Y.applyUpdate, plus a y-protocols Awareness per peer kept in sync the same way.
import { registerDestructor } from '@ember/destroyable';
import {
  applyAwarenessUpdate,
  Awareness,
  encodeAwarenessUpdate,
} from 'y-protocols/awareness';
import * as Y from 'yjs';

export interface LocalPeer {
  doc: Y.Doc;
  /** Has the `awareness` property CollaborationCaret reads from a provider. */
  provider: { awareness: Awareness };
}

const REMOTE = 'local-peer';

/**
 * Creates two peers whose documents and awareness states are synced in memory, destroyed with
 * `owner`.
 */
export function createLocalPeers(owner: object): [LocalPeer, LocalPeer] {
  const peers = [0, 1].map(() => {
    const doc = new Y.Doc();

    return { doc, provider: { awareness: new Awareness(doc) } };
  }) as [LocalPeer, LocalPeer];

  const link = (from: LocalPeer, to: LocalPeer) => {
    from.doc.on('update', (update: Uint8Array, origin: unknown) => {
      if (origin !== REMOTE) {
        Y.applyUpdate(to.doc, update, REMOTE);
      }
    });
    from.provider.awareness.on(
      'update',
      (
        { added, updated, removed }: { added: number[]; updated: number[]; removed: number[] },
        origin: unknown,
      ) => {
        if (origin !== REMOTE) {
          const changed = [...added, ...updated, ...removed];

          applyAwarenessUpdate(
            to.provider.awareness,
            encodeAwarenessUpdate(from.provider.awareness, changed),
            REMOTE,
          );
        }
      },
    );
  };

  link(peers[0], peers[1]);
  link(peers[1], peers[0]);

  registerDestructor(owner, () => {
    for (const peer of peers) {
      peer.provider.awareness.destroy();
      peer.doc.destroy();
    }
  });

  return peers;
}
