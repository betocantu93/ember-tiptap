# Node views

Node views render a node of the document with your own code instead of the extension's
`renderHTML`: interactive widgets (a counter, a task checkbox, an embed with controls), editable
blocks with chrome around their content, anything you'd build as a component. Tiptap's
[node views guide](https://tiptap.dev/docs/editor/extensions/custom-extensions/node-views) explains
the concepts; in Ember, a node view is a **Glimmer component**:

```ts
import { mergeAttributes, Node } from '@tiptap/core';
import { EmberNodeViewRenderer } from 'ember-tiptap';
import Counter from './counter.gts';

export default Node.create({
  name: 'counter',
  group: 'block',
  atom: true,
  addAttributes: () => ({ count: { default: 0 } }),
  parseHTML: () => [{ tag: 'counter-component' }],
  renderHTML: ({ HTMLAttributes }) => ['counter-component', mergeAttributes(HTMLAttributes)],
  addNodeView() {
    return EmberNodeViewRenderer(Counter);
  },
});
```

- [Ember components](./ember): the component, its args, options.
- [Editable content](./content): `<NodeViewContent>`.
- [Services in node views](./services).
- [Mark views](./mark-views) and [widget decorations](./widgets).

<EmberDemo name="Examples/InteractivityComponent" />
