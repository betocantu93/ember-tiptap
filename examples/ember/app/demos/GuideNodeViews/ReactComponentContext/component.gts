import Component from '@glimmer/component';
import { service } from '@ember/service';
import { NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

import type NodeViewContextService from './context.ts';
import { SERVICE_NAME } from './context.ts';

export default class Counter extends Component<EmberNodeViewSignature> {
  // Upstream: `const { value } = useContext(Context)`.
  @service(SERVICE_NAME) declare context: NodeViewContextService;

  get count(): number {
    return this.args.node.attrs['count'] as number;
  }

  increase = () => {
    this.args.updateAttributes({
      count: this.count + 1,
    });
  };

  <template>
    {{! "react-component" is upstream's class name }}
    <NodeViewWrapper class="react-component">
      <label>Ember Component: {{this.context.value}}</label>

      <div class="content">
        <button type="button" {{on "click" this.increase}}>
          This button has been clicked {{this.count}} times.
        </button>
      </div>
    </NodeViewWrapper>
  </template>
}
