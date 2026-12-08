import type { TOC } from '@ember/component/template-only';
import { type EmberNodeViewSignature, NodeViewWrapper } from 'ember-tiptap';

import ValidateInject from './validate-inject.gts';

const EmberComponent: TOC<EmberNodeViewSignature> = <template>
  {{! "vue-component" is upstream's class, which the vendored spec selects }}
  <NodeViewWrapper class="vue-component">
    <label>Ember Component</label>
    <ValidateInject />
  </NodeViewWrapper>
</template>;

export default EmberComponent;
