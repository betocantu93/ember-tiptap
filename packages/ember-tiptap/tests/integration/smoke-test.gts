import Component from '@glimmer/component';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled } from '@ember/test-helpers';
import StarterKit from '@tiptap/starter-kit';
import { on } from '@ember/modifier';
import {
  EditorContent,
  EmberNodeViewRenderer,
  Node,
  NodeViewWrapper,
  NodeViewContent,
  mergeAttributes,
  useEditor,
  type EmberNodeViewSignature,
} from '#src/index.ts';

class CounterView extends Component<EmberNodeViewSignature> {
  get count(): number {
    return this.args.node.attrs['count'] as number;
  }

  increase = () => {
    this.args.updateAttributes({ count: this.count + 1 });
  };

  <template>
    <NodeViewWrapper class="counter">
      <button type="button" {{on "click" this.increase}}>
        clicked
        {{this.count}}
        times
      </button>
      <NodeViewContent class="content" />
    </NodeViewWrapper>
  </template>
}

const Counter = Node.create({
  name: 'counter',
  group: 'block',
  content: 'inline*',
  addAttributes() {
    return { count: { default: 0 } };
  },
  parseHTML() {
    return [{ tag: 'counter-component' }];
  },
  renderHTML({ HTMLAttributes }) {
    return ['counter-component', mergeAttributes(HTMLAttributes), 0];
  },
  addNodeView() {
    return EmberNodeViewRenderer(CounterView);
  },
});

class Host extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, Counter],
    content: '<p>before</p><counter-component count="2">inside</counter-component>',
  });

  <template><EditorContent @editor={{this.editor}} class="host" /></template>
}

module('Integration | smoke', function (hooks) {
  setupRenderingTest(hooks);

  test('renders the editor and an Ember node view', async function (assert) {
    await render(<template><Host /></template>);
    await settled();

    assert.dom('.host .tiptap').exists();
    assert.dom('.tiptap p').hasText('before');
    assert.dom('.counter button').hasText('clicked 2 times');
    assert.dom('.counter .content [data-node-view-content-ember]').hasText('inside');

    await click('.counter button');
    assert.dom('.counter button').hasText('clicked 3 times');
  });
});
