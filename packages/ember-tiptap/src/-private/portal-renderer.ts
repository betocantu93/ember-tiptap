import { trackedObject } from '@ember/reactive/collections';

import type { AnyEditor } from '../editor.ts';
import type { PortalRenderer } from './content-component.ts';

let nextId = 0;

/**
 * Maps a portal's element to the node or mark view that owns it. `<NodeViewWrapper>`,
 * `<NodeViewContent>` and `<MarkViewContent>` find their view by walking up the DOM from their own
 * element to the nearest registered one, which is what React and Vue do with context.
 */
const views = new WeakMap<Element, object>();

export function registerView(element: Element, view: object): void {
  views.set(element, view);
}

export function findView<T extends object>(element: Element): T | undefined {
  let current: Element | null = element.parentElement;

  while (current) {
    const view = views.get(current);

    if (view) {
      return view as T;
    }

    current = current.parentElement;
  }

  return undefined;
}

export interface PortalRendererOptions {
  editor: AnyEditor;
  kind: 'node' | 'mark';
  props: Record<string, unknown>;
  as: string;
  className?: string;
}

/**
 * Renders a component through `<EditorContent>`'s portals, into an element created here.
 * The node-view equivalent of `ReactRenderer`.
 */
export class EditorPortal implements PortalRenderer {
  readonly id: string;

  readonly kind: 'node' | 'mark';

  readonly component: object;

  readonly element: HTMLElement;

  readonly props: Record<string, unknown>;

  readonly editor: AnyEditor;

  /**
   * Set once destroyed, so queued or late renders do nothing.
   */
  destroyed = false;

  constructor(component: object, { editor, kind, props, as, className }: PortalRendererOptions) {
    nextId += 1;
    this.id = `ember-tiptap-${nextId}`;
    this.kind = kind;
    this.component = component;
    this.editor = editor;
    this.props = trackedObject({ ...props });
    this.element = document.createElement(as);
    this.element.classList.add('ember-renderer');

    if (className) {
      this.element.classList.add(...className.split(' ').filter(Boolean));
    }

    this.render();
  }

  /**
   * (Re-)registers the portal with the editor's `<EditorContent>`.
   */
  render(): void {
    if (this.destroyed) {
      return;
    }

    this.editor.contentComponent?.setRenderer(this.id, this);
  }

  /**
   * Updates the component's args. Keys whose value is unchanged are skipped, so only what reads a
   * changed arg re-renders.
   */
  updateProps(props: Record<string, unknown> = {}): void {
    if (this.destroyed) {
      return;
    }

    for (const [key, value] of Object.entries(props)) {
      if (this.props[key] !== value) {
        this.props[key] = value;
      }
    }
  }

  /**
   * Sets attributes on the element that holds the component.
   */
  updateAttributes(attributes: Record<string, string>): void {
    for (const [key, value] of Object.entries(attributes)) {
      this.element.setAttribute(key, value);
    }
  }

  destroy(): void {
    if (this.destroyed) {
      return;
    }

    this.destroyed = true;
    this.editor.contentComponent?.removeRenderer(this.id);
  }
}
