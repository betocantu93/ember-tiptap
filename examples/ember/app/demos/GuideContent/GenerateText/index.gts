// Port of demos/src/GuideContent/GenerateText (tiptap v3.35.2).
import { generateText } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import HardBreak from '@tiptap/extension-hard-break';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

const json = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        {
          type: 'text',
          text: 'This is a paragraph.',
        },
      ],
    },
    {
      type: 'paragraph',
      content: [
        {
          type: 'text',
          text: 'Here is another paragraph …',
        },
        {
          type: 'hardBreak',
        },
        {
          type: 'text',
          text: '… with an hard break.',
        },
      ],
    },
  ],
};

// Computed once, like upstream's `useMemo(…, [])`.
const output = generateText(
  json,
  [
    Document,
    Paragraph,
    Text,
    HardBreak,
    // other extensions …
  ],
  {
    // define a custom block separator if you want to
    blockSeparator: '\n\n',
  },
);

<template>
  <pre><code>{{output}}</code></pre>
</template>
