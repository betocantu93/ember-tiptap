# Examples

Ports of [tiptap.dev's examples](https://tiptap.dev/docs/examples), one by one, as Ember components. Each one is the same component the examples app serves to Tiptap's own e2e specs.

| Example | |
|---|---|
| [Default text editor](./default-text-editor) | The default setup: StarterKit, text styles, task lists and a toolbar whose button states come from `useEditorState`. |
| [Text formatting](./formatting) | Marks and alignment: highlight, text align, and the usual inline formatting. |
| [Tables](./tables) | `@tiptap/extension-table` with row and column commands, merging and headers. |
| [Tasks](./tasks) | Task lists with nested items. |
| [Images](./images) | Images inserted by URL. |
| [Long texts](./long-texts) | A whole novel (Moby-Dick) in one editor: ProseMirror only renders what changes. |
| [Markdown shortcuts](./markdown-shortcuts) | Input rules: type `#`, `>`, `*`, `1.` or backticks and the content turns into headings, quotes, lists and code. |
| [Minimal setup](./minimal-setup) | Only Document, Paragraph and Text. |
| [Text direction](./text-direction) | Right-to-left and automatic text direction. |
| [Clever editor](./clever-editor) | Custom input rules and extensions that react to what you type. |
| [Collaborative editing](./collaborative-editing) | Y.js collaboration with carets. Upstream connects to a hosted provider; here two Y.Docs are synced inside the page, so the second editor plays another user. |
| [Drawing](./drawing) | A node view with an SVG drawing canvas (d3). |
| [Forced content structure](./forced-content-structure) | A custom document schema that always starts with a heading. |
| [Interactive node views](./interactive-node-views) | Glimmer components inside the document: a counter with `updateAttributes`, a node view with editable content, and a node view that reads a service (Vue's provide/inject example). |
| [Mentions](./mentions) | `@tiptap/extension-mention` with the suggestion list rendered by a Glimmer component through `EmberRenderer`, plus a character count. |
| [Menus](./menus) | `<BubbleMenu>` and `<FloatingMenu>` from `ember-tiptap/menus`. |
| [Performance](./performance) | Toolbar re-renders with `useEditorState` vs. reading the editor directly. See the [performance guide](/guides/performance). |
| [Syntax highlighting](./syntax-highlighting) | Code blocks highlighted with lowlight, with a language picker node view. |
| [Drag handle](./drag-handle) | `<DragHandle>` from `ember-tiptap/drag-handle`, and a node view with its own `data-drag-handle`. |
| [Character count](./character-count) | `CharacterCount` with a limit, read through `editor.storage` (autotracked). |
| [Markdown](./markdown) | `@tiptap/markdown`: parse Markdown into the editor, serialize it back, and custom syntax. |
| [Slash commands](./slash-commands) | Type `/` for a command list rendered with `EmberRenderer`; keyboard handling goes through `renderer.ref`. |
| [Linting](./linting) | Decorations that flag problems in the text. |
| [iframe embeds](./iframe) | An iframe node. |
| [Collaborative fields](./collaborative-fields) | Several editors on one Y.Doc. |
| [Figure](./figure) | An image with a caption. |
| [Generic figure](./generic-figure) | Figures around tables and images. |

## Every demo

All 163 ported demos of upstream's demo app, by category:

- [Bugs](./all-bugs) (1)
- [Commands](./all-commands) (4)
- [Demos](./all-demos) (2)
- [Examples](./all-examples) (39)
- [Experiments](./all-experiments) (18)
- [Extensions](./all-extensions) (36)
- [GuideContent](./all-guidecontent) (8)
- [GuideGettingStarted](./all-guidegettingstarted) (1)
- [GuideMarkViews](./all-guidemarkviews) (2)
- [GuideNodeViews](./all-guidenodeviews) (9)
- [Markdown](./all-markdown) (4)
- [Marks](./all-marks) (11)
- [Nodes](./all-nodes) (23)
- [Overview](./all-overview) (1)
- [Tutorials](./all-tutorials) (4)

Not an example but worth a look: [`/project/parity`](/project/parity) lists each upstream demo and its spec status.
