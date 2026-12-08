import { computePosition, flip, shift } from '@floating-ui/dom';
import type { Editor } from '@tiptap/core';
import type { MentionNodeAttrs, MentionOptions } from '@tiptap/extension-mention';
import type { SuggestionProps } from '@tiptap/suggestion';
import { EmberRenderer, posToDOMRect } from 'ember-tiptap';

import MentionList from './mention-list.gts';

type SuggestionOptions = MentionOptions<string>['suggestion'];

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

// Upstream repeats the same `render` for both triggers; it is shared here.
const render: SuggestionOptions['render'] = () => {
  let component: EmberRenderer<MentionList, SuggestionProps<string, MentionNodeAttrs>> | undefined;

  return {
    onStart: (props) => {
      // `tiptap-demo` makes the demo's scoped styles apply to the popup in document.body.
      component = new EmberRenderer(MentionList, {
        props,
        editor: props.editor,
        className: 'tiptap-demo',
      });

      if (!props.clientRect) {
        return;
      }

      // scopes this demo's styles (`.tiptap-demo[data-demo=…]`) to the popup
      component.element.dataset['demo'] = 'Examples/MultiMention';
      component.element.style.position = 'absolute';

      document.body.appendChild(component.element);

      updatePosition(props.editor, component.element);
    },

    onUpdate(props) {
      component?.updateProps(props);

      if (!props.clientRect || !component) {
        return;
      }

      updatePosition(props.editor, component.element);
    },

    onKeyDown(props) {
      if (props.event.key === 'Escape') {
        component?.destroy();

        return true;
      }

      return component?.ref?.onKeyDown(props) ?? false;
    },

    onExit() {
      component?.destroy();
    },
  };
};

export default [
  {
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

    render,
  },
  {
    char: '#',
    items: ({ query }) => {
      return ['Dirty Dancing', 'Pirates of the Caribbean', 'The Matrix']
        .filter((item) => item.toLowerCase().startsWith(query.toLowerCase()))
        .slice(0, 5);
    },

    render,
  },
] satisfies SuggestionOptions[];
