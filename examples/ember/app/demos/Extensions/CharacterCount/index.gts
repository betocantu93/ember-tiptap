// Port of demos/src/Extensions/CharacterCount (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { CharacterCount as CharacterCountExtension } from '@tiptap/extensions';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const limit = 280;

export default class CharacterCount extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      CharacterCountExtension.configure({
        limit,
      }),
    ],
    content: `
        <p>
          Let‘s make sure people can’t write more than 280 characters. I bet you could build one of the biggest social networks on that idea.
        </p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (context) => ({
      charactersCount: context.editor.storage.characterCount.characters(),
      wordsCount: context.editor.storage.characterCount.words(),
    }),
  });

  get charactersCount(): number {
    return this.editorState.current?.charactersCount ?? 0;
  }

  get wordsCount(): number {
    return this.editorState.current?.wordsCount ?? 0;
  }

  get percentage(): number {
    return Math.round((100 / limit) * this.charactersCount);
  }

  get className(): string {
    return `character-count ${this.charactersCount === limit ? 'character-count--warning' : ''}`;
  }

  get dashArray(): string {
    return `calc(${this.percentage} * 31.4 / 100) 31.4`;
  }

  <template>
    <EditorContent @editor={{this.editor}} />

    <div class={{this.className}}>
      <svg height="20" width="20" viewBox="0 0 20 20">
        <circle r="10" cx="10" cy="10" fill="#e9ecef" />
        <circle
          r="5"
          cx="10"
          cy="10"
          fill="transparent"
          stroke="currentColor"
          stroke-width="10"
          stroke-dasharray={{this.dashArray}}
          transform="rotate(-90) translate(-20)"
        />
        <circle r="6" cx="10" cy="10" fill="white" />
      </svg>
      {{this.charactersCount}} / {{limit}} characters
      <br />
      {{this.wordsCount}} words
    </div>
  </template>
}
