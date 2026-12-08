// Port of demos/src/Extensions/CollaborationMapPositions (tiptap v3.35.2).
// Difference: upstream syncs with other browsers through y-webrtc (public signaling servers). Here
// a second editor on a second Y.Doc is kept in sync in the page (./local-sync.ts): insert a
// decoration in the first editor, then type in the second one to watch the decoration's mappable
// position follow the remote changes.
import Component from '@glimmer/component';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Placeholder } from '@tiptap/extensions';
import type { Node } from '@tiptap/pm/model';
import { Plugin, PluginKey } from '@tiptap/pm/state';
import { Decoration, DecorationSet } from '@tiptap/pm/view';
import { EditorContent, Extension, type MappablePosition, useEditor } from 'ember-tiptap';
import type * as Y from 'yjs';

import { createLocalPeers } from './local-sync.ts';
import './styles.scss';

/**
 * Creates a ProseMirror DecorationSet from a list of decoration data.
 * @returns A ProseMirror DecorationSet
 */
function createDecorations(data: MappablePosition[], doc: Node): DecorationSet {
  return DecorationSet.create(
    doc,
    data.map(({ position }) =>
      Decoration.widget(position, () => {
        const element = document.createElement('span');

        element.classList.add('decoration');

        return element;
      }),
    ),
  );
}

/**
 * The state of the DecorationsExtension ProseMirror plugin.
 */
interface PluginState {
  decorationData: MappablePosition[];
  decorations: DecorationSet;
}

const DecorationsPluginKey = new PluginKey<PluginState>('decorations');

/**
 * An extension that allows you to insert decorations into the editor. Inside
 * its ProseMirror plugin, it keeps track of the decoration data and
 * decorations.
 */
const DecorationsExtension = Extension.create({
  name: 'decorations',
  addProseMirrorPlugins() {
    const editor = this.editor;

    return [
      new Plugin<PluginState>({
        key: DecorationsPluginKey,
        state: {
          init: () => ({
            decorationData: [],
            decorations: DecorationSet.empty,
          }),
          apply(transaction, pluginState, _oldState, newState) {
            let decorationData = pluginState.decorationData;

            // If the transaction changes the document, update the decoration
            // positions
            if (transaction.docChanged) {
              decorationData = decorationData.map((position) => {
                const result = editor.utils.getUpdatedPosition(position, transaction);

                return result.position;
              });
            }

            // If the transaction adds a decoration, add it to the decoration data.
            const metadata = transaction.getMeta(DecorationsPluginKey) as MappablePosition | undefined;

            if (metadata) {
              decorationData.push(metadata);
            }

            return {
              decorationData,
              // Create new ProseMirror decorations in the positions determined
              // by the decoration data.
              decorations: createDecorations(decorationData, newState.doc),
            };
          },
        },
        props: {
          decorations: (state) => DecorationsPluginKey.getState(state)?.decorations,
        },
      }),
    ];
  },
});

const extensions = (document: Y.Doc, withDecorations: boolean) => [
  Document,
  Paragraph,
  Text,
  Collaboration.configure({
    document,
  }),
  Placeholder.configure({
    placeholder: 'Write something … It’ll be shared with everyone else looking at this example.',
  }),
  ...(withDecorations ? [DecorationsExtension] : []),
];

export default class CollaborationMapPositions extends Component {
  peers = createLocalPeers(this);

  editor = useEditor(this, { extensions: extensions(this.peers[0].doc, true) });

  remote = useEditor(this, { extensions: extensions(this.peers[1].doc, false) });

  insertDecoration = () =>
    this.editor.commands.command((props) => {
      const position = props.state.selection.from;
      const decorationData = this.editor.utils.createMappablePosition(position);

      props.tr.setMeta(DecorationsPluginKey, decorationData);

      return true;
    });

  <template>
    <div>
      <button type="button" {{on "click" this.insertDecoration}}>
        Insert decoration
      </button>
    </div>
    <EditorContent @editor={{this.editor}} />
    <div class="collab-peer">
      <p class="collab-peer-label">Remote peer (a second Y.Doc, synced in this page)</p>
      <EditorContent @editor={{this.remote}} />
    </div>
  </template>
}
