// Port of demos/src/Examples/Decorations (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { HighlightDecorations } from './highlight-decorations.ts';
import './styles.scss';

const initialTerm = 'tiptap';

export default class Decorations extends Component {
  @tracked term = initialTerm;

  editor = useEditor(this, {
    extensions: [StarterKit, HighlightDecorations.configure({ term: initialTerm })],
    content: `
      <h2>The Decorations API</h2>
      <p>
        With the new Decorations API, an extension can declare its decorations the
        same way it declares commands or keymaps. This Tiptap demo highlights every
        occurrence of a search term using an <strong>inline</strong> decoration, adds
        a <strong>widget</strong> marker before each match, and outlines headings with
        a <strong>node</strong> decoration.
      </p>
      <h2>Try it out</h2>
      <p>
        Change the search term below. Tiptap forces a recompute with
        <code>updateDecorations</code>. Editing the document rescans only the
        changed blocks because this extension uses <code>update: 'changedRanges'</code>.
      </p>
    `,
  });

  handleTermChange = (event: Event) => {
    const value = (event.target as HTMLInputElement).value;

    this.term = value;
    this.editor.storage.highlightDecorations.term = value;
    this.editor.commands.updateDecorations('highlightDecorations');
  };

  reapply = () => {
    this.editor.commands.updateDecorations();
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <label>
          Highlight term:
          <input type="text" value={{this.term}} {{on "input" this.handleTermChange}} placeholder="Search term" />
        </label>
        <button type="button" {{on "click" this.reapply}}>Re-apply</button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
