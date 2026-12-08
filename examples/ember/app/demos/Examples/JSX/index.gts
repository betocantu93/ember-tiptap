// Port of demos/src/Examples/JSX (tiptap v3.35.2).
// Deliberate difference: Paragraph's renderHTML calls Tiptap's JSX runtime (`jsx()` from
// `@tiptap/core/jsx-runtime`) instead of JSX syntax, since the app's Babel config has no JSX
// transform (see paragraph.ts). The output is identical.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { Paragraph } from './paragraph.ts';
import './styles.scss';

export default class JSXDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit.configure({
        paragraph: false,
      }),
      Paragraph,
    ],
    content: `
    <p>
      Each paragraph will be red
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
