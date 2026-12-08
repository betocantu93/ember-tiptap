# Floating menu

A menu that appears in empty lines. Port of `FloatingMenu` from `@tiptap/react/menus`.

```gts
import { FloatingMenu } from 'ember-tiptap/menus';

<template>
  <FloatingMenu @editor={{this.editor}} class="floating-menu">
    <button type="button" {{on "click" this.h1}}>H1</button>
    <button type="button" {{on "click" this.bulletList}}>Bullet list</button>
  </FloatingMenu>
</template>
```

Same args as [`<BubbleMenu>`](./bubble-menu), minus `@getReferencedVirtualElement`; the default
`@shouldShow` shows it in an empty top-level paragraph.

<EmberDemo name="Extensions/FloatingMenu" />
