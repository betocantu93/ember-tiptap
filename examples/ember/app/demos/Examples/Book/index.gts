// Port of demos/src/Examples/Book (tiptap v3.35.2): the whole of Moby-Dick in one editor.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { content } from './content.ts';
import MenuBar from './menu-bar.gts';
import './styles.scss';

export default class Book extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content,
    editorProps: {
      attributes: {
        spellcheck: 'false',
      },
    },
  });

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
