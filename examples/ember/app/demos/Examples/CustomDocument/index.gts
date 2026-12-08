// Port of demos/src/Examples/CustomDocument (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import { Placeholder } from '@tiptap/extensions';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

const CustomDocument = Document.extend({
  content: 'heading block*',
});

export default class CustomDocumentDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      CustomDocument,
      StarterKit.configure({
        document: false,
        trailingNode: {
          node: 'paragraph',
        },
      }),
      Placeholder.configure({
        placeholder: ({ node }) => {
          if (node.type.name === 'heading') {
            return 'What’s the title?';
          }

          return 'Can you add some further context?';
        },
      }),
    ],
    content: `
      <h1>
        It’ll always have a heading …
      </h1>
      <p>
        … if you pass a custom document. That’s the beauty of having full control over the schema.
      </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
