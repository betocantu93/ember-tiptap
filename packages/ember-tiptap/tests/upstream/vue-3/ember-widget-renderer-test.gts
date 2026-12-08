// Port of packages/vue-3/src/VueWidgetRenderer.test.ts (tiptap v3.35.2). Test names are upstream's.
// Tests of Vue's props system (declared props, defaults, Boolean casting, array declarations) are
// N/A: Glimmer components take any named arg. See PARITY.md.
import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { settled } from '@ember/test-helpers';
import { type AnyExtension, Extension } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { UndoRedo } from '@tiptap/extensions';

import { Editor, EmberWidgetRenderer } from '#src/index.ts';

let renderCount = 0;
let unmountCount = 0;

function countRender(..._deps: unknown[]): string {
  renderCount += 1;

  return '';
}

class Counter extends Component<{ Args: { index: number } }> {
  count = 0;

  constructor(owner: Owner, args: { index: number }) {
    super(owner, args);
    registerDestructor(this, () => (unmountCount += 1));
  }

  <template>
    {{countRender @index}}<button
      type="button"
      class="counter"
    >{{@index}}:{{this.count}}</button>
  </template>
}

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
              EmberWidgetRenderer(Counter, {
                editor,
                pos: offset + node.nodeSize - 1,
                key: `p-${index}`,
                props: { index },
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

const CounterNoInheritAttrs: TOC<{ Args: { index: number } }> = <template>
  <button type="button" class="counter-no-inherit">{{@index}}:0</button>
</template>;

// Records the args each render received, so a test can assert the widget never
// loses `editor` / `getPos` during the two-phase prop update.
const propLog: Array<{ hasEditor: boolean; hasGetPos: boolean }> = [];

function logProps(
  editor: unknown,
  getPos: unknown,
  ..._deps: unknown[]
): string {
  propLog.push({
    hasEditor: !!editor,
    hasGetPos: typeof getPos === 'function',
  });

  return '';
}

const PropSpy: TOC<{
  Args: { size: number; editor: unknown; getPos: unknown };
}> = <template>
  {{logProps @editor @getPos @size}}<span class="spy"></span>
</template>;

// A single stable-keyed widget whose `size` prop changes on every edit, so the
// pre-render `updateProps` (which pushes only user props, not editor/getPos)
// actually fires.
function spyWidget() {
  return Extension.create({
    name: 'spyWidget',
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
              key: 'spy-stable',
              props: { size: state.doc.content.size },
              side: 1,
            }),
          ];
        },
      };
    },
  });
}

// Widget props queued during a transaction are pushed on the next microtask,
// so `state.apply` stays pure.
async function flushWidgetProps() {
  await Promise.resolve();
  await new Promise((resolve) => setTimeout(resolve, 0));
  await settled();
}

