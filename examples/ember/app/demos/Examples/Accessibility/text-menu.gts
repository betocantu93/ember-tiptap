import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import { Selection } from '@tiptap/pm/state';
import { useEditorState } from 'ember-tiptap';
import { BubbleMenu } from 'ember-tiptap/menus';

import { focusFirstOnContainerFocus, menubarNav, type MenubarNavCallback } from './menubar-nav.ts';

const not = (value: boolean) => !value;
const activeClass = (active: boolean) => (active ? 'is-active' : '');
const pressed = (value: boolean) => String(value);

/**
 * Handles formatting text with marks like bold, italic, etc.
 */
export default class TextMenu extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => {
      return {
        isBold: ctx.editor.isActive('bold'),
        canBold: ctx.editor.can().chain().focus().toggleBold().run(),
        isItalic: ctx.editor.isActive('italic'),
        canItalic: ctx.editor.can().chain().focus().toggleItalic().run(),
        isStrike: ctx.editor.isActive('strike'),
        canStrike: ctx.editor.can().chain().focus().toggleStrike().run(),
        isCode: ctx.editor.isActive('code'),
        canCode: ctx.editor.can().chain().focus().toggleCode().run(),
        canClearMarks: ctx.editor.can().chain().focus().unsetAllMarks().run(),
      };
    },
  });

  get state() {
    return this.editorState.current;
  }

  // On escape, focus the editor & dismiss the menu by moving the selection to the end of the selection
  onEscape: MenubarNavCallback = (e) => {
    e.preventDefault();
    this.args.editor
      .chain()
      .focus()
      .command(({ tr }) => {
        tr.setSelection(Selection.near(tr.selection.$to));
        return true;
      })
      .run();
  };

  toggleBold = () => this.args.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.args.editor.chain().focus().toggleItalic().run();
  toggleStrike = () => this.args.editor.chain().focus().toggleStrike().run();
  toggleCode = () => this.args.editor.chain().focus().toggleCode().run();
  unsetAllMarks = () => this.args.editor.chain().focus().unsetAllMarks().run();

  <template>
    <BubbleMenu
      @editor={{@editor}}
      aria-label="Text formatting menu"
      aria-orientation="horizontal"
      role="menubar"
      class="bubble-menu"
      tabindex="0"
      {{menubarNav editor=@editor onEscape=this.onEscape}}
      {{on "focus" focusFirstOnContainerFocus}}
    >
      <button
        type="button"
        {{on "click" this.toggleBold}}
        disabled={{not this.state.canBold}}
        class={{activeClass this.state.isBold}}
        aria-pressed={{pressed this.state.isBold}}
        aria-label="Bold"
        tabindex="-1"
      >
        Bold
      </button>
      <button
        type="button"
        {{on "click" this.toggleItalic}}
        disabled={{not this.state.canItalic}}
        class={{activeClass this.state.isItalic}}
        aria-pressed={{pressed this.state.isItalic}}
        aria-label="Italic"
        tabindex="-1"
      >
        Italic
      </button>
      <button
        type="button"
        {{on "click" this.toggleStrike}}
        disabled={{not this.state.canStrike}}
        class={{activeClass this.state.isStrike}}
        aria-pressed={{pressed this.state.isStrike}}
        tabindex="-1"
      >
        Strike
      </button>
      <button
        type="button"
        {{on "click" this.toggleCode}}
        disabled={{not this.state.canCode}}
        class={{activeClass this.state.isCode}}
        aria-pressed={{pressed this.state.isCode}}
        aria-label="Code"
        tabindex="-1"
      >
        Code
      </button>
      <button
        type="button"
        disabled={{not this.state.canClearMarks}}
        {{on "click" this.unsetAllMarks}}
        aria-label="Clear Marks"
        tabindex="-1"
      >
        Clear marks
      </button>
    </BubbleMenu>
  </template>
}
