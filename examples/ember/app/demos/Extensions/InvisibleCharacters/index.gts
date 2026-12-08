// Port of demos/src/Extensions/InvisibleCharacters (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import HardBreak from '@tiptap/extension-hard-break';
import Heading from '@tiptap/extension-heading';
import InvisibleCharactersExtension from '@tiptap/extension-invisible-characters';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class InvisibleCharacters extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Heading, Text, InvisibleCharactersExtension, HardBreak],
    content: `
      <h1>
        This is a heading.
      </h1>
      <p>
        This<br>is<br>a<br>paragraph.
      </p>
      <p>
        This is a paragraph, but without breaks.
      </p>
    `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isVisible: ctx.editor.storage.invisibleCharacters.visibility() ?? false,
    }),
  });

  show = () => this.editor.commands.showInvisibleCharacters();
  hide = () => this.editor.commands.hideInvisibleCharacters();
  toggle = () => this.editor.commands.toggleInvisibleCharacters();

  onChange = (event: Event) => {
    const value = (event.currentTarget as HTMLInputElement).checked;

    this.editor.commands.showInvisibleCharacters(value);
  };

  <template>
    <div>
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.show}}>
            Show invisible characters
          </button>
          <button type="button" {{on "click" this.hide}}>
            Hide invisible characters
          </button>
          <button type="button" {{on "click" this.toggle}}>
            Toggle invisible characters
          </button>
        </div>
        <div>
          <input
            type="checkbox"
            id="show-invisible-characters"
            checked={{this.editorState.current.isVisible}}
            {{on "change" this.onChange}}
          />
          <label for="show-invisible-characters">Show invisibles</label>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
