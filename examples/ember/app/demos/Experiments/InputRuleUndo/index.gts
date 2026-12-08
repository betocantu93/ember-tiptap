// Port of demos/src/Experiments/InputRuleUndo (tiptap v3.35.2).
// Upstream creates the Y.Doc once per page load (module scope); here each mounted demo gets its own.
import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import { Extension, InputRule } from '@tiptap/core';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import { BulletList, ListItem } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor } from 'ember-tiptap';
import * as Y from 'yjs';

const CustomListInputRule = Extension.create({
  name: 'customListInputRule',

  addInputRules() {
    return [
      new InputRule({
        find: /^-\s$/,
        handler: ({ chain, range, state }) => {
          const $from = state.doc.resolve(range.from);

          chain()
            .setTextSelection({ from: $from.start(), to: $from.end() })
            .toggleBulletList()
            .command(({ tr }) => {
              tr.delete(tr.selection.from, tr.selection.from + 2);
              return true;
            })
            .run();
        },
      }),
    ];
  },
});

export default class InputRuleUndo extends Component {
  document = new Y.Doc();

  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      BulletList,
      ListItem,
      CustomListInputRule,
      Collaboration.configure({ document: this.document }),
    ],
  });

  constructor(owner: Owner, args: object) {
    super(owner, args);
    registerDestructor(this, () => this.document.destroy());
  }

  undo = () => this.editor.commands.undo();

  redo = () => this.editor.commands.redo();

  <template>
    <div class="control-group">
      <p>Type "- " at the start of the paragraph. Undo should restore the marker.</p>
      <div class="button-group">
        <button type="button" {{on "click" this.undo}}>
          Undo
        </button>
        <button type="button" {{on "click" this.redo}}>
          Redo
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
