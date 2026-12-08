// Port of demos/src/Extensions/Selection (tiptap v3.35.2).
import Component from '@glimmer/component';
import Code from '@tiptap/extension-code';
import Document from '@tiptap/extension-document';
import { BulletList, ListItem } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Selection as SelectionExtension } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Selection extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      SelectionExtension.configure({
        className: 'selection',
      }),
      Code,
      BulletList,
      ListItem,
    ],
    content: `
        <p>
          The selection extension adds a class to the selected text when the editor loses focus. This lets you keep the selection visible even while the editor is blurred. By default, it adds the <code>.selection</code> class name.
        </p>
      `,

    onCreate: (ctx) => {
      ctx.editor.commands.setTextSelection({ from: 5, to: 30 });
    },
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
