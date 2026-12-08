// Port of demos/src/Experiments/CollaborationAnnotation (tiptap v3.35.2, Vue only upstream).
// Both clients live in the page, as upstream. The Vue `shallowRef` client list becomes a
// `Client` class with tracked fields; `v-model` on the drafts becomes a tracked field plus an
// `input` listener. The landscape image is bundled with the demo instead of served from
// upstream's public folder.
import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { getSchema } from '@tiptap/core';
import Collaboration from '@tiptap/extension-collaboration';
import Image from '@tiptap/extension-image';
import StarterKit from '@tiptap/starter-kit';
import { prosemirrorJSONToYXmlFragment } from '@tiptap/y-tiptap';
import { EditorContent, useEditor, type Editor } from 'ember-tiptap';
import * as Y from 'yjs';

import AnnotationList from './annotation-list.gts';
import { connectDocuments } from './connectDocuments.ts';
import { content } from './content.ts';
import CollaborationAnnotation from './extension/index.ts';
import type { Annotation, ResolvedAnnotation } from './extension/types/Annotation.ts';
import { moveSelectedBlock } from './moveSelectedBlock.ts';
import './styles.scss';

class Client {
  name: string;
  document: Y.Doc;
  editor: Editor;
  @tracked draft: string;
  @tracked annotations: ResolvedAnnotation[] = [];
  @tracked stored = '{}';
  @tracked content: string;

  constructor(owner: object, index: number, document: Y.Doc, draft: string) {
    this.name = `Client ${index + 1}`;
    this.document = document;
    this.draft = draft;
    this.editor = useEditor(owner, {
      extensions: [
        StarterKit.configure({ undoRedo: false }),
        Image,
        Collaboration.configure({ document }),
        CollaborationAnnotation.configure({
          map: document.getMap<Annotation>('annotations'),
          onUpdate: (annotations) => this.refresh(annotations),
        }),
      ],
      onSelectionUpdate: () => this.refresh(),
    });
    this.content = JSON.stringify(this.editor.getJSON(), null, 2);
  }

  refresh(annotations?: ResolvedAnnotation[]) {
    this.annotations = annotations ?? this.annotations;
    this.stored = JSON.stringify(this.document.getMap('annotations').toJSON(), null, 2);
    this.content = JSON.stringify(this.editor.getJSON(), null, 2);
  }

  get canAnnotate() {
    return this.editor.can().addAnnotation(this.draft);
  }

  get canUndo() {
    return this.editor.can().undo();
  }

  get canRedo() {
    return this.editor.can().redo();
  }

  updateDraft = (event: Event) => {
    this.draft = (event.target as HTMLInputElement).value;
  };

  annotate = () => this.editor.commands.addAnnotation(this.draft);
  moveBlock = () => moveSelectedBlock(this.editor);
  undo = () => this.editor.commands.undo();
  redo = () => this.editor.commands.redo();
}

const preventDefault = (event: Event) => event.preventDefault();

const plusOne = (index: number) => index + 1;

export default class CollaborationAnnotationDemo extends Component {
  @tracked syncPaused = false;

  documents = [new Y.Doc(), new Y.Doc()] as const;
  disconnect: () => void;
  clients: Client[];

  constructor(owner: Owner, args: object) {
    super(owner, args);

    const [first, second] = this.documents;

    prosemirrorJSONToYXmlFragment(getSchema([StarterKit, Image]), content, first.getXmlFragment('default'));
    Y.applyUpdate(second, Y.encodeStateAsUpdate(first));
    this.disconnect = connectDocuments(first, second);

    const drafts = ['A text or image annotation', 'Another annotation'];

    this.clients = this.documents.map((document, index) => new Client(this, index, document, drafts[index]!));

    // Registered after the editors' destructors, so it runs after them.
    registerDestructor(this, () => {
      this.disconnect();
      this.documents.forEach((document) => document.destroy());
    });
  }

  toggleSync = () => {
    if (this.syncPaused) {
      const [first, second] = this.documents;
      const firstUpdate = Y.encodeStateAsUpdate(first, Y.encodeStateVector(second));
      const secondUpdate = Y.encodeStateAsUpdate(second, Y.encodeStateVector(first));

      this.disconnect = connectDocuments(first, second);
      Y.applyUpdate(first, secondUpdate);
      Y.applyUpdate(second, firstUpdate);
    } else {
      this.disconnect();
    }

    this.syncPaused = !this.syncPaused;
  };

  <template>
    <div class="annotation-demo">
      <div class="control-group">
        <button type="button" {{on "click" this.toggleSync}}>{{if this.syncPaused "Resume sync" "Pause sync"}}</button>
      </div>
      <div class="annotation-clients">
        {{#each this.clients key="name" as |client index|}}
          <section class="annotation-client" aria-label={{client.name}}>
            <div class="control-group">
              <h2>{{client.name}}</h2>
              <label for="annotation-text-{{index}}">Annotation</label>
              <input
                id="annotation-text-{{index}}"
                value={{client.draft}}
                placeholder="Write an annotation"
                {{on "input" client.updateDraft}}
              />
              <div class="button-group">
                <button
                  type="button"
                  disabled={{if client.canAnnotate false true}}
                  {{on "mousedown" preventDefault}}
                  {{on "click" client.annotate}}
                >
                  Annotate
                </button>
                <button type="button" {{on "mousedown" preventDefault}} {{on "click" client.moveBlock}}>
                  Move block to end
                </button>
                <button type="button" disabled={{if client.canUndo false true}} {{on "click" client.undo}}>
                  Undo
                </button>
                <button type="button" disabled={{if client.canRedo false true}} {{on "click" client.redo}}>
                  Redo
                </button>
              </div>
            </div>

            <EditorContent @editor={{client.editor}} class="annotation-editor editor-{{plusOne index}}" />

            <AnnotationList @editor={{client.editor}} @annotations={{client.annotations}} />

            <details class="output-group">
              <summary>Stored Y.Map annotations</summary>
              <pre data-testid="annotations-{{index}}">{{client.stored}}</pre>
            </details>
            <details class="output-group">
              <summary>Document JSON without annotations</summary>
              <pre data-testid="document-{{index}}">{{client.content}}</pre>
            </details>
          </section>
        {{/each}}
      </div>
    </div>
  </template>
}
