// Port of demos/src/Extensions/UniqueID (tiptap v3.35.2).
import Component from '@glimmer/component';
import UniqueIDExtension from '@tiptap/extension-unique-id';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class UniqueID extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      UniqueIDExtension.configure({
        types: ['heading', 'paragraph'],
      }),
    ],
    content: `
      <h1>
        This is a very unique heading.
      </h1>
      <p>
        This is a unique paragraph. It’s so unique, it even has an ID attached to it.
      </p>
      <p>
        And this one, too.
      </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
