// Port of demos/src/Extensions/TrailingNode (tiptap v3.35.2).
import Component from '@glimmer/component';
import Code from '@tiptap/extension-code';
import CodeBlock from '@tiptap/extension-code-block';
import Document from '@tiptap/extension-document';
import { BulletList, ListItem } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { TrailingNode as TrailingNodeExtension } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class TrailingNode extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, TrailingNodeExtension, Code, BulletList, ListItem, CodeBlock],
    content: `
        <p>A paragraph</p>
        <pre><code>There should be a paragraph right after this one, because it is a code-block</code></pre>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
