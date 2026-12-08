// Port of packages/vue-3/src/VueRenderer.test.ts (tiptap v3.35.2). Test names are upstream's.
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import { EmberRenderer } from '#src/index.ts';

const TestComponent: TOC<{ Args: object }> = <template>
  <div>Test</div>
</template>;

module('vue-3 | VueRenderer', function (hooks) {
  let editor: Editor | null = null;
  let editorElement: HTMLElement | null = null;

  hooks.beforeEach(function () {
    editorElement = document.createElement('div');
    document.body.appendChild(editorElement);

    editor = new Editor({
      element: editorElement,
      extensions: [Document, Paragraph, Text],
      content: '<p>Hello World</p>',
    });
  });

  hooks.afterEach(function () {
    if (editor) {
      editor.destroy();
      editor = null;
    }

    if (editorElement && editorElement.parentNode) {
      editorElement.parentNode.removeChild(editorElement);
      editorElement = null;
    }
  });

  test('should initialize with destroyed flag set to false', function (assert) {
    const renderer = new EmberRenderer(TestComponent, {
      editor: editor!,
      props: {},
    });

    assert.false(renderer.destroyed);

    renderer.destroy();
  });

  test('should set destroyed flag to true after destroy', function (assert) {
    const renderer = new EmberRenderer(TestComponent, {
      editor: editor!,
      props: {},
    });

    assert.false(renderer.destroyed);
    renderer.destroy();
    assert.true(renderer.destroyed);
  });

  test('should allow multiple destroy calls without errors', function (assert) {
    const renderer = new EmberRenderer(TestComponent, {
      editor: editor!,
      props: {},
    });

    renderer.destroy();
    renderer.destroy();
    renderer.destroy();

    assert.true(renderer.destroyed);
  });

  test('should not update props when destroyed', function (assert) {
    const ValueComponent: TOC<{ Args: { value: string } }> = <template>
      <div>{{@value}}</div>
    </template>;

    const renderer = new EmberRenderer(ValueComponent, {
      editor: editor!,
      props: { value: 'initial' },
    });

    assert.strictEqual(renderer.props.value, 'initial');

    renderer.destroy();
    renderer.updateProps({ value: 'updated' });

    // Props should not be updated after destroy
    assert.strictEqual(renderer.props.value, 'initial');
  });

  test('should not render when destroyed', function (assert) {
    const renderer = new EmberRenderer(TestComponent, {
      editor: editor!,
      props: {},
    });

    const originalContent = renderer.element.innerHTML;

    renderer.destroy();
    renderer.render();

    // Should not re-render
    assert.strictEqual(renderer.element.innerHTML, originalContent);
  });

  test('should handle props updates before destroy', function (assert) {
    const CountComponent: TOC<{ Args: { count: number } }> = <template>
      <div>{{@count}}</div>
    </template>;

    const renderer = new EmberRenderer(CountComponent, {
      editor: editor!,
      props: { count: 0 },
    });

    assert.strictEqual(renderer.props.count, 0);

    renderer.updateProps({ count: 5 });
    assert.strictEqual(renderer.props.count, 5);

    renderer.updateProps({ count: 10 });
    assert.strictEqual(renderer.props.count, 10);

    renderer.destroy();
  });

  test('should create and render element', function (assert) {
    const ContentComponent: TOC<{ Args: object }> = <template>
      <div class="test-class">Content</div>
    </template>;

    const renderer = new EmberRenderer(ContentComponent, {
      editor: editor!,
      props: {},
    });

    assert.ok(renderer.element);
    assert.strictEqual(renderer.element.textContent?.trim(), 'Content');

    renderer.destroy();
  });
});
