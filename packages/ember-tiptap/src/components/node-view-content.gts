import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';
import element from 'ember-element-helper/helpers/element';
import { modifier } from 'ember-modifier';

import { findView } from '../-private/portal-renderer.ts';

interface ContentHost {
  attachContentDOM(element: HTMLElement): void;
  detachContentDOM(element: HTMLElement): void;
}

export interface NodeViewContentSignature {
  Args: {
    /**
     * The tag name of the content element.
     * @default 'div'
     */
    as?: string;
  };
  Element: Element;
}

/**
 * Moves the node view's content element (the one ProseMirror renders the node's content into)
 * into this element. Port of the `nodeViewContentRef` callback in `@tiptap/react`.
 */
export const attachContent = modifier<{ Element: Element }>((element) => {
  const host = element as HTMLElement;
  const view = findView<ContentHost>(host);

  if (!view) {
    return;
  }

  view.attachContentDOM(host);

  return () => view.detachContentDOM(host);
});

const WHITE_SPACE = htmlSafe('white-space: pre-wrap;');

/**
 * Where a node view renders the node's editable content.
 *
 * @example
 * <template>
 *   <NodeViewWrapper>
 *     <span contenteditable="false">label</span>
 *     <NodeViewContent class="content" />
 *   </NodeViewWrapper>
 * </template>
 */
export default class NodeViewContent extends Component<NodeViewContentSignature> {
  get tag(): string {
    return this.args.as ?? 'div';
  }

  <template>
    {{#let (element this.tag) as |Tag|}}
      <Tag
        data-node-view-content=""
        style={{WHITE_SPACE}}
        ...attributes
        {{attachContent}}
      />
    {{/let}}
  </template>
}
