import { mergeAttributes, Node } from '@tiptap/core';
import { EmberNodeViewRenderer } from 'ember-tiptap';

import Component from './component.gts';

export default Node.create({
  name: 'emberComponent',

  group: 'block',

  atom: true,

  addAttributes() {
    return {
      count: {
        default: 0,
      },
    };
  },

  parseHTML() {
    return [
      {
        tag: 'ember-component',
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['ember-component', mergeAttributes(HTMLAttributes)];
  },

  addNodeView() {
    return EmberNodeViewRenderer(Component);
  },
});
