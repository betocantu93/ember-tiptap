// Port of demos/src/Extensions/FontFamily (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { FontFamily as FontFamilyExtension, TextStyle } from '@tiptap/extension-text-style';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

// In upstream's button order.
const fonts = [
  { label: 'Inter', value: 'Inter', testId: 'inter' },
  { label: 'Comic Sans', value: '"Comic Sans MS", "Comic Sans"', testId: 'comic-sans' },
  { label: 'Serif', value: 'serif', testId: 'serif' },
  { label: 'Monospace', value: 'monospace', testId: 'monospace' },
  { label: 'Cursive', value: 'cursive', testId: 'cursive' },
  { label: 'CSS variable', value: 'var(--title-font-family)', testId: 'css-variable' },
  { label: 'Exo 2', value: '"Exo 2"', testId: 'exo2' },
];

export default class FontFamily extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, TextStyle, FontFamilyExtension],
    content: `
        <p><span style="font-family: Inter">Did you know that Inter is a really nice font for interfaces?</span></p>
        <p><span style="font-family: Comic Sans MS, Comic Sans">It doesn’t look as professional as Comic Sans.</span></p>
        <p><span style="font-family: serif">Serious people use serif fonts anyway.</span></p>
        <p><span style="font-family: monospace">The cool kids can apply monospace fonts aswell.</span></p>
        <p><span style="font-family: cursive">But hopefully we all can agree, that cursive fonts are the best.</span></p>
        <p><span style="font-family: var(--title-font-family)">Then there are CSS variables, the new hotness.</span></p>
        <p><span style="font-family: 'Exo 2'">TipTap even can handle exotic fonts as Exo 2.</span></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => fonts.map((font) => ctx.editor.isActive('textStyle', { fontFamily: font.value })),
  });

  isActive = (index: number) => (this.editorState.current?.[index] ? 'is-active' : '');

  set = (fontFamily: string) => this.editor.chain().focus().setFontFamily(fontFamily).run();

  unset = () => this.editor.chain().focus().unsetFontFamily().run();

  <template>
    <link
      href="https://fonts.googleapis.com/css2?family=Exo+2:ital,wght@0,100..900;1,100..900&display=swap"
      rel="stylesheet"
    />
    <div class="control-group">
      <div class="button-group">
        {{#each fonts as |font index|}}
          <button
            type="button"
            {{on "click" (fn this.set font.value)}}
            class={{this.isActive index}}
            data-test-id={{font.testId}}
          >
            {{font.label}}
          </button>
        {{/each}}
        <button type="button" {{on "click" this.unset}} data-test-id="unsetFontFamily">
          Unset font family
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
