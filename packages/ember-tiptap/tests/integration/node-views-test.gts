import Component from '@glimmer/component';
import Service, { service } from '@ember/service';
import { registerDestructor } from '@ember/destroyable';
import { on } from '@ember/modifier';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, triggerEvent } from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Plugin } from '@tiptap/pm/state';
import { Decoration, DecorationSet } from '@tiptap/pm/view';

import {
  Editor,
  EditorContent,
  EmberNodeViewRenderer,
  Extension,
  Node,
  NodeViewContent,
  NodeViewWrapper,
  mergeAttributes,
  useEditor,
  type EmberNodeViewSignature,
} from '#src/index.ts';

class GreetingService extends Service {
  greeting = 'Hello from a service';
}

let destroyed = 0;

class CounterView extends Component<EmberNodeViewSignature> {
  @service('greeting') declare greeter: GreetingService;

  constructor(owner: Owner, args: EmberNodeViewSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => (destroyed += 1));
  }

  get count(): number {
    return this.args.node.attrs['count'] as number;
  }

  increase = () => this.args.updateAttributes({ count: this.count + 1 });

  remove = () => this.args.deleteNode();

  get position(): string {
    return String(this.args.getPos());
  }

  <template>
    <NodeViewWrapper class="counter" data-selected="{{@selected}}">
      <span
        class="handle"
        contenteditable="false"
        draggable="true"
        data-drag-handle
      >⠿</span>
      <span
        class="greeting"
        contenteditable="false"
      >{{this.greeter.greeting}}</span>
      <button
        type="button"
        class="increase"
        {{on "click" this.increase}}
      >{{this.count}}</button>
      <button
        type="button"
        class="remove"
        {{on "click" this.remove}}
      >remove</button>
      <span class="pos" contenteditable="false">{{this.position}}</span>
      <span class="extension" contenteditable="false">{{@extension.name}}</span>
      <NodeViewContent class="content" />
    </NodeViewWrapper>
  </template>
}

const Counter = Node.create({
  name: 'counter',
  group: 'block',
  content: 'inline*',
  draggable: true,
  addAttributes() {
    return { count: { default: 0 } };
  },
  parseHTML() {
    return [{ tag: 'counter-node' }];
  },
  renderHTML({ HTMLAttributes }) {
    return ['counter-node', mergeAttributes(HTMLAttributes), 0];
  },
  addNodeView() {
    return EmberNodeViewRenderer(CounterView);
  },
});

const LeafView: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper class="leaf">leaf {{@node.attrs.label}}</NodeViewWrapper>
</template>;

const Leaf = Node.create({
  name: 'leaf',
  group: 'block',
  atom: true,
  addAttributes() {
    return { label: { default: '' } };
  },
  parseHTML() {
    return [{ tag: 'leaf-node' }];
  },
  renderHTML({ HTMLAttributes }) {
    return ['leaf-node', mergeAttributes(HTMLAttributes)];
  },
  addNodeView() {
    return EmberNodeViewRenderer(LeafView, {
      className: 'extra',
      attrs: { 'data-kind': 'leaf' },
    });
  },
});

// Decorates every counter node with a class, toggled by a meta transaction.
const DecorateCounters = Extension.create({
  name: 'decorateCounters',
  addProseMirrorPlugins() {
    return [
      new Plugin({
        state: {
          init: () => false,
          apply: (tr, on: boolean) =>
            (tr.getMeta('decorate') as boolean | undefined) ?? on,
        },
        props: {
          decorations(state) {
            if (!this.getState(state)) {
              return DecorationSet.empty;
            }

            const decorations: Decoration[] = [];

            state.doc.descendants((node, pos) => {
              if (node.type.name === 'counter') {
                decorations.push(
                  Decoration.node(pos, pos + node.nodeSize, {
                    class: 'is-decorated',
                  }),
                );
              }
            });

            return DecorationSet.create(state.doc, decorations);
          },
        },
      }),
    ];
  },
});

