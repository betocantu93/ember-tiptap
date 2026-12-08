import { mergeAttributes, Node } from '@tiptap/core';
import { EmberNodeViewRenderer } from 'ember-tiptap';

import RecommendationView from './recommendation-view.gts';

declare module '@tiptap/core' {
  interface Commands<ReturnType> {
    recommendation: {
      setRecommendation: () => ReturnType;
    };
  }
}

export const Recommendation = Node.create({
  name: 'recommendation',

  group: 'block',

  draggable: true,

  addOptions() {
    return {
      publicationId: '',
      HTMLAttributes: {
        class: `node-${this.name}`,
      },
    };
  },

  addAttributes() {
    return {
      id: {
        default: undefined,
        parseHTML: (element) => element.getAttribute('data-id'),
        renderHTML: (attributes) => ({
          'data-id': attributes['id'] as string | undefined,
        }),
      },
    };
  },

  parseHTML() {
    return [
      {
        tag: `div.node-${this.name}`,
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['div', mergeAttributes(this.options.HTMLAttributes, HTMLAttributes)];
  },

  addCommands() {
    return {
      setRecommendation:
        () =>
        ({ chain }) =>
          chain()
            .focus()
            .insertContent({
              type: this.name,
            })
            .run(),
    };
  },

  addNodeView() {
    return EmberNodeViewRenderer(RecommendationView, {
      trackNodeViewPosition: true,
    });
  },
});

export default Recommendation;
