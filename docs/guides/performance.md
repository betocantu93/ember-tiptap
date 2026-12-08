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

Typing 200 characters at the end of a 1,000-block document with a 24-button toolbar (headless
Chromium, `node scripts/perf.mjs`, harness `examples/ember/app/demos/Perf/Typing`; one keystroke per
frame, latency measured to the next frame):

| Toolbar | Keystrokes | Toolbar renders | Median keystroke → frame (ms) | p95 (ms) | Total (ms) |
|---|---|---|---|---|---|
| `useEditorState` selector | 200 | 2 | 16.7 | 17.4 | 3335 |
| reads the editor directly | 200 | 202 | 16.7 | 18.1 | 3327 |

Both stay within a frame at this size: the document itself never re-renders through Glimmer, and
Tiptap's own transaction work dominates. The difference is the toolbar: with `useEditorState` it
rendered twice (first render, and once when "Undo" became enabled) instead of once per keystroke.
That headroom is what keeps large toolbars, word counters and sidebars cheap.

<EmberDemo name="Examples/Performance" />
