// Port of demos/src/Experiments/ExtensionStorage (tiptap v3.35.2).
// Reads of `editor.storage` are autotracked, so the output updates after each transaction like
// upstream's re-render.
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import { CustomExtension, type CustomStorage } from './custom-extension.ts';
import './styles.scss';

export default class ExtensionStorage extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, CustomExtension],
    content: `
      <p>
        This is a radically reduced version of Tiptap. It has support for a document, with paragraphs and text. That’s it. It’s probably too much for real minimalists though.
      </p>
      <p>
        The paragraph extension is not really required, but you need at least one node. Sure, that node can be something different.
      </p>
    `,
  });

  get foo() {
    return (this.editor.storage as unknown as { custom: CustomStorage }).custom.foo;
  }

  <template>
    <EditorContent @editor={{this.editor}} />
    <div class="output-group">Reactive storage: {{this.foo}}</div>
  </template>
}
