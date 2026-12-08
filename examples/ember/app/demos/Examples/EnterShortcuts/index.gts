// Port of demos/src/Examples/EnterShortcuts (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, Extension, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const CustomKeyboardShortcutExtension = Extension.create({
  name: 'customKeyboardShortcuts',
  // Set a higher priority to make sure this extension is executed first before the default keyboard shortcuts (paragraph has 1000)
  priority: 3001,
  addKeyboardShortcuts() {
    return {
      'Ctrl-Enter': (ctx) => {
        // Creates a transaction with this custom meta set
        return ctx.editor.commands.setMeta('customKeyboardShortcutHandler', 'Ctrl-Enter');
      },
      'Meta-Enter': (ctx) => {
        // Creates a transaction with this custom meta set
        return ctx.editor.commands.setMeta('customKeyboardShortcutHandler', 'Meta-Enter');
      },
      'Shift-Enter': (ctx) => {
        return ctx.editor.commands.setMeta('customKeyboardShortcutHandler', 'Shift-Enter');
      },
    };
  },
});

const shortcuts = ['Ctrl-Enter', 'Meta-Enter', 'Shift-Enter'];

export default class EnterShortcuts extends Component {
  @tracked lastShortcut: string | null = null;

  editor = useEditor(this, {
    extensions: [StarterKit, CustomKeyboardShortcutExtension],
    // Listen for the custom meta set in the transaction
    onTransaction: ({ transaction }) => {
      const shortcut = transaction.getMeta('customKeyboardShortcutHandler') as string | undefined;

      if (shortcut && shortcuts.includes(shortcut)) {
        this.lastShortcut = shortcut;
      }
    },
    content: `
      <p>
        Hey, try to hit Shift+Enter, Ctrl+Enter or Meta+Enter. The last shortcut hit will be displayed above.
      </p>
    `,
  });

  editorState = useEditorState(this, {
    editor: this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
    }),
  });

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.editor.chain().focus().toggleItalic().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggleBold}} class={{if this.editorState.current.isBold "is-active"}}>
          Bold
        </button>
        <button type="button" {{on "click" this.toggleItalic}} class={{if this.editorState.current.isItalic "is-active"}}>
          Italic
        </button>
      </div>
      <div class="hint">
        {{#if this.lastShortcut}}
          {{this.lastShortcut}} was the last shortcut hit, and was handled by Ember
        {{else}}
          No shortcut has been hit yet, use Shift+Enter to trigger a shortcut handler
        {{/if}}
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
