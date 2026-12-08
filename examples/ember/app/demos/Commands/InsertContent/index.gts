// Port of demos/src/Commands/InsertContent (tiptap v3.35.2).
// React's `useCurrentEditor()` becomes the editor yielded by `<EditorProvider>`'s `slotBefore` block.
import Component from '@glimmer/component';
import { Image } from '@tiptap/extension-image';
import Link from '@tiptap/extension-link';
import { Color, TextStyle } from '@tiptap/extension-text-style';
import StarterKit from '@tiptap/starter-kit';
import { EditorProvider, type Editor } from 'ember-tiptap';

import './styles.scss';

const htmlContent = `
  <h1><a href="https://tiptap.dev/">Tiptap</a></h1>
  <p><strong>Hello World</strong></p>
  <p>This is a paragraph<br />with a break.</p>
  <p>And this is some additional string content.</p>
`;

const textContent = `Hello World
This is content with a new line. Is this working?

Lets see if multiple new lines are inserted correctly

And more lines`;

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  insertImage = () => {
    const url = prompt('Enter an image URL');

    this.args.editor.chain().insertContent(`<img src="${url}" alt="Example image" />`).focus().run();
  };

  insertHtml = () => this.args.editor.chain().insertContent(htmlContent).focus().run();

  insertHtmlSpans = () =>
    this.args.editor.chain().insertContent('<p><b>Hello</b> <i>World</i></p>').focus().run();

  insertText = () => this.args.editor.chain().insertContent(textContent).focus().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" data-test-id="html-content" {{on "click" this.insertHtml}}>
          Insert HTML content
        </button>
        <button type="button" data-test-id="html-content-spans" {{on "click" this.insertHtmlSpans}}>
          Insert HTML with span tags content
        </button>
        <button type="button" data-test-id="text-content" {{on "click" this.insertText}}>
          Insert text content
        </button>
        <button type="button" data-test-id="image-content" {{on "click" this.insertImage}}>
          Insert image
        </button>
      </div>
    </div>
  </template>
}

const options = {
  extensions: [Image, Color, TextStyle, Link, StarterKit],
  content: '',
};

<template>
  <EditorProvider @options={{options}}>
    <:slotBefore as |editor|><MenuBar @editor={{editor}} /></:slotBefore>
  </EditorProvider>
</template>
