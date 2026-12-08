// Port of demos/src/Examples/CSSModules (tiptap v3.35.2).
// The CSS module is processed by Vite (`*.module.css`), as upstream.
import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, type EditorStateSnapshot, useEditor, useEditorState } from 'ember-tiptap';

import styles from './index.module.css';
import './styles.scss';

const menuBarStateSelector = (ctx: EditorStateSnapshot<Editor>) => ({
  isBold: ctx.editor.isActive('bold') ?? false,
  isItalic: ctx.editor.isActive('italic') ?? false,
  isStrike: ctx.editor.isActive('strike') ?? false,
  isCode: ctx.editor.isActive('code') ?? false,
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
});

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
} satisfies Record<string, Command>;

const activeClass = (active: boolean) => (active ? 'is-active' : '');
const toolbarClass = `toolbar ${styles['toolbar']}`;

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: menuBarStateSelector,
  });

  get state() {
    return this.editorState.current;
  }

  run = (name: keyof typeof commands) => commands[name](this.args.editor);

  <template>
    <div class={{toolbarClass}}>
      <button type="button" {{on "click" (fn this.run "bold")}} class={{activeClass this.state.isBold}}>Bold</button>
      <button type="button" {{on "click" (fn this.run "italic")}} class={{activeClass this.state.isItalic}}>Italic</button>
      <button type="button" {{on "click" (fn this.run "strike")}} class={{activeClass this.state.isStrike}}>Strike</button>
      <button type="button" {{on "click" (fn this.run "code")}} class={{activeClass this.state.isCode}}>Code</button>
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
      <button type="button" {{on "click" (fn this.run "undo")}}>Undo</button>
      <button type="button" {{on "click" (fn this.run "redo")}}>Redo</button>
    </div>
  </template>
}

export default class CSSModules extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
      <h2>
        Hi there,
      </h2>
      <p>
        this is a <em>basic</em> example of <strong>Tiptap</strong>. Sure, there are all kind of basic text styles you’d probably expect from a text editor. But wait until you see the lists:
      </p>
      <ul>
        <li>
          That’s a bullet list with one …
        </li>
        <li>
          … or two list items.
        </li>
      </ul>
      <p>
        Isn’t that great? And all of that is editable. But wait, there’s more. Let’s try a code block:
      </p>
      <pre><code class="language-css">body {
  display: none;
}</code></pre>
      <p>
        I know, I know, this is impressive. It’s only the tip of the iceberg though. Give it a try and click a little bit around. Don’t forget to check the other examples too.
      </p>
      <blockquote>
        Wow, that’s amazing. Good work, boy! 👏
        <br />
        — Mom
      </blockquote>
    `,
  });

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
