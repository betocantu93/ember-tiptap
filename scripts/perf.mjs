#!/usr/bin/env node
// Measures typing in a long document (1,000 blocks) with a 24-button toolbar, reading the editor
// directly vs. through useEditorState (examples/ember/app/demos/Perf/Typing). Needs the examples
// dev server: `pnpm --filter ember-examples exec vite --port 4080`.
//
//   node scripts/perf.mjs [baseURL=http://127.0.0.1:4080] [chars=200]
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(path.join(root, 'tests/playwright/package.json'));
const { chromium } = require('@playwright/test');
const arg = (name, fallback) => process.argv.find((a) => a.startsWith(`${name}=`))?.split('=')[1] ?? fallback;
const baseURL = arg('baseURL', 'http://127.0.0.1:4080');
const chars = Number(arg('chars', 200));

const browser = await chromium.launch();
const results = [];

for (const mode of ['state', 'direct']) {
  const page = await browser.newPage();
  await page.goto(`${baseURL}/src/Perf/Typing/Ember/?mode=${mode}`);
  await page.locator('.tiptap').waitFor();
  await page.evaluate(() => {
    const el = document.querySelector('.tiptap');
    el.editor.commands.focus('end');
    window.__toolbarRenders = 0;
  });
  const text = 'abcdefghij '.repeat(Math.ceil(chars / 11)).slice(0, chars);
  const start = Date.now();
  // one key per animation frame, like a fast typist: input latency includes the re-render
  const latencies = await page.evaluate(async (t) => {
    const out = [];
    const el = document.querySelector('.tiptap');
    for (const ch of t) {
      const before = performance.now();
      el.editor.commands.insertContent(ch);
      await new Promise((r) => requestAnimationFrame(() => setTimeout(r, 0)));
      out.push(performance.now() - before);
    }
    return out;
  }, text);
  const total = Date.now() - start;
  const renders = await page.evaluate(() => window.__toolbarRenders);
  latencies.sort((a, b) => a - b);
  const p = (q) => latencies[Math.min(latencies.length - 1, Math.floor(q * latencies.length))].toFixed(1);
  results.push({ mode, chars, total, renders, median: p(0.5), p95: p(0.95) });
  await page.close();
}

await browser.close();
console.log('| Toolbar | Keystrokes | Toolbar renders | Median keystroke → frame (ms) | p95 (ms) | Total (ms) |');
console.log('|---|---|---|---|---|---|');
for (const r of results) {
  const label = r.mode === 'state' ? '`useEditorState` selector' : 'reads the editor directly';
  console.log(`| ${label} | ${r.chars} | ${r.renders} | ${r.median} | ${r.p95} | ${r.total} |`);
}
