# API: `ember-tiptap`

Also re-exports everything from `@tiptap/core` (`Node`, `Mark`, `Extension`, `mergeAttributes`,
commands, utilities, types), with `Editor` replaced by the autotracked one.

## Functions

### `useEditor(owner, options)`

```ts
function useEditor(owner: object, options?: UseEditorOptions | (() => UseEditorOptions)): Editor;
type UseEditorOptions = Partial<EditorOptions> & {
  immediatelyRender?: boolean;          // default true; false: no view until <EditorContent> mounts it
  shouldRerenderOnTransaction?: boolean; // accepted, ignored
};
```

Creates an `Editor` destroyed with `owner`. With a function, tracked state it reads is re-applied
with `setOptions` while `<EditorContent>` renders the editor. See [configure](/getting-started/configure).

### `useEditorState(owner, options)`

```ts
function useEditorState<T>(owner: object, options: {
  editor: Editor | null | (() => Editor | null);
  selector: (snapshot: { editor: Editor; transactionNumber: number }) => T;
  equalityFn?: (a: T, b: T | null) => boolean; // default circularDeepEqual (fast-equals)
}): { readonly current: T };
```

### `untrackedEditorRead(editor, callback)`

Runs `callback` without subscribing the current tracking frame to the editor's state.

### `EmberNodeViewRenderer(component, options?)` · `EmberMarkViewRenderer(component, options?)`

Return a `NodeViewRenderer` / `MarkViewRenderer` for `addNodeView()` / `addMarkView()`. See
[node views](/node-views/ember) and [mark views](/node-views/mark-views).

### `EmberWidgetRenderer(component, options)`

Returns a widget decoration for `addDecorations()`. See [widgets](/node-views/widgets).

### `createContentComponent()`

The registry `<EditorContent>` renders node and mark views from (React's `createContentComponent`).

### `getLiveRenderers(editor)`

The `EmberRenderer`s of an editor that aren't destroyed yet.

## Classes

### `Editor`

Tiptap's `Editor`; `state`, `storage` and `isEditable` are autotracked. Extra fields:
`contentComponent` (set while an `<EditorContent>` renders it), `isEditorContentInitialized`.

### `EmberRenderer<R, TProps>`

```ts
new EmberRenderer(component, { editor, props?, as = 'div', className? });
renderer.element;          // stable element the component renders into
renderer.props;            // tracked props
renderer.ref;              // whatever the component passed to @ref
renderer.updateProps(partial);
renderer.updateAttributes(attrs);
renderer.destroy();        // also removes element from the document
```

### `EmberNodeView`, `EmberMarkView`

The node / mark view classes behind the renderers, for subclassing.

## Components

| Component | Args | Element / blocks |
|---|---|---|
| `<EditorContent>` | `@editor` | `...attributes` on the wrapper `div` |
| `<NodeViewWrapper>` | `@as` (default `div`) | root of a node view, `...attributes` |
| `<NodeViewContent>` | `@as` (default `div`) | holds the node's editable content |
| `<MarkViewContent>` | `@as` (default `span`) | holds a mark's content |
| `<Tiptap>` | `@editor` | yields `{ editor, Content }` |
| `<EditorProvider>` | `@options` | `...attributes` on the content; blocks `slotBefore`, default, `slotAfter` yield the editor |

## Types

`EmberNodeViewProps`, `EmberNodeViewSignature`, `EmberMarkViewProps`, `EmberMarkViewSignature`,
`EmberNodeViewRendererOptions`, `EmberMarkViewRendererOptions`, `EmberNodeViewComponent`,
`EmberMarkViewComponent`, `EmberRendererOptions`, `EmberRendererRefArgs`,
`EmberWidgetRendererOptions`, `EmberWidgetDecorationProps`, `UseEditorOptions`,
`UseEditorStateOptions`, `EditorStateSnapshot`, `EditorStateBox`, `AnyEditor`, and the component
signatures (`EditorContentSignature`, `NodeViewWrapperSignature`, `NodeViewContentSignature`,
`MarkViewContentSignature`, `TiptapSignature`, `EditorProviderSignature`).
