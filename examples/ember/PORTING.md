# Porting a Tiptap demo to Ember

Each upstream demo `demos/src/<Category>/<Demo>/` (tiptap `v3.35.2`) becomes one folder
`examples/ember/app/demos/<Category>/<Demo>/` with an `index.gts` whose default export is the demo
component. The registry (`app/demos/index.ts`) finds it automatically; the examples app serves it at
`/src/<Category>/<Demo>/<Framework>/` for every framework, and the docs mount the same component.

Reference ports: `Examples/Default` (toolbar with `useEditorState`) and `Examples/InteractivityComponent`
(node view). Upstream sources: a checkout of ueberdosis/tiptap at `v3.35.2`.

## Rules

1. **Port the React version** (`React/`), and the Vue version when there is no React one. Same
   extensions, same content, same behaviour, same DOM that the spec looks at: element structure,
   class names (keep `react-component` etc. only when a vendored spec selects them; otherwise use Ember names such as `ember-component`), button labels, `data-*`
   attributes, ids. Visible prose may say "Ember" instead of "React".
2. **The vendored spec is the judge**: `tests/playwright/demos/src/<Category>/<Demo>/index.spec.ts`
   must pass unchanged. Never edit files under `tests/playwright/demos/` (CI checks their hashes).
   Some demos have no spec; make them behave like upstream anyway.
3. **Styles**: copy upstream's `styles.scss` (and other `.scss`) next to `index.gts`, wrapped in
   `.tiptap-demo[data-demo='<Category>/<Demo>'] { … }` (the app and the docs wrap every demo in
   `<div class="tiptap-demo" data-demo="<Category>/<Demo>">`; nesting keeps demo styles out of the docs' theme
   and out of other demos, which share one bundle: the docs' all-examples pages mount many at once). Indent the original by two spaces inside the wrapper; `@use` lines
   stay above the wrapper (Sass rejects them inside a rule). Import it from `index.gts`
   (`import './styles.scss';`).
4. **Ember idioms**, from `ember-tiptap`:
   - `editor = useEditor(this, { extensions, content })` in a class component; `<EditorContent @editor={{this.editor}} />`.
   - Toolbars: `state = useEditorState(this, { editor: () => this.args.editor, selector })`, read `this.state.current.x`.
     Simple demos may read the editor directly in getters (it is autotracked).
   - Template keywords `on`, `fn`, `hash`, `array`, `eq` are built in (Ember 7.1+), no imports needed.
     Never call editor methods unbound in templates (`{{editor.getHTML}}` loses `this`): use a getter or a helper function.
   - Node views: `EmberNodeViewRenderer(Component, options)`; the component uses `<NodeViewWrapper>` (root) and
     `<NodeViewContent @as="…">`; args are `@node @updateAttributes @deleteNode @selected @selectionInside @getPos @editor @extension @decorations @HTMLAttributes`.
   - Mark views: `EmberMarkViewRenderer`, `<MarkViewContent>`.
   - Menus: `import { BubbleMenu, FloatingMenu } from 'ember-tiptap/menus'` with `@editor` (required) and
     the same options as React's props (`@shouldShow`, `@options`, `@pluginKey`, …). `...attributes`
     (class, style, `{{on}}`) go to the menu's content element.
   - Drag handle: `import { DragHandle } from 'ember-tiptap/drag-handle'`, `@class` sets the handle element's class.
   - Suggestion popups / anything rendered outside the content: `new EmberRenderer(Component, { editor, props, className: 'tiptap-demo' })`
     plus `renderer.element.dataset['demo'] = '<Category>/<Demo>'` (so the demo's scoped styles apply to the popup), append `renderer.element`
     to `document.body`, position it with `@floating-ui/dom` like upstream, `renderer.updateProps(…)`,
     `renderer.destroy()`. Keyboard: the list component calls `this.args.ref?.(this)` in its constructor,
     and `onKeyDown` delegates to `renderer.ref?.onKeyDown(props)` (React's `ref.current.onKeyDown`).
   - Services work in node views and renderers (the app's owner), e.g. `@service` in a node view component.
5. **Gotchas**: type constructor owners as `Owner` from `@ember/owner`; callbacks that fire while the
   editor is first created (Y.js awareness, `onCreate`) and write tracked state must defer the write
   (`queueMicrotask`), since the editor is created during render; a demo that needs its own service
   registers it on the owner (`owner.register`) if it isn't registered yet.
6. **TypeScript**: strict, typed signatures (`Component<EmberNodeViewSignature>`, `Component<{ Args: { editor: Editor } }>`).
   `pnpm --filter ember-examples lint:types` must not report errors in your files.
7. Header comment in `index.gts`: `// Port of demos/src/<Category>/<Demo> (tiptap v3.35.2).` plus any deliberate difference.

## Running a spec

```sh
pnpm build                                  # the addon (examples consume its dist/)
cd tests/playwright
PORT=4081 pnpm exec playwright test --project=chromium demos/src/<Category>/<Demo>
```

The config only runs specs whose demo exists here, and starts the examples dev server itself
(`PORT` picks a free port). For specs that only test Vue (`frameworkPaths = ['Vue']`), use
`--project=chromium-vue-only`.
