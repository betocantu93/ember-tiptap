// Port of demos/src/Extensions/FontSize (tiptap v3.35.2).
import Component from '@glimmer/component';
import { FontSize as FontSizeExtension, TextStyle } from '@tiptap/extension-text-style';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

export default class FontSize extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, TextStyle, FontSizeExtension],
    content: `
        <p>Adjusting font sizes can greatly affect the readability of your text, making it easier for users to engage with your content.</p>
        <p>When designing a website, it's crucial to balance large headings and smaller body text for a clean, organized layout.</p>
        <p>When setting font sizes, it's important to consider accessibility, ensuring that text is readable for users with different visual impairments.</p>
        <p><span style="font-size: 10px">Too small</span> a font size can strain the eyes, while <span style="font-size: 40px">too large</span> can disrupt the flow of the design.</p>
        <p>When designing for mobile, font sizes should be adjusted to maintain readability on smaller screens.</p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      is28px: ctx.editor.isActive('textStyle', { fontSize: '28px' }) ?? false,
      is32px: ctx.editor.isActive('textStyle', { fontSize: '32px' }) ?? false,
    }),
  });

  set = (size: string) => this.editor.chain().focus().setFontSize(size).run();

  unset = () => this.editor.chain().focus().unsetFontSize().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button
          type="button"
          {{on "click" (fn this.set "28px")}}
          class={{if this.editorState.current.is28px "is-active"}}
          data-test-id="28px"
        >
          Font size 28px
        </button>
        <button
          type="button"
          {{on "click" (fn this.set "32px")}}
          class={{if this.editorState.current.is32px "is-active"}}
          data-test-id="32px"
        >
          Font size 32px
        </button>
        <button type="button" {{on "click" this.unset}} data-test-id="unsetFontSize">
          Unset font size
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
