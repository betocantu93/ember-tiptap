// Port of demos/src/Extensions/Focus (tiptap v3.35.2).
import Component from '@glimmer/component';
import Code from '@tiptap/extension-code';
import Document from '@tiptap/extension-document';
import { BulletList, ListItem } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Focus as FocusExtension } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class Focus extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      FocusExtension.configure({
        className: 'has-focus',
        mode: 'all',
      }),
      Code,
      BulletList,
      ListItem,
    ],
    autofocus: true,
    content: `
        <p>
          The focus extension adds a class to the focused node only. That enables you to add a custom styling to just that node. By default, it’ll add <code>.has-focus</code>, even to nested nodes.
        </p>
        <ul>
          <li>Nested elements (like this list item) will be focused with the default setting of <code>mode: all</code>.</li>
          <li>Otherwise the whole list will get the focus class, even when just a single list item is selected.</li>
        </ul>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
