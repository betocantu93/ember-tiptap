// Port of demos/src/GuideContent/ExportHTML (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class ExportHTML extends Component {
  @tracked html: string | null = null;

  editor = useEditor(this, {
    content: `
        <p>
          Wow, this editor instance exports its content as HTML.
        </p>
      `,
    extensions: [StarterKit],
    // Get the initial content …
    onCreate: ({ editor }) => {
      this.html = editor.getHTML();
    },
    // … and get the content after every change.
    onUpdate: ({ editor }) => {
      this.html = editor.getHTML();
    },
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
    }),
  });

  setContent = () => {
    // You can pass a HTML document to the editor.
    this.editor.commands.setContent(
      `
        <p>
          It’s 19871. You can’t turn on a radio, or go to a mall without hearing Olivia Newton-John’s hit song, Physical.
        </p>
      `,
    );

    // It’s likely that you’d like to focus the Editor after most commands.
    this.editor.commands.focus();
  };

  clearContent = () => {
    this.editor.chain().clearContent(true).focus().run();
  };

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.editor.chain().focus().toggleItalic().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" class="button" {{on "click" this.setContent}}>
          Set content
        </button>
        <button type="button" class="button" {{on "click" this.clearContent}}>
          Clear content
        </button>
        <button type="button" {{on "click" this.toggleBold}} class={{if this.editorState.current.isBold "is-active"}}>
          Bold
        </button>
        <button type="button" {{on "click" this.toggleItalic}} class={{if this.editorState.current.isItalic "is-active"}}>
          Italic
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />

    <div class="output-group">
      <label>HTML</label>
      <pre><code>{{this.html}}</code></pre>
    </div>
  </template>
}
