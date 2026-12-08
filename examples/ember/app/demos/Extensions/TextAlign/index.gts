// Port of demos/src/Extensions/TextAlign (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import TextAlignExtension from '@tiptap/extension-text-align';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

type Alignment = 'left' | 'center' | 'right' | 'justify';

export default class TextAlign extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Heading,
      TextAlignExtension.configure({
        types: ['heading', 'paragraph'],
      }),
    ],
    content: `
        <h2>Heading</h2>
        <p style="text-align: center">first paragraph</p>
        <p style="text-align: right">second paragraph</p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isLeft: ctx.editor.isActive({ textAlign: 'left' }) ?? false,
      isCenter: ctx.editor.isActive({ textAlign: 'center' }) ?? false,
      isRight: ctx.editor.isActive({ textAlign: 'right' }) ?? false,
      isJustify: ctx.editor.isActive({ textAlign: 'justify' }) ?? false,
      isHeading1: ctx.editor.isActive({ level: 1 }) ?? false,
      isHeading2: ctx.editor.isActive({ level: 2 }) ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  setAlign = (alignment: Alignment) => this.editor.chain().focus().setTextAlign(alignment).run();
  unsetAlign = () => this.editor.chain().focus().unsetTextAlign().run();
  toggleRight = () => this.editor.chain().focus().toggleTextAlign('right').run();
  h1 = () => this.editor.chain().focus().toggleHeading({ level: 1 }).run();
  h2 = () => this.editor.chain().focus().toggleHeading({ level: 2 }).run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" (fn this.setAlign "left")}} class={{if this.state.isLeft "is-active"}}>
          Left
        </button>
        <button type="button" {{on "click" (fn this.setAlign "center")}} class={{if this.state.isCenter "is-active"}}>
          Center
        </button>
        <button type="button" {{on "click" (fn this.setAlign "right")}} class={{if this.state.isRight "is-active"}}>
          Right
        </button>
        <button type="button" {{on "click" (fn this.setAlign "justify")}} class={{if this.state.isJustify "is-active"}}>
          Justify
        </button>
        <button type="button" {{on "click" this.unsetAlign}}>
          Unset text align
        </button>
        {{! upstream renders this button twice }}
        <button type="button" {{on "click" this.toggleRight}} class={{if this.state.isRight "is-active"}}>
          Toggle Right
        </button>
        <button type="button" {{on "click" this.toggleRight}} class={{if this.state.isRight "is-active"}}>
          Toggle Right
        </button>
        <button type="button" {{on "click" this.h1}} class={{if this.state.isHeading1 "is-active"}}>
          Toggle H1
        </button>
        <button type="button" {{on "click" this.h2}} class={{if this.state.isHeading2 "is-active"}}>
          Toggle H2
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
