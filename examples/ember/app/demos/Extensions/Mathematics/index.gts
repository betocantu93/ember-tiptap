// Port of demos/src/Extensions/Mathematics (tiptap v3.35.2).
// Difference: with a selection, upstream's insert buttons call `setInlineMath()` /
// `setBlockMath()`, which @tiptap/extension-mathematics 3.35.2 does not define (it throws). Here
// they turn the selected text into a math node with `insertInlineMath` / `insertBlockMath`.
import 'katex/dist/katex.min.css';
import Component from '@glimmer/component';
import Mathematics, { migrateMathStrings } from '@tiptap/extension-mathematics';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class MathematicsDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      Mathematics.configure({
        blockOptions: {
          onClick: (node, pos) => {
            const newCalculation = prompt('Enter new calculation:', node.attrs['latex'] as string);

            if (newCalculation) {
              this.editor
                .chain()
                .setNodeSelection(pos)
                .updateBlockMath({ latex: newCalculation })
                .focus()
                .run();
            }
          },
        },
        inlineOptions: {
          onClick: (node, pos) => {
            const newCalculation = prompt('Enter new calculation:', node.attrs['latex'] as string);

            if (newCalculation) {
              this.editor
                .chain()
                .setNodeSelection(pos)
                .updateInlineMath({ latex: newCalculation })
                .focus()
                .run();
            }
          },
        },
      }),
    ],
    onCreate: ({ editor: currentEditor }) => {
      migrateMathStrings(currentEditor);
    },
    content: `
      <h1>
        This editor supports <span data-type="inline-math" data-latex="\\LaTeX"></span> math expressions. And it even supports converting old $\\sub(3*5=15)$ calculations.
      </h1>
      <p>This is a old $\\LaTeX$ calculation string with $3*5=15$ calculations.</p>
      <p>
        Did you know that <span data-type="inline-math" data-latex="3 * 3 = 9"></span>? Isn't that crazy? Also Pythagoras' theorem is <span data-type="inline-math" data-latex="a^2 + b^2 = c^2"></span>.<br />
        Also the square root of 2 is <span data-type="inline-math" data-latex="\\sqrt{2}"></span>. If you want to know more about <span data-type="inline-math" data-latex="\\LaTeX"></span> visit <a href="https://katex.org/docs/supported.html" target="_blank">katex.org</a>.
      </p>
      <code>
        <pre>$\\LaTeX$</pre>
      </code>
      <p>
        Do you want go deeper? Here is a list of all supported functions:
      </p>
      <ul>
        <li><span data-type="inline-math" data-latex="\\sin(x)"></span></li>
        <li><span data-type="inline-math" data-latex="\\cos(x)"></span></li>
        <li><span data-type="inline-math" data-latex="\\tan(x)"></span></li>
        <li><span data-type="inline-math" data-latex="\\log(x)"></span></li>
        <li><span data-type="inline-math" data-latex="\\ln(x)"></span></li>
        <li><span data-type="inline-math" data-latex="\\sqrt{x}"></span></li>
        <li><span data-type="inline-math" data-latex="\\sum_{i=0}^n x_i"></span></li>
        <li><span data-type="inline-math" data-latex="\\int_a^b x^2 dx"></span></li>
        <li><span data-type="inline-math" data-latex="\\frac{1}{x}"></span></li>
        <li><span data-type="inline-math" data-latex="\\binom{n}{k}"></span></li>
        <li><span data-type="inline-math" data-latex="\\sqrt[n]{x}"></span></li>
        <li><span data-type="inline-math" data-latex="\\left(\\frac{1}{x}\\right)"></span></li>
        <li><span data-type="inline-math" data-latex="\\left\\{\\begin{matrix}x&\\text{if }x>0\\\\0&\\text{otherwise}\\end{matrix}\\right."></span></li>
      </ul>
      <p>The math extension also supports block level math nodes:</p>
      <div data-type="block-math" data-latex="\\int_a^b x^2 dx"></div>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isEditable: ctx.editor.isEditable ?? false,
    }),
  });

  toggleEditing = (event: Event) => {
    const { checked } = event.target as HTMLInputElement;

    this.editor.setEditable(!checked, true);
    this.editor.view.dispatch(this.editor.view.state.tr.scrollIntoView());
  };

  get selectedText(): string {
    const { from, to } = this.editor.state.selection;

    return this.editor.state.doc.textBetween(from, to, ' ');
  }

  onInsertInlineMath = () => {
    const hasSelection = !this.editor.state.selection.empty;

    if (hasSelection) {
      return this.editor.chain().deleteSelection().insertInlineMath({ latex: this.selectedText }).focus().run();
    }

    const latex = prompt('Enter inline math expression:', '') ?? '';

    return this.editor.chain().insertInlineMath({ latex }).focus().run();
  };

  onRemoveInlineMath = () => {
    this.editor.chain().deleteInlineMath().focus().run();
  };

  onInsertBlockMath = () => {
    const hasSelection = !this.editor.state.selection.empty;

    if (hasSelection) {
      return this.editor.chain().deleteSelection().insertBlockMath({ latex: this.selectedText }).focus().run();
    }

    const latex = prompt('Enter block math expression:', '') ?? '';

    return this.editor.chain().insertBlockMath({ latex }).focus().run();
  };

  onRemoveBlockMath = () => {
    this.editor.chain().deleteBlockMath().focus().run();
  };

  <template>
    <div class="control-group">
      <label>
        <input
          type="checkbox"
          checked={{if this.editorState.current.isEditable false true}}
          {{on "change" this.toggleEditing}}
        />
        Readonly
      </label>
    </div>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.onInsertInlineMath}}>Insert inline math</button>
        <button type="button" {{on "click" this.onRemoveInlineMath}}>Remove inline math</button>
        <button type="button" {{on "click" this.onInsertBlockMath}}>Insert block math</button>
        <button type="button" {{on "click" this.onRemoveBlockMath}}>Remove block math</button>
      </div>
    </div>
    <p>Type x$$a$$ in the editor to create inline math after a letter.</p>
    <EditorContent @editor={{this.editor}} />
  </template>
}
