# ember-tiptap: design

Ember port of Tiptap's framework adapters, `@tiptap/react` and `@tiptap/vue-3`, on top of `@tiptap/core` and `@tiptap/pm`.
npm name: `ember-tiptap`. Repo: `betocantu93/ember-tiptap`. Design date: 2026-12-08.
Status: M0–M6 implemented locally (CI not yet run on GitHub). QUnit 118/118 (95/95 ported+adapted upstream tests), 163/163 upstream demos ported, 397/397 vendored spec tests pass on Chromium, docs smoke: 217 live demos, no errors.

Reference checkout: `ueberdosis/tiptap` at tag `v3.35.2` (`727aec5e5c9289654a618fc18ca19459a1ac6c24`), the version on npm `latest`.
Primary models: `packages/react` (the richer adapter: portals, `useEditorState`, menus, widgets, selection tracking) and `packages/vue-3` (an autotracked `Editor`, which is what Ember's autotracking also wants). Where they disagree this document says which one Ember follows.

## 0. Is the port worth it?

Yes. An Ember layer that only re-exported `@tiptap/core` would be pointless, but the adapters are not pass-through:

- **Reactivity bridge.** Tiptap's state changes in ProseMirror transactions, outside any framework. Templates need it tracked (Vue's `customRef` editor), and toolbars need a selector that only invalidates when the selected value changes (React's `useEditorState` over `useSyncExternalStore`).
- **Rendering integration.** Node views and mark views are framework components rendered *inside* ProseMirror's DOM, with ProseMirror owning the content element. That needs portals, a content-element handshake (`NodeViewWrapper` / `NodeViewContent`), selection state, drag handling, decoration classes and teardown in the right order. This is most of both adapters' code.
- **Component API.** `<EditorContent>`, `<BubbleMenu>`, `<FloatingMenu>`, `<DragHandle>`, renderers for suggestion popups and widget decorations.

An existing port, `@acsi/tiptap-ember` 0.1.2 (MIT, Tiptap 3, Ember 7.1+), has node views and menus but no demos or docs. The user decided to build this one anyway, to the parity standard below. We read it; section 3.4 credits the one idea we reuse.

## 1. Verified facts this design rests on

| Fact | Source |
|---|---|
| `@tiptap/core` latest is 3.35.2; `main` of ueberdosis/tiptap is the next major (no `vue-3` package, core 3.30.3), so we pin the `v3.35.2` tag | `npm view`, `git ls-remote` |
| Tiptap 3 can create an editor without a view (`element: null`) and mount it later with `editor.mount(el)`; until then `editor.view` is a proxy that serves `state` and throws for DOM access | `packages/core/src/Editor.ts` |
| `NodeView` (core) calls `this.mount()` from its constructor, before subclass field initializers run | `packages/core/src/NodeView.ts` |
| `createWidgetDecoration` (core) owns the widget cache, prop diffing and the deferred flush; adapters only supply `create` / `materialize` | `packages/core/src/decorations/createWidgetDecoration.ts` |
| ember-source 7.4.2 (npm `latest`): `renderComponent` is public in `@ember/renderer`, renders synchronously unless the owner's renderer is mid-render (then the root is queued), caches one renderer per owner, defaults `owner` to `{}`; `trackedObject` is in `@ember/reactive/collections`; no context API, no effect primitive | `node_modules/ember-source` (`dist/dev/packages/shared-chunks/index-*.js`, types) |
| A modifier body is autotracked: a modifier that reads `editor.state` re-runs on every transaction | observed: the first prototype looped (mount → setOptions → notify → re-run) |
| A tracked write to state already read in the same render throws (backtracking assertion), and Tiptap emits events synchronously inside transactions, which can run during a render | Glimmer |
| tiptap.dev's docs are in `ueberdosis/tiptap-docs`, `content/` is MIT (LICENSE-DOCS) | repo |
| Upstream e2e specs live next to each demo (`demos/src/<Category>/<Demo>/index.spec.ts`), visit `/src/<Category>/<Demo>/<Framework>/` and find the editor via `.tiptap` and `el.editor` | `demos/test/helpers.ts`, specs |
| `ember-tiptap` is free on npm | `npm view ember-tiptap` → 404 |

## 2. Repo layout

```
ember-tiptap/
├── packages/ember-tiptap/        # the v2 addon (@ember/addon-blueprint: rollup, Vite tests, gts, ember-tsc)
│   ├── src/
│   │   ├── index.ts              # `ember-tiptap`: core adapter (+ `export * from '@tiptap/core'`)
│   │   ├── menus/index.ts        # `ember-tiptap/menus`: BubbleMenu, FloatingMenu (Floating UI)
│   │   ├── drag-handle/index.ts  # `ember-tiptap/drag-handle`: DragHandle
│   │   ├── components/           # EditorContent, NodeViewWrapper, NodeViewContent, MarkViewContent, Tiptap, EditorProvider
│   │   └── -private/             # content component (portal registry), schedule, selection tracker, options sync
│   └── tests/                    # QUnit: ported upstream unit tests (same names) + integration tests
├── examples/ember/               # "ember-examples": Vite + Embroider app serving /src/<Category>/<Demo>/<Framework>/
│   └── app/demos/<Category>/<Demo>.gts   # one component per upstream demo, shared with docs
├── docs/                         # VitePress, tiptap.dev structure for one framework, live demos via renderComponent
├── tests/playwright/             # upstream demo specs, vendored byte-for-byte + our config
└── scripts/                      # sync-tiptap-specs.mjs (vendor + --check), parity.mjs
```

## 3. Architecture

### 3.1 The editor and reactivity (two layers, like upstream)

- **`Editor`** (Vue model): extends core `Editor`. Reads of `state`, `storage` and `isEditable` consume a per-editor tracked revision; `transaction`, `update`, `mount`, `unmount`, `setOptions`, `registerPlugin` and `unregisterPlugin` bump it. So `{{if (this.editor.isActive "bold") ...}}` and getters over the editor just work, re-running once per transaction. The bump is deferred to a microtask (with a test waiter) because a transaction can run during a render that already read the revision. Vue debounces with two `requestAnimationFrame`s; a microtask keeps tests deterministic and still coalesces bursts.
- **`useEditorState(this, { editor, selector, equalityFn })`** (React model): the selector runs on `transaction`/`update` (deduplicated per transaction, as upstream) *outside* of tracking (`untrackedEditorRead`), the result is compared with `circularDeepEqual` from `fast-equals` (upstream's default), and only a change bumps the tracked version behind `.current`. A toolbar reading `.current` re-renders when its selection changes, not per keystroke.

### 3.2 `useEditor(this, options)`

- Creates the editor immediately (like React's default `immediatelyRender: true`) and destroys it with `this` (`registerDestructor`).
- `options` may be a function. While `<EditorContent>` renders the editor, an autotracked modifier re-reads it and applies changed keys with `setOptions` (React compares options on each render the same way: callbacks ignored, `extensions` compared item by item). Callbacks always call the latest version, as React does.
- `immediatelyRender: false`, or no `window`: the editor is created without a view; `<EditorContent>` calls `editor.mount(element)` on the client. The returned `Editor` is the same object either way, which is why Ember doesn't need React's `Editor | null`.
- The editor gets the caller's owner (`setOwner`), used by `EmberRenderer` so popups and widgets can inject services.

### 3.3 Node and mark views: portals through `<EditorContent>` (React model)

ProseMirror asks for a node view synchronously and expects `dom` and `contentDOM` immediately. Two ways to put a Glimmer component there:

1. `renderComponent` per node view (synchronous, like Vue's `render()`).
2. A portal registry rendered by `<EditorContent>` with `{{#each}}` + `{{#in-element}}` (React's `contentComponent` + `createPortal`).

**Decision: portals (2).** `<EditorContent>` owns a `ContentComponent`; `EmberNodeView` creates its `dom` element eagerly (`div.ember-renderer.node-<name>`, `span` for inline), registers a portal, and Glimmer renders the component into it on the next render. Reasons:
- Node views are created *during* renders (an editor created in a constructor, `createNodeViews()` when `<EditorContent>` mounts, `setContent` in a constructor). `renderComponent` from inside a render either queues the root (same owner) or re-enters Glimmer; `@acsi/tiptap-ember` throws in that case and asks users to move transactions out of render. Portals just add an item to a tracked list (flushed in a microtask, batched like React's `notifySubscribers`).
- Components render in the app's tree: owner, services and any context library work with no plumbing.
- One render pass for all node views; a node view re-renders only for the args that changed (props are a `trackedObject`, `updateProps` skips equal values).
- `contentDOM` is created eagerly and appended to `dom` (React does the same: "ProseMirror maps the selection before the queued portal render"); `<NodeViewContent>` moves it into itself once rendered, preserving the DOM selection (`captureDOMSelection`, ported).

`<NodeViewWrapper>`, `<NodeViewContent>` and `<MarkViewContent>` find their view by walking up the DOM to the portal element (a `WeakMap` from portal element to view), so users never pass a context arg. The wrapper wires `dragstart` to `NodeView.onDragStart` and applies decoration classes (Vue's `decorationClasses`).

Port 1:1 from `ReactNodeView`: the fallback node view before `<EditorContent>` mounts, `update` option, `as` / `className` / `attrs` options, `trackNodeViewPosition`, `selectedOnTextSelection`, `selectionInside` via a per-editor selection tracker (`ReactNodeViewSelectionTracker`), the extension proxy whose `storage` reads live editor storage, `ProseMirror-selectednode` toggling, `handleMobileEnter`, teardown that resets `nodeViews`/`markViews` before detaching.

### 3.4 `EmberRenderer` (suggestion popups, widgets, anything outside the content)

`EmberRenderer(component, { editor, props, as, className })` mirrors `ReactRenderer`/`VueRenderer`: a stable `element` (created here), each prop is a named arg (`renderComponent` args with one getter per key over a `trackedObject`), `updateProps`, `updateAttributes`, `destroy()` (also removes `element` from the document), and `ref` (the component passes `@ref` whatever it wants to expose, like a React ref / `useImperativeHandle`).

Glimmer templates can't splat a dynamic set of args, so the portal approach can't render arbitrary props; `renderComponent` can. It renders with a child of the app owner (`Object.create(owner)`) so the renderer is never the one the app or `render()` in tests is rendering with: lookups still reach the app's services. **This child-owner idea is from `@acsi/tiptap-ember` (MIT, © Ács Dániel)**; credited in the source.

### 3.5 Menus (`ember-tiptap/menus`) and drag handle (`ember-tiptap/drag-handle`)

`<BubbleMenu>` / `<FloatingMenu>` register `BubbleMenuPlugin` / `FloatingMenuPlugin` (Floating UI based, from `@tiptap/extension-bubble-menu` / `-floating-menu`) with an element created in JS, and render their block into it with `{{in-element}}` (React's `createPortal`). Glimmer can't let a plugin re-parent an element it rendered in place (teardown would `removeChild` from the wrong parent), so the menu element is created in JS as in React, and `...attributes` are mirrored onto it from a never-rendered `<template>` element (the role of React's `useMenuElementProps`). Option args update the plugin with an `updateOptions` meta transaction, as React does; the plugin is registered once per editor/plugin key. Separate entry points keep Floating UI out of apps that don't use menus (upstream's `@tiptap/react/menus`). `<DragHandle>` ports `@tiptap/extension-drag-handle-react` the same way.

### 3.6 Suggestion (mentions, slash commands)

Upstream has no adapter code for `@tiptap/suggestion`: demos render the list with `ReactRenderer`/`VueRenderer` from the suggestion's `render()` callbacks and position it with Floating UI. Ember does the same with `EmberRenderer`; keyboard handling goes through `renderer.ref.onKeyDown(props)` exactly like the React demos' `ref.current.onKeyDown`. Mention and slash-command demos and an integration test cover it.

## 4. Public API mapping

`ember-tiptap` re-exports `@tiptap/core` like both upstream packages, and overrides `Editor` with the autotracked one (Vue does the same).

| Upstream (react / vue-3) | ember-tiptap | Notes |
|---|---|---|
| `useEditor(options, deps?)` → `Editor \| null` (react), `ShallowRef<Editor>` (vue) | `useEditor(this, options \| () => options)` → `Editor` | owner-bound; option updates via thunk; no `deps` (render a new component instead); `immediatelyRender: false` creates the editor without a view instead of returning `null` |
| `Editor` (vue-3, reactive) | `Editor` | autotracked `state`/`storage`/`isEditable` |
| `useEditorState({ editor, selector, equalityFn })` | `useEditorState(this, { editor, selector, equalityFn })` → `{ current }` | `editor` may be a thunk (`() => this.args.editor`); `{ current }` box like ember-flow's hooks |
| `EditorContent` | `<EditorContent @editor={{e}} ...attributes />` | renders node/mark view portals |
| `Tiptap`, `Tiptap.Content`, `useTiptap`, `useTiptapState`, `EditorContext`, `useCurrentEditor`, `EditorConsumer` | `<Tiptap @editor as \|t\|>` yielding `t.editor`, `<t.Content>` | Ember has no context API: the editor is yielded. `useTiptapState` = `useEditorState(this, { editor: () => t.editor, … })` |
| `EditorProvider` (`slotBefore`, `slotAfter`, `editorContainerProps`) | `<EditorProvider @options>` with `<:slotBefore>`, default, `<:slotAfter>` blocks; `...attributes` → content element | yields the editor to each block |
| `ReactNodeViewRenderer` / `VueNodeViewRenderer` | `EmberNodeViewRenderer(Component, options)` | options: `update`, `as`, `className`, `attrs`, `contentDOMElementTag`, `stopEvent`, `ignoreMutation`, `selectedOnTextSelection`, `trackNodeViewPosition` |
| `ReactNodeViewProps` / `nodeViewProps` | `EmberNodeViewProps`, `EmberNodeViewSignature` | args: `@editor @node @decorations @innerDecorations @view @selected @selectionInside @extension @HTMLAttributes @getPos @updateAttributes @deleteNode` |
| `NodeViewWrapper` (`as`) | `<NodeViewWrapper @as>` | `...attributes` |
| `NodeViewContent` (`as`) | `<NodeViewContent @as>` | `...attributes` |
| `ReactMarkViewRenderer` / `VueMarkViewRenderer`, `MarkViewContent` | `EmberMarkViewRenderer`, `<MarkViewContent @as>` | |
| `ReactRenderer` / `VueRenderer` | `EmberRenderer` | `element`, `props`, `updateProps`, `updateAttributes`, `destroy`, `ref` |
| `ReactWidgetRenderer` / `VueWidgetRenderer` | `EmberWidgetRenderer` | on core's `createWidgetDecoration` |
| `createContentComponent` (react) | `createContentComponent` | |
| `useReactNodeView`, `ReactNodeViewContext` | not exported | wrappers find their view through the DOM |
| `@tiptap/react/menus`: `BubbleMenu`, `FloatingMenu` | `ember-tiptap/menus`: `<BubbleMenu>`, `<FloatingMenu>` | args = plugin props (`@editor @pluginKey @updateDelay @resizeDelay @appendTo @shouldShow @getReferencedVirtualElement @options`); `@editor` is required (no context) |
| `@tiptap/extension-drag-handle-react` / `-vue-3`: `DragHandle` | `ember-tiptap/drag-handle`: `<DragHandle>` | `@editor @pluginKey @onNodeChange @onElementDragStart @onElementDragEnd @getReferencedVirtualElement @computePositionConfig @nested`, `class` via `...attributes`/`@class` |

## 5. Deliberate differences (each one is Ember-shaped, not a feature gap)

1. **Owner-first functions.** `useEditor(this, …)` and `useEditorState(this, …)` take the owning object for lifetime (destroyables), like ember-flow's hooks. No rules-of-hooks.
2. **No `deps` in `useEditor`.** The editor is stable for the owner's lifetime; to recreate, render a new component (`{{#each}}` keyed by the dependency). Options still update through the thunk.
3. **No React context.** `useCurrentEditor`/`useTiptap` become yields from `<Tiptap>` / `<EditorProvider>`, and menus take `@editor`.
4. **`shouldRerenderOnTransaction` is accepted and ignored**: the Ember `Editor` is always autotracked (what Vue does), and `useEditorState` is the fine-grained path.
5. **Node view DOM is React's, not Vue's.** `dom` is a `div.ember-renderer` (or `span`) holding the component; `<NodeViewContent>` contains the content element rather than becoming it. Vue adopts the `<node-view-content>` element itself as `contentDOM`; that only works with synchronous rendering. For tables (`as="tbody"`), set `contentDOMElementTag` so the content element is the right tag.
6. **Node view args are named args**: `@node`, `@updateAttributes`, … (`this.args.node` in a class). There is no `ref` arg on node views (use `{{did-insert}}`-style modifiers on your own elements).
7. **`EmberRenderer` args are fixed at first render.** Glimmer can't add named args to a rendered component; `updateProps` with a new key re-renders the component from scratch.
8. **Menus' `...attributes`** are mirrored as attributes only; element modifiers (`{{on}}`) in `...attributes` don't reach the menu element. Put handlers on the block's elements.

## 6. Supported versions

- `ember-source >= 6.12` (the current LTS). 6.8 has `@ember/reactive/collections` and `renderComponent`, but its `renderComponent` fails when a root is destroyed or re-rendered (`Cannot read properties of null (reading 'syscall')`, 25 of 117 QUnit tests, all `EmberRenderer`/widget ones, measured with `@embroider/try apply ember-lts-6.8`); 6.12.1 passes all 117. The addon's templates import `on`, `fn`, `hash` from `@ember/modifier` / `@ember/helper` instead of relying on Ember 7.1's built-in keywords, so 6.12 works. Docs and examples use the keywords.
- `@tiptap/core`, `@tiptap/pm` `^3.35.2` as peers (upstream adapters peer on the same version).
- Tested with `@embroider/try`: `ember-lts-6.12`, `ember-latest`, `ember-beta`, `ember-alpha`.

## 7. Tree-shaking

ESM only, `"sideEffects": false` (except `./tests/**`), rollup `preserveModules` so each component is its own module (a component registers its template at module scope; a bundler can only drop that statement by dropping the whole module). Three entry points: `ember-tiptap`, `ember-tiptap/menus` (pulls Floating UI), `ember-tiptap/drag-handle`. No app-tree re-exports. `scripts/tree-shaking-check.mjs` (CI) bundles a consumer that imports only `useEditor` + `EditorContent` with Vite and asserts that menus, the drag handle, `EmberRenderer`, the widget renderer and `useEditorState` (fast-equals) are absent: 15.5 KiB of ember-tiptap code remain. (esbuild keeps more: it can't drop a namespace that `export * from '@tiptap/core'` re-exports from an external; Vite/Rollup/Rolldown, which Embroider apps use, can.)

## 8. Tests

### 8.1 Ported upstream tests (QUnit, same names)

Every `*.test.ts` in `packages/react` and `packages/vue-3` at the pinned tag, translated to QUnit + `@ember/test-helpers` with `module`/`test` names equal to upstream's `describe`/`it`. A test that tests a React or Vue mechanism with no Ember counterpart is listed as N/A with the reason. `scripts/parity.mjs` extracts upstream names from the reference checkout and fails if a non-N/A name has no QUnit test.

The table is generated into section 11 by `pnpm parity`.

### 8.2 Integration tests (ours)

Node views (args, `updateAttributes`, `deleteNode`, `getPos`, selection, decorations, `contentDOM` with and without `<NodeViewContent>`, nested views, services inside node views, teardown on `setContent`/destroy, node views created during a render), mark views, `useEditor` options updates and `immediatelyRender: false`, `useEditorState` render counts, menus (show/hide, attributes, options updates, unregister), suggestion (mention list keyboard, command), drag handle.

### 8.3 Upstream e2e specs (Playwright, byte-for-byte)

`scripts/sync-tiptap-specs.mjs` vendors `demos/src/**/index.spec.ts` and `demos/test/helpers.ts` for the demos we port, with `UPSTREAM.json` (tag, commit, sha256 per file); `--check` (CI) fails if a vendored file changed. The examples app serves every Ember demo at `/src/<Category>/<Demo>/Ember/` and also at the framework paths the specs visit (`React/`, `Vue/`, `Svelte/`). The config runs one framework per spec (React variant, or the whole file for Vue-only demos), so each spec runs once against Ember, against a production build served by `vite preview` (the dev server's on-the-fly dependency optimization made full runs flaky). The workspace pins `prosemirror-view` to 1.42.6, the version upstream's lockfile uses: 1.44 changed click handling (`handleClickOn` only on mouseup when a drag could start), which SchemaSpec and the Linter demo rely on. CI: Chromium, Firefox (the browsers upstream runs these specs on) and WebKit gate, 397 specs each. WebKit surfaced a core bug that only shows in Safari: `focus()` focuses the DOM synchronously there, so `FocusEvents` dispatches in the middle of a command chain, and a plugin's `appendTransaction` (StarterKit's TrailingNode) can change the document under the chain; applying the chain's transaction then throws "Applying a mismatched transaction" (a plain `@tiptap/core` editor does too). ember-tiptap's `Editor` keeps the steps of its recent transactions and rebases such a transaction onto the current state, the way `prosemirror-collab` rebases (`src/-private/rebase-transaction.ts`); a transaction from an unrelated document still throws.

### 8.4 Performance

`scripts/perf.mjs` types 200 characters at the end of a 1,000-block document (harness `examples/ember/app/demos/Perf/Typing`, 24-button toolbar) and reports toolbar renders and keystroke-to-next-frame latency, with the toolbar reading the editor directly vs. through `useEditorState`. Result (headless Chromium, 2026-12-08):

| Toolbar | Keystrokes | Toolbar renders | Median keystroke → frame (ms) | p95 (ms) | Total (ms) |
|---|---|---|---|---|---|
| `useEditorState` selector | 200 | 2 | 16.7 | 17.4 | 3335 |
| reads the editor directly | 200 | 202 | 16.7 | 18.1 | 3327 |

Latency is within one frame either way (ProseMirror owns the document; no Glimmer re-render of the content); the toolbar renders 2 times with `useEditorState` vs. once per keystroke when it reads the editor.

## 9. Docs and CI

VitePress at `docs/`, base `/ember-tiptap/` on Pages. Structure mirrors tiptap.dev's docs for one framework: Getting started (install, configure), Editor (`useEditor`, `EditorContent`, `useEditorState`, Tiptap/EditorProvider), Node views, Mark views, Menus (bubble, floating), Drag handle, Suggestion, Widgets, API reference, and the Examples section with every ported example live. Demos are the same components as the examples app (`examples/ember/app/demos`), mounted with `renderComponent` and a real (booted) application instance as owner, so services work in the docs too. A smoke script loads every built page in Chromium and fails on console errors, page errors or an empty demo.

GitHub Actions: `ci.yml` (lint + types + publint + spec check, QUnit, try matrix, e2e on three browsers, docs build + smoke, consumer tree-shaking check), `docs.yml` (Pages deploy), `publish.yml` (copied from ember-flow: stage publish with provenance via trusted publishing when CI passes on main and the version is new, then a GitHub release).

## 10. Out of scope

Tiptap Pro / paid extensions and services (Tiptap Cloud collaboration, AI, comments, version history, Pro extensions, Tiptap UI components/templates). The collaborative editing demo uses Y.js locally (two editors sharing a `Y.Doc` in the page), not Hocuspocus/Tiptap Cloud. `@tiptap/vue-2`, Svelte and static renderer for React (`@tiptap/static-renderer/pm/react`) are not ported.

## 11. Parity tables

### 11.1 Upstream unit tests

Filled by `pnpm parity` (see `PARITY.md`).

### 11.2 Examples

See `PARITY.md`: upstream demo → Ember demo → status (docs page, e2e spec status).

## 12. Risks

| Risk | Mitigation |
|---|---|
| Portal render is async: code reading the node view's DOM right after a transaction sees the empty wrapper | Same as React; tests `await settled()`; the content element is connected immediately so ProseMirror's selection mapping works |
| A tracked write during render (transaction inside a render) | every editor-driven tracked write goes through `scheduleMicrotask` |
| Autotracked modifiers re-running on every transaction | `<EditorContent>`'s modifiers read the editor inside `untrackedEditorRead` |
| `renderComponent` changes (it is new public API; broken for destroy/re-render in 6.8) | only `EmberRenderer` uses it; minimum 6.12; try scenarios cover 6.12 → alpha |
| Upstream specs that depend on React-only DOM (`.react-renderer`) | listed in PARITY.md as adapted or N/A, never edited |

## 13. Milestones

- **M0** scaffold, DESIGN.md. 
- **M1** core: `Editor`, `useEditor`, `useEditorState`, `<EditorContent>`, `<Tiptap>`, `<EditorProvider>` + ported tests.
- **M2** node/mark views, `EmberRenderer`, widgets + ported tests + integration tests.
- **M3** menus, drag handle, suggestion + tests.
- **M4** examples app with ported demos, vendored specs green on Chromium.
- **M5** docs with every example live, smoke.
- **M6** CI, try matrix, tree-shaking check, publish workflow, RELEASE.md, perf numbers.
