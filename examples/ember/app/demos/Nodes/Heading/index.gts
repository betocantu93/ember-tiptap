// Port of demos/src/Nodes/Heading (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Heading, { type Level } from '@tiptap/extension-heading';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class HeadingDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Heading.configure({
        levels: [1, 2, 3],
      }),
    ],
    content: `
        <h1>This is a 1st level heading</h1>
        <h2>This is a 2nd level heading</h2>
        <h3>This is a 3rd level heading</h3>
        <h4>This 4th level heading will be converted to a paragraph, because levels are configured to be only 1, 2 or 3.</h4>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
      isHeading2: ctx.editor.isActive('heading', { level: 2 }) ?? false,
      isHeading3: ctx.editor.isActive('heading', { level: 3 }) ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggleHeading = (level: Level) => this.editor.chain().focus().toggleHeading({ level }).run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" (fn this.toggleHeading 1)}} class={{if this.state.isHeading1 "is-active"}}>
          H1
        </button>
        <button type="button" {{on "click" (fn this.toggleHeading 2)}} class={{if this.state.isHeading2 "is-active"}}>
          H2
        </button>
        <button type="button" {{on "click" (fn this.toggleHeading 3)}} class={{if this.state.isHeading3 "is-active"}}>
          H3
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
