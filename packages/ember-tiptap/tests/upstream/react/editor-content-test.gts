// Port of packages/react/src/EditorContent.test.ts (tiptap v3.35.2). Test names are upstream's.
import { module, test } from 'qunit';
import { renderComponent } from '@ember/renderer';
import { settled } from '@ember/test-helpers';
import { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import { createContentComponent, EditorContent } from '#src/index.ts';
import type { PortalRenderer } from '#src/-private/content-component.ts';

const createRenderer = (id: string) =>
  ({
    id,
    kind: 'node',
    component: {},
    props: {},
    element: document.createElement('div'),
  }) as PortalRenderer;

module('react | createContentComponent', function () {
  test('batches synchronous renderer change notifications', async function (assert) {
    const contentComponent = createContentComponent();

    contentComponent.setRenderer('first', createRenderer('first'));
    contentComponent.setRenderer('second', createRenderer('second'));

    assert.deepEqual(
      [...contentComponent.getSnapshot().keys()],
      ['first', 'second'],
    );
    assert.strictEqual(contentComponent.notifications, 0);

    await Promise.resolve();

    assert.strictEqual(contentComponent.notifications, 1);
    assert.deepEqual(
      contentComponent.renderers.map((renderer) => renderer.id),
      ['first', 'second'],
    );

    contentComponent.removeRenderer('first');
    contentComponent.removeRenderer('second');

    assert.deepEqual([...contentComponent.getSnapshot().keys()], []);

    await Promise.resolve();

    assert.strictEqual(contentComponent.notifications, 2);
  });
});

module('react | EditorContent', function (hooks) {
  const mountedElements: HTMLElement[] = [];

  hooks.afterEach(function () {
    mountedElements.forEach((element) => element.remove());
    mountedElements.length = 0;
  });

  /**
   * Renders an `EditorContent` for the given editor inside a fresh shadow root
   * attached to `document.body`, and returns the render result plus the shadow root.
   */
  async function mountEditorContentInShadowRoot(editor: Editor) {
    const host = document.createElement('div');

    document.body.appendChild(host);
    mountedElements.push(host);

    const shadowRoot = host.attachShadow({ mode: 'open' });
    const container = document.createElement('div');

    shadowRoot.appendChild(container);

    const view = renderComponent(EditorContent, {
      into: container,
      args: { editor },
    });

    await settled();

    return { view, shadowRoot };
  }

  test('re-resolves the ProseMirror root when remounted into another shadow tree', async function (assert) {
    const editor = new Editor({
      extensions: [Document, Paragraph, Text],
      content: '<p>Hello World</p>',
    });

    try {
      const first = await mountEditorContentInShadowRoot(editor);

      // Populate ProseMirror's lazy root cache, like any selection work would.
      assert.strictEqual(editor.view.root, first.shadowRoot);

      first.view.destroy();
      await settled();

      const second = await mountEditorContentInShadowRoot(editor);

      assert.strictEqual(editor.view.dom.getRootNode(), second.shadowRoot);
      // A stale root breaks all selection handling: the cursor no longer
      // follows clicks because ProseMirror consults the discarded shadow root.
      assert.strictEqual(editor.view.root, second.shadowRoot);

      second.view.destroy();
      await settled();
    } finally {
      editor.destroy();
    }
  });
});
