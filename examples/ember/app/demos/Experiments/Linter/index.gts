// Port of demos/src/Experiments/Linter (tiptap v3.35.2, Vue only upstream).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';

import Linter, { BadWords, HeadingLevel, Punctuation } from './extension/index.ts';
import './styles.scss';

export default class LinterDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Heading,
      Text,
      Linter.configure({
        plugins: [BadWords, Punctuation, HeadingLevel],
      }),
    ],
    content: `
      <h1>
        Lint example
      </h1>
      <p>
        This is a sentence ,but the comma clearly isn't in the right place.
      </p>
      <h3>
        Too-minor header
      </h3>
      <p>
        You can hover over the icons on the right to see what the problem is, click them to select the relevant text, and, obviously, double-click them to automatically fix it (if supported).
      </ul>
    `,
  });

  <template>
    <div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
