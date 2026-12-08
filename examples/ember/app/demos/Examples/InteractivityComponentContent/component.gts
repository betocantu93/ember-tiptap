import Component from '@glimmer/component';
import { NodeViewContent, NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

export default class EditableComponent extends Component<EmberNodeViewSignature> {
  <template>
    {{! "react-component" is upstream's class, which the vendored spec selects }}
    <NodeViewWrapper class="react-component">
      <label contenteditable="false">Ember Component</label>

      <NodeViewContent class="content is-editable" />
    </NodeViewWrapper>
  </template>
}
