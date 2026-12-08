import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { NodeViewContent } from 'ember-tiptap';

import { RenderChildren } from './render-tree.gts';
import type { RenderTree } from './static-render.ts';

interface CustomComponentSignature {
  // `node`/`children` are set by the static renderer; in an editor the component is a node view.
  Args: { node?: unknown; children?: RenderTree[] };
}

// This component does not have a NodeViewContent, so it does not render it's children's rich text content
export class MyCustomComponentWithoutContent extends Component<CustomComponentSignature> {
  @tracked count = 200;

  increment = () => this.count++;

  <template>
    <div class="custom-component-without-content">
      <button type="button" {{on "click" this.increment}}>Click me</button>
      {{this.count}} Custom component without content in Ember!
    </div>
  </template>
}

// This component does have a NodeViewContent, so it will render it's children's rich text content.
// In the static renderer the children come as `@children` (upstream wraps the component in a
// `ReactNodeViewContentProvider`); in an editor, `<NodeViewContent>` takes the node's content.
export class MyCustomComponentWithContent extends Component<CustomComponentSignature> {
  @tracked count = 200;

  increment = () => this.count++;

  <template>
    <div class="custom-component-with-content">
      <button type="button" {{on "click" this.increment}}>Click me</button>
      {{this.count}} Custom component with content in Ember!
      {{#if @children}}
        <div><RenderChildren @children={{@children}} /></div>
      {{else}}
        <NodeViewContent />
      {{/if}}
    </div>
  </template>
}

// Upstream spreads `node.attrs` onto the element (`<h1 {...node.attrs}>`).
const spreadAttributes = modifier<{ Element: Element; Args: { Positional: [Record<string, unknown>] } }>(
  (element, [attrs]) => {
    for (const [name, value] of Object.entries(attrs)) {
      if (value !== null && value !== undefined) {
        element.setAttribute(name, String(value));
      }
    }
  },
);

// You can replace the rendering of a node with a custom Glimmer component, with its own state.
export class Heading extends Component<{ Args: { node: { attrs: Record<string, unknown> }; children: RenderTree[] } }> {
  @tracked show = false;

  enable = () => (this.show = true);

  <template>
    {{! template-lint-disable no-invalid-interactive }}
    <h1 {{spreadAttributes @node.attrs}} {{on "click" this.enable}}>
      {{#if this.show}}
        100% you can use component state!
      {{else}}
        Can you use component state? Click to find out!
      {{/if}}
      <RenderChildren @children={{@children}} />
    </h1>
  </template>
}
