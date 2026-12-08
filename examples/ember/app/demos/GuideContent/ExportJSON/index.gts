// Port of demos/src/GuideContent/ExportJSON (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState, type JSONContent } from 'ember-tiptap';

import './styles.scss';

export default class ExportJSON extends Component {
  @tracked json: JSONContent | null = null;

  editor = useEditor(this, {
    content: `
        <p>
          Wow, this editor instance exports its content as JSON.
        </p>
      `,
    extensions: [StarterKit],
    // Get the initial content …
    onCreate: ({ editor }) => {
      this.json = editor.getJSON();
    },
    // … and get the content after every change.
    onUpdate: ({ editor }) => {
      this.json = editor.getJSON();
    },
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
    }),
  });

  get output(): string {
    return JSON.stringify(this.json, null, 2);
  }

  setContent = () => {
    // You can pass a JSON document to the editor.
    this.editor.commands.setContent({
      type: 'doc',
      content: [
        {
          type: 'paragraph',
          content: [
            {
              type: 'text',
              text: 'It’s 19871. You can’t turn on a radio, or go to a mall without hearing Olivia Newton-John’s hit song, Physical.',
            },
          ],
        },
      ],
    });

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
      <label>JSON</label>
      <pre><code>{{this.output}}</code></pre>
    </div>
  </template>
}
