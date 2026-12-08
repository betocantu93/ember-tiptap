import { tracked } from '@glimmer/tracking';

import { scheduleMicrotask } from './schedule.ts';

/**
 * A component that `<EditorContent>` renders into `element` through `{{in-element}}`, like the
 * React portals `ReactRenderer` registers on `editor.contentComponent`.
 */
export interface PortalRenderer {
  /**
   * Unique per renderer, used as the `{{#each}}` key.
   */
  readonly id: string;
  /**
   * `'node'` or `'mark'`: which set of named args the component receives.
   */
  readonly kind: 'node' | 'mark';
  readonly component: object;
  /**
   * The element the component renders into. Created eagerly, so ProseMirror has a DOM node to
   * place before Glimmer renders.
   */
  readonly element: HTMLElement;
  /**
   * The component's args, a tracked object: changing one key re-renders only what reads it.
   */
  readonly props: Record<string, unknown>;
}

/**
 * The registry of node and mark views that `<EditorContent>` renders.
 * Mirrors `createContentComponent()` in `@tiptap/react`: renderers register synchronously, and
 * the tracked list that `<EditorContent>` renders from is updated once per microtask, so a burst of
 * node views (setContent, a paste) causes one re-render.
 */
export class ContentComponent {
  /**
   * The renderers `<EditorContent>` currently renders.
   */
  @tracked renderers: readonly PortalRenderer[] = [];

  private pending = new Map<string, PortalRenderer>();

  private isNotificationQueued = false;

  /**
   * How many times the tracked list was replaced. Exposed for tests (React's
   * `batches synchronous renderer change notifications`).
   */
  notifications = 0;

  /**
   * Adds a renderer, or re-registers it.
   */
  setRenderer(id: string, renderer: PortalRenderer): void {
    this.pending.set(id, renderer);
    this.notify();
  }

  /**
   * Removes a renderer.
   */
  removeRenderer(id: string): void {
    if (this.pending.delete(id)) {
      this.notify();
    }
  }

  /**
   * The current set of renderers, including ones not yet flushed to the tracked list.
   */
  getSnapshot(): ReadonlyMap<string, PortalRenderer> {
    return this.pending;
  }

  private notify(): void {
    if (this.isNotificationQueued) {
      return;
    }

    this.isNotificationQueued = true;

    scheduleMicrotask(() => {
      this.isNotificationQueued = false;
      this.notifications += 1;
      this.renderers = [...this.pending.values()];
    });
  }
}

/**
 * Creates the registry `<EditorContent>` renders node and mark views from.
 * Mirrors `createContentComponent()` in `@tiptap/react`.
 */
export function createContentComponent(): ContentComponent {
  return new ContentComponent();
}
