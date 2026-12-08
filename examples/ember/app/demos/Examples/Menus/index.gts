// Port of demos/src/Examples/Menus (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';
import { BubbleMenu, FloatingMenu } from 'ember-tiptap/menus';

import './styles.scss';

const activeClass = (active: boolean) => (active ? 'is-active' : '');

export default class Menus extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
      <p>
        Try to select <em>this text</em> to see what we call the bubble menu.
      </p>
      <p>
        Neat, isn’t it? Add an empty paragraph to see the floating menu.
      </p>
    `,
  });

  editorState = useEditorState(this, {
    editor: this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
      isStrike: ctx.editor.isActive('strike') ?? false,
      isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
      isHeading2: ctx.editor.isActive('heading', { level: 2 }) ?? false,
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.editor.chain().focus().toggleItalic().run();
  toggleStrike = () => this.editor.chain().focus().toggleStrike().run();
  toggleH1 = () => this.editor.chain().focus().toggleHeading({ level: 1 }).run();
  toggleH2 = () => this.editor.chain().focus().toggleHeading({ level: 2 }).run();
  toggleBulletList = () => this.editor.chain().focus().toggleBulletList().run();

  <template>
    <BubbleMenu class="bubble-menu" @editor={{this.editor}}>
      <button type="button" {{on "click" this.toggleBold}} class={{activeClass this.state.isBold}}>Bold</button>
      <button type="button" {{on "click" this.toggleItalic}} class={{activeClass this.state.isItalic}}>Italic</button>
      <button type="button" {{on "click" this.toggleStrike}} class={{activeClass this.state.isStrike}}>Strike</button>
    </BubbleMenu>

    <FloatingMenu class="floating-menu" @editor={{this.editor}}>
      <button type="button" {{on "click" this.toggleH1}} class={{activeClass this.state.isHeading1}}>H1</button>
      <button type="button" {{on "click" this.toggleH2}} class={{activeClass this.state.isHeading2}}>H2</button>
      <button type="button" {{on "click" this.toggleBulletList}} class={{activeClass this.state.isBulletList}}>Bullet list</button>
    </FloatingMenu>

    <EditorContent @editor={{this.editor}} />
  </template>
}
