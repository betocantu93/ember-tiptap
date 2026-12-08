import { flip, shift } from '@floating-ui/dom';
import type { MentionNodeAttrs, MentionOptions } from '@tiptap/extension-mention';
import type { SuggestionProps } from '@tiptap/suggestion';
import { EmberRenderer } from 'ember-tiptap';

import DropdownList, { type Item } from './dropdown-list.gts';

const items: Item[] = [
  { id: 'alice', label: 'Alice Johnson' },
  { id: 'bob', label: 'Bob Smith' },
  { id: 'carol', label: 'Carol Williams' },
  { id: 'dave', label: 'Dave Brown' },
  { id: 'eve', label: 'Eve Davis' },
  { id: 'frank', label: 'Frank Miller' },
  { id: 'grace', label: 'Grace Wilson' },
  { id: 'hank', label: 'Hank Moore' },
  { id: 'iris', label: 'Iris Taylor' },
  { id: 'jack', label: 'Jack Anderson' },
];

export default {
  items: ({ query }) =>
    items.filter((item) => item.label.toLowerCase().startsWith(query.toLowerCase())).slice(0, 5),

  placement: 'top-start',

  offset: { mainAxis: 8 },

  flip: false,

  floatingUi: {
    strategy: 'fixed',
    middleware: [flip({ padding: 8 }), shift({ padding: 8 })],
  },

  // Dismiss the popup when clicking outside it (and outside the editor).
  dismissOnOutsideClick: true,

  render: () => {
    let component: EmberRenderer<DropdownList, SuggestionProps<Item, MentionNodeAttrs>> | undefined;
    let unmount: (() => void) | null = null;

    return {
      onStart: (props) => {
        // `tiptap-demo` makes the demo's scoped styles apply wherever the popup is mounted.
        component = new EmberRenderer(DropdownList, {
          props,
          editor: props.editor,
          className: 'tiptap-demo',
        });

        // scopes this demo's styles (`.tiptap-demo[data-demo=…]`) to the popup
        component.element.dataset['demo'] = 'Examples/SuggestionPositioning';
        // Managed positioning: the plugin mounts the element into the container,
        // keeps it anchored to the cursor, and repositions it on scroll/resize.
        unmount = props.mount(component.element);
      },

      onUpdate(props) {
        component?.updateProps(props);
      },

      onKeyDown(props) {
        if (props.event.key === 'Escape') {
          component?.destroy();

          return true;
        }

        return component?.ref?.onKeyDown(props) ?? false;
      },

      onExit() {
        unmount?.();
        component?.destroy();
      },
    };
  },
} satisfies MentionOptions<Item>['suggestion'];
