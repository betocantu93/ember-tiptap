#!/usr/bin/env node
// Writes examples/ember/EXAMPLES.json: every upstream demo with a framework port (tiptap v3.35.2,
// listed in examples/ember/upstream-demos.json), its Ember port, docs page, spec and test count.
//   node scripts/examples-manifest.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const upstream = JSON.parse(fs.readFileSync(path.join(root, 'examples/ember/upstream-demos.json'), 'utf8'));
const pages = JSON.parse(fs.readFileSync(path.join(root, 'docs/examples/pages.json'), 'utf8'));
const notes = JSON.parse(fs.readFileSync(path.join(root, 'examples/ember/notes.json'), 'utf8'));
const demos = path.join(root, 'examples/ember/app/demos');
const specs = path.join(root, 'tests/playwright/demos/src');

const examples = upstream.demos.map(({ id, frameworks }) => {
  const ported = fs.existsSync(path.join(demos, id, 'index.gts'));
  const specFile = [path.join(specs, id, 'index.spec.ts'), path.join(specs, id, 'React/index.spec.ts')].find((f) =>
    fs.existsSync(f),
  );
  const specTests = specFile
    ? (fs.readFileSync(specFile, 'utf8').match(/^\s*test\(/gm) ?? []).length
    : 0;
  const page = pages.find((p) => p.demos.includes(id));
  const category = id.split('/')[0];

  return {
    upstream: `demos/src/${id} (${frameworks.join(', ')})`,
    page: page?.tiptap ? `[${page.title}](${page.tiptap})` : '',
    ember: ported ? `app/demos/${id}` : '',
    docs: page ? `[${page.title}](/examples/${page.slug})` : `[${category}](/examples/all-${category.toLowerCase()})`,
    spec: Boolean(specFile),
    specTests,
    status: ported ? 'ported' : 'not ported',
    ...(notes[id] ? { note: notes[id] } : {}),
  };
});

fs.writeFileSync(path.join(root, 'examples/ember/EXAMPLES.json'), JSON.stringify({ tag: 'v3.35.2', examples }, null, 2) + '\n');
console.log(`${examples.filter((e) => e.status === 'ported').length}/${examples.length} demos ported`);
