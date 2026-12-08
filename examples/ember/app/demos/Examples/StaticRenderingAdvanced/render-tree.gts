import Component from '@glimmer/component';

import type { RenderTree as Tree } from './static-render.ts';

const as = <K extends Tree['kind']>(tree: Tree, kind: K) =>
  tree.kind === kind ? (tree as Extract<Tree, { kind: K }>) : undefined;

// The templates below strip all whitespace (`~`): text nodes in them would end up in the rendered
// content (e.g. inside a <pre>).

/**
 * Renders a tree built by `renderToGlimmerTree`.
 */
export default class RenderTree extends Component<{ Args: { tree: Tree } }> {
  <template>
    {{~#let (as @tree "text") (as @tree "fragment") (as @tree "dom") (as @tree "component") as |text fragment dom comp|~}}
      {{~#if text~}}
        {{~text.text~}}
      {{~else if fragment~}}
        <RenderChildren @children={{fragment.children}} />
      {{~else if dom~}}
        {{~dom.dom~}}
        {{~#if dom.contentDOM~}}
          {{~#in-element dom.contentDOM insertBefore=null~}}
            <RenderChildren @children={{dom.children}} />
          {{~/in-element~}}
        {{~/if~}}
      {{~else if comp~}}
        <comp.component @node={{comp.node}} @children={{comp.children}} />
      {{~/if~}}
    {{~/let~}}
  </template>
}

/**
 * Renders the children a node gets in the static renderer (the counterpart of the `children`
 * React elements).
 */
export class RenderChildren extends Component<{ Args: { children: Tree[] } }> {
  <template>
    {{~#each @children as |child|~}}
      <RenderTree @tree={{child}} />
    {{~/each~}}
  </template>
}
