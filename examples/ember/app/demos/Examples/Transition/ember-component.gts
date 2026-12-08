import Component from '@glimmer/component';
import { type EmberNodeViewSignature, NodeViewWrapper } from 'ember-tiptap';

export default class EmberComponent extends Component<EmberNodeViewSignature> {
  get count(): number {
    return this.args.node.attrs['count'] as number;
  }

  increase = () => {
    this.args.updateAttributes({
      count: this.count + 1,
    });
  };

  <template>
    <NodeViewWrapper>
      <label>Ember Component</label>

      <div class="content">
        <button type="button" {{on "click" this.increase}}>This button has been clicked {{this.count}} times.</button>
      </div>
    </NodeViewWrapper>
  </template>
}
