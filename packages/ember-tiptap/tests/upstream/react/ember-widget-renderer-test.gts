// Port of packages/react/src/ReactWidgetRenderer.test.ts (tiptap v3.35.2). Test names are upstream's.
// React counts portals registered on a mock content component; EmberRenderer renders with
// `renderComponent`, so the same assertions count live renderers (`getLiveRenderers`).
import Component from '@glimmer/component';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  settled,
  waitUntil,
  type RenderingTestContext,
} from '@ember/test-helpers';
import { Editor, Extension } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Plugin, PluginKey } from '@tiptap/pm/state';
import { UndoRedo } from '@tiptap/extensions';

import {
  EditorContent,
  EmberWidgetRenderer,
  getLiveRenderers,
} from '#src/index.ts';

const Widget: TOC<{ Args: object }> = <template></template>;

let widgetRenderCount = 0;
const propLog: Array<{ editor: Editor; getPos: unknown }> = [];

class RenderCounter extends Component<{ Args: object }> {
  constructor(owner: Owner, args: object) {
    super(owner, args);
    widgetRenderCount += 1;
  }

  <template>
    <span class="render-counter"></span>
  </template>
}

function logProps(
  editor: Editor,
  getPos: unknown,
  ..._deps: unknown[]
): string {
  propLog.push({ editor, getPos });

  return '';
}

const PropSpy: TOC<{
  Args: { editor: Editor; getPos: unknown; size: number };
}> = <template>
  {{logProps @editor @getPos @size}}<span class="prop-spy"></span>
</template>;

const AttributeWidget: TOC<{ Args: { index: number } }> = <template>
  <span class="attribute-widget">{{@index}}</span>
</template>;

/**
 * A widget per paragraph, keyed by paragraph index.
 *
 * NOTE: Index-based keys churn when paragraphs are inserted/removed. This is
 * intentional for testing re-keying behavior. In production, use stable domain
 * keys (e.g. `paragraph-${node.attrs.id}`) so the widget DOM and component
 * state are preserved across edits.
 */
function paragraphWidgets() {
  return Extension.create({
    name: 'paragraphWidgets',
    addDecorations() {
      return {
        create: ({ editor, state }) => {
          const decorations: any[] = [];
          let index = 0;

          state.doc.forEach((node, offset) => {
            if (node.type.name !== 'paragraph') {
              return;
            }

            decorations.push(
              EmberWidgetRenderer(Widget, {
                editor,
                pos: offset + node.nodeSize - 1,
                key: `p-${index}`,
                side: 1,
              }),
            );
            index += 1;
          });

          return decorations;
        },
      };
    },
  });
}

function unchangedPropsWidget() {
  return Extension.create({
    name: 'unchangedPropsWidget',
    addDecorations() {
      return {
        create: ({ editor, state }) => {
          const first = state.doc.firstChild;

          if (!first) {
            return [];
          }

          return [
            EmberWidgetRenderer(RenderCounter, {
              editor,
              pos: first.nodeSize - 1,
              key: 'render-counter',
              props: { label: 'constant' },
            }),
          ];
        },
      };
    },
  });
}

function propSpyWidget() {
  return Extension.create({
    name: 'propSpyWidget',
    addDecorations() {
      return {
        create: ({ editor, state }) => {
          const first = state.doc.firstChild;

          if (!first) {
            return [];
          }

          return [
            EmberWidgetRenderer(PropSpy, {
              editor,
              pos: first.nodeSize - 1,
              key: 'prop-spy',
              props: { size: state.doc.content.size },
            }),
          ];
        },
      };
    },
  });
}

function copiedKeyWidgets() {
  return Extension.create({
    name: 'copiedKeyWidgets',
    addGlobalAttributes: () => [
      { types: ['paragraph'], attributes: { id: { default: null } } },
    ],
    addDecorations: () => ({
      create: ({ editor, state }) => {
        const decorations: any[] = [];
        let index = 0;

        state.doc.forEach((node, pos) => {
          if (node.type.name === 'paragraph') {
            decorations.push(
              EmberWidgetRenderer(AttributeWidget, {
                editor,
                pos: pos + node.nodeSize - 1,
                key: `paragraph-${node.attrs['id']}`,
                props: { index },
              }),
            );
            index += 1;
          }
        });

        return decorations;
      },
    }),
    addProseMirrorPlugins: () => [
      new Plugin({
        key: new PluginKey('repairCopiedIds'),
        appendTransaction: (transactions, _oldState, newState) => {
          if (!transactions.some((transaction) => transaction.docChanged)) {
            return;
          }

          const ids = new Set<string>();
          const tr = newState.tr;

          newState.doc.forEach((node, pos) => {
            const id = node.attrs['id'] as string;

            if (node.type.name === 'paragraph' && id && ids.has(id)) {
              tr.setNodeAttribute(pos, 'id', `${id}-copy`);
            }

            ids.add(id);
          });

          return tr.steps.length ? tr : undefined;
        },
      }),
    ],
  });
}

