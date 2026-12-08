import type { ComponentLike } from '@glint/template';
import { createWidgetDecoration } from '@tiptap/core';
import type {
  Editor,
  WidgetDecoration,
  WidgetDecorationOptions,
} from '@tiptap/core';

import { EmberRenderer } from './ember-renderer.ts';
import type { EmberRendererRefArgs } from './ember-renderer.ts';

/**
 * Args every widget-decoration component receives in addition to the props you
 * pass through `EmberWidgetRenderer`.
 */
export interface EmberWidgetDecorationProps {
  editor: Editor;
  getPos: () => number | undefined;
}

export interface EmberWidgetRendererOptions<
  P extends object = object,
> extends WidgetDecorationOptions {
  /**
   * The editor instance.
   */
  editor: Editor;
  /**
   * The document position the widget is rendered at.
   */
  pos: number;
  /**
   * A stable, position-independent identifier for the widget.
   * Reusing the same key keeps the component mounted across re-renders.
   * Good: `comment-${id}`. Bad: paragraph index or document position.
   */
  key: string;
  /**
   * Props passed to the component (merged with {@link EmberWidgetDecorationProps}).
   */
  props?: P;
  /**
   * The tag name of the wrapper element. Defaults to `'span'` (widgets are
   * usually inline). Applied only when the renderer is first created; later
   * renders with the same `key` keep the original tag.
   */
  as?: string;
  /**
   * Applied only when the renderer is first created; later renders with the
   * same `key` keep the original class.
   */
  className?: string;
}

const WIDGET_CACHE = Symbol('tiptapEmberWidgetCache');

/**
 * Renders a Glimmer component into a ProseMirror widget decoration.
 * Reuses `EmberRenderer`, so the component gets the editor's owner. Use a stable `key` for
 * stateful widgets.
 *
 * Port of `ReactWidgetRenderer` / `VueWidgetRenderer`.
 *
 * @example
 * addDecorations() {
 *   return {
 *     create: ({ editor, state }) =>
 *       findMatches(state.doc).map(match =>
 *         EmberWidgetRenderer(MyWidget, {
 *           editor, pos: match.pos, key: `match-${match.id}`,
 *           props: { label: match.label },
 *         }),
 *       ),
 *   }
 * }
 */
export function EmberWidgetRenderer<P extends object = object>(
  component: ComponentLike<{
    Args: P & EmberWidgetDecorationProps & EmberRendererRefArgs;
  }>,
  options: EmberWidgetRendererOptions<P>,
): WidgetDecoration {
  const { editor, props = {} as P, as = 'span', className } = options;

  return createWidgetDecoration<EmberRenderer>({
    // Forwards editor, pos, key and the ProseMirror widget options unchanged.
    ...options,
    props: props as Record<string, unknown>,
    cacheKey: WIDGET_CACHE,
    context: (getPos) => ({ editor, getPos }),
    create: (renderProps) =>
      new EmberRenderer(
        component as ComponentLike<{ Args: Record<string, unknown> }>,
        {
          editor,
          as,
          className,
          props: renderProps,
        },
      ),
    materialize: (renderer) => renderer.element,
  });
}
