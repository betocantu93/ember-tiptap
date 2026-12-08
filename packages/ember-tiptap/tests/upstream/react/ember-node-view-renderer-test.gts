// Port of packages/react/src/ReactNodeViewRenderer.test.ts (tiptap v3.35.2). Test names are upstream's.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { on } from '@ember/modifier';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  resetOnerror,
  setupOnerror,
  type RenderingTestContext,
} from '@ember/test-helpers';
import { Editor, Node } from '@tiptap/core';
import type { NodeViewRendererProps } from '@tiptap/core';
import type { NodeView as ProseMirrorNodeView } from '@tiptap/pm/view';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import {
  EditorContent,
  EmberNodeViewRenderer,
  NodeViewContent,
  NodeViewWrapper,
  type EmberNodeViewSignature,
} from '#src/index.ts';
import { flushAnimationFrame, flushMicrotasks } from '../../helpers/index.ts';

const renderedPositions: Array<number | undefined> = [];
const renderErrors: unknown[] = [];
const bumpHandles = new Map<string, () => void>();
const explodingIds = new Set<string>();
const selectionStateRenderCounts = new Map<string, number>();

// Optional hook run inside the click handler before the replace commands.
let beforeReplace: (() => void) | undefined;

type Args = EmberNodeViewSignature['Args'];

// A helper re-runs when any of its inputs changes: the Glimmer equivalent of a React render.
function countRender(node: Args['node'], ..._deps: unknown[]): string {
  const renderKey = `${node.type.name}:${node.textContent}`;

  selectionStateRenderCounts.set(
    renderKey,
    (selectionStateRenderCounts.get(renderKey) ?? 0) + 1,
  );

  return '';
}

function renderContainer(
  args: Args,
  _tick: number,
  ..._deps: unknown[]
): string {
  const id = args.node.attrs['id'] as string;

  if (explodingIds.has(id)) {
    throw new Error(`render bomb in container ${id}`);
  }

  // Calling getPos in the render path is what crashes with React 19.
  try {
    renderedPositions.push(args.getPos());
  } catch (error) {
    renderErrors.push(error);
    throw error;
  }

  return '';
}

class ContainerComponent extends Component<EmberNodeViewSignature> {
  @tracked tick = 0;

  constructor(owner: Owner, args: Args) {
    super(owner, args);

    const id = this.id;

    bumpHandles.set(id, () => (this.tick += 1));
    registerDestructor(this, () => bumpHandles.delete(id));
  }

  get id(): string {
    return this.args.node.attrs['id'] as string;
  }

  replaceSelf = () => {
    beforeReplace?.();

    // A tracked change first, so Glimmer has a pending render when the transactions below run.
    this.tick += 1;

    const pos = this.args.getPos();

    if (typeof pos !== 'number') {
      return;
    }

    // Destroy this node view while mounted, then create a new one mid-update
    this.args.editor.commands.deleteRange({
      from: pos,
      to: pos + this.args.node.nodeSize,
    });
    this.args.editor.commands.insertContentAt(0, {
      type: 'container',
      attrs: { id: 'fresh' },
      content: [{ type: 'item', content: [{ type: 'paragraph' }] }],
    });
  };

  <template>
    {{countRender @node @selected @selectionInside @getPos this.tick}}
    {{renderContainer this.args this.tick @node @getPos}}
    <NodeViewWrapper
      data-node-view-selected="{{@selected}}"
      data-selection-inside="{{@selectionInside}}"
    >
      <button
        type="button"
        data-testid="replace-{{this.id}}"
        {{on "click" this.replaceSelf}}
      ></button>
      <NodeViewContent />
    </NodeViewWrapper>
  </template>
}

const ItemComponent: TOC<EmberNodeViewSignature> = <template>
  {{countRender @node @selected @selectionInside}}
  <NodeViewWrapper
    data-node-view-selected="{{@selected}}"
    data-selection-inside="{{@selectionInside}}"
  >
    <NodeViewContent />
  </NodeViewWrapper>
</template>;

const WidgetComponent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper />
</template>;

const EmberParagraphComponent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper><NodeViewContent /></NodeViewWrapper>
</template>;

const EmberParagraph = Paragraph.extend({
  addNodeView() {
    return EmberNodeViewRenderer(EmberParagraphComponent);
  },
});

