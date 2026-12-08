// Port of demos/src/Experiments/IsolatingClear (tiptap v3.35.2).
import Component from '@glimmer/component';
import { ListItem } from '@tiptap/extension-list';
import { Color, TextStyle } from '@tiptap/extension-text-style';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, Node, useEditor } from 'ember-tiptap';

import { content } from './content.ts';
import MenuBar from './menu-bar.gts';
import './styles.scss';

const WrapperBlock = Node.create({
  name: 'wrapperBlock',

  group: 'block',

  isolating: true,

  content: 'block*',

  parseHTML() {
    return [{ tag: 'div[data-wrapper-block]' }];
  },

  renderHTML({ HTMLAttributes }) {
    return ['div', { ...HTMLAttributes, 'data-wrapper-block': true }, 0];
  },
});

export default class IsolatingClear extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      WrapperBlock,
      Color.configure({ types: [TextStyle.name, ListItem.name] }),
      TextStyle.configure({ types: [ListItem.name] } as Parameters<typeof TextStyle.configure>[0]),
    ],
    content,
  });

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
