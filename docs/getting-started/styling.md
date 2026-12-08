# Styling

Tiptap is headless: it renders semantic HTML with no styles. The editor element gets the class
`tiptap` (and `ProseMirror`); style it like any HTML:

```css
.tiptap p { margin: 1em 0; }
.tiptap blockquote { border-left: 3px solid #ccc; padding-left: 1rem; }
.tiptap :first-child { margin-top: 0; }
```

Add classes and attributes to the editable element with `editorProps.attributes`:

```ts
editor = useEditor(this, {
  extensions: [StarterKit],
  editorProps: { attributes: { class: 'prose prose-sm focus:outline-none' } },
});
```

`<EditorContent>` passes `...attributes` to its wrapper element:

```hbs
<EditorContent @editor={{this.editor}} class="editor" data-test-editor />
```

Extensions accept `HTMLAttributes`, for example `Heading.configure({ HTMLAttributes: { class: 'heading' } })`.

## Node views

A node view renders inside an element with the classes `ember-renderer` and `node-<name>` (React's
`react-renderer node-<name>`); its `<NodeViewWrapper>` gets the classes of the node's decorations and
the element gets `ProseMirror-selectednode` while the node is selected.

All examples in these docs use Tiptap's demo stylesheets unchanged, scoped to the demo.
