// Port of demos/src/Examples/DecorationComponents (tiptap v3.35.2).
import Component from '@glimmer/component';
import { Extension } from '@tiptap/core';
import type { Decoration } from '@tiptap/core';
import UniqueID from '@tiptap/extension-unique-id';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, EmberWidgetRenderer, useEditor } from 'ember-tiptap';

import Counter from './counter.gts';
import './styles.scss';

/** Renders a Counter widget at the end of every paragraph using EmberWidgetRenderer. */
const ParagraphCounters = Extension.create({
  name: 'paragraphCounters',

  addDecorations() {
    return {
      create: ({ editor, state }) => {
        const decorations: Decoration[] = [];
        let index = 0;

        state.doc.forEach((node, offset) => {
          if (node.type.name !== 'paragraph') {
            return;
          }

          const currentIndex = index;

          decorations.push(
            EmberWidgetRenderer(Counter, {
              editor,
              pos: offset + node.nodeSize - 1,
              // uniqueID sets ids late, so id is null on the first render
              key: `paragraph-counter-${(node.attrs['id'] as string | null) ?? `pos-${offset}`}`,
              props: { index: currentIndex },
              side: 1,
            }),
          );

          index += 1;
        });

        return decorations;
      },
    };
  },
});

export default class DecorationComponents extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, UniqueID.configure({ types: ['paragraph'] }), ParagraphCounters],
    content: `
      <h2>Decoration components</h2>
      <p>Each paragraph gets an interactive Ember widget. Click a counter, then type in this paragraph — the count survives because the widget instance is reused, not remounted.</p>
      <p>This second paragraph has its own independent counter. Add or remove paragraphs to see the indexes update.</p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
