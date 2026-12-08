// Port of demos/src/Nodes/CodeBlock (tiptap v3.35.2).
import Component from '@glimmer/component';
import CodeBlock from '@tiptap/extension-code-block';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class CodeBlockDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, CodeBlock],
    content: `
        <p>
          That’s a boring paragraph followed by a fenced code block:
        </p>
        <pre><code>for (var i=1; i <= 20; i++)
{
  if (i % 15 == 0)
    console.log("FizzBuzz");
  else if (i % 3 == 0)
    console.log("Fizz");
  else if (i % 5 == 0)
    console.log("Buzz");
  else
    console.log(i);
}</code></pre>
        <p>
          Press Command/Ctrl + Enter to leave the fenced code block and continue typing in boring paragraphs.
        </p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isCodeBlock: ctx.editor.isActive('codeBlock') ?? false,
      canSetCodeBlock: ctx.editor.can().chain().focus().setCodeBlock().run() ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  get setDisabled() {
    return this.state.isCodeBlock || !this.state.canSetCodeBlock;
  }

  toggle = () => this.editor.chain().focus().toggleCodeBlock().run();
  set = () => this.editor.chain().focus().setCodeBlock().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{if this.state.isCodeBlock "is-active"}}>
          Toggle code block
        </button>
        <button type="button" {{on "click" this.set}} disabled={{this.setDisabled}}>
          Set code block
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
