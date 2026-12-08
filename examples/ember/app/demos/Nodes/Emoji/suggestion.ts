import type { EmojiItem } from '@tiptap/extension-emoji';
import type { Editor } from '@tiptap/core';
import type { SuggestionOptions, SuggestionProps } from '@tiptap/suggestion';
import { EmberRenderer } from 'ember-tiptap';

import EmojiList from './emoji-list.gts';
import { updatePosition } from './update-position.ts';

type Props = SuggestionProps<EmojiItem, { name: string }>;

export default {
  items: ({ editor, query }) => {
    return editor.storage.emoji.emojis
      .filter(({ shortcodes, tags }) => {
        return (
          shortcodes.find((shortcode) => shortcode.startsWith(query.toLowerCase())) ||
          tags.find((tag) => tag.startsWith(query.toLowerCase()))
        );
      })
      .slice(0, 5);
  },

  allowSpaces: false,

  render: () => {
    let component: EmberRenderer<EmojiList, Props>;

    function repositionComponent(editor: Editor) {
      void updatePosition({
        editor,
        element: component?.element,
        placement: 'bottom-start',
        strategy: 'absolute',
        middleware: [],
      });
    }

    return {
      onStart: (props) => {
        component = new EmberRenderer<EmojiList, Props>(EmojiList, {
          props,
          editor: props.editor,
          // Lets the demo's scoped styles (`.tiptap-demo .dropdown-menu`) apply to the popup.
          className: 'tiptap-demo',
        });

        // scopes this demo's styles (`.tiptap-demo[data-demo=…]`) to the popup
        component.element.dataset['demo'] = 'Nodes/Emoji';
        document.body.appendChild(component.element);
        repositionComponent(props.editor);
      },

      onUpdate(props) {
        component.updateProps(props);
        repositionComponent(props.editor);
      },

      onKeyDown(props) {
        if (props.event.key === 'Escape') {
          document.body.removeChild(component.element);
          component.destroy();

          return true;
        }

        return component.ref?.onKeyDown(props) ?? false;
      },

      onExit() {
        if (document.body.contains(component.element)) {
          document.body.removeChild(component.element);
        }
        component.destroy();
      },
    };
  },
} satisfies Omit<SuggestionOptions<EmojiItem, { name: string }>, 'editor'>;
