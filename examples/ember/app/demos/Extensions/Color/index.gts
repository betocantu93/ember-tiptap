// Port of demos/src/Extensions/Color (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Color as ColorExtension, TextStyle } from '@tiptap/extension-text-style';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const colors = [
  { name: 'Purple', value: '#958DF1' },
  { name: 'Red', value: '#F98181' },
  { name: 'Orange', value: '#FBBC88' },
  { name: 'Yellow', value: '#FAF594' },
  { name: 'Blue', value: '#70CFF8' },
  { name: 'Teal', value: '#94FADB' },
  { name: 'Green', value: '#B9F18D' },
];

export default class Color extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, TextStyle, ColorExtension],
    content: `
        <p><span style="color: #958DF1">Oh, for some reason that’s purple.</span> This text is using <span style="color: rgba(255, 0, 0, 0.5)">transparent, red rgba colors.</span></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      color: ctx.editor.getAttributes('textStyle')['color'] as string | undefined,
      active: colors.map((c) => ctx.editor.isActive('textStyle', { color: c.value })),
    }),
  });

  isActive = (index: number) => (this.editorState.current?.active[index] ? 'is-active' : '');

  onInput = (event: Event) => {
    this.editor.chain().focus().setColor((event.currentTarget as HTMLInputElement).value).run();
  };

  set = (color: string) => this.editor.chain().focus().setColor(color).run();

  unset = () => this.editor.chain().focus().unsetColor().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <input
          type="color"
          {{on "input" this.onInput}}
          value={{this.editorState.current.color}}
          data-testid="setColor"
        />
        {{#each colors as |color index|}}
          <button
            type="button"
            {{on "click" (fn this.set color.value)}}
            class={{this.isActive index}}
            data-testid="set{{color.name}}"
          >
            {{color.name}}
          </button>
        {{/each}}
        <button type="button" {{on "click" this.unset}} data-testid="unsetColor">
          Unset color
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
