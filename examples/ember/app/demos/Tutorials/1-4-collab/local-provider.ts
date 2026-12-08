import * as Y from 'yjs';

type Message =
  | { type: 'sync-request'; stateVector: Uint8Array }
  | { type: 'update'; update: Uint8Array };

const REMOTE = Symbol('local-provider');

/**
 * A stand-in for `TiptapCollabProvider` that needs no server: it syncs a Y.Doc with every other
 * doc of the same `name` in this browser (other tabs, other instances on the page) over a
 * BroadcastChannel. On connect it asks the others for what it is missing.
 */
export class LocalProvider {
  #channel: BroadcastChannel;
  #document: Y.Doc;

  constructor({ name, document }: { name: string; document: Y.Doc }) {
    this.#document = document;
    this.#channel = new BroadcastChannel(`ember-tiptap-tutorial-collab:${name}`);
    this.#channel.addEventListener('message', this.#onMessage);
    document.on('update', this.#onUpdate);

    this.#post({ type: 'sync-request', stateVector: Y.encodeStateVector(document) });
  }

  #post(message: Message) {
    this.#channel.postMessage(message);
  }

  #onUpdate = (update: Uint8Array, origin: unknown) => {
    if (origin !== REMOTE) {
      this.#post({ type: 'update', update });
    }
  };

  #onMessage = (event: MessageEvent<Message>) => {
    const message = event.data;

    if (message.type === 'sync-request') {
      this.#post({ type: 'update', update: Y.encodeStateAsUpdate(this.#document, message.stateVector) });
    } else {
      Y.applyUpdate(this.#document, message.update, REMOTE);
    }
  };

  destroy() {
    this.#document.off('update', this.#onUpdate);
    this.#channel.removeEventListener('message', this.#onMessage);
    this.#channel.close();
  }
}
