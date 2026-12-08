// Port of packages/vue-3/tests/integration/history.test.ts (tiptap v3.35.2). Test names are
// upstream's (`it.each` names expanded; "Vue 3" is ember-tiptap's autotracked Editor here).
import { module, test } from 'qunit';
import { Editor as CoreEditor } from '@tiptap/core';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Plugin, PluginKey } from '@tiptap/pm/state';
import * as Y from 'yjs';

import { Editor } from '#src/index.ts';

const dispose: (() => void)[] = [];

module('vue-3 | collaboration undo and redo', function (hooks) {
  hooks.afterEach(function () {
    dispose.splice(0).forEach((cleanup) => cleanup());
  });

  (
    [
      ['core', CoreEditor],
      ['Vue 3', Editor],
    ] as const
  ).forEach(([name, EditorClass]) => {
    test(`preserves undo and redo after plugin registration and removal in ${name}`, function (assert) {
      const document = new Y.Doc();
      const editor = new EditorClass({
        extensions: [
          Document,
          Paragraph,
          Text,
          Collaboration.configure({ document }),
        ],
      });

      dispose.push(() => {
        editor.destroy();
        document.destroy();
      });

      editor.commands.insertContent('Hello');

      const key = new PluginKey('toolbar');

      editor.registerPlugin(new Plugin({ key }));
      editor.unregisterPlugin(key);

      assert.strictEqual(editor.getText(), 'Hello');
      assert.true(editor.commands.undo());
      assert.strictEqual(editor.getText(), '');
      assert.true(editor.commands.redo());
      assert.strictEqual(editor.getText(), 'Hello');
    });
  });
});
