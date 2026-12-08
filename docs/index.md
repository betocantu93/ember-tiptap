---
layout: home
hero:
  name: ember-tiptap
  text: Tiptap for Ember
  tagline: The headless rich-text editor framework, with node views, menus and suggestions rendered by Glimmer components. A port of @tiptap/react and @tiptap/vue-3.
  image:
    src: /hero.svg
    alt: An editor with a toolbar, a bubble menu and an Ember component inside the document
  actions:
    - theme: brand
      text: Get started
      link: /getting-started/overview
    - theme: alt
      text: Examples
      link: /examples/
features:
  - title: Autotracked editor
    details: useEditor(this, options) gives you an editor bound to your component's lifetime. Templates that read its state update after every transaction.
  - title: Fine-grained toolbars
    details: useEditorState selects what a component shows and re-renders it only when that value changes, not on every keystroke.
  - title: Glimmer node views
    details: EmberNodeViewRenderer renders components inside the document with NodeViewWrapper and NodeViewContent. Services work.
  - title: Menus and suggestions
    details: BubbleMenu, FloatingMenu and DragHandle on Floating UI, and EmberRenderer for mention lists and slash commands.
---

<EmberDemo name="Examples/Default" />
