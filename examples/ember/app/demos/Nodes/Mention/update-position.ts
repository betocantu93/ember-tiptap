// Port of demos/src/utils/updatePosition.js (tiptap v3.35.2).
import { computePosition, flip, offset, shift, type Middleware, type Placement, type Strategy } from '@floating-ui/dom';
import type { Editor } from '@tiptap/core';

function getSelectionClientRect(editor: Editor) {
  const { from } = editor.state.selection;
  const { left, right, top, bottom } = editor.view.coordsAtPos(from);

  return new DOMRect(left, top, right - left, bottom - top);
}

export function updatePosition({
  editor,
  clientRect,
  element,
  placement = 'bottom-start',
  strategy = 'absolute',
  middleware = [shift(), flip()],
  offsetValue,
}: {
  editor?: Editor;
  clientRect?: DOMRect | null;
  element?: HTMLElement;
  placement?: Placement;
  strategy?: Strategy;
  middleware?: Middleware[];
  offsetValue?: number;
}) {
  if (!element) {
    return;
  }

  const rect = clientRect || (editor ? getSelectionClientRect(editor) : null);

  if (!rect) {
    return;
  }

  const virtualElement = {
    getBoundingClientRect: () => rect,
  };

  const resolvedMiddleware = offsetValue ? [offset(offsetValue), ...middleware] : middleware;

  return computePosition(virtualElement, element, {
    placement,
    strategy,
    middleware: resolvedMiddleware,
  }).then(({ x, y, strategy: resolvedStrategy }) => {
    Object.assign(element.style, {
      width: 'max-content',
      position: resolvedStrategy,
      left: `${x}px`,
      top: `${y}px`,
    });
  });
}
