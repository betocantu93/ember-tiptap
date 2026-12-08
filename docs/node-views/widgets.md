# Widget decorations

`EmberWidgetRenderer` renders a component at a position in the document as a ProseMirror widget
decoration, for comment markers, inline badges, anything that isn't part of the content:

```ts
import { Extension } from '@tiptap/core';
import { EmberWidgetRenderer } from 'ember-tiptap';
import Badge from './badge.gts';

export default Extension.create({
  name: 'badges',
  addDecorations() {
    return {
      create: ({ editor, state }) => {
        const widgets = [];
        state.doc.forEach((node, offset) => {
          widgets.push(
            EmberWidgetRenderer(Badge, {
              editor,
              pos: offset + node.nodeSize - 1,
              key: `badge-${node.attrs.id}`,   // stable, position-independent
              props: { label: node.textContent.length },
              side: 1,
            }),
          );
        });
        return widgets;
      },
    };
  },
});
```

The component receives `props` as named args plus `@editor` and `@getPos`. Reusing a `key` keeps the
component (and its state) across recomputes; props are pushed on the next microtask when they change.
Options: `as` (default `span`), `className`, and ProseMirror's widget options (`side`,
`relaxedSide`, `marks`, `stopEvent`, `ignoreSelection`, `destroy`).

<EmberDemo name="Examples/DecorationComponents" />
