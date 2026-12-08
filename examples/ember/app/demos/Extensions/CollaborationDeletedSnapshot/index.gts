// Port of demos/src/Extensions/CollaborationDeletedSnapshot (tiptap v3.35.2).
// Like upstream, a plain ProseMirror EditorView (no Tiptap editor) with y-tiptap's ySyncPlugin.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { Schema, type Node } from '@tiptap/pm/model';
import { EditorState } from '@tiptap/pm/state';
import { EditorView } from '@tiptap/pm/view';
import { ySyncPlugin, ySyncPluginKey } from '@tiptap/y-tiptap';
import { modifier } from 'ember-modifier';
import * as Y from 'yjs';

const schema = new Schema({
  nodes: {
    doc: { content: 'paragraph+' },
    paragraph: {
      content: 'text*',
      attrs: { id: { default: null }, ychange: { default: null } },
      toDOM: (node: Node) => ['p', { 'data-id': node.attrs['id'] as string | null }, 0],
    },
    text: {},
  },
  marks: {
    ychange: {
      attrs: { type: {}, user: { default: null }, color: { default: null } },
      toDOM: (mark) => [mark.attrs['type'] === 'removed' ? 'del' : 'ins', 0],
    },
  },
});

interface Clients {
  document: Y.Doc;
  view: EditorView;
  previous: Y.Snapshot;
}

export default class CollaborationDeletedSnapshot extends Component {
  @tracked output = '';

  clients: Clients | null = null;

  setup = modifier((host: HTMLElement) => {
    const document = new Y.Doc({ gc: false });
    // eslint-disable-next-line @typescript-eslint/no-this-alias
    const demo = this;
    const view = new EditorView(host, {
      state: EditorState.create({
        schema,
        plugins: [ySyncPlugin(document.getXmlFragment('prosemirror'))],
      }),
      dispatchTransaction(this: EditorView, transaction) {
        this.updateState(this.state.apply(transaction));
        demo.output = JSON.stringify(this.state.doc.toJSON(), null, 2);
      },
    });

    view.dispatch(
      view.state.tr.replaceWith(0, view.state.doc.content.size, [
        schema.node('paragraph', { id: 'original' }, schema.text('Original text')),
        schema.node('paragraph', { id: 'remaining' }, schema.text('Remaining paragraph')),
      ]),
    );

    const previous = Y.snapshot(document);

    this.clients = { document, view, previous };

    return () => {
      this.clients = null;
      view.destroy();
      document.destroy();
    };
  });

  compare = () => {
    if (!this.clients) {
      return;
    }

    const { document, view, previous } = this.clients;
    const size = view.state.doc.firstChild!.nodeSize;

    view.dispatch(view.state.tr.delete(0, size));
    // eslint-disable-next-line @typescript-eslint/no-unsafe-call, @typescript-eslint/no-unsafe-member-access
    (ySyncPluginKey.getState(view.state) as { binding: { renderSnapshot(a: Y.Snapshot, b: Y.Snapshot): void } }).binding.renderSnapshot(
      Y.snapshot(document),
      previous,
    );
  };

  <template>
    <div>
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.compare}}>Delete the first paragraph and compare snapshots</button>
        </div>
      </div>
      <div {{this.setup}}></div>
      <div class="output-group">
        <pre>{{this.output}}</pre>
      </div>
    </div>
  </template>
}
