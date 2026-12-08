// Port of packages/vue-3/src/Editor.test.ts (tiptap v3.35.2). Test name is upstream's ("Vue
// effects" are Ember autotracking here: a cache over `editor.state`).
import { module, test } from 'qunit';
import { createCache, getValue } from '@glimmer/tracking/primitives/cache';
import { settled } from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import { Editor } from '#src/index.ts';

module('vue-3 | Editor', function () {
  test('updates Vue effects that read the editor state', async function (assert) {
    const editor = new Editor({ extensions: [Document, Paragraph, Text] });
    let runs = 0;
    const text = createCache(() => {
      runs += 1;

      return editor.state.doc.textContent;
    });

    try {
      assert.strictEqual(getValue(text), '');

      editor.commands.insertContent('Hello');
      await settled();

      assert.strictEqual(getValue(text), 'Hello');
      assert.strictEqual(
        runs,
        2,
        'the cache was invalidated by the transaction',
      );
    } finally {
      editor.destroy();
    }
  });
});
