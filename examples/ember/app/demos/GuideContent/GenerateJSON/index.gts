// Port of demos/src/GuideContent/GenerateJSON (tiptap v3.35.2).
// Option 2: Browser-only (lightweight)
// import { generateJSON } from '@tiptap/core'
import Bold from '@tiptap/extension-bold';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
// Option 1: Browser + server-side
import { generateJSON } from '@tiptap/html';

const html = '<p>Example <strong>Text</strong></p>';

// Computed once, like upstream's `useMemo(…, [])`.
const output = generateJSON(html, [
  Document,
  Paragraph,
  Text,
  Bold,
  // other extensions …
]);

const formatted = JSON.stringify(output, null, 2);

<template>
  <pre><code>{{formatted}}</code></pre>
</template>