const Container = Node.create({
  name: 'container',
  group: 'block',
  content: 'item+',

  addAttributes() {
    return {
      id: { default: null },
    };
  },

  parseHTML() {
    return [{ tag: 'div[data-type="container"]' }];
  },

  renderHTML() {
    return ['div', { 'data-type': 'container' }, 0];
  },

  addNodeView() {
    return EmberNodeViewRenderer(ContainerComponent);
  },
});

const Item = Node.create({
  name: 'item',
  group: 'block',
  content: 'paragraph+',

  parseHTML() {
    return [{ tag: 'div[data-type="item"]' }];
  },

  renderHTML() {
    return ['div', { 'data-type': 'item' }, 0];
  },

  addNodeView() {
    return EmberNodeViewRenderer(ItemComponent);
  },
});

const ContainerWithTextSelection = Container.extend({
  addNodeView() {
    return EmberNodeViewRenderer(ContainerComponent, {
      selectedOnTextSelection: true,
    });
  },
});

const ItemWithTextSelection = Item.extend({
  addNodeView() {
    return EmberNodeViewRenderer(ItemComponent, {
      selectedOnTextSelection: true,
    });
  },
});

const Widget = Node.create({
  name: 'widget',
  group: 'block',
  atom: true,

  parseHTML() {
    return [{ tag: 'div[data-type="widget"]' }];
  },

  renderHTML() {
    return ['div', { 'data-type': 'widget' }];
  },

  addNodeView() {
    return EmberNodeViewRenderer(WidgetComponent);
  },
});

const createEditorWithContainers = ({
  selectedOnTextSelection = false,
} = {}) => {
  return new Editor({
    extensions: [
      Document,
      Paragraph,
      Text,
      selectedOnTextSelection ? ContainerWithTextSelection : Container,
      selectedOnTextSelection ? ItemWithTextSelection : Item,
    ],
    content:
      '<div data-type="container" id="a"><div data-type="item"><p>first</p></div></div>' +
      '<div data-type="container" id="b"><div data-type="item"><p>second</p></div></div>',
  });
};

const createEditorWithEmberParagraph = () => {
  return new Editor({
    extensions: [Document, EmberParagraph, Text],
    content: '<p>Hello</p>',
  });
};

const createEditorWithWidget = () => {
  return new Editor({
    extensions: [Document, Paragraph, Text, Widget],
    content: '<p>abc</p><div data-type="widget"></div>',
  });
};

const clickReplace = (id: string) => {
  document
    .querySelector(`[data-testid="replace-${id}"]`)!
    .dispatchEvent(
      new MouseEvent('click', { bubbles: true, cancelable: true }),
    );
};

const getSelectedStates = (container: Element) => {
  return Array.from(
    container.querySelectorAll('[data-node-view-selected]'),
    (element) => element.getAttribute('data-node-view-selected'),
  );
};

