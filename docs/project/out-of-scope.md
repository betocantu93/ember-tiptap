# Out of scope

- **Tiptap Pro and paid services** are not ported or demoed: Tiptap Cloud collaboration and
  Hocuspocus Cloud, Content AI, Comments, Version history, Pro extensions, Tiptap UI components and
  templates. Their framework-agnostic parts may work with `ember-tiptap`, but nothing here relies on
  or tests them.
- The collaborative-editing demos use **Y.js locally** (documents synced inside the page) instead of a
  hosted provider. Real deployments use Hocuspocus, y-websocket or Tiptap Cloud the same way as with
  React.
- `@tiptap/vue-2`, Svelte, and React-specific renderers (`@tiptap/static-renderer/pm/react`) are not
  ported.
