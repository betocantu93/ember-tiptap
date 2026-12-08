// Port of demos/src/Extensions/FindAndReplaceContinuedParagraphs (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Document from '@tiptap/extension-document';
import FindAndReplace from '@tiptap/extension-find-and-replace';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const ContinuedParagraph = Paragraph.extend({
  addAttributes() {
    return {
      continued: {
        default: false,
        parseHTML: (element) => element.hasAttribute('data-continued'),
        renderHTML: (attributes) => (attributes['continued'] ? { 'data-continued': '' } : {}),
      },
    };
  },
});

const paragraph = (text: string, continued = false) => ({
  type: 'paragraph',
  attrs: { continued },
  content: [{ type: 'text', text }],
});

const value = (event: Event) => (event.currentTarget as HTMLInputElement).value;

export default class FindAndReplaceContinuedParagraphs extends Component {
  @tracked searchInput = '';

  editor = useEditor(this, {
    extensions: [
      Document,
      ContinuedParagraph,
      Text,
      FindAndReplace.configure({ continuesNode: (node) => node.attrs['continued'] === true }),
    ],
    // JSON keeps the trailing spaces that HTML parsing would trim
    content: {
      type: 'doc',
      content: [
        paragraph('The dashed paragraph continues this one. The quick brown '),
        paragraph('fox jumps over the lazy dog.', true),
        paragraph('This paragraph does not continue into the next one. The sleepy '),
        paragraph('cat stays apart.'),
      ],
    },
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      replaceTerm: ctx.editor.storage.findAndReplace.replaceTerm,
      resultCount: ctx.editor.storage.findAndReplace.results.length,
      currentIndex: ctx.editor.storage.findAndReplace.currentIndex,
    }),
  });

  get state() {
    return this.editorState.current!;
  }

  get noResults(): boolean {
    return this.state.resultCount === 0;
  }

  get resultLabel(): string {
    return this.noResults
      ? 'No results'
      : `${(this.state.currentIndex ?? 0) + 1} of ${this.state.resultCount}`;
  }

  setSearchTerm = (event: Event) => {
    this.searchInput = value(event);
    this.editor.commands.setSearchTerm(this.searchInput);
  };

  setReplaceTerm = (event: Event) => this.editor.commands.setReplaceTerm(value(event));
  next = () => this.editor.commands.goToNextResult();
  replace = () => this.editor.commands.replace();

  <template>
    <div class="control-group">
      <div class="button-group">
        <input
          type="text"
          placeholder="Search"
          aria-label="Search"
          value={{this.searchInput}}
          {{on "input" this.setSearchTerm}}
        />
        <input
          type="text"
          placeholder="Replace"
          aria-label="Replace"
          value={{this.state.replaceTerm}}
          {{on "input" this.setReplaceTerm}}
        />
        <button type="button" {{on "click" this.next}} disabled={{this.noResults}}>
          Next
        </button>
        <button type="button" {{on "click" this.replace}} disabled={{this.noResults}}>
          Replace
        </button>
        <span class="result-count" data-testid="result-count">{{this.resultLabel}}</span>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
