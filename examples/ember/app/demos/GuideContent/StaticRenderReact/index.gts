// Port of demos/src/GuideContent/StaticRenderReact (tiptap v3.35.2).
// Upstream renders to React elements with `renderToReactElement`. There is no Glimmer renderer in
// `@tiptap/static-renderer`, so this port builds the same generic `renderToElement` pipeline with
// DOM nodes as the target type (ProseMirror's `DOMSerializer.renderSpec` turns each extension's
// `renderHTML` output into elements) and lets Glimmer insert the resulting nodes. Imports come from
// the `pm/html-string` / `json/html-string` subpaths: the package root imports `react`.
import Component from '@glimmer/component';
import type { Extensions, JSONContent } from '@tiptap/core';
import Bold from '@tiptap/extension-bold';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import type { DOMOutputSpec, Mark as PMMark, Node as PMNode } from '@tiptap/pm/model';
import { DOMSerializer } from '@tiptap/pm/model';
import { TiptapStaticRenderer } from '@tiptap/static-renderer/json/html-string';
import { renderToElement } from '@tiptap/static-renderer/pm/html-string';

const json = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        {
          type: 'text',
          text: 'Example ',
        },
        {
          type: 'text',
          marks: [
            {
              type: 'bold',
            },
          ],
          text: 'Text',
        },
      ],
    },
  ],
};

function appendChildren(parent: Node, children?: Node | Node[]) {
  for (const child of ([] as Node[]).concat(children ?? [])) {
    parent.appendChild(child);
  }
}

/**
 * Take a DOMOutputSpec and return a function that renders it to a DOM node (the DOM counterpart
 * of `domOutputSpecToReactElement`).
 */
function domOutputSpecToDOMNode(spec: DOMOutputSpec) {
  return (children?: Node | Node[]): Node => {
    const { dom, contentDOM } = DOMSerializer.renderSpec(document, spec);

    if (contentDOM) {
      appendChildren(contentDOM, children);
    }

    return dom;
  };
}

/**
 * Render a Prosemirror Node (or JSON Content) to DOM nodes, using the extensions' `renderHTML`.
 */
function renderToDOMNode({ content, extensions }: { content: JSONContent; extensions: Extensions }): Node {
  return renderToElement<Node>({
    renderer: (options) =>
      TiptapStaticRenderer<Node, PMMark, PMNode>(
        (ctx) => (ctx.component as (props: unknown) => Node)(ctx.props),
        options,
      ),
    domOutputSpecToElement: domOutputSpecToDOMNode,
    mapDefinedTypes: {
      // Map a doc node to its children
      doc: ({ children }) => {
        const fragment = document.createDocumentFragment();

        appendChildren(fragment, children);

        return fragment;
      },
      // Map a text node to its text content
      text: ({ node }) => document.createTextNode(node.text ?? ''),
    },
    content,
    extensions,
  });
}

/**
 * This example demonstrates how to render a Prosemirror Node (or JSON Content) to DOM nodes that
 * a Glimmer template inserts, the Ember counterpart of rendering to a React Element.
 * It will use your extensions to render the content based on each Node's/Mark's `renderHTML` method.
 * This can be useful if you want to render content without having an actual editor instance.
 *
 * You have complete control over the rendering process. And can replace how each Node/Mark is rendered.
 */
export default class StaticRenderReact extends Component {
  // Rendered once per component instance (a DOM node can only be inserted in one place).
  output = renderToDOMNode({
    content: json,
    extensions: [
      Document,
      Paragraph,
      Text,
      Bold,
      // other extensions …
    ],
  });

  <template>
    <div>{{this.output}}</div>
  </template>
}