module('Integration | node views', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.owner.register('service:greeting', GreetingService);
    destroyed = 0;
  });

  async function renderEditor(content: string) {
    let editor!: Editor;

    class Host extends Component {
      editor = useEditor(this, {
        extensions: [
          Document,
          Paragraph,
          Text,
          Counter,
          Leaf,
          DecorateCounters,
        ],
        content,
      });

      constructor(owner: Owner, args: object) {
        super(owner, args);
        editor = this.editor;
      }

      <template><EditorContent @editor={{this.editor}} /></template>
    }

    await render(<template><Host /></template>);
    await settled();

    return editor;
  }

  test('services, args and updateAttributes work inside node views', async function (assert) {
    const editor = await renderEditor(
      '<counter-node count="1">text</counter-node>',
    );

    assert.dom('.counter .greeting').hasText('Hello from a service');
    assert.dom('.counter .extension').hasText('counter');
    assert.dom('.counter .pos').hasText('0');
    assert.dom('.counter .content').hasText('text');

    await click('.counter .increase');
    assert.dom('.counter .increase').hasText('2');
    assert.strictEqual(editor.getJSON().content?.[0]?.attrs?.['count'], 2);
  });

  test('deleteNode removes the node and tears the component down', async function (assert) {
    const editor = await renderEditor(
      '<p>a</p><counter-node>text</counter-node>',
    );

    await click('.counter .remove');

    assert.dom('.counter').doesNotExist();
    assert.strictEqual(destroyed, 1);
    assert.strictEqual(editor.state.doc.childCount, 1);
  });

  test('getPos follows the node, and typed text lands in the content element', async function (assert) {
    const editor = await renderEditor(
      '<p>a</p><counter-node>text</counter-node>',
    );

    assert.dom('.counter .pos').hasText('3');

    editor.commands.insertContentAt(1, 'xyz');
    // getPos is current when called; re-rendering on position changes is opt-in
    // (trackNodeViewPosition), like upstream.
    editor.commands.updateAttributes('counter', { count: 5 });
    editor.commands.setTextSelection(editor.state.doc.content.size - 1);
    editor.commands.insertContent('!');
    await settled();

    assert.dom('.counter .increase').hasText('0');
    assert.dom('.counter .content').hasText('text!');
  });

  test('the wrapper gets decoration classes and the ProseMirror-selectednode class', async function (assert) {
    const editor = await renderEditor(
      '<p>a</p><counter-node>text</counter-node>',
    );

    assert.dom('.counter').doesNotHaveClass('is-decorated');

    editor.view.dispatch(editor.state.tr.setMeta('decorate', true));
    await settled();
    assert.dom('.counter').hasClass('is-decorated');

    editor.view.dispatch(editor.state.tr.setMeta('decorate', false));
    await settled();
    assert.dom('.counter').doesNotHaveClass('is-decorated');

    editor.commands.setNodeSelection(3);
    await settled();
    assert.dom('.node-counter').hasClass('ProseMirror-selectednode');
    assert.dom('.counter').hasAttribute('data-selected', 'true');
  });

  test('className and attrs options apply to the node view element', async function (assert) {
    await renderEditor('<leaf-node label="one"></leaf-node>');

    assert
      .dom('.ember-renderer.node-leaf.extra[data-kind="leaf"] .leaf')
      .hasText('leaf one');
  });

  test('setContent removes node views and destroys their components', async function (assert) {
    const editor = await renderEditor(
      '<counter-node>a</counter-node><counter-node>b</counter-node>',
    );

    assert.dom('.counter').exists({ count: 2 });

    editor.commands.setContent('<p>c</p>');
    await settled();

    assert.dom('.counter').doesNotExist();
    assert.dom('.tiptap p').hasText('c');
    assert.strictEqual(destroyed, 2);
  });

  test('destroying the owner destroys the editor and every node view', async function (assert) {
    let editor!: Editor;

    class Host extends Component {
      editor = useEditor(this, {
        extensions: [Document, Paragraph, Text, Counter],
        content: '<counter-node>a</counter-node>',
      });

      constructor(owner: Owner, args: object) {
        super(owner, args);
        editor = this.editor;
      }

      <template><EditorContent @editor={{this.editor}} /></template>
    }

    class State {
      @tracked show = true;
    }

    const state = new State();

    await render(<template>{{#if state.show}}<Host />{{/if}}</template>);
    assert.dom('.counter').exists();

    state.show = false;
    await settled();

    assert.true(editor.isDestroyed);
    assert.dom('.counter').doesNotExist();
    assert.strictEqual(destroyed, 1);
  });

  test('dragging from the wrapper selects the node', async function (assert) {
    const editor = await renderEditor(
      '<p>a</p><counter-node>text</counter-node>',
    );

    await triggerEvent('.counter .handle', 'dragstart', {
      dataTransfer: new DataTransfer(),
    });

    assert.strictEqual(editor.state.selection.from, 3);
    assert.strictEqual(
      editor.state.selection.to,
      3 + editor.state.doc.child(1).nodeSize,
    );
  });
});

import { tracked } from '@glimmer/tracking';
