import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { Editor } from '@tiptap/core';
import { useEditorState } from 'ember-tiptap';
import { modifier } from 'ember-modifier';

const activeClass = (active: boolean) => (active ? 'is-active' : '');
const pressed = (value: boolean) => String(value);
const capitalize = (value: string) => value.slice(0, 1).toUpperCase() + value.slice(1);

type Command = (editor: Editor) => boolean;

const commands = {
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
} satisfies Record<string, Command>;

/**
 * Handles the heading dropdown
 */
export default class NodeTypeDropdown extends Component<{ Args: { editor: Editor } }> {
  @tracked isOpen = false;

  dropdown: HTMLElement | null = null;

  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => {
      const activeNode = ctx.editor.state.selection.$from.node(1);

      return {
        activeNodeType: (activeNode?.type.name ?? 'paragraph') as string,
        isParagraph: ctx.editor.isActive('paragraph'),
        isHeading1: ctx.editor.isActive('heading', { level: 1 }),
        isHeading2: ctx.editor.isActive('heading', { level: 2 }),
        isHeading3: ctx.editor.isActive('heading', { level: 3 }),
        isHeading4: ctx.editor.isActive('heading', { level: 4 }),
        isHeading5: ctx.editor.isActive('heading', { level: 5 }),
        isHeading6: ctx.editor.isActive('heading', { level: 6 }),
        isBulletList: ctx.editor.isActive('bulletList'),
        isOrderedList: ctx.editor.isActive('orderedList'),
        isCodeBlock: ctx.editor.isActive('codeBlock'),
        isBlockquote: ctx.editor.isActive('blockquote'),
      };
    },
  });

  get state() {
    return this.editorState.current;
  }

  // Closes the dropdown on a click outside of it.
  clickOutside = modifier((menu: HTMLElement) => {
    const handleClickOutside = (event: MouseEvent) => {
      if (!menu.contains(event.target as Node)) {
        this.isOpen = false;
      }
    };

    document.addEventListener('click', handleClickOutside);
    return () => {
      document.removeEventListener('click', handleClickOutside);
    };
  });

  registerDropdown = modifier((element: HTMLElement) => {
    this.dropdown = element;

    return () => {
      this.dropdown = null;
    };
  });

  onContainerKeyDown = (e: KeyboardEvent) => {
    // Escape or tab should close the dropdown if it's open
    if (this.isOpen && (e.key === 'Escape' || e.key === 'Tab')) {
      this.isOpen = false;
      if (e.key === 'Escape') {
        // Prevent the editor from handling the escape key
        e.preventDefault();
      }
    }
  };

  onTriggerClick = (e: MouseEvent) => {
    this.isOpen = !this.isOpen;
    e.stopPropagation();
  };

  onTriggerKeyDown = (e: KeyboardEvent) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      this.isOpen = !this.isOpen;
    }
  };

  // The first and last items close the dropdown when focus leaves it.
  onEdgeBlur = (e: FocusEvent) => {
    // Is it not within the dropdown? (Skipped when already closed: removing the focused item
    // on close blurs it during rendering.)
    if (this.isOpen && !this.dropdown?.contains(e.relatedTarget as Node)) {
      e.preventDefault();
      this.isOpen = false;
    }
  };

  run = (name: keyof typeof commands) => {
    commands[name](this.args.editor);
    this.isOpen = false;
  };

  <template>
    <div class="node-type-dropdown__container" {{this.clickOutside}} {{on "keydown" this.onContainerKeyDown}}>
      <button
        type="button"
        {{on "click" this.onTriggerClick}}
        {{on "keydown" this.onTriggerKeyDown}}
        aria-haspopup="true"
        aria-expanded={{if this.isOpen "true" "false"}}
        aria-controls="heading-dropdown"
        class="node-type-dropdown__trigger{{if this.isOpen ' is-active'}}"
        tabindex="-1"
      >
        Node Type:
        {{capitalize this.state.activeNodeType}}
      </button>
      {{#if this.isOpen}}
        <div
          id="node-type-dropdown"
          role="menu"
          aria-orientation="vertical"
          class="node-type-dropdown__items"
          {{this.registerDropdown}}
        >
          <button
            type="button"
            {{on "click" (fn this.run "paragraph")}}
            class={{activeClass this.state.isParagraph}}
            tabindex="-1"
            role="menuitem"
            aria-label="Paragraph"
            aria-pressed={{pressed this.state.isParagraph}}
            {{on "blur" this.onEdgeBlur}}
          >
            Paragraph
          </button>
          <button type="button" {{on "click" (fn this.run "h1")}} class={{activeClass this.state.isHeading1}} aria-pressed={{pressed this.state.isHeading1}} tabindex="-1" role="menuitem" aria-label="H1">
            H1
          </button>
          <button type="button" {{on "click" (fn this.run "h2")}} class={{activeClass this.state.isHeading2}} aria-pressed={{pressed this.state.isHeading2}} tabindex="-1" role="menuitem" aria-label="H2">
            H2
          </button>
          <button type="button" {{on "click" (fn this.run "h3")}} class={{activeClass this.state.isHeading3}} aria-pressed={{pressed this.state.isHeading3}} tabindex="-1" role="menuitem" aria-label="H3">
            H3
          </button>
          <button type="button" {{on "click" (fn this.run "h4")}} class={{activeClass this.state.isHeading4}} aria-pressed={{pressed this.state.isHeading4}} tabindex="-1" role="menuitem" aria-label="H4">
            H4
          </button>
          <button type="button" {{on "click" (fn this.run "h5")}} class={{activeClass this.state.isHeading5}} aria-pressed={{pressed this.state.isHeading5}} tabindex="-1" role="menuitem" aria-label="H5">
            H5
          </button>
          <button type="button" {{on "click" (fn this.run "h6")}} class={{activeClass this.state.isHeading6}} aria-pressed={{pressed this.state.isHeading6}} tabindex="-1" role="menuitem" aria-label="H6">
            H6
          </button>
          <button type="button" {{on "click" (fn this.run "bulletList")}} class={{activeClass this.state.isBulletList}} aria-pressed={{pressed this.state.isBulletList}} tabindex="-1" role="menuitem" aria-label="Bullet list">
            Bullet list
          </button>
          <button type="button" {{on "click" (fn this.run "orderedList")}} class={{activeClass this.state.isOrderedList}} aria-pressed={{pressed this.state.isOrderedList}} tabindex="-1" role="menuitem" aria-label="Ordered List">
            Ordered list
          </button>
          <button type="button" {{on "click" (fn this.run "codeBlock")}} class={{activeClass this.state.isCodeBlock}} aria-pressed={{pressed this.state.isCodeBlock}} tabindex="-1" role="menuitem" aria-label="Code block">
            Code block
          </button>
          <button
            type="button"
            {{on "click" (fn this.run "blockquote")}}
            class={{activeClass this.state.isBlockquote}}
            aria-pressed={{pressed this.state.isBlockquote}}
            tabindex="-1"
            role="menuitem"
            aria-label="Blockquote"
            {{on "blur" this.onEdgeBlur}}
          >
            Blockquote
          </button>
        </div>
      {{/if}}
    </div>
  </template>
}
