# ember-tiptap

[Tiptap](https://tiptap.dev) for Ember: the headless rich-text editor framework, with node views,
mark views, menus and suggestion popups rendered by Glimmer components. A port of `@tiptap/react` and
`@tiptap/vue-3` on top of `@tiptap/core`.

**Docs and live examples: https://betocantu93.github.io/ember-tiptap/**

```sh
pnpm add ember-tiptap @tiptap/core @tiptap/pm @tiptap/starter-kit
```

```gts
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

export default class MyEditor extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: '<p>Hello World! 🌎️</p>',
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
```

- `useEditor(this, options)`: an editor bound to the component's lifetime; the `Editor` is autotracked.
- `useEditorState(this, { editor, selector })`: re-render only when the selected value changes.
- `EmberNodeViewRenderer`, `<NodeViewWrapper>`, `<NodeViewContent>`, `EmberMarkViewRenderer`: Glimmer node and mark views (services work).
- `ember-tiptap/menus`: `<BubbleMenu>`, `<FloatingMenu>`; `ember-tiptap/drag-handle`: `<DragHandle>`.
- `EmberRenderer`, `EmberWidgetRenderer`: components for suggestion lists (mentions, slash commands) and widget decorations.

Requires `ember-source` 6.12+ and `@tiptap/core` / `@tiptap/pm` 3.35+. Tiptap Pro extensions and
Tiptap Cloud are out of scope.

## Repository

| Path | |
|---|---|
| `packages/ember-tiptap` | the addon (this package) |
| `examples/ember` | every ported Tiptap demo, served where Tiptap's e2e specs look for them |
| `docs` | VitePress docs with the same demos, live |
| `tests/playwright` | Tiptap's demo specs, vendored byte-for-byte, run against the Ember demos |
| `DESIGN.md` | architecture, API mapping, deliberate differences |
| `PARITY.md` | upstream tests and demos, and their status |
| `RELEASE.md` | how releases work, one-time setup |

```sh
pnpm install
pnpm build           # the addon
pnpm test            # QUnit (ported @tiptap/react + @tiptap/vue-3 tests, integration tests)
pnpm test:e2e        # Tiptap demo specs (Playwright)
pnpm docs:dev        # docs at localhost:5173
pnpm dev             # addon watch + examples app
```

Thanks to [`@acsi/tiptap-ember`](https://github.com/ACsi/tiptap-ember) (MIT), whose child-owner
technique `EmberRenderer` uses. Tiptap is a trademark of Tiptap GmbH; this is a community port.

MIT licensed.
