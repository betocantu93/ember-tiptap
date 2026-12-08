// Port of demos/src/Examples/CodeBlockLanguage (tiptap v3.35.2).
import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import CodeBlockLowlight from '@tiptap/extension-code-block-lowlight';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, EmberNodeViewRenderer, useEditor, useEditorState } from 'ember-tiptap';
import css from 'highlight.js/lib/languages/css';
import js from 'highlight.js/lib/languages/javascript';
import ts from 'highlight.js/lib/languages/typescript';
import html from 'highlight.js/lib/languages/xml';
// load all languages with "all" or common languages with "common"
import { all, createLowlight } from 'lowlight';

import CodeBlockComponent from './code-block-component.gts';
import './styles.scss';

// create a lowlight instance
const lowlight = createLowlight(all);

// you can also register individual languages
lowlight.register('html', html);
lowlight.register('css', css);
lowlight.register('js', js);
lowlight.register('ts', ts);

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => ({
      isCodeBlock: ctx.editor.isActive('codeBlock') ?? false,
    }),
  });

  toggleCodeBlock = () => this.args.editor.chain().focus().toggleCodeBlock().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button
          type="button"
          {{on "click" this.toggleCodeBlock}}
          class={{if this.editorState.current.isCodeBlock "is-active"}}
        >
          Toggle code block
        </button>
      </div>
    </div>
  </template>
}

export default class CodeBlockLanguage extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      CodeBlockLowlight.extend({
        addNodeView() {
          return EmberNodeViewRenderer(CodeBlockComponent);
        },
      }).configure({ lowlight }),
    ],
    content: `
        <p>
          That's a boring paragraph followed by a fenced code block:
        </p>
        <pre><code class="language-javascript">for (var i=1; i <= 20; i++)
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

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
