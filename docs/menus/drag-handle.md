# Drag handle

A handle next to the hovered block that drags it. Port of `@tiptap/extension-drag-handle-react`.

```sh
pnpm add @tiptap/extension-drag-handle @tiptap/extension-node-range @tiptap/extension-collaboration @tiptap/y-tiptap yjs
```

(`@tiptap/extension-drag-handle`'s own peers.)

```gts
import { DragHandle } from 'ember-tiptap/drag-handle';

<template>
  <DragHandle @editor={{this.editor}} @nested={{true}}>
    <div class="custom-drag-handle"></div>
  </DragHandle>
  <EditorContent @editor={{this.editor}} />
</template>
```

| Arg | |
|---|---|
| `@editor` | required |
| `@class` | class of the element the plugin positions (default `drag-handle`) |
| `@pluginKey` | default `dragHandlePluginDefaultKey` |
| `@computePositionConfig` | Floating UI config |
| `@nested` | `true` or `NestedOptions` for nested blocks (list items, blockquotes) |
| `@onNodeChange({ node, editor, pos })`, `@onElementDragStart`, `@onElementDragEnd` | callbacks (always the latest; changing them doesn't re-register the plugin) |
| `@getReferencedVirtualElement` | position relative to something else |

<EmberDemo name="Extensions/DragHandle" />
