// Port of demos/src/Extensions/LineHeight (tiptap v3.35.2).
import Component from '@glimmer/component';
import { LineHeight as LineHeightExtension, TextStyle } from '@tiptap/extension-text-style';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class LineHeight extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, TextStyle, LineHeightExtension],
    content: `
        <p>Adjusting line heights can greatly affect the readability of your text, making it easier for users to engage with your content.</p>
        <p>Line height is the vertical distance between lines of text in a paragraph. It's also known as leading, which comes from the days of metal type, when strips of lead were placed between lines of type to add space.</p>
        <p>Line height is expressed as a ratio, meaning the default line height is 1.0. A line height of 1.5 would be 1.5 times the height of the font, while a line height of 2.0 would be twice the height of the font.</p>
        <p>It's important to choose a line height that's appropriate for your font size and line length. A line height that's too small can make text feel cramped, while a line height that's too large can make text feel disconnected.</p>
        <p><span style="line-height: 1.5">This paragraph has a line height of 1.5.</span></p>
        <p>This paragraph has the default line height of 1.0.</p>
        <p><span style="line-height: 4.0">This paragraph has a line height of 4.0.</span></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isSmall: ctx.editor.isActive('textStyle', { lineHeight: '1.5' }),
      isLarge: ctx.editor.isActive('textStyle', { lineHeight: '2.0' }),
      isExtraLarge: ctx.editor.isActive('textStyle', { lineHeight: '4.0' }),
    }),
  });

  toggle = (lineHeight: string) =>
    this.editor.chain().focus().toggleTextStyle({ lineHeight }).run();

  unset = () => this.editor.chain().focus().unsetLineHeight().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button
          type="button"
          {{on "click" (fn this.toggle "1.5")}}
          class={{if this.editorState.current.isSmall "is-active"}}
          data-test-id="1.5"
        >
          Line height 1.5
        </button>
        <button
          type="button"
          {{on "click" (fn this.toggle "2.0")}}
          class={{if this.editorState.current.isLarge "is-active"}}
          data-test-id="2.0"
        >
          Line height 2.0
        </button>
        <button
          type="button"
          {{on "click" (fn this.toggle "4.0")}}
          class={{if this.editorState.current.isExtraLarge "is-active"}}
          data-test-id="4.0"
        >
          Line height 4.0
        </button>
        <button type="button" {{on "click" this.unset}} data-test-id="unsetLineHeight">
          Unset line height
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
