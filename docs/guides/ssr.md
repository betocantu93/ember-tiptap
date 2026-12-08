# Server-side rendering

React's `useEditor` returns `null` on the server and with `immediatelyRender: false`. In Ember,
`useEditor` always returns the same `Editor`: on the server (no `window`), or with
`immediatelyRender: false`, it is created **without a view** (Tiptap 3 supports that), and
`<EditorContent>` mounts it on the client.

```ts
editor = useEditor(this, {
  extensions: [StarterKit],
  content: { type: 'doc', content: [/* … */] },
  immediatelyRender: false,
});
```

Before it is mounted, state, commands, `getJSON()` and `getText()` work; anything that needs the DOM
(`editor.view.dom`, focus) doesn't. On the server, prefer JSON content: parsing HTML content needs a
DOM parser.
