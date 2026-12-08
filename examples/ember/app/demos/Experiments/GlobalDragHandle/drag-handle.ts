// Port of DragHandle.js, typed. Upstream's commented-out experiments are left out.
import { Extension } from '@tiptap/core';
import { NodeSelection, Plugin } from '@tiptap/pm/state';
import type { EditorView } from '@tiptap/pm/view';

// `docView` and `dragging` are internal to ProseMirror's EditorView; upstream uses them as well.
interface ViewDesc {
  posBefore: number;
}

type InternalView = EditorView & {
  docView: ViewDesc & { nearestDesc(dom: Node, onlyNodes: boolean): ViewDesc | undefined };
};

function removeNode(node: Node) {
  node.parentNode?.removeChild(node);
}

function absoluteRect(node: Element) {
  const data = node.getBoundingClientRect();

  return {
    top: data.top,
    left: data.left,
    width: data.width as number | string,
  };
}

export default Extension.create({
  addProseMirrorPlugins() {
    function blockPosAtCoords(coords: { left: number; top: number }, view: EditorView) {
      const pos = view.posAtCoords(coords);

      if (!pos) {
        return null;
      }

      let node: Node | null = view.domAtPos(pos.pos).node;

      while (node && node.parentNode) {
        if ((node.parentNode as Element).classList?.contains('ProseMirror')) {
          // todo
          break;
        }

        node = node.parentNode;
      }

      if (node && node.nodeType === 1) {
        const { docView } = view as InternalView;
        const desc = docView.nearestDesc(node, true);

        if (!(!desc || desc === docView)) {
          return desc.posBefore;
        }
      }
      return null;
    }

    function dragStart(e: DragEvent, view: EditorView) {
      if (!e.dataTransfer) {
        return;
      }

      const coords = { left: e.clientX + 50, top: e.clientY };
      const pos = blockPosAtCoords(coords, view);

      if (pos != null) {
        view.dispatch(view.state.tr.setSelection(NodeSelection.create(view.state.doc, pos)));

        const slice = view.state.selection.content();
        const { dom, text } = view.serializeForClipboard(slice);

        e.dataTransfer.clearData();
        e.dataTransfer.setData('text/html', dom.innerHTML);
        e.dataTransfer.setData('text/plain', text);

        const el = document.querySelector('.ProseMirror-selectednode');

        if (el) {
          e.dataTransfer.setDragImage(el, 0, 0);
        }

        view.dragging = { slice, move: true };
      }
    }

    function dragEnd(_e: DragEvent, view: EditorView) {
      // reset the dragging, otherwise wrong content after dragging across multi editors repeatedly
      view.dragging = null;
    }

    let dropElement: HTMLElement | null = null;
    const WIDTH = 28;

    return [
      new Plugin({
        view(editorView) {
          const element = document.createElement('div');

          element.draggable = true;
          element.classList.add('global-drag-handle');
          element.addEventListener('dragstart', (e) => dragStart(e, editorView));
          element.addEventListener('dragend', (e) => dragEnd(e, editorView));
          dropElement = element;
          // append to editor's parentNode (not document.body), to match the logic of dragging across multi editors in pasteRule.ts
          editorView.dom.parentNode?.appendChild(dropElement);

          return {
            destroy() {
              if (dropElement) {
                removeNode(dropElement);
              }
              dropElement = null;
            },
          };
        },
        props: {
          handleDOMEvents: {
            mousemove(view, event) {
              const coords = {
                left: event.clientX + WIDTH + 50,
                top: event.clientY,
              };
              const pos = view.posAtCoords(coords);

              if (pos) {
                let node: Node | null = view.domAtPos(pos.pos).node;

                while (node && node.parentNode) {
                  if ((node.parentNode as Element).classList?.contains('ProseMirror')) {
                    // todo
                    break;
                  }
                  node = node.parentNode;
                }

                if (node instanceof Element && dropElement) {
                  const cstyle = window.getComputedStyle(node);
                  const lineHeight = parseInt(cstyle.lineHeight, 10);
                  const top = 0;
                  const rect = absoluteRect(node);
                  const win = node.ownerDocument.defaultView!;

                  rect.top += win.pageYOffset + (lineHeight - 24) / 2 + top;
                  rect.left += win.pageXOffset;
                  rect.width = `${WIDTH}px`;

                  dropElement.style.left = `${-WIDTH + rect.left}px`;
                  dropElement.style.top = `${rect.top}px`;
                }
              }

              return false;
            },
          },
        },
      }),
    ];
  },
});
