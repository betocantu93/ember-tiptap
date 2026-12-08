import Component from '@glimmer/component';
import { NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

export default class Counter extends Component<EmberNodeViewSignature> {
  get count(): number {
    return this.args.node.attrs['count'] as number;
  }

  increase = () => {
    this.args.updateAttributes({
      count: this.count + 1,
    });
  };

  <template>
    {{! "react-component" is upstream's class, which the vendored spec selects }}
    <NodeViewWrapper class="react-component">
      <label>Ember Component</label>

      <div class="content">
        <button type="button" {{on "click" this.increase}}>
          This button has been clicked {{this.count}} times.
        </button>
      </div>
    </NodeViewWrapper>
  </template>
}
