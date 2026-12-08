// Port of demos/src/Markdown/Serialize (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Image from '@tiptap/extension-image';
import { TableKit } from '@tiptap/extension-table';
import { Markdown } from '@tiptap/markdown';
import StarterKit from '@tiptap/starter-kit';
import type { Editor } from '@tiptap/core';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Serialize extends Component {
  @tracked serializedContent = '';

  updateMarkdown = ({ editor: currentEditor }: { editor: Editor }) => {
    this.serializedContent = currentEditor.getMarkdown();
  };

  editor = useEditor(this, {
    extensions: [Markdown, StarterKit, Image, TableKit],
    content: `
      <p>In this demo, you can serialize Tiptap content into Markdown on the client-side via <code>@tiptap/markdown</code>.</p>
      <p>Feel free to edit this document to see the live-changes.</p>
      <p><strong>Bold and <em>italic</em> </strong>can end at the same word.</p>
      <p><u>Underlined text</u> exports as inline HTML. c++ is a good language, and c++ is nice.</p>
    `,
    onUpdate: this.updateMarkdown,
    onCreate: this.updateMarkdown,
  });

  <template>
    <div class="grid">
      <EditorContent class="editor-wrapper" @editor={{this.editor}} />
      <div class="preview">
        <pre>{{this.serializedContent}}</pre>
      </div>
    </div>
  </template>
}