module('react | ReactNodeViewRenderer', function (hooks) {
  setupRenderingTest(hooks);

  async function renderEditor(
    this: RenderingTestContext,
    editor: Editor,
  ): Promise<Element> {
    await render(<template><EditorContent @editor={{editor}} /></template>);
    await flushMicrotasks();

    return this.element as Element;
  }

  hooks.afterEach(function () {
    renderedPositions.length = 0;
    renderErrors.length = 0;
    bumpHandles.clear();
    explodingIds.clear();
    selectionStateRenderCounts.clear();
    beforeReplace = undefined;
    resetOnerror();
  });

  test('returns a valid fallback node view before EditorContent initializes', function (assert) {
    let fallbackNodeView: ProseMirrorNodeView | undefined;
    const FallbackParagraph = Paragraph.extend({
      addNodeView() {
        const renderNodeView = EmberNodeViewRenderer(EmberParagraphComponent);

        return (props: NodeViewRendererProps) => {
          fallbackNodeView = renderNodeView(props);

          return fallbackNodeView;
        };
      },
    });
    const editor = new Editor({
      extensions: [Document, FallbackParagraph, Text],
      content: '<p>Hello</p>',
    });

    assert.ok(fallbackNodeView?.dom instanceof HTMLElement);
    assert.strictEqual(fallbackNodeView?.contentDOM, null);
    assert.false((fallbackNodeView?.update as (() => boolean) | undefined)?.());
    editor?.destroy();
    assert.true(editor.isDestroyed);
  });

  test('renders nested node views and resolves getPos during render', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers();
    const container = await renderEditor.call(this, editor);

    assert.dom('[data-node-view-wrapper]', container).exists();
    assert.ok(renderedPositions.length > 0);
    assert.ok(renderedPositions.includes(0));

    editor.destroy();
  });

  test('only selects the node view targeted by ProseMirror', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers();
    const container = await renderEditor.call(this, editor);

    editor.commands.setNodeSelection(0);

    await flushAnimationFrame();

    assert.deepEqual(getSelectedStates(container), [
      'true',
      'false',
      'false',
      'false',
    ]);

    editor.destroy();
  });

  test('marks only node views containing the text selection as selectionInside', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers();
    const container = await renderEditor.call(this, editor);

    editor.commands.setTextSelection(3);

    await flushMicrotasks();

    const selectionInsideStates = Array.from(
      container.querySelectorAll('[data-selection-inside]'),
      (element) => element.getAttribute('data-selection-inside'),
    );

    assert.deepEqual(selectionInsideStates, ['true', 'true', 'false', 'false']);

    const renderCounts = new Map(selectionStateRenderCounts);

    editor.commands.setTextSelection(4);

    await flushMicrotasks();

    assert.deepEqual(selectionStateRenderCounts, renderCounts);

    editor.destroy();
  });

  test('keeps selectedOnTextSelection without rerendering an unchanged node view path', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers({
      selectedOnTextSelection: true,
    });
    const container = await renderEditor.call(this, editor);

    editor.commands.selectAll();

    await flushMicrotasks();

    const initialRenderCounts = new Map(selectionStateRenderCounts);

    editor.commands.setTextSelection(3);

    await flushMicrotasks();

    assert.deepEqual(getSelectedStates(container), [
      'true',
      'true',
      'false',
      'false',
    ]);
    assert.strictEqual(
      selectionStateRenderCounts.get('container:first'),
      initialRenderCounts.get('container:first')! + 1,
    );
    assert.strictEqual(
      selectionStateRenderCounts.get('item:first'),
      initialRenderCounts.get('item:first')! + 1,
    );
    assert.strictEqual(
      selectionStateRenderCounts.get('container:second'),
      initialRenderCounts.get('container:second'),
    );
    assert.strictEqual(
      selectionStateRenderCounts.get('item:second'),
      initialRenderCounts.get('item:second'),
    );

    const renderCounts = new Map(selectionStateRenderCounts);

    editor.commands.setTextSelection(4);

    await flushMicrotasks();

    assert.deepEqual(selectionStateRenderCounts, renderCounts);

    editor.destroy();
  });

  test('keeps a node selected when its NodeSelection moves to an internal text selection', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers({
      selectedOnTextSelection: true,
    });
    const container = await renderEditor.call(this, editor);

    editor.commands.setNodeSelection(0);
    await flushMicrotasks();

    const renderCount = selectionStateRenderCounts.get('container:first')!;

    editor.commands.setTextSelection(3);
    await flushMicrotasks();

    const selectedState = container.querySelector('[data-node-view-selected]')!;

    assert.strictEqual(
      selectedState.getAttribute('data-node-view-selected'),
      'true',
    );
    assert.strictEqual(
      selectionStateRenderCounts.get('container:first'),
      renderCount + 1,
    );

    editor.destroy();
  });

  test('deselects a node when its NodeSelection moves to an external text selection', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers({
      selectedOnTextSelection: true,
    });
    const container = await renderEditor.call(this, editor);

    editor.commands.setNodeSelection(0);
    await flushMicrotasks();

    const secondContainerPosition = editor.state.doc.firstChild!.nodeSize;

    editor.commands.setTextSelection(secondContainerPosition + 3);
    await flushMicrotasks();

    assert.deepEqual(getSelectedStates(container), [
      'false',
      'false',
      'true',
      'true',
    ]);

    editor.destroy();
  });

  test('keeps new React paragraph content connected while its portal is queued', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithEmberParagraph();
    const container = await renderEditor.call(this, editor);

    editor.commands.setTextSelection(6);
    editor.commands.splitBlock();

    const secondParagraphPosition = editor.state.doc.firstChild!.nodeSize;

    assert.strictEqual(
      editor.state.selection.from,
      secondParagraphPosition + 1,
    );

    const contentElements = container.querySelectorAll(
      '[data-node-view-content-ember]',
    );

    assert.strictEqual(contentElements.length, 2);
    assert.true(contentElements[1]!.isConnected);

    editor.commands.insertContent('Second');

    assert.strictEqual(editor.state.doc.child(0).textContent, 'Hello');
    assert.strictEqual(editor.state.doc.child(1).textContent, 'Second');

    await flushMicrotasks();

    assert.true(
      contentElements[1]!.parentElement?.hasAttribute('data-node-view-content'),
    );

    editor.destroy();
  });

  test('resolves getPos to undefined while the view desc is detached mid-update', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers();
    const container = await renderEditor.call(this, editor);

    // Recreate the state ProseMirror's view tree goes through while it
    // updates: the desc has a parent but is not in parent.children yet.
    // getPos then walks past the end of the children array and throws.
    const desc = (
      container.querySelector('.ember-renderer') as unknown as {
        pmViewDesc: any;
      }
    ).pmViewDesc;
    const siblings = desc.parent.children as unknown[];

    siblings.splice(siblings.indexOf(desc), 1);

    renderedPositions.length = 0;

    bumpHandles.get('a')?.();
    await flushMicrotasks();

    // put the tree back so teardown works on a consistent view
    siblings.unshift(desc);

    assert.deepEqual(renderErrors, []);
    assert.deepEqual(renderedPositions, [undefined]);

    editor.destroy();
  });

  test('does not select the node view when the selection covers its former position', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithWidget();
    const container = await renderEditor.call(this, editor);

    // The widget starts at position 5 and moves to 8 when text is typed above it.
    editor.commands.insertContentAt(4, 'def');
    editor.commands.setTextSelection({ from: 5, to: 6 });

    await flushAnimationFrame();

    const widget = container.querySelector('.node-widget')!;

    assert.false(widget.classList.contains('ProseMirror-selectednode'));

    editor.destroy();
  });

  test('selects the node view when it is selected at its new position', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithWidget();
    const container = await renderEditor.call(this, editor);

    editor.commands.insertContentAt(4, 'def');
    editor.commands.setNodeSelection(8);

    await flushAnimationFrame();

    const widget = container.querySelector('.node-widget')!;

    assert.true(widget.classList.contains('ProseMirror-selectednode'));

    editor.destroy();
  });

  test('does not crash when node views are created while React has pending updates', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers();
    const container = await renderEditor.call(this, editor);

    clickReplace('b');

    await flushMicrotasks();

    // getPos must not throw while node views are replaced.
    assert.deepEqual(renderErrors, []);

    // The editor and the component tree must stay intact and usable.
    assert.strictEqual(editor.state.doc.firstChild?.attrs['id'], 'fresh');
    assert.dom('.tiptap', container).exists();
    assert.true(
      editor.commands.insertContentAt(editor.state.doc.content.size, {
        type: 'paragraph',
      }),
    );

    editor.destroy();
  });

  test('renders node views without React warnings when setContent runs inside an effect', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithWidget();
    const errors: unknown[] = [];

    setupOnerror((error: unknown) => errors.push(error));

    // Ember's equivalent of an effect that runs during the first render: a constructor.
    class Example extends Component {
      constructor(owner: Owner, args: object) {
        super(owner, args);
        editor.commands.setContent(
          '<p>abc</p><div data-type="widget"></div><div data-type="widget"></div>',
        );
      }

      <template><EditorContent @editor={{editor}} /></template>
    }

    await render(<template><Example /></template>);

    await flushMicrotasks();

    assert.deepEqual(errors, []);
    assert.dom('[data-node-view-wrapper]', this.element).exists({ count: 2 });

    editor.destroy();
  });

  test('keeps the editor intact when a component throws after node views are replaced', async function (this: RenderingTestContext, assert) {
    const editor = createEditorWithContainers();
    await renderEditor.call(this, editor);

    const renderFailures: unknown[] = [];

    setupOnerror((error: unknown) => renderFailures.push(error));

    // Make container "a" throw on its next render and give it a pending update.
    beforeReplace = () => {
      explodingIds.add('a');
      bumpHandles.get('a')?.();
    };

    let clickError: unknown;

    try {
      clickReplace('b');
    } catch (error) {
      clickError = error;
    }

    try {
      await flushMicrotasks();
    } catch (error) {
      renderFailures.push(error);
    }

    assert.true(
      renderFailures.some((error) =>
        String(error).includes('render bomb in container a'),
      ),
      'the render error surfaces',
    );

    // The render error must not propagate into the ProseMirror transaction.
    assert.strictEqual(clickError, undefined);

    // The ProseMirror transaction must complete even though a component render threw.
    assert.strictEqual(editor.state.doc.firstChild?.attrs['id'], 'fresh');
    assert.true(
      editor.commands.insertContentAt(editor.state.doc.content.size, {
        type: 'paragraph',
      }),
    );

    editor.destroy();
  });
});
