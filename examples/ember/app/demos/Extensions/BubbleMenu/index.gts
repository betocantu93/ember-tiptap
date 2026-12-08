// Port of demos/src/Extensions/BubbleMenu (tiptap v3.35.2), with `BubbleMenu` from
// `ember-tiptap/menus`.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import {
  EditorContent,
  findParentNode,
  posToDOMRect,
  useEditor,
  useEditorState,
} from 'ember-tiptap';
import { BubbleMenu as BubbleMenuComponent } from 'ember-tiptap/menus';

import './styles.scss';

const formatOptions = { placement: 'bottom', offset: 8, flip: true } as const;
const listOptions = { placement: 'top-start', offset: 8 } as const;

export default class BubbleMenu extends Component {
  @tracked showMenu = true;
  @tracked isEditable = true;

  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
      <p>
        Hey, try to select some text here. There will popup a menu for selecting some inline styles. Remember: you have full control about content and styling of this menu.
      </p>
      <ul>
        <li>Select any item to display a global menu</li>
        <li>Item 1</li>
        <li>Item 2</li>
        <li>Item 3</li>
        <li>Item 4</li>
      </ul>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
      isStrikethrough: ctx.editor.isActive('strike') ?? false,
    }),
  });

  toggleMenu = () => {
    this.showMenu = !this.showMenu;
    this.editor.commands.focus();
  };

  toggleEditable = () => {
    this.isEditable = !this.isEditable;
    this.editor.setEditable(this.isEditable);
  };

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.editor.chain().focus().toggleItalic().run();
  toggleStrike = () => this.editor.chain().focus().toggleStrike().run();

  shouldShowListMenu = () => this.editor.isActive('bulletList') || this.editor.isActive('orderedList');

  getListElement = () => {
    const parentNode = findParentNode(
      (node) => node.type.name === 'bulletList' || node.type.name === 'orderedList',
    )(this.editor.state.selection);

    if (parentNode) {
      const domRect = posToDOMRect(
        this.editor.view,
        parentNode.start,
        parentNode.start + parentNode.node.nodeSize,
      );

      return {
        getBoundingClientRect: () => domRect,
        getClientRects: () => [domRect],
      };
    }

    return null;
  };

  toggleListType = () => {
    const chain = this.editor.chain().focus();

    if (this.editor.isActive('bulletList')) {
      chain.toggleOrderedList();
    } else {
      chain.toggleBulletList();
    }

    chain.run();
  };

  <template>
    <button type="button" {{on "click" this.toggleMenu}}>
      Toggle menu
    </button>
    <div class="control-group">
      <label>
        <input type="checkbox" checked={{this.isEditable}} {{on "change" this.toggleEditable}} />
        Editable
      </label>
    </div>

    {{#if this.showMenu}}
      <BubbleMenuComponent @editor={{this.editor}} @options={{formatOptions}}>
        <div class="bubble-menu">
          <button
            type="button"
            {{on "click" this.toggleBold}}
            class={{if this.editorState.current.isBold "is-active"}}
          >
            Bold
          </button>
          <button
            type="button"
            {{on "click" this.toggleItalic}}
            class={{if this.editorState.current.isItalic "is-active"}}
          >
            Italic
          </button>
          <button
            type="button"
            {{on "click" this.toggleStrike}}
            class={{if this.editorState.current.isStrikethrough "is-active"}}
          >
            Strike
          </button>
        </div>
      </BubbleMenuComponent>

      <BubbleMenuComponent
        @editor={{this.editor}}
        @shouldShow={{this.shouldShowListMenu}}
        @getReferencedVirtualElement={{this.getListElement}}
        @options={{listOptions}}
      >
        <div class="bubble-menu">
          <button type="button" {{on "click" this.toggleListType}}>
            Toggle list type
          </button>
        </div>
      </BubbleMenuComponent>
    {{/if}}
    <EditorContent @editor={{this.editor}} />
  </template>
}
