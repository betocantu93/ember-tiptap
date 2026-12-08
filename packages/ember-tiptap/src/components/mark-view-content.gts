import Component from '@glimmer/component';
import element from 'ember-element-helper/helpers/element';

import { attachContent } from './node-view-content.gts';

export interface MarkViewContentSignature {
  Args: {
    /**
     * The tag name of the content element.
     * @default 'span'
     */
    as?: string;
  };
  Element: Element;
}

/**
 * Where a mark view renders the marked content.
 */
export default class MarkViewContent extends Component<MarkViewContentSignature> {
  get tag(): string {
    return this.args.as ?? 'span';
  }

  <template>
    {{#let (element this.tag) as |Tag|}}
      <Tag data-mark-view-content="" ...attributes {{attachContent}} />
    {{/let}}
  </template>
}
