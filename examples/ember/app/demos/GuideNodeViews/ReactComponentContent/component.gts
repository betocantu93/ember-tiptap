import type { TOC } from '@ember/component/template-only';
import { NodeViewContent, NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

const EmberComponent: TOC<EmberNodeViewSignature> = <template>
  {{! "react-component" is upstream's class name, which the vendored spec selects }}
  <NodeViewWrapper class="react-component">
    <label contenteditable="false">Ember Component</label>

    <NodeViewContent class="content is-editable" />
  </NodeViewWrapper>
</template>;

export default EmberComponent;
