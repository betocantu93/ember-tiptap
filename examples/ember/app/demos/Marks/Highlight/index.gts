// Port of demos/src/Marks/Highlight (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Highlight from '@tiptap/extension-highlight';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const activeClass = (active: boolean) => (active ? 'is-active' : '');

export default class HighlightDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, Highlight.configure({ multicolor: true })],
    content: `
        <p>This isn’t highlighted.</s></p>
        <p><mark>But that one is.</mark></p>
        <p><mark style="background-color: red;">And this is highlighted too, but in a different color.</mark></p>
        <p><mark data-color="#ffa8a8">And this one has a data attribute.</mark></p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isHighlight: ctx.editor.isActive('highlight') ?? false,
      isOrange: ctx.editor.isActive('highlight', { color: '#ffc078' }) ?? false,
      isGreen: ctx.editor.isActive('highlight', { color: '#8ce99a' }) ?? false,
      isBlue: ctx.editor.isActive('highlight', { color: '#74c0fc' }) ?? false,
      isPurple: ctx.editor.isActive('highlight', { color: '#b197fc' }) ?? false,
      isRed: ctx.editor.isActive('highlight', { color: 'red' }) ?? false,
      isLightRed: ctx.editor.isActive('highlight', { color: '#ffa8a8' }) ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggle = () => this.editor.chain().focus().toggleHighlight().run();
  toggleColor = (color: string) => this.editor.chain().focus().toggleHighlight({ color }).run();
  unset = () => this.editor.chain().focus().unsetHighlight().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggle}} class={{activeClass this.state.isHighlight}}>
          Toggle highlight
        </button>
        <button type="button" {{on "click" (fn this.toggleColor "#ffc078")}} class={{activeClass this.state.isOrange}}>
          Orange
        </button>
        <button type="button" {{on "click" (fn this.toggleColor "#8ce99a")}} class={{activeClass this.state.isGreen}}>
          Green
        </button>
        <button type="button" {{on "click" (fn this.toggleColor "#74c0fc")}} class={{activeClass this.state.isBlue}}>
          Blue
        </button>
        <button type="button" {{on "click" (fn this.toggleColor "#b197fc")}} class={{activeClass this.state.isPurple}}>
          Purple
        </button>
        <button type="button" {{on "click" (fn this.toggleColor "red")}} class={{activeClass this.state.isRed}}>
          Red ('red')
        </button>
        <button type="button" {{on "click" (fn this.toggleColor "#ffa8a8")}} class={{activeClass this.state.isLightRed}}>
          Red (#ffa8a8)
        </button>
        <button type="button" {{on "click" this.unset}} disabled={{if this.state.isHighlight false true}}>
          Unset highlight
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
