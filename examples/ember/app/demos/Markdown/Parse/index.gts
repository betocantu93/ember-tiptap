// Port of demos/src/Markdown/Parse (tiptap v3.35.2).
import Component from '@glimmer/component';
import Image from '@tiptap/extension-image';
import { TableKit } from '@tiptap/extension-table';
import { Markdown } from '@tiptap/markdown';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

const markdown = `# Markdown parsing demo

This document demonstrates which Markdown constructs are parsed and preserved when using the @tiptap/markdown extension together with the editor's registered extensions.

## Headings

### H3 example

Headings (H1, H2, H3...) are preserved when ${'`'}StarterKit${'`'} is enabled.

## Lists

- Unordered list item A
- Unordered list item B
  - Nested item B.1

1. Ordered item 1
2. Ordered item 2

## Code

Inline code works: ${'`'}const x = 1${'`'}

Code block example:

${'```'}js
function greet(name) {
  return ${'`'}Hello, ${'${'}name${'}'}!${'`'}
}
${'```'}

## Table

| Name | Feature | Left Column | Center Column | Right Column |
| ---- | ------- | :---------- | :-----------: | -----------: |
| A    | Headings |left|centered|$1,600|
| B    | Lists    |left|centered|$12|
| C    | Markdown |left|centered|$1|

## Image (example)

![Alt text](https://unsplash.it/800/500)

## Notes

- The demo calls ${'`'}editor.commands.setContent(markdownText, { contentType: 'markdown' })${'`'} to parse Markdown.
- Supported constructs are preserved only if a matching extension is registered (e.g., tables require ${'`'}TableKit${'`'}, images require ${'`'}Image${'`'}).
- Unsupported constructs will be dropped/stripped from the resulting editor document.

Feel free to click "Parse Markdown" or upload a \`.md\` file to test parsing with your editor configuration.
`;

export default class Parse extends Component {
  editor = useEditor(this, {
    extensions: [Markdown, StarterKit, Image, TableKit.configure({ table: { cellMinWidth: 150 } })],
    content: `
      <p>In this demo you can parse Markdown content into Tiptap on the client-side via <code>@tiptap/markdown</code>.</p>
      <p>Click the button above or use your own markdown file to test it out.</p>
    `,
  });

  parseMarkdown = () => {
    this.editor.commands.setContent(markdown, { contentType: 'markdown' });
  };

  onFileChange = (event: Event) => {
    const file = (event.target as HTMLInputElement).files?.[0];

    if (file) {
      const reader = new FileReader();

      reader.onload = (e) => {
        const text = e.target?.result;

        if (typeof text === 'string') {
          this.editor.commands.setContent(text, { contentType: 'markdown' });
        }
      };

      reader.readAsText(file);
    }
  };

  selectFile = () => {
    document.getElementById('upload')?.click();
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.parseMarkdown}}>
          Parse Markdown
        </button>
        {{! upstream writes "fileaccept", which browsers ignore; written as "accept" here }}
        <input
          type="file"
          id="upload"
          style="display: none"
          accept=".md,.markdown,text/markdown,text/md"
          {{on "change" this.onFileChange}}
        />
        <button type="button" {{on "click" this.selectFile}}>
          Select Markdown File
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
