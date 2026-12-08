# Install

```sh
pnpm add ember-tiptap @tiptap/core @tiptap/pm @tiptap/starter-kit
```

`@tiptap/core` and `@tiptap/pm` are peer dependencies, like for `@tiptap/react`. `@tiptap/starter-kit`
bundles the common extensions (paragraphs, headings, lists, bold, italic, code, links, undo/redo…);
add any other `@tiptap/extension-*` the same way.

## Create an editor

```gts
// app/components/my-editor.gts
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

export default class MyEditor extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: '<p>Hello World! 🌎️</p>',
  });

  <template>
    <EditorContent @editor={{this.editor}} />
  </template>
}
```

That's a working editor. `useEditor` destroys the editor when the component is destroyed.

<EmberDemo name="Examples/Minimal" />

## Add a menu

```gts
import Component from '@glimmer/component';
import type { Editor } from 'ember-tiptap';
import { useEditorState } from 'ember-tiptap';

export default class Toolbar extends Component<{ Args: { editor: Editor } }> {
  state = useEditorState(this, {
    editor: () => this.args.editor,
    selector: ({ editor }) => ({
      isBold: editor.isActive('bold'),
      canUndo: editor.can().undo(),
    }),
  });

  toggleBold = () => this.args.editor.chain().focus().toggleBold().run();
  undo = () => this.args.editor.chain().focus().undo().run();

  <template>
    <button type="button" class={{if this.state.current.isBold "is-active"}} {{on "click" this.toggleBold}}>Bold</button>
    <button type="button" disabled={{if this.state.current.canUndo false true}} {{on "click" this.undo}}>Undo</button>
  </template>
}
```

Continue with [configure](./configure), [styling](./styling) and [custom menus](./custom-menus).

## TypeScript and Glint

Everything is typed. Component signatures are exported (`EditorContentSignature`,
`EmberNodeViewSignature`, `BubbleMenuSignature`, …) and the addon ships declarations for
`ember-tsc` / Glint.
