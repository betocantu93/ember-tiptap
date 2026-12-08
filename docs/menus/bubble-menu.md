# Bubble menu

A menu that appears next to the selection. Port of `BubbleMenu` from `@tiptap/react/menus`, on
`@tiptap/extension-bubble-menu` (Floating UI).

```gts
import { BubbleMenu } from 'ember-tiptap/menus';

<template>
  <EditorContent @editor={{this.editor}} />
  <BubbleMenu @editor={{this.editor}} class="bubble-menu">
    <button type="button" {{on "click" this.toggleBold}}>Bold</button>
    <button type="button" {{on "click" this.toggleItalic}}>Italic</button>
  </BubbleMenu>
</template>
```

## Args

| Arg | |
|---|---|
| `@editor` | required (there is no editor context in Ember) |
| `@pluginKey` | a `PluginKey` or string; a unique one per menu by default |
| `@shouldShow` | `({ editor, view, state, from, to, element }) => boolean`; default: a non-empty text selection |
| `@updateDelay`, `@resizeDelay` | debounce in ms |
| `@appendTo` | element (or function returning one) the menu is appended to |
| `@getReferencedVirtualElement` | position the menu relative to something else |
| `@options` | Floating UI options: `placement`, `offset`, `flip`, `shift`, `arrow`, `size`, `autoPlacement`, `hide`, `inline`, `onShow`, `onHide`, … |

Changing an arg updates the plugin (an `updateOptions` meta transaction, like React) without
re-registering it. `...attributes` (including <code v-pre>{{on}}</code>) apply to the menu's content element, which
sits inside the element the plugin positions.

<EmberDemo name="Extensions/BubbleMenu" />
