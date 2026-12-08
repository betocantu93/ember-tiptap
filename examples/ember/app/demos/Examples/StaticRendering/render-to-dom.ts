// The Ember stand-in for `renderToReactElement`: static-renderer's generic `renderToElement`
// with a DOM target. Built only from the React-free entry points of @tiptap/static-renderer
// (its root entry imports React).
import type { DOMOutputSpec, Mark as PMMark, Node as PMNode } from '@tiptap/pm/model';
import type { Extensions, JSONContent } from '@tiptap/core';
import { TiptapStaticRenderer } from '@tiptap/static-renderer/json/html-string';
import { renderToElement } from '@tiptap/static-renderer/pm/html-string';

type Children = Node | Node[] | undefined;

function append(parent: Node, children: Children) {
  for (const child of ([] as Node[]).concat(children ?? [])) {
    parent.appendChild(child);
  }
}

function createElement(tag: string, attrs: Record<string, unknown> | undefined): Element {
  const space = tag.indexOf(' ');
  const element =
    space > 0
      ? document.createElementNS(tag.slice(0, space), tag.slice(space + 1))
      : document.createElement(tag);

  for (const [name, value] of Object.entries(attrs ?? {})) {
    if (value !== null && value !== undefined && value !== false) {
      element.setAttribute(name, String(value));
    }
  }

  return element;
}

/**
 * Like `domOutputSpecToReactElement`: turns a `renderHTML` result into a function that takes
 * the rendered children (put into the `0` hole) and returns a DOM node.
 */
export function domOutputSpecToDOM(spec: DOMOutputSpec): (children?: Children) => Node {
  if (typeof spec === 'string') {
    return () => document.createTextNode(spec);
  }

  if (Array.isArray(spec)) {
    const [tag, maybeAttrs, ...rest] = spec as [string, ...unknown[]];
    const hasAttrs =
      maybeAttrs !== null && typeof maybeAttrs === 'object' && !Array.isArray(maybeAttrs);
    const attrs = hasAttrs ? (maybeAttrs as Record<string, unknown>) : undefined;
    const content = hasAttrs ? rest : [maybeAttrs, ...rest].filter((part) => part !== undefined);

    return (children) => {
      const element = createElement(tag, attrs);

      for (const part of content) {
        if (part === 0) {
          append(element, children);
        } else {
          element.appendChild(domOutputSpecToDOM(part as DOMOutputSpec)(children));
        }
      }

      return element;
    };
  }

  throw new Error(
    '[tiptap error]: Unsupported DomOutputSpec type, check the `renderHTML` method output or implement a node mapping',
    { cause: spec },
  );
}

type Options = NonNullable<Parameters<typeof renderToElement<Node>>[0]['options']>;

export function renderToDOM({
  content,
  extensions,
  options,
}: {
  content: JSONContent;
  extensions: Extensions;
  options?: Options;
}): Node {
  return renderToElement<Node>({
    // `renderJSONContentToString`'s renderer, with a DOM return type.
    renderer: (rendererOptions) =>
      TiptapStaticRenderer<Node, PMMark, PMNode>(
        (ctx) => (ctx.component as (props: typeof ctx.props) => Node)(ctx.props),
        rendererOptions,
      ),
    domOutputSpecToElement: domOutputSpecToDOM,
    mapDefinedTypes: {
      doc: ({ children }) => {
        const fragment = document.createDocumentFragment();

        append(fragment, children);

        return fragment;
      },
      text: ({ node }) => document.createTextNode(node.text ?? ''),
    },
    content,
    extensions,
    ...(options ? { options } : {}),
  });
}
