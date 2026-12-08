import type { ComponentLike } from '@glint/template';
import type {
  MarkViewProps,
  MarkViewRenderer,
  MarkViewRendererOptions,
} from '@tiptap/core';
import { MarkView } from '@tiptap/core';

import { EditorPortal, registerView } from './-private/portal-renderer.ts';
import type { EmberMarkViewSignature } from './types.ts';

export interface EmberMarkViewRendererOptions extends MarkViewRendererOptions {
  /**
   * The tag name of the element wrapping the component.
   */
  as?: string;
  className?: string;
  attrs?: { [key: string]: string };
}

/**
 * A component that can render a mark view.
 */
export type EmberMarkViewComponent = ComponentLike<
  EmberMarkViewSignature<Element>
>;

/**
 * Port of `ReactMarkView`: the component renders through `<EditorContent>`'s portals into
 * `dom`, and `<MarkViewContent>` receives the mark's content element.
 */
export class EmberMarkView extends MarkView<
  EmberMarkViewComponent,
  EmberMarkViewRendererOptions
> {
  renderer: EditorPortal;

  contentDOMElement: HTMLElement;

  constructor(
    component: EmberMarkViewComponent,
    props: MarkViewProps,
    options?: Partial<EmberMarkViewRendererOptions>,
  ) {
    super(component, props, options);

    const { as = 'span', attrs, className = '' } = options || {};
    const componentProps = {
      ...props,
      updateAttributes: this.updateAttributes.bind(this),
    } satisfies MarkViewProps;

    this.contentDOMElement = document.createElement('span');

    this.renderer = new EditorPortal(component, {
      editor: props.editor,
      kind: 'mark',
      props: componentProps,
      as,
      className: `mark-${props.mark.type.name} ${className}`.trim(),
    });

    registerView(this.renderer.element, this);

    // Connected right away, like the node view's content: <MarkViewContent> moves it once it renders.
    this.renderer.element.appendChild(this.contentDOMElement);

    if (attrs) {
      this.renderer.updateAttributes(attrs);
    }
  }

  override get dom(): HTMLElement {
    return this.renderer.element;
  }

  override get contentDOM(): HTMLElement {
    return this.contentDOMElement;
  }

  /**
   * Called by `<MarkViewContent>` once it renders.
   */
  attachContentDOM(element: HTMLElement): void {
    if (!element.contains(this.contentDOMElement)) {
      element.appendChild(this.contentDOMElement);
    }
  }

  /**
   * Called by `<MarkViewContent>` when it is torn down.
   */
  detachContentDOM(element: HTMLElement): void {
    if (
      this.contentDOMElement.parentNode === element &&
      !this.renderer.destroyed
    ) {
      this.renderer.element.appendChild(this.contentDOMElement);
    }
  }

  // ProseMirror's NodeView / MarkView interface, not Ember's classic hook.
  // eslint-disable-next-line ember/classic-decorator-hooks
  destroy(): void {
    this.renderer.destroy();
  }
}

/**
 * Create an Ember mark view renderer.
 *
 * @example
 * addMarkView() {
 *   return EmberMarkViewRenderer(MarkComponent);
 * }
 */
export function EmberMarkViewRenderer(
  component: EmberMarkViewComponent,
  options: Partial<EmberMarkViewRendererOptions> = {},
): MarkViewRenderer {
  return (props) => new EmberMarkView(component, props, options);
}
