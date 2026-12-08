// Loads every page of the built docs site and fails on any page error, console error, failed request
// or demo that rendered nothing. The docs build alone can't catch a demo that crashes at runtime.
//
//   pnpm build && DOCS_BASE=/ember-tiptap/ pnpm docs:build
//   node tests/playwright/docs-smoke.mjs [base=/ember-tiptap/]
import { chromium } from '@playwright/test';
import { createServer } from 'node:http';
import { readFile, readdir } from 'node:fs/promises';
import { extname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const dist = resolve(fileURLToPath(import.meta.url), '../../../docs/.vitepress/dist');
const base = process.argv.find((a) => a.startsWith('base='))?.slice(5) ?? process.env.DOCS_BASE ?? '/';
const types = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.svg': 'image/svg+xml',
  '.json': 'application/json',
  '.woff2': 'font/woff2',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
};

const server = createServer(async (req, res) => {
  const path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (!path.startsWith(base)) return res.writeHead(404).end();
  let file = join(dist, path.slice(base.length));
  if (file.endsWith('/')) file += 'index.html';
  try {
    const body = await readFile(file);
    res.writeHead(200, { 'content-type': types[extname(file)] ?? 'application/octet-stream' }).end(body);
  } catch {
    try {
      // cleanUrls: /guide/x → /guide/x.html
      const body = await readFile(`${file}.html`);
      res.writeHead(200, { 'content-type': 'text/html' }).end(body);
    } catch {
      res.writeHead(404).end();
    }
  }
});
await new Promise((r) => server.listen(0, r));
const origin = `http://localhost:${server.address().port}`;

async function htmlPages(dir) {
  const out = [];
  for (const entry of await readdir(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) out.push(...(await htmlPages(full)));
    else if (entry.name.endsWith('.html') && entry.name !== '404.html') out.push(relative(dist, full));
  }
  return out;
}

// Demos that talk to hosts the docs can't reach (external media, embeds) may log network errors;
// they are not ember-tiptap errors.
const ignored = [
  /youtube|twitch|unsplash|placehold|picsum|googleapis|gstatic/i,
  // the browser's log line for any failed request: same-origin failures are reported by the response listener
  /Failed to load resource/,
];

// Errors from embedded players (YouTube, Twitch iframes) are theirs, not the docs': only messages
// whose source is the docs' own origin, or unknown, count.
const fromOtherOrigin = (url) => Boolean(url) && !url.startsWith(origin) && !url.startsWith('about:');
const stackUrls = (stack = '') => stack.match(/https?:\/\/[^\s)]+/g) ?? [];

const browser = await chromium.launch(
  process.env.PLAYWRIGHT_CHROMIUM_PATH ? { executablePath: process.env.PLAYWRIGHT_CHROMIUM_PATH } : {},
);
const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
const problems = [];
let current = '';
const report = (message) => {
  if (!ignored.some((pattern) => pattern.test(message))) problems.push(`${current}: ${message}`);
};
page.on('pageerror', (e) => {
  const urls = stackUrls(e.stack);
  if (urls.length && urls.every(fromOtherOrigin)) return;
  report(e.message);
});
page.on('console', (m) => {
  if (m.type() !== 'error' || fromOtherOrigin(m.location().url)) return;
  report(`console: ${m.text()}`);
});
// Only the site's own requests count: demos embed media from external hosts (YouTube, image
// placeholders) that may rate-limit or be unreachable from CI.
page.on('response', (r) => r.status() >= 400 && r.url().startsWith(origin) && report(`${r.status()} ${r.url()}`));

let demos = 0;
for (const path of await htmlPages(dist)) {
  current = path;
  // not 'networkidle': external embeds (YouTube) can keep the network busy; each demo is awaited below
  await page.goto(`${origin}${base}${path}`, { waitUntil: 'load' });
  const count = await page.locator('.ember-demo').count();
  for (let i = 0; i < count; i++) {
    const demo = page.locator('.ember-demo').nth(i);
    await demo.scrollIntoViewIfNeeded();
    try {
      // a demo rendered when its canvas has content; most render an editor (.tiptap)
      await demo.locator('.ember-demo__canvas > *').first().waitFor({ state: 'attached', timeout: 15_000 });
      if (await demo.locator('.ember-demo__error').count()) throw new Error('error');
      demos++;
    } catch (error) {
      const name = await demo.locator('[data-demo]').getAttribute('data-demo').catch(() => '?');
      problems.push(`${path}: demo ${i + 1} (${name}) rendered nothing or failed: ${String(error).split('\n')[0]}`);
    }
  }
}
await browser.close();
server.close();

if (problems.length) {
  console.error(`docs smoke: ${problems.length} problem(s)\n${problems.join('\n')}`);
  process.exit(1);
}
console.log(`docs smoke: ${demos} demos rendered, no errors`);
