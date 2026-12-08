import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import { useEditorState, type EditorStateSnapshot } from 'ember-tiptap';

function selector(ctx: EditorStateSnapshot<Editor>) {
  return {
    // Text formatting
    isBold: ctx.editor.isActive('bold') ?? false,
    isItalic: ctx.editor.isActive('italic') ?? false,
    isStrike: ctx.editor.isActive('strike') ?? false,
    isHighlight: ctx.editor.isActive('highlight') ?? false,

    // Text alignment
    isAlignLeft: ctx.editor.isActive({ textAlign: 'left' }) ?? false,
    isAlignCenter: ctx.editor.isActive({ textAlign: 'center' }) ?? false,
    isAlignRight: ctx.editor.isActive({ textAlign: 'right' }) ?? false,
    isAlignJustify: ctx.editor.isActive({ textAlign: 'justify' }) ?? false,

    // Block types
    isParagraph: ctx.editor.isActive('paragraph') ?? false,
    isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
    isHeading2: ctx.editor.isActive('heading', { level: 2 }) ?? false,
    isHeading3: ctx.editor.isActive('heading', { level: 3 }) ?? false,
  };
}

const commands = {
  h1: (e) => e.chain().focus().toggleHeading({ level: 1 }).run(),
  h2: (e) => e.chain().focus().toggleHeading({ level: 2 }).run(),
  h3: (e) => e.chain().focus().toggleHeading({ level: 3 }).run(),
  paragraph: (e) => e.chain().focus().setParagraph().run(),
  bold: (e) => e.chain().focus().toggleBold().run(),
  italic: (e) => e.chain().focus().toggleItalic().run(),
  strike: (e) => e.chain().focus().toggleStrike().run(),
  highlight: (e) => e.chain().focus().toggleHighlight().run(),
  left: (e) => e.chain().focus().setTextAlign('left').run(),
  center: (e) => e.chain().focus().setTextAlign('center').run(),
  right: (e) => e.chain().focus().setTextAlign('right').run(),
  justify: (e) => e.chain().focus().setTextAlign('justify').run(),
} satisfies Record<string, (editor: Editor) => boolean>;

const activeClass = (active: boolean) => (active ? 'is-active' : '');

export default class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector,
  });

  get state() {
    return this.editorState.current;
  }

  run = (name: keyof typeof commands) => commands[name](this.args.editor);

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" (fn this.run "h1")}} class={{activeClass this.state.isHeading1}}>H1</button>
        <button type="button" {{on "click" (fn this.run "h2")}} class={{activeClass this.state.isHeading2}}>H2</button>
        <button type="button" {{on "click" (fn this.run "h3")}} class={{activeClass this.state.isHeading3}}>H3</button>
        <button type="button" {{on "click" (fn this.run "paragraph")}} class={{activeClass this.state.isParagraph}}>Paragraph</button>
        <button type="button" {{on "click" (fn this.run "bold")}} class={{activeClass this.state.isBold}}>Bold</button>
        <button type="button" {{on "click" (fn this.run "italic")}} class={{activeClass this.state.isItalic}}>Italic</button>
        <button type="button" {{on "click" (fn this.run "strike")}} class={{activeClass this.state.isStrike}}>Strike</button>
        <button type="button" {{on "click" (fn this.run "highlight")}} class={{activeClass this.state.isHighlight}}>Highlight</button>
        <button type="button" {{on "click" (fn this.run "left")}} class={{activeClass this.state.isAlignLeft}}>Left</button>
        <button type="button" {{on "click" (fn this.run "center")}} class={{activeClass this.state.isAlignCenter}}>Center</button>
        <button type="button" {{on "click" (fn this.run "right")}} class={{activeClass this.state.isAlignRight}}>Right</button>
        <button type="button" {{on "click" (fn this.run "justify")}} class={{activeClass this.state.isAlignJustify}}>Justify</button>
      </div>
    </div>
  </template>
}
