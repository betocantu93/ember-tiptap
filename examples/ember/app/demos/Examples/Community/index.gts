// Port of demos/src/Examples/Community (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Mention from '@tiptap/extension-mention';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { CharacterCount } from '@tiptap/extensions';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import suggestion from './suggestion.ts';
import './styles.scss';

const limit = 280;

export default class Community extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      CharacterCount.configure({
        limit,
      }),
      Mention.configure({
        HTMLAttributes: {
          class: 'mention',
        },
        suggestion,
      }),
    ],
    content: `
      <p>
        What do you all think about the new <span data-type="mention" data-id="Winona Ryder"></span> movie?
      </p>
    `,
  });

  editorState = useEditorState(this, {
    editor: this.editor,
    selector: (ctx) => ({
      characterCount: ctx.editor.storage.characterCount.characters() as number,
    }),
  });

  limit = limit;

  get characterCount() {
    return this.editorState.current.characterCount;
  }

  get percentage() {
    return Math.round((100 / limit) * this.characterCount);
  }

  get isAtLimit() {
    return this.characterCount === limit;
  }

  get dashArray() {
    return `calc(${this.percentage} * 31.4 / 100) 31.4`;
  }

  <template>
    <EditorContent @editor={{this.editor}} />
    <div class="character-count {{if this.isAtLimit 'character-count--warning'}}">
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
      {{this.characterCount}} / {{this.limit}} characters
    </div>
  </template>
}
