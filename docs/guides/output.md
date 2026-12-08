# Output: HTML, JSON, text

Same as upstream ([tiptap.dev: output](https://tiptap.dev/docs/editor/core-concepts/schema)):

```ts
this.editor.getJSON();   // the document as JSON, best for storage
this.editor.getHTML();   // HTML
this.editor.getText();   // plain text
```

In Ember, read them in a getter: the editor is autotracked, so the getter updates after every change.

```gts
get json() {
  return JSON.stringify(this.editor.getJSON(), null, 2);
}
```

To persist on change, use `onUpdate`:

```ts
editor = useEditor(this, () => ({
  extensions: [StarterKit],
  content: this.args.value,
  onUpdate: ({ editor }) => this.args.onChange(editor.getHTML()),
}));
```

That's the Ember version of Vue's `v-model` example: an `@value` arg plus an `@onChange` callback.

`generateHTML`, `generateJSON` (`@tiptap/html`) and the static renderer (`@tiptap/static-renderer`)
work without an editor, as upstream.

<EmberDemo name="GuideContent/ExportHTML" />
