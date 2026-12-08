import type { SuggestionOptions, SuggestionProps } from '@tiptap/suggestion';
import { EmberRenderer } from 'ember-tiptap';

import MentionList from './mention-list.gts';
import { updatePosition } from './update-position.ts';

type Props = SuggestionProps<string, { id: string }>;

const allItems = [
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
];

export default {
  items: async ({ query, signal }) => {
    // Simulate an async API call
    await new Promise((resolve) => {
      setTimeout(resolve, 300);
    });

    // Bail out if the request was aborted (e.g. user kept typing or closed the popup)
    if (signal.aborted) {
      return [];
    }

    // find items that include this character query
    return allItems.filter((item) => item.toLowerCase().includes(query.toLowerCase())).slice(0, 5);
  },

  minQueryLength: 2,

  debounce: 300,

  initialItems: ['Lea Thompson', 'Cyndi Lauper', 'Tom Cruise'],

  render: () => {
    let component: EmberRenderer<MentionList, Props>;

    return {
      onStart: (props) => {
        component = new EmberRenderer<MentionList, Props>(MentionList, {
          props,
          editor: props.editor,
          // Lets the demo's scoped styles (`.tiptap-demo .dropdown-menu`) apply to the popup.
          className: 'tiptap-demo',
        });

        if (!props.clientRect) {
          return;
        }

        // scopes this demo's styles (`.tiptap-demo[data-demo=…]`) to the popup
        component.element.dataset['demo'] = 'Nodes/Mention';
        component.element.style.position = 'absolute';

        document.body.appendChild(component.element);

        void updatePosition({ editor: props.editor, element: component.element });
      },

      onUpdate(props) {
        component.updateProps(props);

        if (!props.clientRect) {
          return;
        }

        void updatePosition({ editor: props.editor, element: component.element });
      },

      onKeyDown(props) {
        if (props.event.key === 'Escape') {
          component.destroy();

          return true;
        }

        return component.ref?.onKeyDown(props) ?? false;
      },

      onExit() {
        component.element.remove();
        component.destroy();
      },
    };
  },
} satisfies Omit<SuggestionOptions<string, { id: string }>, 'editor'>;
