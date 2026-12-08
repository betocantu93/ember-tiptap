# Overview

[Tiptap](https://tiptap.dev) is a headless editor framework on top of ProseMirror: you choose the
extensions (nodes, marks, behaviour) and own the UI. `ember-tiptap` is the Ember adapter, the
counterpart of `@tiptap/react` and `@tiptap/vue-3`:

- **`useEditor(this, options)`** creates an `Editor` bound to your component's lifetime.
- **`<EditorContent @editor>`** renders it.
- The **`Editor` is autotracked**: getters and templates that read `editor.isActive('bold')`,
  `editor.can().undo()` or `editor.getHTML()` update after every transaction.
- **`useEditorState(this, { editor, selector })`** re-renders a component only when the selected
  value changes (React's `useEditorState`).
- **Node views and mark views** are Glimmer components: `EmberNodeViewRenderer`,
  `<NodeViewWrapper>`, `<NodeViewContent>`, `EmberMarkViewRenderer`, `<MarkViewContent>`.
- **Menus**: `<BubbleMenu>`, `<FloatingMenu>` (`ember-tiptap/menus`) and `<DragHandle>`
  (`ember-tiptap/drag-handle`).
- **`EmberRenderer`** renders components outside the document: suggestion popups (mentions, slash
  commands), tooltips, and `EmberWidgetRenderer` for widget decorations.

Everything else (extensions, commands, schema, content, events) is plain Tiptap: `ember-tiptap`
re-exports `@tiptap/core`, and the rest of [tiptap.dev's docs](https://tiptap.dev/docs/editor) applies
as written.

<EmberDemo name="Examples/Default" />

## Requirements

- `ember-source` 6.12 or newer, Embroider (Vite) or any build that consumes v2 addons.
- `@tiptap/core` and `@tiptap/pm` 3.35 or newer, which you install next to `ember-tiptap`.
- Templates in the examples use Ember 7.1's built-in template keywords (`on`, `fn`, `hash`); on 6.12
  import them from `@ember/modifier` and `@ember/helper`.
