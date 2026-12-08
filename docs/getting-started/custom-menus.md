# Custom menus

Tiptap has no built-in toolbar: you build one from buttons that run commands. There are two ways to
keep a toolbar in sync with the editor.

## Read the editor directly

The `Editor` from `useEditor` is autotracked, so a getter or template reading it updates after every
transaction:

```gts
class Toolbar extends Component<{ Args: { editor: Editor } }> {
  get isBold() {
    return this.args.editor.isActive('bold');
  }

  toggleBold = () => this.args.editor.chain().focus().toggleBold().run();

  <template>
    <button type="button" class={{if this.isBold "is-active"}} {{on "click" this.toggleBold}}>Bold</button>
  </template>
}
```

Simple, and fine for small toolbars. It re-runs on every keystroke.

## Select the state with useEditorState

`useEditorState` runs your selector after each transaction and re-renders only when the result
changes (deep equality). This is what upstream recommends since Tiptap 3, and what the default
example does:

```ts
state = useEditorState(this, {
  editor: () => this.args.editor,
  selector: ({ editor }) => ({
    isBold: editor.isActive('bold'),
    isItalic: editor.isActive('italic'),
    canUndo: editor.can().chain().undo().run(),
  }),
});
```

Read it as `this.state.current.isBold`. See [performance](/guides/performance).

## Bubble and floating menus

For menus next to the selection or in empty lines, see [bubble menu](/menus/bubble-menu) and
[floating menu](/menus/floating-menu).

<EmberDemo name="Examples/Menus" />
