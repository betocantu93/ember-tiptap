// Port of packages/vue-3/src/VueNodeViewRenderer.test.ts (tiptap v3.35.2). Test names are upstream's.
// Ember node views follow React's DOM (DESIGN.md §5.5): `dom` is the `.ember-renderer` element, and
// the content element is nested in <NodeViewContent> (or appended to `dom` without one).
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  settled,
  type RenderingTestContext,
} from '@ember/test-helpers';
import { Editor, Node, mergeAttributes } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import {
  EditorContent,
  EmberNodeViewRenderer,
  NodeViewContent,
  NodeViewWrapper,
  type EmberNodeViewComponent,
  type EmberNodeViewRendererOptions,
  type EmberNodeViewSignature,
} from '#src/index.ts';

const ComponentWithoutContent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper class="no-content"><div class="custom-content">Custom UI</div></NodeViewWrapper>
</template>;

const ComponentWithContent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper class="with-content"><NodeViewContent
      class="content-editable"
    /></NodeViewWrapper>
</template>;

const ComponentWithTbodyContent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper @as="table"><NodeViewContent @as="tbody" /></NodeViewWrapper>
</template>;

const LeafComponent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper class="leaf"><div
      class="leaf-content"
    >Leaf</div></NodeViewWrapper>
</template>;

function createBlockNode(
  component: EmberNodeViewComponent,
  options?: Partial<EmberNodeViewRendererOptions>,
) {
  return Node.create({
    name: 'customBlock',
    group: 'block',
    content: 'inline*',
    parseHTML: () => [{ tag: 'custom-block' }],
    renderHTML: ({ HTMLAttributes }) => [
      'custom-block',
      mergeAttributes(HTMLAttributes),
      0,
    ],
    addNodeView: () => EmberNodeViewRenderer(component, options),
  });
}

function createLeafNode(component: EmberNodeViewComponent) {
  return Node.create({
    name: 'customLeaf',
    group: 'block',
    atom: true,
    parseHTML: () => [{ tag: 'custom-leaf' }],
    renderHTML: ({ HTMLAttributes }) => [
      'custom-leaf',
      mergeAttributes(HTMLAttributes),
    ],
    addNodeView: () => EmberNodeViewRenderer(component),
  });
}

function contentDOMOf(el: Element): HTMLElement | undefined {
  const desc = (
    el.querySelector('.ember-renderer') as unknown as { pmViewDesc?: any }
  )?.pmViewDesc;

  return desc?.contentDOM as HTMLElement | undefined;
}

module('vue-3 | VueNodeViewRenderer contentDOM', function (hooks) {
  setupRenderingTest(hooks);

  let editor: Editor | null = null;

  async function withEditor(
    this: RenderingTestContext,
    content: string,
    component: EmberNodeViewComponent,
    leaf = false,
    options?: Partial<EmberNodeViewRendererOptions>,
  ): Promise<Element> {
    const instance = new Editor({
      extensions: [
        Document,
        Paragraph,
        Text,
        leaf ? createLeafNode(component) : createBlockNode(component, options),
      ],
      content,
    });

    editor = instance;
    await render(<template><EditorContent @editor={{instance}} /></template>);
    await settled();

    return this.element as Element;
  }

  hooks.afterEach(function () {
    editor?.destroy();
    editor = null;
  });

  test('does not thrash the DOM when <node-view-content> is absent', async function (this: RenderingTestContext, assert) {
    const el = await withEditor.call(
      this,
      '<custom-block>Hello World</custom-block>',
      ComponentWithoutContent,
    );

    // Node view wrapper should mount
    assert.dom('.no-content[data-node-view-wrapper]', el).exists();

    // Without <NodeViewContent> there is no content host element.
    assert.dom('[data-node-view-content]', el).doesNotExist();

    // Verify the internal contentDOM is not null (fixes the thrashing bug)
    assert.ok(contentDOMOf(el));
  });

  test('returns null for leaf nodes', async function (this: RenderingTestContext, assert) {
    const el = await withEditor.call(
      this,
      '<custom-leaf></custom-leaf>',
      LeafComponent,
      true,
    );

    assert.dom('[data-node-view-content]', el).doesNotExist();
    assert.dom('.leaf', el).exists();
    assert.notOk(contentDOMOf(el));
  });

  test('works with <node-view-content> in the component', async function (this: RenderingTestContext, assert) {
    const el = await withEditor.call(
      this,
      '<custom-block>Hello World</custom-block>',
      ComponentWithContent,
    );
    const content = el.querySelector('[data-node-view-content]');

    assert.ok(content);
    assert.ok(content!.textContent?.includes('Hello World'));
  });

  test('adopts <node-view-content as="tbody"> as the contentDOM instead of nesting a wrapper div inside it', async function (this: RenderingTestContext, assert) {
    // Adapted: Ember renders node views asynchronously (portals), after ProseMirror already holds
    // the content element, so it can't adopt <NodeViewContent>'s element. The content element is
    // nested, and `contentDOMElementTag` picks its tag; with `tr` a table body stays valid.
    const el = await withEditor.call(
      this,
      '<custom-block>Hello World</custom-block>',
      ComponentWithTbodyContent,
      false,
      { contentDOMElementTag: 'tr' },
    );
    const tbody = el.querySelector('tbody[data-node-view-content]');

    assert.ok(tbody);
    // A <tbody> may only contain <tr> elements.
    assert.deepEqual(
      Array.from(tbody!.children, (child) => child.tagName.toLowerCase()),
      ['tr'],
    );
    assert.ok(tbody!.textContent?.includes('Hello World'));
  });

  test('does not throw on destroy', async function (this: RenderingTestContext, assert) {
    await withEditor.call(
      this,
      '<custom-block>Hello World</custom-block>',
      ComponentWithoutContent,
    );
    editor!.destroy();
    assert.true(editor!.isDestroyed);
  });

  // Uses `<NodeViewContent>` as the host of `contentDOM`; `contentDOMElementTag` sets the tag of
  // the content element itself, so with a real <NodeViewContent> the host keeps its own tag.
  test('ignores contentDOMElementTag when a real <node-view-content> is present', async function (this: RenderingTestContext, assert) {
    const el = await withEditor.call(
      this,
      '<custom-block>Hello World</custom-block>',
      ComponentWithContent,
      false,
      { contentDOMElementTag: 'custom-content-dom' },
    );
    const content = el.querySelector('[data-node-view-content]');

    assert.ok(content);
    assert.strictEqual(content!.tagName.toLowerCase(), 'div');
    assert.ok(content!.textContent?.includes('Hello World'));
  });

  test('use custom content dom element tag as the fallback when there is no <node-view-content>', async function (this: RenderingTestContext, assert) {
    const el = await withEditor.call(
      this,
      '<custom-block>Hello World</custom-block>',
      ComponentWithoutContent,
      false,
      { contentDOMElementTag: 'custom-content-dom' },
    );
    const contentDOM = contentDOMOf(el);

    assert.ok(contentDOM);
    assert.strictEqual(contentDOM!.tagName.toLowerCase(), 'custom-content-dom');
  });
});
