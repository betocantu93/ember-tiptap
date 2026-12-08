import { mergeAttributes, Node } from '@tiptap/core';
import { EmberNodeViewRenderer } from 'ember-tiptap';

import Component from './component.gts';

export default Node.create({
  name: 'paper',

  group: 'block',

  atom: true,

  addAttributes() {
    return {
      lines: {
        default: [],
      },
    };
  },

  parseHTML() {
    return [
      {
        tag: 'div[data-type="paper"]',
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['div', mergeAttributes(HTMLAttributes, { 'data-type': 'paper' })];
  },

  addNodeView() {
    return EmberNodeViewRenderer(Component);
  },
});
