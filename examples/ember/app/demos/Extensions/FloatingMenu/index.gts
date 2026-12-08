// Port of demos/src/Extensions/FloatingMenu (tiptap v3.35.2), with `FloatingMenu` from
// `ember-tiptap/menus`.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';
import { FloatingMenu as FloatingMenuComponent } from 'ember-tiptap/menus';

import './styles.scss';

export default class FloatingMenu extends Component {
  @tracked isEditable = true;

  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
      <p>
        This is an example of a Medium-like editor. Enter a new line and some buttons will appear.
      </p>
      <p></p>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
      isHeading2: ctx.editor.isActive('heading', { level: 2 }) ?? false,
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
    }),
  });

  toggleEditable = () => {
    this.isEditable = !this.isEditable;
    this.editor.setEditable(this.isEditable);
  };

  h1 = () => this.editor.chain().focus().toggleHeading({ level: 1 }).run();
  h2 = () => this.editor.chain().focus().toggleHeading({ level: 2 }).run();
  bulletList = () => this.editor.chain().focus().toggleBulletList().run();

  <template>
    <div class="control-group">
      <label>
        <input type="checkbox" checked={{this.isEditable}} {{on "change" this.toggleEditable}} />
        Editable
      </label>
    </div>
    <FloatingMenuComponent @editor={{this.editor}}>
      <div class="floating-menu" data-testid="floating-menu">
        <button
          type="button"
          {{on "click" this.h1}}
          class={{if this.editorState.current.isHeading1 "is-active"}}
        >
          H1
        </button>
        <button
          type="button"
          {{on "click" this.h2}}
          class={{if this.editorState.current.isHeading2 "is-active"}}
        >
          H2
        </button>
        <button
          type="button"
          {{on "click" this.bulletList}}
          class={{if this.editorState.current.isBulletList "is-active"}}
        >
          Bullet list
        </button>
      </div>
    </FloatingMenuComponent>
    <EditorContent @editor={{this.editor}} />
  </template>
}
