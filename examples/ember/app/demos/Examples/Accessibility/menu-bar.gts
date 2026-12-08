import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import { useEditorState } from 'ember-tiptap';

import { menubarNav, type MenubarNavCallback } from './menubar-nav.ts';
import NodeTypeDropdown from './node-type-dropdown.gts';

const not = (value: boolean) => !value;

/**
 * An accessible static top menu bar for the editor
 */
export default class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => {
      return {
        canUndo: ctx.editor.can().chain().focus().undo().run(),
        canRedo: ctx.editor.can().chain().focus().redo().run(),
      };
    },
  });

  // Handle focus on alt + f10
  onKeydown: MenubarNavCallback = (event, { element }) => {
    if (event.altKey && event.key === 'F10') {
      event.preventDefault();
      element.querySelector('button')?.focus();
    }
  };

  undo = () => this.args.editor.chain().focus().undo().run();
  redo = () => this.args.editor.chain().focus().redo().run();

  <template>
    <div
      class="control-group"
      role="toolbar"
      aria-orientation="horizontal"
      aria-keyshortcuts="Alt+F10"
      {{menubarNav editor=@editor onKeydown=this.onKeydown}}
    >
      <div class="button-group">
        <NodeTypeDropdown @editor={{@editor}} />
        <button
          type="button"
          {{on "click" this.undo}}
          disabled={{not this.editorState.current.canUndo}}
          tabindex="-1"
          aria-label="Undo"
        >
          Undo
        </button>
        <button
          type="button"
          {{on "click" this.redo}}
          disabled={{not this.editorState.current.canRedo}}
          tabindex="-1"
          aria-label="Redo"
        >
          Redo
        </button>
      </div>
    </div>
  </template>
}
