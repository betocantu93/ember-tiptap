// Port of demos/src/Extensions/CollaborationContentCheck (tiptap v3.35.2).
// The Y.Doc is created per demo instance instead of at module level.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState, type Editor } from 'ember-tiptap';
import * as Y from 'yjs';

class ReaderStatus extends Component<{ Args: { reader: Editor; contentError: string } }> {
  isEditable = useEditorState(this, {
    editor: () => this.args.reader,
    selector: (ctx) => ctx.editor.isEditable,
  });

  <template>
    <div class="output-group">
      <p>Reader is editable: {{if this.isEditable.current "yes" "no"}}</p>
      <p>Last content error: {{@contentError}}</p>
    </div>
  </template>
}

const destroyedWith = <T extends { destroy(): void }>(owner: object, value: T): T => {
  registerDestructor(owner, () => value.destroy());

  return value;
};

export default class CollaborationContentCheck extends Component {
  @tracked contentError = 'none';

  ydoc = destroyedWith(this, new Y.Doc());

  writer = useEditor(this, {
    extensions: [Document, Paragraph, Text, Heading, Collaboration.configure({ document: this.ydoc })],
  });

  // The reader's schema has no headings
  reader = useEditor(this, {
    extensions: [Document, Paragraph, Text, Collaboration.configure({ document: this.ydoc })],
    enableContentCheck: true,
    onContentError: ({ error }) => {
      this.contentError = error.message;
    },
  });

  addHeading = () =>
    this.writer
      .chain()
      .insertContentAt(this.writer.state.doc.content.size, '<h1>A heading</h1>')
      .run();

  headingsToParagraphs = () => this.writer.chain().selectAll().setParagraph().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.addHeading}}>
          Add a heading
        </button>
        <button type="button" {{on "click" this.headingsToParagraphs}}>
          Turn headings into paragraphs
        </button>
      </div>
    </div>

    <h2>Writer</h2>
    <EditorContent @editor={{this.writer}} />

    <h2>Reader with enableContentCheck</h2>
    <EditorContent @editor={{this.reader}} />

    <ReaderStatus @reader={{this.reader}} @contentError={{this.contentError}} />
  </template>
}
