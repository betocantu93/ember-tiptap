// Port of demos/src/Marks/RubyText (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import RubyText from '@tiptap/extension-ruby-text';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

export default class RubyTextDemo extends Component {
  @tracked rt = '';

  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, RubyText],
    content: `
        <p><ruby>東京<rp>(</rp><rt>とうきょう</rt><rp>)</rp></ruby>は日本の首都です。</p>
        <p><ruby>漢字<rt>かんじ</rt></ruby>の上にルビを表示できます。</p>
      `,
    onSelectionUpdate: ({ editor: currentEditor }) => {
      this.rt = (currentEditor.getAttributes('rubyText')['rt'] as string | undefined) ?? '';
    },
  });

  // The editor is autotracked: these getters re-render on every transaction.
  get selectionEmpty() {
    return this.editor.state.selection.empty;
  }

  get isRubyText() {
    return this.editor.isActive('rubyText');
  }

  submit = (event: SubmitEvent) => {
    event.preventDefault();
    this.editor.chain().focus().setRubyText({ rt: this.rt }).run();
  };

  updateRt = (event: Event) => {
    this.rt = (event.target as HTMLInputElement).value;
  };

  unset = () => this.editor.chain().focus().unsetRubyText().run();

  <template>
    <div class="control-group">
      <form class="button-group" {{on "submit" this.submit}}>
        <label>
          Ruby text (rt):
          <input data-test-id="ruby-text-input" type="text" value={{this.rt}} {{on "input" this.updateRt}} />
        </label>
        <button data-test-id="set-ruby-text-button" type="submit" disabled={{this.selectionEmpty}}>
          Set ruby text
        </button>
        <button
          data-test-id="unset-ruby-text-button"
          type="button"
          {{on "click" this.unset}}
          disabled={{if this.isRubyText false true}}
        >
          Unset ruby text
        </button>
      </form>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
