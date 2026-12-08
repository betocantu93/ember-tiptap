// Port of packages/vue-3/src/VueMarkViewRenderer.test.ts (tiptap v3.35.2). Test names are upstream's.
// Vue renders mark views synchronously without <EditorContent>; Ember renders them through
// <EditorContent>'s portals, so the editor is rendered with it.
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  settled,
  type RenderingTestContext,
} from '@ember/test-helpers';
import { Editor, Mark, mergeAttributes } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import {
  EditorContent,
  EmberMarkViewRenderer,
  MarkViewContent,
  type EmberMarkViewSignature,
} from '#src/index.ts';

const TestMarkComponent: TOC<EmberMarkViewSignature> = <template>
  <mark><MarkViewContent /></mark>
</template>;

// Create a custom mark that uses EmberMarkViewRenderer
const CustomMark = Mark.create({
  name: 'customMark',

  parseHTML() {
    return [{ tag: 'mark' }];
  },

  renderHTML({ HTMLAttributes }) {
    return ['mark', mergeAttributes(HTMLAttributes), 0];
  },

  addMarkView() {
    return EmberMarkViewRenderer(TestMarkComponent);
  },
});

module('vue-3 | VueMarkViewRenderer IME composition', function (hooks) {
  setupRenderingTest(hooks);

  let editor: Editor | null = null;

  hooks.afterEach(function () {
    if (editor) {
      editor.destroy();
      editor = null;
    }
  });

  async function mount(content: string): Promise<Editor> {
    const instance = new Editor({
      extensions: [Document, Paragraph, Text, CustomMark],
      content,
    });

    editor = instance;
    await render(<template><EditorContent @editor={{instance}} /></template>);
    await settled();

    return instance;
  }

  test('should handle rapid content changes without errors', async function (this: RenderingTestContext, assert) {
    const instance = await mount(
      '<p>This is <mark>marked text</mark> here.</p>',
    );

    // Get the mark view element
    assert.dom('mark', this.element).exists();

    // Rapidly change content which could trigger mark view recreation
    // This simulates what happens during IME composition
    const { tr } = instance.state;

    instance.view.dispatch(tr.insertText('a', 15));
    instance.view.dispatch(instance.state.tr.insertText('b', 16));
    instance.view.dispatch(instance.state.tr.insertText('c', 17));
    await settled();

    // Mark should still be present
    assert.dom('mark', this.element).exists();
  });

  test('should allow multiple destroy calls without errors', async function (this: RenderingTestContext, assert) {
    const instance = await mount(
      '<p>This is <mark>marked text</mark> here.</p>',
    );

    // Verify mark is rendered
    assert.dom('mark', this.element).exists();

    // Destroy editor (which destroys all mark views)
    instance.destroy();

    // Try to destroy again - should not throw
    instance.destroy();
    assert.true(instance.isDestroyed);
  });

  test('should handle content replacement without errors', async function (this: RenderingTestContext, assert) {
    const instance = await mount(
      '<p>This is <mark>marked text</mark> here.</p>',
    );

    assert.dom('mark', this.element).exists();

    // Replace content entirely, which destroys and recreates mark views
    instance.commands.setContent(
      '<p>New content with <mark>new mark</mark>!</p>',
    );
    await settled();

    // New mark should be present
    assert.dom('mark', this.element).exists({ count: 1 });
    assert.dom('mark', this.element).hasText('new mark');
  });
});