module('vue-3 | VueWidgetRenderer', function (hooks) {
  let editor: Editor | null = null;
  let el: HTMLElement | null = null;

  hooks.afterEach(async function () {
    editor?.destroy();
    editor = null;

    if (el?.parentNode) {
      el.parentNode.removeChild(el);
    }

    el = null;
    await settled();
    renderCount = 0;
    unmountCount = 0;
  });

  function mount(content: string, extraExtensions: AnyExtension[] = []) {
    el = document.createElement('div');
    document.body.appendChild(el);
    editor = new Editor({
      element: el,
      extensions: [
        Document,
        Paragraph,
        Text,
        paragraphWidgets(),
        ...extraExtensions,
      ],
      content,
    });

    return editor;
  }

  function mountWithUndo(content: string) {
    return mount(content, [UndoRedo]);
  }

  test('renders a widget per paragraph', function (assert) {
    mount('<p>aaa</p><p>bbb</p>');

    assert.strictEqual(el!.querySelectorAll('.counter').length, 2);
  });

  test('passes ProseMirror widget options through', function (assert) {
    let destroyCalls = 0;
    const stopEvent = () => true;
    const destroy = () => (destroyCalls += 1);
    const extension = Extension.create({
      name: 'widgetOptions',
      addDecorations: () => ({
        create: ({ editor: e }) => [
          EmberWidgetRenderer(Counter, {
            editor: e,
            pos: 1,
            key: 'options',
            props: { index: 0 },
            side: -1,
            relaxedSide: true,
            ignoreSelection: true,
            stopEvent,
            destroy,
          }),
        ],
      }),
    });

    mount('<p>a</p>', [extension]);

    const decorationState = editor!.state.plugins
      .find((plugin) => plugin.props.decorations)
      ?.getState(editor!.state) as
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

    editor!.destroy();
    assert.strictEqual(destroyCalls, 0);
    editor = null;
  });

  test('does not re-render widgets when props are unchanged on a transaction', async function (assert) {
    mount('<p>aaa</p><p>bbb</p>');

    const afterMount = renderCount;

    // Typing does not change any widget's `index` prop — the guard must avoid
    // re-rendering every widget on every transaction (the cause of the hang).
    editor!.commands.insertContentAt(2, 'X');
    editor!.commands.insertContentAt(2, 'Y');
    editor!.commands.insertContentAt(2, 'Z');
    await settled();

    assert.strictEqual(renderCount, afterMount);
  });

  test('does not push props while a transaction is being applied', async function (assert) {
    propLog.length = 0;
    mount('<p>aaa</p>', [spyWidget()]);

    const afterMount = propLog.length;

    // `create()` runs inside `state.apply`, which must stay pure, so the push has to wait.
    editor!.commands.insertContentAt(2, 'X');
    assert.strictEqual(propLog.length, afterMount);

    await flushWidgetProps();
    assert.true(propLog.length > afterMount);
  });

  test('never drops editor/getPos from widget props across updates', async function (assert) {
    propLog.length = 0;
    mount('<p>aaa</p>', [spyWidget()]);

    assert.true(propLog.length > 0);

    // Each insert changes the spy's `size` prop, which queues a deferred
    // updateProps pushing only user props. Because updateProps merges,
    // editor/getPos pushed by the previous render must survive.
    editor!.commands.insertContentAt(2, 'X');
    editor!.commands.insertContentAt(2, 'Y');
    await flushWidgetProps();

    assert.true(propLog.length > 1);
    assert.true(propLog.every((entry) => entry.hasEditor && entry.hasGetPos));
  });

  test('keeps every widget mounted when keys are reassigned by a split', function (assert) {
    mount('<p>aaa</p><p>bbb</p>');
    assert.strictEqual(el!.querySelectorAll('.counter').length, 2);

    editor!.chain().setTextSelection(2).splitBlock().run();

    assert.strictEqual(editor!.state.doc.childCount, 3);
    assert.strictEqual(el!.querySelectorAll('.counter').length, 3);
  });

  test('removes the widget when a paragraph is removed', function (assert) {
    mount('<p>aaa</p><p>bbb</p>');
    assert.strictEqual(el!.querySelectorAll('.counter').length, 2);

    editor!.chain().setTextSelection(6).joinBackward().run();

    assert.strictEqual(editor!.state.doc.childCount, 1);
    assert.strictEqual(el!.querySelectorAll('.counter').length, 1);
  });

  test('removes stale widgets when setContent replaces the whole document', function (assert) {
    mount('<p>a</p><p>b</p><p>c</p>');
    assert.strictEqual(el!.querySelectorAll('.counter').length, 3);

    editor!.commands.setContent('<p>only</p>');

    assert.strictEqual(editor!.state.doc.childCount, 1);
    assert.strictEqual(el!.querySelectorAll('.counter').length, 1);
  });

  test('destroys all active widget components when the editor is destroyed', async function (assert) {
    mount('<p>a</p><p>b</p>');
    assert.strictEqual(el!.querySelectorAll('.counter').length, 2);

    const local = editor!;
    const prevUnmount = unmountCount;

    local.destroy();
    await settled();

    assert.strictEqual(unmountCount, prevUnmount + 2);
  });

  test('does not leak components after undo of a paragraph split', async function (assert) {
    mountWithUndo('<p>a</p><p>b</p>');
    assert.strictEqual(el!.querySelectorAll('.counter').length, 2);

    const prevUnmount = unmountCount;

    // Split first paragraph — 3 widgets.
    editor!.chain().setTextSelection(2).splitBlock().run();
    assert.strictEqual(editor!.state.doc.childCount, 3);
    assert.strictEqual(el!.querySelectorAll('.counter').length, 3);

    // Undo removes the split-created paragraph, which destroys its widget.
    // The 1 unmount is correct cleanup — not a leak.
    editor!.commands.undo();
    await settled();
    assert.strictEqual(editor!.state.doc.childCount, 2);
    assert.strictEqual(el!.querySelectorAll('.counter').length, 2);
    assert.strictEqual(unmountCount, prevUnmount + 1);
  });

  test('does not leak editor/getPos as DOM attributes without inheritAttrs: false', function (assert) {
    const extension = Extension.create({
      name: 'noInheritAttrsWidgets',
      addDecorations() {
        return {
          create: ({ editor: e, state }) => {
            const decorations: any[] = [];
            let index = 0;

            state.doc.forEach((node, offset) => {
              if (node.type.name !== 'paragraph') {
                return;
              }

              decorations.push(
                EmberWidgetRenderer(CounterNoInheritAttrs, {
                  editor: e,
                  pos: offset + node.nodeSize - 1,
                  key: `no-inherit-${index}`,
                  props: { index },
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

    mount('<p>aaa</p><p>bbb</p>', [extension]);

    const buttons = el!.querySelectorAll('.counter-no-inherit');

    assert.strictEqual(buttons.length, 2);

    buttons.forEach((button) => {
      assert.false(button.hasAttribute('editor'));
      assert.false(button.hasAttribute('getpos'));
      assert.false(button.hasAttribute('getPos'));
    });
  });

  test('renders a plain functional component', function (assert) {
    // Ember's functional component: a template-only component.
    const Functional: TOC<{ Args: { label: string } }> = <template>
      <span class="functional">{{@label}}</span>
    </template>;

    mount('<p>a</p>', [
      Extension.create({
        name: 'functionalWidget',
        addDecorations: () => ({
          create: ({ editor: e }) => [
            EmberWidgetRenderer(Functional, {
              editor: e,
              pos: 1,
              key: 'functional',
              props: { label: 'hi' },
            }),
          ],
        }),
      }),
    ]);

    const widget = el!.querySelector('.functional');

    assert.strictEqual(widget?.textContent, 'hi');
  });

  test('gives the component setup an emit function', function (assert) {
    // Ember components emit by calling a callback arg.
    const emitted: string[] = [];

    class Emitter extends Component<{ Args: { onReady: () => void } }> {
      constructor(owner: Owner, args: { onReady: () => void }) {
        super(owner, args);
        args.onReady();
      }

      <template>
        <span class="emitter"></span>
      </template>
    }

    mount('<p>a</p>', [
      Extension.create({
        name: 'emitterWidget',
        addDecorations: () => ({
          create: ({ editor: e }) => [
            EmberWidgetRenderer(Emitter, {
              editor: e,
              pos: 1,
              key: 'emitter',
              props: { onReady: () => emitted.push('ready') },
            }),
          ],
        }),
      }),
    ]);

    assert.strictEqual(el!.querySelectorAll('.emitter').length, 1);
    assert.deepEqual(emitted, ['ready']);
  });
});
