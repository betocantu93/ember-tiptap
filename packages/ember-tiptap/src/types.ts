import type {
  MarkViewProps,
  NodeViewProps as CoreNodeViewProps,
} from '@tiptap/core';

/**
 * The args of a component rendered by `EmberNodeViewRenderer`.
 * Mirrors `ReactNodeViewProps` from `@tiptap/react` (minus React's `ref`).
 */
export type EmberNodeViewProps = CoreNodeViewProps & {
  /**
   * Whether a text selection is fully inside the node view. Always provided by
   * `EmberNodeViewRenderer`.
   */
  selectionInside: boolean;
};

/**
 * The signature of a node-view component: `Component<EmberNodeViewSignature>`.
 *
 * @example
 * class Counter extends Component<EmberNodeViewSignature> {
 *   increase = () => this.args.updateAttributes({ count: this.args.node.attrs.count + 1 });
 *   <template><NodeViewWrapper>…</NodeViewWrapper></template>
 * }
 */
export interface EmberNodeViewSignature<
  TElement extends Element = HTMLElement,
> {
  Args: EmberNodeViewProps;
  Element?: TElement;
}

/**
 * The args of a component rendered by `EmberMarkViewRenderer`.
 */
export type EmberMarkViewProps = MarkViewProps;

/**
 * The signature of a mark-view component.
 */
export interface EmberMarkViewSignature<
  TElement extends Element = HTMLElement,
> {
  Args: EmberMarkViewProps;
  Element?: TElement;
}
