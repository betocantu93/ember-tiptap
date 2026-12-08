import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';
import { NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

const DIMMED = htmlSafe('opacity: 0.5');

export default class RecommendationView extends Component<EmberNodeViewSignature> {
  get id(): string | undefined {
    return this.args.node.attrs['id'] as string | undefined;
  }

  // `@getPos` is replaced on every position change (trackNodeViewPosition), so this re-renders.
  get pos(): number | undefined {
    return this.args.getPos();
  }

  <template>
    <NodeViewWrapper data-drag-handle>
      <div class="title">Recommendation {{this.id}}</div>
      <p>Test</p>
      <small style={{DIMMED}}>pos: {{this.pos}}</small>
    </NodeViewWrapper>
  </template>
}
