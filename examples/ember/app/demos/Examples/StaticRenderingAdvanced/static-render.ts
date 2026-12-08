// A Glimmer target for @tiptap/static-renderer's generic `renderToElement` pipeline (the Ember
// counterpart of `renderToReactElement`). The renderer builds a tree of descriptors; `<RenderTree>`
// (./render-tree.gts) renders it. Nodes rendered from an extension's `renderHTML` become real DOM
// elements (ProseMirror's `DOMSerializer.renderSpec`), and their children are rendered by Glimmer
// into the spec's content hole with `{{#in-element}}`, so mapped nodes can be Glimmer components
// with their own state anywhere in the tree. Imports come from the `pm/html-string` /
// `json/html-string` subpaths: the package root imports `react`.
import type { ComponentLike } from '@glint/template';
import type { Extensions, JSONContent } from '@tiptap/core';
import type { DOMOutputSpec, Mark as PMMark, Node as PMNode } from '@tiptap/pm/model';
import { DOMSerializer } from '@tiptap/pm/model';
import {
  type NodeProps,
  TiptapStaticRenderer,
  type TiptapStaticRendererOptions,
} from '@tiptap/static-renderer/json/html-string';
import { renderToElement } from '@tiptap/static-renderer/pm/html-string';

export interface StaticNodeComponentSignature {
  Args: {
    node: PMNode;
    children: RenderTree[];
  };
}

export type RenderTree =
  | { kind: 'text'; text: string }
  | { kind: 'fragment'; children: RenderTree[] }
  | { kind: 'dom'; dom: Node; contentDOM?: HTMLElement; children: RenderTree[] }
  | {
      kind: 'component';
      component: ComponentLike<StaticNodeComponentSignature>;
      node: PMNode;
      children: RenderTree[];
    };

const toArray = (children?: RenderTree | RenderTree[]): RenderTree[] =>
  children === undefined ? [] : Array.isArray(children) ? children : [children];

/**
 * Use a Glimmer component to render a node: the counterpart of returning JSX from a `nodeMapping`
 * function.
 */
export function component(
  component: ComponentLike<StaticNodeComponentSignature>,
  { node, children }: NodeProps<PMNode, RenderTree | RenderTree[]>,
): RenderTree {
  return { kind: 'component', component, node, children: toArray(children) };
}

function domOutputSpecToTree(spec: DOMOutputSpec) {
  return (children?: RenderTree | RenderTree[]): RenderTree => {
    const { dom, contentDOM } = DOMSerializer.renderSpec(document, spec);

    return { kind: 'dom', dom, contentDOM, children: toArray(children) };
  };
}

/**
 * Render a Prosemirror Node (or JSON Content) to a tree that `<RenderTree>` renders.
 */
export function renderToGlimmerTree({
  content,
  extensions,
  options,
}: {
  content: JSONContent | PMNode;
  extensions: Extensions;
  options?: Partial<TiptapStaticRendererOptions<RenderTree, PMMark, PMNode>>;
}): RenderTree {
  return renderToElement<RenderTree>({
    renderer: (rendererOptions) =>
      TiptapStaticRenderer<RenderTree, PMMark, PMNode>(
        (ctx) => (ctx.component as (props: unknown) => RenderTree)(ctx.props),
        rendererOptions,
      ),
    domOutputSpecToElement: domOutputSpecToTree,
    mapDefinedTypes: {
      // Map a doc node to its children
      doc: ({ children }) => ({ kind: 'fragment', children: toArray(children) }),
      // Map a text node to its text content
      text: ({ node }) => ({ kind: 'text', text: node.text ?? '' }),
    },
    content,
    extensions,
    options,
  });
}
