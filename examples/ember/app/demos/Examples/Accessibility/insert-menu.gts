import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import { useEditorState } from 'ember-tiptap';
import { FloatingMenu } from 'ember-tiptap/menus';

import { focusFirstOnContainerFocus, menubarNav, type MenubarNavCallback } from './menubar-nav.ts';

const activeClass = (active: boolean) => (active ? 'is-active' : '');
const pressed = (value: boolean) => String(value);

/**
 * A floating menu for inserting new elements like lists, horizontal rules, etc.
 */
export default class InsertMenu extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => {
      const activeNode = ctx.editor.state.selection.$from.node(1);

      return {
        activeNodeType: (activeNode?.type.name ?? 'paragraph') as string,
      };
    },
  });

  get isBulletList() {
    return this.editorState.current.activeNodeType === 'bulletList';
  }

  get isOrderedList() {
    return this.editorState.current.activeNodeType === 'orderedList';
  }

  // On escape, focus the editor
  onEscape: MenubarNavCallback = (e) => {
    e.preventDefault();
    this.args.editor.chain().focus().run();
  };

  toggleBulletList = () => this.args.editor.chain().focus().toggleBulletList().run();
  toggleOrderedList = () => this.args.editor.chain().focus().toggleOrderedList().run();
  setHorizontalRule = () => this.args.editor.chain().focus().setHorizontalRule().run();
  setHardBreak = () => this.args.editor.chain().focus().setHardBreak().run();

  <template>
    <FloatingMenu
      @editor={{@editor}}
      aria-orientation="horizontal"
      role="menubar"
      aria-label="Insert Element menu"
      class="floating-menu"
      tabindex="0"
      {{menubarNav editor=@editor onEscape=this.onEscape}}
      {{on "focus" focusFirstOnContainerFocus}}
    >
      <button
        type="button"
        {{on "click" this.toggleBulletList}}
        class={{activeClass this.isBulletList}}
        aria-pressed={{pressed this.isBulletList}}
        aria-label="Bullet List"
        tabindex="-1"
      >
        Bullet list
      </button>
      <button
        type="button"
        {{on "click" this.toggleOrderedList}}
        class={{activeClass this.isOrderedList}}
        aria-pressed={{pressed this.isOrderedList}}
        aria-label="Ordered List"
        tabindex="-1"
      >
        Ordered List
      </button>
      <button type="button" {{on "click" this.setHorizontalRule}} aria-label="Horizontal rule" tabindex="-1">
        Horizontal rule
      </button>
      <button type="button" {{on "click" this.setHardBreak}} aria-label="Hard break" tabindex="-1">
        Hard break
      </button>
    </FloatingMenu>
  </template>
}
