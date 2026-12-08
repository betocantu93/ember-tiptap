import { Extension } from '@tiptap/core';
import type { Editor, Range } from '@tiptap/core';
import Suggestion, { type SuggestionOptions } from '@tiptap/suggestion';

export interface CommandItem {
  title: string;
  command: (props: { editor: Editor; range: Range }) => void;
}

export interface CommandsOptions {
  suggestion: Omit<SuggestionOptions<CommandItem, CommandItem>, 'editor'>;
}

export default Extension.create<CommandsOptions>({
  name: 'commands',

  addOptions() {
    return {
      suggestion: {
        char: '/',
        command: ({ editor, range, props }) => {
          props.command({ editor, range });
        },
      },
    };
  },

  addProseMirrorPlugins() {
    return [
      Suggestion({
        editor: this.editor,
        ...this.options.suggestion,
      }),
    ];
  },
});
