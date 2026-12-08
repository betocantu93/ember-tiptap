import type { TOC } from '@ember/component/template-only';
import { NodeViewContent, NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

const DraggableItemView: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper class="draggable-item">
    <div class="drag-handle" contenteditable="false" draggable="true" data-drag-handle></div>
    <NodeViewContent class="content" />
  </NodeViewWrapper>
</template>;

export default DraggableItemView;
