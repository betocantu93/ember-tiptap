import Component from '@glimmer/component';
import { NodeViewContent, NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

export default class DecorationsView extends Component<EmberNodeViewSignature> {
  // Upstream counts React renders with a ref. Glimmer has no render function; the closest
  // equivalent counts how often the template re-reads the node (an untracked counter, so
  // counting does not itself cause re-renders).
  #renderCount = 0;

  get renderCount(): number {
    void this.args.node;

    this.#renderCount += 1;

    return this.#renderCount;
  }

  get highlight(): boolean {
    return Boolean(this.args.node.attrs['highlight']);
  }

  toggleHighlight = () => {
    this.args.updateAttributes({
      highlight: !this.highlight,
    });
  };

  showPosition = () => {
    alert(`Current position: ${this.args.getPos()}`);
  };

  <template>
    {{! "react-component" is upstream's class name }}
    <NodeViewWrapper class="react-component">
      <label contenteditable="false">Ember Decorations (rendered: {{this.renderCount}}x)</label>

      <NodeViewContent class="content is-editable" />

      <div class="toolbar" contenteditable="false">
        <button type="button" {{on "click" this.toggleHighlight}}>
          {{if this.highlight "Remove Decorations" "Add Decorations"}}
        </button>
        <button type="button" {{on "click" this.showPosition}}>Show Position</button>
      </div>
    </NodeViewWrapper>
  </template>
}
