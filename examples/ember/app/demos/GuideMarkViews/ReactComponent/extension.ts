import { Mark } from '@tiptap/core';
import { EmberMarkViewRenderer } from 'ember-tiptap';

import Component from './component.gts';

export default Mark.create({
  name: 'reactComponent',

  addAttributes() {
    return {
      'data-count': { default: 0 },
    };
  },

  parseHTML() {
    return [
      {
        tag: 'react-component',
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['react-component', HTMLAttributes];
  },

  addMarkView() {
    return EmberMarkViewRenderer(Component);
  },
});
