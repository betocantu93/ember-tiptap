import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { MarkViewContent, type EmberMarkViewSignature } from 'ember-tiptap';

export default class Counter extends Component<EmberMarkViewSignature> {
  @tracked count: number = (this.args.HTMLAttributes['data-count'] as number | undefined) ?? 0;

  get dataCount(): string | number | undefined {
    return this.args.HTMLAttributes['data-count'] as string | number | undefined;
  }

  increase = () => {
    this.count += 1;
  };

  updateCountAttr = () => {
    this.args.updateAttributes({ 'data-count': this.count });
  };

  <template>
    <span class="content" data-test-id="mark-view" data-count={{this.dataCount}}>
      <span class="mark-view-content-wrapper" data-test-id="mark-view-content-wrapper">
        <MarkViewContent />
      </span>
      <label contenteditable="false">
        Ember component:
        <button type="button" data-test-id="count-button" {{on "click" this.increase}}>
          This button has been clicked {{this.count}} times.
        </button>
        <button type="button" data-test-id="update-attributes-button" {{on "click" this.updateCountAttr}}>
          Update attributes
        </button>
      </label>
    </span>
  </template>
}
