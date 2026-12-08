import { computePosition, flip, shift } from '@floating-ui/dom';
import type { SuggestionProps } from '@tiptap/suggestion';
import type { Editor } from '@tiptap/core';
import { EmberRenderer, posToDOMRect } from 'ember-tiptap';

import CommandsList, { type CommandsListArgs } from './commands-list.gts';
import type { CommandItem, CommandsOptions } from './commands.ts';

type Props = SuggestionProps<CommandItem, CommandItem>;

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
    return (
      [
        {
          title: 'Heading 1',
          command: ({ editor, range }) => {
            editor.chain().focus().deleteRange(range).setNode('heading', { level: 1 }).run();
          },
        },
        {
          title: 'Heading 2',
          command: ({ editor, range }) => {
            editor.chain().focus().deleteRange(range).setNode('heading', { level: 2 }).run();
          },
        },
        {
          title: 'Bold',
          command: ({ editor, range }) => {
            editor.chain().focus().deleteRange(range).setMark('bold').run();
          },
        },
        {
          title: 'Italic',
          command: ({ editor, range }) => {
            editor.chain().focus().deleteRange(range).setMark('italic').run();
          },
        },
      ] satisfies CommandItem[]
    )
      .filter((item) => item.title.toLowerCase().startsWith(query.toLowerCase()))
      .slice(0, 10);
  },

  render: () => {
    let component: EmberRenderer<CommandsList, CommandsListArgs>;

    return {
      onStart: (props: Props) => {
        component = new EmberRenderer<CommandsList, CommandsListArgs>(CommandsList, {
          props,
          editor: props.editor,
          // Lets the demo's scoped styles (`.tiptap-demo .dropdown-menu`) apply to the popup.
          className: 'tiptap-demo',
        });

        if (!props.clientRect) {
          return;
        }

        // scopes this demo's styles (`.tiptap-demo[data-demo=…]`) to the popup
        component.element.dataset['demo'] = 'Experiments/Commands';
        component.element.style.position = 'absolute';

        document.body.appendChild(component.element);

        updatePosition(props.editor, component.element);
      },

      onUpdate(props: Props) {
        component.updateProps(props);

        if (!props.clientRect) {
          return;
        }

        updatePosition(props.editor, component.element);
      },

      onKeyDown(props) {
        if (props.event.key === 'Escape') {
          component.destroy();
          component.element.remove();

          return true;
        }

        return (component.ref as CommandsList | null)?.onKeyDown(props) ?? false;
      },

      onExit() {
        component.destroy();
        component.element.remove();
      },
    };
  },
} satisfies Partial<CommandsOptions['suggestion']>;
