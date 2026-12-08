# Configure

`useEditor(this, options)` takes the same options as Tiptap's `Editor` (see
[tiptap.dev: configure](https://tiptap.dev/docs/editor/getting-started/configure)), plus
`immediatelyRender`:

```ts
editor = useEditor(this, {
  extensions: [StarterKit],
  content: '<p>Hello</p>',
  autofocus: true,
  editable: true,
  injectCSS: false,
  editorProps: {
    attributes: { class: 'prose' },
  },
  onUpdate: ({ editor }) => this.args.onChange?.(editor.getHTML()),
});
```

## Options that change

Pass a **function** instead of an object, and the options follow tracked state. While the editor is
rendered by `<EditorContent>`, changed keys are applied with `editor.setOptions()` (the Ember
equivalent of re-rendering `useEditor` with new options in React):

```ts
editor = useEditor(this, () => ({
  extensions: [StarterKit],
  content: this.args.initialContent,
  editable: this.args.editable,          // toggling @editable updates the editor
  onUpdate: ({ editor }) => this.args.onChange(editor.getHTML()),
}));
```

Callbacks (`onUpdate`, `onSelectionUpdate`, `onTransaction`, …) always call the latest version, like
React. `extensions` are compared item by item; changing them doesn't rebuild the schema (Tiptap
doesn't support that), render a new component instead.

## Lifetime

The first argument is the owner of the editor: usually `this`, a component. The editor is destroyed
with it (`@ember/destroyable`). There is no `deps` array like React's: to get a fresh editor for a new
document, render a new component, for example keyed by the document id:

```hbs
{{#each (array this.documentId) key="@identity"}}
  <DocumentEditor @id={{this.documentId}} />
{{/each}}
```

## immediatelyRender

`immediatelyRender` (default `true`) creates the editor's view right away. With `false`, or when
there is no `window`, the editor is created without a view and `<EditorContent>` mounts it on the
client: the `Editor` object is the same either way, and `editor.getText()`, commands and storage work
before it is mounted. See [server-side rendering](/guides/ssr).

## shouldRerenderOnTransaction

Accepted for compatibility with `@tiptap/react` and ignored: the Ember `Editor` is always autotracked.
