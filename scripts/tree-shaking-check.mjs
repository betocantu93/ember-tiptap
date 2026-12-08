#!/usr/bin/env node
// Checks that ember-tiptap is tree-shakable: an app that imports only `useEditor` and
// `<EditorContent>` must not bundle menus (Floating UI), the drag handle, EmberRenderer, widgets or
// useEditorState. Bundles a one-line consumer with the examples app's Vite (which honours `"sideEffects": false`),
// with every other package external, and greps the output.
//
//   pnpm build && node scripts/tree-shaking-check.mjs
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const consumerDir = path.join(root, 'examples/ember');
// The examples app's Vite (what an Embroider app ships with), resolved from there.
const require = createRequire(path.join(consumerDir, 'package.json'));
const { build } = await import(pathToFileURL(require.resolve('vite')).href);
const entry = path.join(consumerDir, '.tree-shaking-consumer.js');

fs.writeFileSync(
  entry,
  "import { useEditor, EditorContent } from 'ember-tiptap'; export { useEditor, EditorContent };\n",
);


const result = await build({
  root: consumerDir,
  logLevel: 'silent',
  configFile: false,
  build: {
    write: false,
    minify: false,
    lib: { entry, formats: ['es'], fileName: 'consumer' },
    rollupOptions: {
      // bundle ember-tiptap's own modules, keep every other package external
      external: (id) => /^[^./\0]/.test(id) && !id.startsWith('ember-tiptap'),
    },
  },
}).finally(() => fs.rmSync(entry, { force: true }));

const output = (Array.isArray(result) ? result[0] : result).output.map((chunk) => chunk.code ?? '').join('\n');
if (process.env.DEBUG) console.log(output);
const forbidden = {
  'menus (BubbleMenuPlugin)': /BubbleMenuPlugin|extension-bubble-menu/,
  'menus (FloatingMenuPlugin)': /FloatingMenuPlugin|extension-floating-menu/,
  'drag handle': /DragHandlePlugin|extension-drag-handle/,
  EmberRenderer: /renderComponent/,
  EmberWidgetRenderer: /createWidgetDecoration/,
  useEditorState: /circularDeepEqual|fast-equals/,
};
const required = { useEditor: /function useEditor/, EditorContent: /EditorContent/ };
const failures = [
  ...Object.entries(forbidden)
    .filter(([, pattern]) => pattern.test(output))
    .map(([name]) => `bundled although unused: ${name}`),
  ...Object.entries(required)
    .filter(([, pattern]) => !pattern.test(output))
    .map(([name]) => `missing: ${name}`),
];

if (failures.length) {
  console.error(failures.map((f) => `✗ ${f}`).join('\n'));
  process.exit(1);
}

console.log(`✓ tree-shaking: useEditor + EditorContent bundle to ${(output.length / 1024).toFixed(1)} KiB of ember-tiptap code; menus, drag handle, renderers and useEditorState are dropped`);
