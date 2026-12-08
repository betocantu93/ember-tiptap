import { mergeAttributes, Node } from '@tiptap/core';
import { EmberNodeViewRenderer } from 'ember-tiptap';

import Component from './component.gts';

export default Node.create({
  name: 'reactComponent',

  group: 'block',

  content: 'inline*',

  parseHTML() {
    return [
      {
        tag: 'react-component',
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['react-component', mergeAttributes(HTMLAttributes), 0];
  },

  addNodeView() {
    return EmberNodeViewRenderer(Component);
  },
});
