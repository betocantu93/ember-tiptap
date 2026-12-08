import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';
import element from 'ember-element-helper/helpers/element';
import { modifier } from 'ember-modifier';

import { findView } from '../-private/portal-renderer.ts';
import type { EmberNodeView } from '../ember-node-view-renderer.ts';

export interface NodeViewWrapperSignature {
  Args: {
    /**
     * The tag name of the wrapper element.
     * @default 'div'
     */
    as?: string;
  };
  Element: Element;
  Blocks: { default: [] };
}

/**
 * Connects the wrapper to its node view: selects the node when a drag starts from it, and applies
 * the node's decoration classes (Vue's `NodeViewWrapper` does the same through `inject`).
 */
const connectWrapper = modifier<{ Element: Element }>((element) => {
  const wrapper = element as HTMLElement;
  const view = findView<EmberNodeView>(wrapper);

  if (!view) {
    return;
  }

  const onDragStart = (event: DragEvent) => view.onDragStart(event);

  wrapper.addEventListener('dragstart', onDragStart);

  return () => wrapper.removeEventListener('dragstart', onDragStart);
});

const decorate = modifier<{ Element: Element }>((element) => {
  const wrapper = element as HTMLElement;
  const view = findView<EmberNodeView>(wrapper);
  // Autotracked: re-runs when the node's decorations change.
  const classes = (view?.decorationClasses ?? '').split(' ').filter(Boolean);

  wrapper.classList.add(...classes);

  return () => wrapper.classList.remove(...classes);
});

const WHITE_SPACE = htmlSafe('white-space: normal;');

/**
 * The root element of a node-view component. Required: ProseMirror needs to know which element
 * is the node view.
 *
 * @example
 * <template>
 *   <NodeViewWrapper class="counter">…</NodeViewWrapper>
 * </template>
 */
export default class NodeViewWrapper extends Component<NodeViewWrapperSignature> {
  get tag(): string {
    return this.args.as ?? 'div';
  }

  <template>
    {{#let (element this.tag) as |Tag|}}
      <Tag
        data-node-view-wrapper=""
        style={{WHITE_SPACE}}
        ...attributes
        {{connectWrapper}}
        {{decorate}}
      >{{yield}}</Tag>
    {{/let}}
  </template>
}
