# Performance

Port of tiptap.dev's [React performance](https://tiptap.dev/docs/examples/advanced/react-performance)
guide, for Ember.

## What re-renders

- **The document** never re-renders through Glimmer: ProseMirror owns it.
- **Node views** re-render only for the args that changed (each node view's args are a tracked
  object; `update` with the same node skips the re-render, like React's `ReactNodeView`).
- **Components reading the editor directly** (`get isBold() { return this.args.editor.isActive('bold'); }`)
  re-run after every transaction: once per keystroke.
- **Components reading `useEditorState(...).current`** re-run only when the selected value changes.

## Recommendations

1. Isolate the editor in its own component, so unrelated state doesn't touch it.
2. Toolbars, counters and menus: `useEditorState` with a selector that returns only what they show.
3. Keep selectors cheap; they run after every transaction.
4. Long documents: prefer node views without per-transaction work (avoid `trackNodeViewPosition`
   unless you render `getPos()`).

## Measured

Typing 200 characters at the end of the long-text demo (Chromium, Playwright, this repo's
`scripts/perf.mjs`) with a 25-button toolbar:

<!--PERF-->

<EmberDemo name="Examples/Performance" />
