// Port of packages/vue-3/src/EditorContent.test.ts (tiptap v3.35.2). Test name is upstream's.
import { module, test } from 'qunit';
import { renderComponent } from '@ember/renderer';
import { settled } from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import { Editor, EditorContent } from '#src/index.ts';

module('vue-3 | EditorContent', function (hooks) {
  const mountedApps: Array<{ destroy(): void }> = [];
  const mountedElements: HTMLElement[] = [];

  hooks.afterEach(function () {
    mountedApps.forEach((app) => app.destroy());
    mountedApps.length = 0;

    mountedElements.forEach((element) => element.remove());
    mountedElements.length = 0;
  });

  /**
   * Mounts an `EditorContent` for the given editor inside a fresh shadow root
   * attached to `document.body`, and returns the app plus the shadow root.
   */
  function mountEditorContentInShadowRoot(editor: Editor) {
    const host = document.createElement('div');

    document.body.appendChild(host);
    mountedElements.push(host);

    const shadowRoot = host.attachShadow({ mode: 'open' });
    const target = document.createElement('div');

    shadowRoot.appendChild(target);

    const app = renderComponent(EditorContent, {
      into: target,
      args: { editor },
    });

    mountedApps.push(app);

    return { app, shadowRoot };
  }

  test('re-resolves the ProseMirror root when remounted into another shadow tree', async function (assert) {
    const editor = new Editor({
      extensions: [Document, Paragraph, Text],
      content: '<p>Hello World</p>',
    });

    try {
      const first = mountEditorContentInShadowRoot(editor);

      await settled();

      // Populate ProseMirror's lazy root cache, like any selection work would.
      assert.strictEqual(editor.view.root, first.shadowRoot);

      first.app.destroy();
      await settled();

      const second = mountEditorContentInShadowRoot(editor);

      await settled();

      assert.strictEqual(editor.view.dom.getRootNode(), second.shadowRoot);
      // A stale root breaks all selection handling: the cursor no longer
      // follows clicks because ProseMirror consults the discarded shadow root.
      assert.strictEqual(editor.view.root, second.shadowRoot);
    } finally {
      editor.destroy();
    }
  });
});
