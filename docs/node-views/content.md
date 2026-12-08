# Editable content

A node with `content` (not an `atom`) has editable content that ProseMirror renders. Put
`<NodeViewContent>` where it goes:

```gts
<template>
  <NodeViewWrapper class="callout">
    <span class="label" contenteditable="false">Note</span>
    <NodeViewContent class="content" @as="p" />
  </NodeViewWrapper>
</template>
```

Mark the non-editable parts `contenteditable="false"`. The content element (with
`data-node-view-content-ember`) is created before your component renders and moved into
`<NodeViewContent>` when it does, keeping the caret where it was. Without `<NodeViewContent>`, the
content renders after your component's elements.

For tables or lists, give the content element the right tag with `contentDOMElementTag`, since it is
nested inside `<NodeViewContent>`.

<EmberDemo name="Examples/InteractivityComponentContent" />
