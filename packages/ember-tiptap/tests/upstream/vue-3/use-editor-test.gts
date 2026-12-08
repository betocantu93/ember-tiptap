// Port of packages/vue-3/src/useEditor.test.ts (tiptap v3.35.2). Test name is upstream's.
import Component from '@glimmer/component';
import { module, test } from 'qunit';
import { renderComponent } from '@ember/renderer';
import { settled } from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import { EditorContent, useEditor } from '#src/index.ts';

module('vue-3 | useEditor', function (hooks) {
  const mountedElements: HTMLElement[] = [];

  hooks.afterEach(function () {
    mountedElements.forEach((element) => {
      if (element.parentNode) {
        element.parentNode.removeChild(element);
      }
    });

    mountedElements.length = 0;
  });

  test('should not replace Vue-owned DOM on unmount', async function (assert) {
    const original = Node.prototype.replaceChild;
    let replaceChildCalls = 0;

    Node.prototype.replaceChild = function <T extends Node>(
      this: Node,
      node: Node,
      child: T,
    ): T {
      replaceChildCalls += 1;

      return original.call(this, node, child) as T;
    };

    try {
      class TestComponent extends Component {
        editor = useEditor(this, {
          extensions: [Document, Paragraph, Text],
          content: '<p>Hello World</p>',
        });

        <template><EditorContent @editor={{this.editor}} /></template>
      }

      const target = document.createElement('div');

      document.body.appendChild(target);
      mountedElements.push(target);

      const app = renderComponent(TestComponent, { into: target });

      await settled();

      assert.dom('.tiptap', target).hasText('Hello World');

      app.destroy();
      await settled();

      assert.strictEqual(replaceChildCalls, 0);
    } finally {
      Node.prototype.replaceChild = original;
    }
  });
});
