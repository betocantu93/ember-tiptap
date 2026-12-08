import { module, test } from 'qunit';
import { Editor as CoreEditor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import type { Editor, EditorStateSnapshot } from '#src/index.ts';
import { useEditorState } from '#src/index.ts';

module('Integration | types', function () {
  test('the ember-tiptap Editor and the @tiptap/core Editor types are interchangeable', function (assert) {
    // Compile-time checks (ember-tsc): either `Editor` type works where the other is expected.
    const core: CoreEditor = new CoreEditor({
      extensions: [Document, Paragraph, Text],
    });
    const asEmber: Editor = core;
    const backToCore: CoreEditor = asEmber;
    const selector = (ctx: { editor: Editor }) => ctx.editor.isEditable;
    const owner = {};
    const state = useEditorState(owner, { editor: core, selector });
    const snapshotSelector = (ctx: EditorStateSnapshot<CoreEditor>) =>
      ctx.transactionNumber;

    useEditorState(owner, { editor: asEmber, selector: snapshotSelector });

    assert.true(state.current);
    assert.strictEqual(backToCore, core);
    core.destroy();
  });
});