function createEditor(content: string) {
  const editor = new Editor({
    extensions: [Document, Paragraph, Text, paragraphWidgets()],
    content,
  });

  return { editor, live: () => getLiveRenderers(editor) };
}

function createEditorWithUndo(content: string) {
  const editor = new Editor({
    extensions: [Document, Paragraph, Text, paragraphWidgets(), UndoRedo],
    content,
  });

  return { editor, live: () => getLiveRenderers(editor) };
}

async function flush() {
  await Promise.resolve();
  await new Promise((resolve) => setTimeout(resolve, 0));
  await settled();
}

module('react | ReactWidgetRenderer', function (hooks) {
  setupRenderingTest(hooks);

  let active: Editor | null = null;

  async function createMountedEditor(content: string, extension: Extension) {
    const editor = new Editor({
      extensions: [Document, Paragraph, Text, extension],
      content,
    });

    await render(<template><EditorContent @editor={{editor}} /></template>);

    return { editor };
  }

  hooks.afterEach(function () {
    active?.destroy();
    active = null;
    widgetRenderCount = 0;
    propLog.length = 0;
  });

  test('registers a portal for every widget', async function (this: RenderingTestContext, assert) {
    const { editor, live } = createEditor('<p>a</p><p>b</p>');

    active = editor;
    await flush();

    assert.strictEqual(live().size, 2);
  });

  test('passes ProseMirror widget options through', function (this: RenderingTestContext, assert) {
    let destroyCalls = 0;
    const stopEvent = () => true;
    const destroy = () => {
      destroyCalls += 1;
    };
    const extension = Extension.create({
      name: 'widgetOptions',
      addDecorations: () => ({
        create: ({ editor }) => [
          EmberWidgetRenderer(Widget, {
            editor,
            pos: 1,
            key: 'options',
            side: -1,
            relaxedSide: true,
            ignoreSelection: true,
            stopEvent,
            destroy,
          }),
        ],
      }),
    });
    const editor = new Editor({
      extensions: [Document, Paragraph, Text, extension],
      content: '<p>a</p>',
    });
    const decorationState = editor.state.plugins
      .find((plugin) => plugin.props.decorations)
      ?.getState(editor.state) as
      | {
          mergedDecorationSet?: {
            find: () => Array<{ spec: Record<string, unknown> }>;
          };
        }
      | undefined;
    const widget = decorationState?.mergedDecorationSet?.find()[0];

    assert.strictEqual(widget?.spec['side'], -1);
    assert.true(widget?.spec['relaxedSide']);
    assert.true(widget?.spec['ignoreSelection']);
    assert.strictEqual(widget?.spec['stopEvent'], stopEvent);
    assert.strictEqual(typeof widget?.spec['destroy'], 'function');

    editor.destroy();
    assert.strictEqual(destroyCalls, 0);
  });

  test('does not render a mounted widget again when props are unchanged', async function (this: RenderingTestContext, assert) {
    const mounted = await createMountedEditor(
      '<p>a</p>',
      unchangedPropsWidget(),
    );

    active = mounted.editor;
    await waitUntil(() => widgetRenderCount > 0);
    const rendersAfterMount = widgetRenderCount;

    mounted.editor.commands.insertContentAt(2, 'X');
    await flush();

    assert.strictEqual(widgetRenderCount, rendersAfterMount);
  });

  test('keeps editor and getPos when mounted widget props change', async function (this: RenderingTestContext, assert) {
    const mounted = await createMountedEditor('<p>a</p>', propSpyWidget());

    active = mounted.editor;
    await waitUntil(() => propLog.length > 0);

    mounted.editor.commands.insertContentAt(2, 'X');
    await flush();
    mounted.editor.commands.insertContentAt(2, 'Y');
    await flush();

    assert.true(propLog.length > 1);
    assert.true(propLog.every((entry) => entry.editor === mounted.editor));
    assert.true(propLog.every((entry) => typeof entry.getPos === 'function'));
  });

  test('keeps every widget registered when keys are reassigned by a split', async function (this: RenderingTestContext, assert) {
    const { editor, live } = createEditor('<p>a</p><p>b</p>');

    active = editor;
    await flush();
    assert.strictEqual(live().size, 2);

    // Splitting inserts a paragraph; index-based keys churn (the old second
    // paragraph's key shifts), which previously clobbered a reused renderer.
    editor.chain().setTextSelection(2).splitBlock().run();
    await flush();

    assert.strictEqual(editor.state.doc.childCount, 3);
    assert.strictEqual(live().size, 3);
  });

  test('keeps props from the final state when an appended transaction repairs a copied key', async function (this: RenderingTestContext, assert) {
    const editor = new Editor({
      extensions: [Document, Paragraph, Text, copiedKeyWidgets()],
      content: {
        type: 'doc',
        content: [
          {
            type: 'paragraph',
            attrs: { id: 'first' },
            content: [{ type: 'text', text: 'a' }],
          },
          {
            type: 'paragraph',
            attrs: { id: 'second' },
            content: [{ type: 'text', text: 'b' }],
          },
        ],
      },
    });

    await render(<template><EditorContent @editor={{editor}} /></template>);

    active = editor;
    editor.chain().setTextSelection(2).splitBlock().run();
    await flush();

    const widgets = Array.from(
      this.element.querySelectorAll('.attribute-widget'),
    );

    assert.strictEqual(widgets.length, 3);
    assert.deepEqual(
      widgets.map((widget) => widget.textContent?.trim()),
      ['0', '1', '2'],
    );
  });

  test('tears down the renderer when a widget is genuinely removed', async function (this: RenderingTestContext, assert) {
    const { editor, live } = createEditor('<p>aaa</p><p>bbb</p>');

    active = editor;
    await flush();
    assert.strictEqual(live().size, 2);

    // Join the two paragraphs into one — the second widget should be removed.
    editor.chain().setTextSelection(6).joinBackward().run();
    await flush();

    assert.strictEqual(editor.state.doc.childCount, 1);
    assert.strictEqual(live().size, 1);
  });

  test('tears down stale widgets when setContent replaces the whole document', async function (this: RenderingTestContext, assert) {
    const { editor, live } = createEditor('<p>a</p><p>b</p><p>c</p>');

    active = editor;
    await flush();
    assert.strictEqual(live().size, 3);

    editor.commands.setContent('<p>only</p>');
    await flush();

    assert.strictEqual(editor.state.doc.childCount, 1);
    assert.strictEqual(live().size, 1);
  });

  test('destroys all active widget renderers when the editor is destroyed', async function (this: RenderingTestContext, assert) {
    const { editor, live } = createEditor('<p>a</p><p>b</p>');

    // Don't assign to `active` — we destroy manually before afterEach.
    const activeRef = editor;
    await flush();
    assert.strictEqual(live().size, 2);

    activeRef.destroy();
    await flush();

    assert.strictEqual(live().size, 0);
  });

  test('does not leak renderers after undo of a paragraph split', async function (this: RenderingTestContext, assert) {
    const { editor, live } = createEditorWithUndo('<p>a</p><p>b</p>');

    active = editor;
    await flush();
    assert.strictEqual(live().size, 2);

    // Split first paragraph — 3 widgets.
    editor.chain().setTextSelection(2).splitBlock().run();
    await flush();
    assert.strictEqual(editor.state.doc.childCount, 3);
    assert.strictEqual(live().size, 3);

    // Undo removes the split-created paragraph, which destroys its widget.
    // The 1 removal is correct cleanup — not a leak.
    editor.commands.undo();
    await flush();
    assert.strictEqual(editor.state.doc.childCount, 2);
    assert.strictEqual(live().size, 2);
  });

  // Duplicate widget keys intentionally not tested here — ProseMirror's view
  // crashes when it encounters same-key widgets, and the type-level contract
  // ("keys must be unique") is documented on WidgetDecoration.key.
});
