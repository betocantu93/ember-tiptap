// Port of demos/src/Nodes/Details (tiptap v3.35.2).
import Component from '@glimmer/component';
import { Details, DetailsContent, DetailsSummary } from '@tiptap/extension-details';
import { Placeholder } from '@tiptap/extensions';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class DetailsDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      Details.configure({
        persist: true,
        HTMLAttributes: {
          class: 'details',
        },
      }),
      DetailsSummary,
      DetailsContent,
      Placeholder.configure({
        includeChildren: true,
        placeholder: ({ node }) => {
          if (node.type.name === 'detailsSummary') {
            return 'Summary';
          }

          // Upstream returns null; the option's type only allows strings.
          return null as unknown as string;
        },
      }),
    ],
    content: `
      <p>Look at these details</p>
      <details>
        <summary>This is a summary</summary>
        <p>Surprise!</p>
      </details>
      <p>Nested details are also supported</p>
      <details open>
        <summary>This is another summary</summary>
        <p>And there is even more.</p>
        <details>
          <summary>We need to go deeper</summary>
          <p>Booya!</p>
        </details>
      </details>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      canSetDetails: ctx.editor.can().setDetails() ?? false,
      canUnsetDetails: ctx.editor.can().unsetDetails() ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  setDetails = () => this.editor.chain().focus().setDetails().run();
  unsetDetails = () => this.editor.chain().focus().unsetDetails().run();
  forceOpen = () =>
    this.editor
      .chain()
      .focus()
      .command(({ tr }) => {
        tr.setNodeAttribute(23, 'open', true);
        return true;
      })
      .run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.setDetails}} disabled={{if this.state.canSetDetails false true}}>
          Set details
        </button>
        <button type="button" {{on "click" this.unsetDetails}} disabled={{if this.state.canUnsetDetails false true}}>
          Unset details
        </button>
        <button type="button" {{on "click" this.forceOpen}}>
          Force open first details
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
