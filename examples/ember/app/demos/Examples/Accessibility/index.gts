// Port of demos/src/Examples/Accessibility (tiptap v3.35.2).
// `useMenubarNav` is the `menubarNav` modifier (menubar-nav.ts). Deliberate difference: React's
// menus get `tabIndex`/`onFocus` on the positioned menu element, and its focus handler refocuses
// the first button whenever any button in the menu gains focus (which undoes arrow navigation).
// Here the attributes go to the menu's content element and only focusing that element itself
// (tabbing into the menu) moves focus to the first enabled button.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import InsertMenu from './insert-menu.gts';
import MenuBar from './menu-bar.gts';
import TextMenu from './text-menu.gts';
import './styles.scss';

export default class Accessibility extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: `
    <h2>Accessibility Demo</h2>
    <p>Tab into the demo & navigate around with only your keyboard</p>
    <p>Use <code>Alt + F10</code> to focus the menu bar</p>
    `,
    editorProps: {
      attributes: {
        // Make sure the editor is announced as a rich text editor
        'aria-label': 'Rich Text Editor',
        // editor accepts multiline input
        'aria-multiline': 'true',
        'aria-readonly': 'false',
      },
    },
  });

  <template>
    <div role="application" class="editor-application">
      {{! The static menu bar }}
      <MenuBar @editor={{this.editor}} />
      {{! The editor content }}
      <EditorContent @editor={{this.editor}} />
      {{! Handles marks: bold, italic, etc. using a bubble menu }}
      <TextMenu @editor={{this.editor}} />
      {{! Handles nodes: headings, lists, etc. using a floating menu }}
      <InsertMenu @editor={{this.editor}} />
    </div>
  </template>
}
