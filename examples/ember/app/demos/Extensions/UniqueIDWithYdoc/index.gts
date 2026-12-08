// Port of demos/src/Extensions/UniqueIDWithYdoc (tiptap v3.35.2).
// Difference: upstream builds the Y.Doc with `TiptapTransformer.toYdoc` from
// @hocuspocus/transformer, which the examples app does not depend on. Here the same document is
// converted with y-tiptap's `prosemirrorJSONToYDoc` (what the transformer uses), into the same
// 'default' fragment, using the demo's own schema. The Y.Doc is created per demo instance.
import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import UniqueIDExtension from '@tiptap/extension-unique-id';
import { prosemirrorJSONToYDoc } from '@tiptap/y-tiptap';
import { EditorContent, getSchema, useEditor } from 'ember-tiptap';

import './styles.scss';

const json = {
  type: 'doc',
  content: [
    {
      type: 'heading',
      attrs: { level: 1 },
      content: [{ type: 'text', text: 'This is a predefined, collaborative ydoc' }],
    },
    {
      type: 'paragraph',
      content: [{ type: 'text', text: "Let's see how this works out." }],
    },
    {
      type: 'paragraph',
      content: [{ type: 'text', text: 'This should now generate unique IDs correctly' }],
    },
  ],
};

const createDoc = () => prosemirrorJSONToYDoc(getSchema([Document, Heading, Paragraph, Text]), json, 'default');

const destroyedWith = <T extends { destroy(): void }>(owner: object, value: T): T => {
  registerDestructor(owner, () => value.destroy());

  return value;
};

export default class UniqueIDWithYdoc extends Component {
  doc = destroyedWith(this, createDoc());

  editor = useEditor(this, {
    extensions: [
      Document,
      Heading,
      Paragraph,
      Text,
      Collaboration.configure({
        document: this.doc,
      }),
      UniqueIDExtension.configure({
        types: ['heading', 'paragraph'],
        filterTransaction: () => true,
      }),
    ],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
