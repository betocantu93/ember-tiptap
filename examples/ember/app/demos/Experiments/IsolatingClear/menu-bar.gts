import Component from '@glimmer/component';
import { useEditorState, type Editor } from 'ember-tiptap';

type Command = (editor: Editor) => void;

const commands = {
  bold: (e) => e.chain().focus().toggleBold().run(),
  italic: (e) => e.chain().focus().toggleItalic().run(),
  strike: (e) => e.chain().focus().toggleStrike().run(),
  code: (e) => e.chain().focus().toggleCode().run(),
  clearMarks: (e) => e.chain().focus().unsetAllMarks().run(),
  clearNodes: (e) => e.chain().focus().clearNodes().run(),
  paragraph: (e) => e.chain().focus().setParagraph().run(),
  h1: (e) => e.chain().focus().toggleHeading({ level: 1 }).run(),
  h2: (e) => e.chain().focus().toggleHeading({ level: 2 }).run(),
  h3: (e) => e.chain().focus().toggleHeading({ level: 3 }).run(),
  h4: (e) => e.chain().focus().toggleHeading({ level: 4 }).run(),
  h5: (e) => e.chain().focus().toggleHeading({ level: 5 }).run(),
  h6: (e) => e.chain().focus().toggleHeading({ level: 6 }).run(),
  bulletList: (e) => e.chain().focus().toggleBulletList().run(),
  orderedList: (e) => e.chain().focus().toggleOrderedList().run(),
  codeBlock: (e) => e.chain().focus().toggleCodeBlock().run(),
  blockquote: (e) => e.chain().focus().toggleBlockquote().run(),
  horizontalRule: (e) => e.chain().focus().setHorizontalRule().run(),
  hardBreak: (e) => e.chain().focus().setHardBreak().run(),
  undo: (e) => e.chain().focus().undo().run(),
  redo: (e) => e.chain().focus().redo().run(),
  purple: (e) => e.chain().focus().setColor('#958DF1').run(),
} satisfies Record<string, Command>;

const activeClass = (active: boolean) => (active ? 'is-active' : '');

export default class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      canBold: ctx.editor.can().chain().focus().toggleBold().run() ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
      canItalic: ctx.editor.can().chain().focus().toggleItalic().run() ?? false,
      isStrike: ctx.editor.isActive('strike') ?? false,
      canStrike: ctx.editor.can().chain().focus().toggleStrike().run() ?? false,
      isCode: ctx.editor.isActive('code') ?? false,
      canCode: ctx.editor.can().chain().focus().toggleCode().run() ?? false,
      isParagraph: ctx.editor.isActive('paragraph') ?? false,
      isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
      isHeading2: ctx.editor.isActive('heading', { level: 2 }) ?? false,
      isHeading3: ctx.editor.isActive('heading', { level: 3 }) ?? false,
      isHeading4: ctx.editor.isActive('heading', { level: 4 }) ?? false,
      isHeading5: ctx.editor.isActive('heading', { level: 5 }) ?? false,
      isHeading6: ctx.editor.isActive('heading', { level: 6 }) ?? false,
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
      isOrderedList: ctx.editor.isActive('orderedList') ?? false,
      isCodeBlock: ctx.editor.isActive('codeBlock') ?? false,
      isBlockquote: ctx.editor.isActive('blockquote') ?? false,
      canUndo: ctx.editor.can().chain().focus().undo().run() ?? false,
      canRedo: ctx.editor.can().chain().focus().redo().run() ?? false,
      isPurple: ctx.editor.isActive('textStyle', { color: '#958DF1' }) ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  run = (name: keyof typeof commands) => commands[name](this.args.editor);

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" (fn this.run "bold")}} disabled={{if this.state.canBold false true}} class={{activeClass this.state.isBold}}>Bold</button>
        <button type="button" {{on "click" (fn this.run "italic")}} disabled={{if this.state.canItalic false true}} class={{activeClass this.state.isItalic}}>Italic</button>
        <button type="button" {{on "click" (fn this.run "strike")}} disabled={{if this.state.canStrike false true}} class={{activeClass this.state.isStrike}}>Strike</button>
        <button type="button" {{on "click" (fn this.run "code")}} disabled={{if this.state.canCode false true}} class={{activeClass this.state.isCode}}>Code</button>
        <button type="button" {{on "click" (fn this.run "clearMarks")}}>Clear marks</button>
        <button type="button" {{on "click" (fn this.run "clearNodes")}}>Clear nodes</button>
        <button type="button" {{on "click" (fn this.run "paragraph")}} class={{activeClass this.state.isParagraph}}>Paragraph</button>
        <button type="button" {{on "click" (fn this.run "h1")}} class={{activeClass this.state.isHeading1}}>H1</button>
        <button type="button" {{on "click" (fn this.run "h2")}} class={{activeClass this.state.isHeading2}}>H2</button>
        <button type="button" {{on "click" (fn this.run "h3")}} class={{activeClass this.state.isHeading3}}>H3</button>
        <button type="button" {{on "click" (fn this.run "h4")}} class={{activeClass this.state.isHeading4}}>H4</button>
        <button type="button" {{on "click" (fn this.run "h5")}} class={{activeClass this.state.isHeading5}}>H5</button>
        <button type="button" {{on "click" (fn this.run "h6")}} class={{activeClass this.state.isHeading6}}>H6</button>
        <button type="button" {{on "click" (fn this.run "bulletList")}} class={{activeClass this.state.isBulletList}}>Bullet list</button>
        <button type="button" {{on "click" (fn this.run "orderedList")}} class={{activeClass this.state.isOrderedList}}>Ordered list</button>
        <button type="button" {{on "click" (fn this.run "codeBlock")}} class={{activeClass this.state.isCodeBlock}}>Code block</button>
        <button type="button" {{on "click" (fn this.run "blockquote")}} class={{activeClass this.state.isBlockquote}}>Blockquote</button>
        <button type="button" {{on "click" (fn this.run "horizontalRule")}}>Horizontal rule</button>
        <button type="button" {{on "click" (fn this.run "hardBreak")}}>Hard break</button>
        <button type="button" {{on "click" (fn this.run "undo")}} disabled={{if this.state.canUndo false true}}>Undo</button>
        <button type="button" {{on "click" (fn this.run "redo")}} disabled={{if this.state.canRedo false true}}>Redo</button>
        <button type="button" {{on "click" (fn this.run "purple")}} class={{activeClass this.state.isPurple}}>Purple</button>
      </div>
    </div>
  </template>
}
