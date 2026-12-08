# Coming from React or Vue

`ember-tiptap` mirrors `@tiptap/react` and `@tiptap/vue-3` name for name, adapted to Ember idioms.

| React / Vue | Ember |
|---|---|
| `const editor = useEditor({ … })` | `editor = useEditor(this, { … })` (class field) |
| `useEditor(options, deps)` | no `deps`: render a new component for a new editor |
| options re-read on every render | pass a function: `useEditor(this, () => ({ … }))` |
| `useEditorState({ editor, selector })` | `useEditorState(this, { editor: () => this.args.editor, selector }).current` |
| Vue's reactive `Editor` | the same: `Editor` is autotracked |
| `<EditorContent editor={editor} />` | <code v-pre>&lt;EditorContent @editor={{this.editor}} /></code> |
| `<Tiptap editor>` + `useTiptap()` | `<Tiptap @editor as \|tiptap\|>` yields `tiptap.editor` and `<tiptap.Content>` |
| `useCurrentEditor()`, `EditorContext` | pass `@editor` or yield it (Ember has no context API) |
| `ReactNodeViewRenderer(Component, options)` | `EmberNodeViewRenderer(Component, options)` |
| node view props (`props.node`, `props.updateAttributes`) | args (`@node`, `@updateAttributes`; `this.args.node`) |
| `<NodeViewWrapper as="span">` | `<NodeViewWrapper @as="span">` |
| `<NodeViewContent as="p">` | `<NodeViewContent @as="p">` |
| `ReactMarkViewRenderer`, `<MarkViewContent>` | `EmberMarkViewRenderer`, `<MarkViewContent>` |
| `new ReactRenderer(Component, { props, editor })` | `new EmberRenderer(Component, { props, editor })` |
| `ref.current.onKeyDown` (forwardRef) | `renderer.ref.onKeyDown` (the component calls `@ref` with itself) |
| `ReactWidgetRenderer` | `EmberWidgetRenderer` |
| `@tiptap/react/menus` | `ember-tiptap/menus` |
| `<BubbleMenu editor={editor} className="x">` | <code v-pre>&lt;BubbleMenu @editor={{this.editor}} class="x"></code> |
| `@tiptap/extension-drag-handle-react` | `ember-tiptap/drag-handle` |
| React context / Vue provide-inject into node views | services (node views run with the app's owner) |

## Differences worth knowing

- **Node view DOM** follows React's: the node view element is a `div.ember-renderer.node-<name>`
  (a `span` for inline nodes) containing your `<NodeViewWrapper>`, and `<NodeViewContent>` contains
  the editable content element rather than becoming it. Node views render on the next render after
  ProseMirror creates them (React does the same); the content element is connected immediately.
- **Tables in node views**: Vue adopts `<node-view-content as="tbody">` as the content element. In
  Ember, set `contentDOMElementTag` (e.g. `'tr'`) so the content element nested in your
  `<NodeViewContent @as="tbody">` has a valid tag.
- **Menus**: `...attributes` (class, style, <code v-pre>{{on}}</code>) go to the menu's content element, inside the
  element the plugin positions (Glimmer can't let a plugin move an element it rendered in place).
- **`EmberRenderer` args** are the keys of `props` at first render; `updateProps` with a new key
  re-renders the component.
