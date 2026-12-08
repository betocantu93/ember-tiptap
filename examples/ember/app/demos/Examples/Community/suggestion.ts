import { computePosition, flip, shift } from '@floating-ui/dom';
import type { Editor } from '@tiptap/core';
import type { MentionNodeAttrs, MentionOptions } from '@tiptap/extension-mention';
import type { SuggestionProps } from '@tiptap/suggestion';
import { EmberRenderer, posToDOMRect } from 'ember-tiptap';

import MentionList from './mention-list.gts';

const updatePosition = (editor: Editor, element: HTMLElement) => {
  const virtualElement = {
    getBoundingClientRect: () =>
      posToDOMRect(editor.view, editor.state.selection.from, editor.state.selection.to),
  };

  void computePosition(virtualElement, element, {
    placement: 'bottom-start',
    strategy: 'absolute',
    middleware: [shift(), flip()],
  }).then(({ x, y, strategy }) => {
    element.style.width = 'max-content';
    element.style.position = strategy;
    element.style.left = `${x}px`;
    element.style.top = `${y}px`;
  });
};

export default {
  items: ({ query }) => {
    return [
      'Lea Thompson',
      'Cyndi Lauper',
      'Tom Cruise',
      'Madonna',
      'Jerry Hall',
      'Joan Collins',
      'Winona Ryder',
      'Christina Applegate',
      'Alyssa Milano',
      'Molly Ringwald',
      'Ally Sheedy',
      'Debbie Harry',
      'Olivia Newton-John',
      'Elton John',
      'Michael J. Fox',
      'Axl Rose',
      'Emilio Estevez',
      'Ralph Macchio',
      'Rob Lowe',
      'Jennifer Grey',
      'Mickey Rourke',
      'John Cusack',
      'Matthew Broderick',
      'Justine Bateman',
      'Lisa Bonet',
    ]
      .filter((item) => item.toLowerCase().startsWith(query.toLowerCase()))
      .slice(0, 5);
  },

  render: () => {
    let renderer: EmberRenderer<MentionList, SuggestionProps<string, MentionNodeAttrs>> | undefined;

    return {
      onStart: (props) => {
        if (!props.clientRect) {
          return;
        }

        // `tiptap-demo` makes the demo's scoped styles apply to the popup in document.body.
        renderer = new EmberRenderer(MentionList, {
          props,
          editor: props.editor,
          className: 'tiptap-demo',
        });

        // scopes this demo's styles (`.tiptap-demo[data-demo=…]`) to the popup
        renderer.element.dataset['demo'] = 'Examples/Community';
        renderer.element.style.position = 'absolute';

        document.body.appendChild(renderer.element);

        updatePosition(props.editor, renderer.element);
      },

      onUpdate(props) {
        renderer?.updateProps(props);

        if (!props.clientRect || !renderer) {
          return;
        }
        updatePosition(props.editor, renderer.element);
      },

      onKeyDown(props) {
        if (props.event.key === 'Escape') {
          renderer?.destroy();
          renderer?.element.remove();

          return true;
        }

        return renderer?.ref?.onKeyDown(props) ?? false;
      },

      onExit() {
        renderer?.destroy();
        renderer?.element.remove();
      },
    };
  },
} satisfies MentionOptions<string>['suggestion'];
