import Component from '@glimmer/component';
import { Paragraph as BaseParagraph } from '@tiptap/extension-paragraph';
import {
  EmberNodeViewRenderer,
  type EmberNodeViewSignature,
  NodeViewContent,
  NodeViewWrapper,
} from 'ember-tiptap';

class ParagraphComponent extends Component<EmberNodeViewSignature> {
  <template>
    <NodeViewWrapper style="position: relative">
      <span contenteditable="false" class="label" style="position: absolute; right: 100%; font-size: 10px; color: #999">
        {{@node.textContent.length}}
      </span>
      <NodeViewContent @as="p" />
    </NodeViewWrapper>
  </template>
}

export const Paragraph = BaseParagraph.extend({
  addNodeView() {
    return EmberNodeViewRenderer(ParagraphComponent);
  },
});
