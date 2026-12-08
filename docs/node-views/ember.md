# Node views with Ember components

```gts
import Component from '@glimmer/component';
import { NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

export default class Counter extends Component<EmberNodeViewSignature> {
  get count() {
    return this.args.node.attrs.count as number;
  }

  increase = () => this.args.updateAttributes({ count: this.count + 1 });

  <template>
    <NodeViewWrapper class="counter">
      <button type="button" {{on "click" this.increase}}>Clicked {{this.count}} times</button>
    </NodeViewWrapper>
  </template>
}
```

The root must be a `<NodeViewWrapper>` (`@as` picks the tag, default `div`; `...attributes` apply).

## Args

| Arg | |
|---|---|
| `@editor` | the editor |
| `@node` | the ProseMirror node; `@node.attrs` for attributes |
| `@decorations`, `@innerDecorations` | decorations around / inside the node |
| `@selected` | `true` while the node is selected (`NodeSelection`; or a text selection inside it with `selectedOnTextSelection`) |
| `@selectionInside` | `true` while a text selection is fully inside the node |
| `@extension` | the node's extension (`@extension.options`, `@extension.storage` stays live) |
| `@HTMLAttributes` | the rendered attributes |
| `@getPos()` | the node's current position (always current when called) |
| `@updateAttributes(attrs)` | sets attributes on the node |
| `@deleteNode()` | removes the node |
| `@view` | the ProseMirror view |

Use the type `EmberNodeViewSignature` (args: `EmberNodeViewProps`, upstream's `ReactNodeViewProps`).

## Options

`EmberNodeViewRenderer(Component, options)`, same as `ReactNodeViewRenderer`:

| Option | |
|---|---|
| `as` | tag of the node view element (default `div`, `span` for inline nodes) |
| `className` | classes on the node view element (always has `ember-renderer node-<name>`) |
| `attrs` | attributes on the node view element: an object, or a function of `{ node, HTMLAttributes }` re-run on update |
| `contentDOMElementTag` | tag of the content element (default `div`, `span` inline) |
| `update` | `({ oldNode, newNode, updateProps, … }) => boolean` to control updates |
| `stopEvent`, `ignoreMutation` | ProseMirror hooks |
| `selectedOnTextSelection` | `@selected` is also true for a text selection inside |
| `trackNodeViewPosition` | re-render when the position changes, for components that render `getPos()` |

## Dragging

Set `draggable: true` on the node and mark the handle with `data-drag-handle`; the wrapper selects the
node when a drag starts from it.

```hbs
<NodeViewWrapper>
  <div contenteditable="false" draggable="true" data-drag-handle>⠿</div>
  <NodeViewContent />
</NodeViewWrapper>
```

<EmberDemo name="GuideNodeViews/ReactComponent" />
