# The editor and reactivity

## The Editor

`useEditor` returns an `Editor`: Tiptap's `Editor` with autotracked reads. `editor.state`,
`editor.storage`, `editor.isEditable` and everything derived from them (`isActive`, `can()`,
`getHTML()`, `getJSON()`, `getText()`, `isEmpty`) are tracked, and every transaction invalidates
them. The invalidation runs on the next microtask (a transaction can happen during a render, and
Glimmer forbids changing state a render already read), so the UI updates once per burst of
transactions.

You can also create one yourself, for example in a service:

```ts
import { Editor } from 'ember-tiptap';

const editor = new Editor({ extensions: [StarterKit], content: '<p>Hi</p>' });
// …render it with <EditorContent @editor={{editor}} />, destroy it with editor.destroy()
```

`<EditorContent>` also renders plain `@tiptap/core` editors; those just aren't autotracked.

::: tip Methods in templates
<code v-pre>{{this.editor.getHTML}}</code> calls `getHTML` without `this`. Use a getter
(`get html() { return this.editor.getHTML(); }`) or a helper function.
:::

## EditorContent

<code v-pre>&lt;EditorContent @editor={{this.editor}} /></code> mounts the editor's DOM into its element and renders the
editor's node views and mark views (as <code v-pre>{{in-element}}</code> portals, like React's portals). Its
`...attributes` go on the wrapper element. If it is torn down, the editor survives and can be
rendered again by another `<EditorContent>`.

## useEditorState

```ts
useEditorState(owner, { editor, selector, equalityFn? }): { current }
```

- `editor`: an editor, `null`, or a function returning one (`() => this.args.editor`), read lazily so
  the box follows arg changes.
- `selector({ editor, transactionNumber })`: runs after every transaction (deduplicated when one
  transaction emits both `transaction` and `update`), outside of autotracking.
- `equalityFn`: defaults to `circularDeepEqual` from `fast-equals`, like upstream.
- `current`: the selected value; reading it re-renders only when it changes.

## Tiptap and EditorProvider

React's `<Tiptap>` provides the editor through context; Ember yields it:

```hbs
<Tiptap @editor={{this.editor}} as |tiptap|>
  <Toolbar @editor={{tiptap.editor}} />
  <tiptap.Content class="editor" />
</Tiptap>
```

`<EditorProvider>` creates the editor too:

```hbs
<EditorProvider @options={{this.options}} class="editor">
  <:slotBefore as |editor|><Toolbar @editor={{editor}} /></:slotBefore>
  <:slotAfter as |editor|><WordCount @editor={{editor}} /></:slotAfter>
</EditorProvider>
```

## untrackedEditorRead

Modifiers are autotracked: a modifier that reads `editor.state` re-runs on every transaction. Wrap
editor reads that shouldn't subscribe in `untrackedEditorRead(editor, () => …)` (the menus and
`<EditorContent>` do this internally).
