import { module, test } from 'qunit';
import { Editor as CoreEditor, Extension } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { AllSelection, Plugin, PluginKey } from '@tiptap/pm/state';

import { Editor } from '#src/index.ts';

// Appends an empty paragraph whenever a transaction carries the `poke` meta, like StarterKit's
// TrailingNode does on the first transaction after the content ends in a non-paragraph.
const AppendOnPoke = Extension.create({
  name: 'appendOnPoke',
  addProseMirrorPlugins() {
    return [
      new Plugin({
        key: new PluginKey('appendOnPoke'),
        appendTransaction: (transactions, _oldState, newState) => {
          if (!transactions.some((tr) => tr.getMeta('poke'))) {
            return null;
          }

          return newState.tr.insert(
            newState.doc.content.size,
            newState.schema.nodes['paragraph']!.create(),
          );
        },
      }),
    ];
  },
});

const extensions = [Document, Paragraph, Text, AppendOnPoke];

// What Safari does in `chain().focus()`: the DOM focus is synchronous, so FocusEvents dispatches
// a transaction while the chain is still building its own.
function runChainWithDispatchInTheMiddle(editor: CoreEditor) {
  editor
    .chain()
    .command(() => {
      editor.view.dispatch(editor.state.tr.setMeta('poke', true));

      return true;
    })
    .setContent('<p>Example Text</p>')
    .selectAll()
    .run();
}

module('Integration | transaction rebase', function () {
  test('a chain whose document changed under it is rebased instead of throwing', function (assert) {
    const editor = new Editor({
      element: document.createElement('div'),
      extensions,
      content: '<p>Hello</p>',
    });

    runChainWithDispatchInTheMiddle(editor);

    assert.strictEqual(editor.getHTML(), '<p>Example Text</p><p></p>');
    assert.ok(
      editor.state.selection instanceof AllSelection,
      'the chain selection is kept',
    );

    editor.destroy();
  });

  test('a plain @tiptap/core editor throws in the same case (upstream behavior)', function (assert) {
    const editor = new CoreEditor({
      element: document.createElement('div'),
      extensions,
      content: '<p>Hello</p>',
    });

    assert.throws(
      () => runChainWithDispatchInTheMiddle(editor),
      /mismatched transaction/,
    );

    editor.destroy();
  });

  test('a transaction from an unrelated document still throws', function (assert) {
    const editor = new Editor({
      element: document.createElement('div'),
      extensions,
      content: '<p>Hello</p>',
    });
    const other = new Editor({ extensions, content: '<p>Other</p>' });

    assert.throws(
      () => editor.view.dispatch(other.state.tr.insertText('!')),
      /mismatched transaction/,
    );

    editor.destroy();
    other.destroy();
  });
});
