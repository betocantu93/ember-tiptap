// Port of demos/src/Extensions/FindAndReplace (tiptap v3.35.2). Upstream's `useFindAndReplace`
// hook becomes tracked state plus `useEditorState` on the component.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Document from '@tiptap/extension-document';
import FindAndReplaceExtension from '@tiptap/extension-find-and-replace';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const value = (event: Event) => (event.currentTarget as HTMLInputElement).value;
const checked = (event: Event) => (event.currentTarget as HTMLInputElement).checked;

export default class FindAndReplace extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, FindAndReplaceExtension],
    content: `
      <p>
        Find and replace is one of those features you only miss once it is gone.
        Try searching for "tiptap" in this text. Tiptap highlights every match
        right inside the editor, no matter if it is written as tiptap, Tiptap
        or even TIPTAP.
      </p>
      <p>
        Toggle "Match case" to only find exact matches. Enable "Regex" and search
        for colou?r to find both color and colour at once. Hit "Replace" to swap
        the current match and jump straight to the next one.
      </p>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => {
      const storage = ctx.editor.storage.findAndReplace;

      return {
        searchTerm: storage.searchTerm,
        replaceTerm: storage.replaceTerm,
        caseSensitive: storage.caseSensitive,
        useRegex: storage.useRegex,
        wholeWord: storage.wholeWord,
        resultCount: storage.results.length,
        currentIndex: storage.currentIndex,
      };
    },
  });

  // The search field's own value, so typing is never overwritten mid-keystroke.
  @tracked searchInput = '';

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
  setCaseSensitive = (event: Event) => this.editor.commands.setCaseSensitive(checked(event));
  setUseRegex = (event: Event) => this.editor.commands.setUseRegex(checked(event));
  setWholeWord = (event: Event) => this.editor.commands.setWholeWord(checked(event));
  goToNextResult = () => this.editor.commands.goToNextResult();
  goToPreviousResult = () => this.editor.commands.goToPreviousResult();
  replace = () => this.editor.commands.replace();
  replaceAll = () => this.editor.commands.replaceAll();

  clearSearch = () => {
    this.searchInput = '';
    this.editor.commands.clearSearch();
  };

  onSearchKeyDown = (event: KeyboardEvent) => {
    if (event.key !== 'Enter') {
      return;
    }

    if (event.shiftKey) {
      this.editor.commands.goToPreviousResult();
    } else {
      this.editor.commands.goToNextResult();
    }
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <input
          type="text"
          placeholder="Search"
          aria-label="Search"
          value={{this.searchInput}}
          {{on "input" this.setSearchTerm}}
          {{on "keydown" this.onSearchKeyDown}}
          data-testid="search-input"
        />
        <input
          type="text"
          placeholder="Replace"
          aria-label="Replace"
          value={{this.state.replaceTerm}}
          {{on "input" this.setReplaceTerm}}
          data-testid="replace-input"
        />
        <label>
          <input
            type="checkbox"
            checked={{this.state.caseSensitive}}
            {{on "change" this.setCaseSensitive}}
            data-testid="case-sensitive-checkbox"
          />
          Match case
        </label>
        <label>
          <input
            type="checkbox"
            checked={{this.state.wholeWord}}
            disabled={{this.state.useRegex}}
            {{on "change" this.setWholeWord}}
            data-testid="whole-word-checkbox"
          />
          Whole word
        </label>
        <label>
          <input
            type="checkbox"
            checked={{this.state.useRegex}}
            {{on "change" this.setUseRegex}}
            data-testid="regex-checkbox"
          />
          Regex
        </label>
      </div>
      <div class="button-group">
        <button type="button" {{on "click" this.goToPreviousResult}} disabled={{this.noResults}} data-testid="previous-button">
          Previous
        </button>
        <button type="button" {{on "click" this.goToNextResult}} disabled={{this.noResults}} data-testid="next-button">
          Next
        </button>
        <button type="button" {{on "click" this.replace}} disabled={{this.noResults}} data-testid="replace-button">
          Replace
        </button>
        <button type="button" {{on "click" this.replaceAll}} disabled={{this.noResults}} data-testid="replace-all-button">
          Replace all
        </button>
        <button type="button" {{on "click" this.clearSearch}} data-testid="clear-button">
          Clear
        </button>
        <span class="result-count" data-testid="result-count">{{this.resultLabel}}</span>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
