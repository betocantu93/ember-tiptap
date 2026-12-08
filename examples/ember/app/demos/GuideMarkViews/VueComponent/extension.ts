import { Mark } from '@tiptap/core';
import { EmberMarkViewRenderer } from 'ember-tiptap';

import Component from './component.gts';

export default Mark.create({
  name: 'vueComponent',

  addAttributes() {
    return {
      'data-count': { default: 0 },
    };
  },

  parseHTML() {
    return [
      {
        tag: 'vue-component',
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['vue-component', HTMLAttributes];
  },

  addMarkView() {
    return EmberMarkViewRenderer(Component);
  },
});
