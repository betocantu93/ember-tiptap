// Port of demos/src/GuideContent/GenerateHTML (tiptap v3.35.2).
// Option 2: Browser-only (lightweight)
// import { generateHTML } from '@tiptap/core'
import Bold from '@tiptap/extension-bold';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
// Option 1: Browser + server-side
import { generateHTML } from '@tiptap/html';

const json = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        {
          type: 'text',
          text: 'Example ',
        },
        {
          type: 'text',
          marks: [
            {
              type: 'bold',
            },
          ],
          text: 'Text',
        },
      ],
    },
  ],
};

// Computed once, like upstream's `useMemo(…, [])`.
const output = generateHTML(json, [
  Document,
  Paragraph,
  Text,
  Bold,
  // other extensions …
]);

<template>
  <pre><code>{{output}}</code></pre>
</template>
