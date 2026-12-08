// Port of demos/src/Commands/Cut (tiptap v3.35.2).
import Component from '@glimmer/component';
import { Color, TextStyle } from '@tiptap/extension-text-style';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, type Editor } from 'ember-tiptap';

import './styles.scss';

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  onCutToStart = () => {
    const { editor } = this.args;

    editor
      .chain()
      .cut({ from: editor.state.selection.$from.pos, to: editor.state.selection.$to.pos }, 1)
      .run();
  };

  onCutToEnd = () => {
    const { editor } = this.args;

    editor
      .chain()
      .cut(
        { from: editor.state.selection.$from.pos, to: editor.state.selection.$to.pos },
        editor.state.doc.nodeSize - 2,
      )
      .run();
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.onCutToStart}}>Cut content to start of document</button>
        <button type="button" {{on "click" this.onCutToEnd}}>Cut content to end of document</button>
      </div>
    </div>
  </template>
}

export default class Cut extends Component {
  editor = useEditor(this, {
    extensions: [Color, TextStyle, StarterKit],
    content: `
      <h2>
        Hi there,
      </h2>
      <p>
        this is a <em>basic</em> example of <strong>Tiptap</strong>. Sure, there are all kind of basic text styles you’d probably expect from a text editor. But wait until you see the lists:
      </p>
      <ul>
        <li>
          That’s a bullet list with one …
        </li>
        <li>
          … or two list items.
        </li>
      </ul>
      <p>
        Isn’t that great? And all of that is editable. But wait, there’s more. Let’s try a code block:
      </p>
      <pre><code class="language-css">body {
  display: none;
}</code></pre>
      <p>
        I know, I know, this is impressive. It’s only the tip of the iceberg though. Give it a try and click a little bit around. Don’t forget to check the other examples too.
      </p>
      <blockquote>
        Wow, that’s amazing. Good work, boy! 👏
        <br />
        — Mom
      </blockquote>
    `,
  });

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
