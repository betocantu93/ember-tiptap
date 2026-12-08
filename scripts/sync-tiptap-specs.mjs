#!/usr/bin/env node
// Vendors Tiptap's demo e2e specs byte-for-byte, so they run against the Ember demos.
//
//   node scripts/sync-tiptap-specs.mjs [--ref <tag|sha>]   # fetch and copy, write UPSTREAM.json
//   node scripts/sync-tiptap-specs.mjs --check             # fail if a vendored file was edited
//
// Copies demos/src/**/index.spec.ts and demos/test/helpers.ts from ueberdosis/tiptap at the pinned
// ref into tests/playwright/demos/, keeping their paths (specs import '../../../test/helpers.js').
import { execFileSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const target = path.join(root, 'tests/playwright');
const manifestPath = path.join(target, 'UPSTREAM.json');
const args = process.argv.slice(2);

const sha256 = (file) => crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');

function walk(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const p = path.join(dir, entry.name);

    return entry.isDirectory() ? walk(p) : [p];
  });
}

if (args[0] === '--check') {
  const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  let failed = false;

  for (const [file, hash] of Object.entries(manifest.files)) {
    const p = path.join(target, file);

    if (!fs.existsSync(p)) {
      console.error(`✗ missing vendored file: ${file}`);
      failed = true;
    } else if (sha256(p) !== hash) {
      console.error(`✗ vendored file was edited: ${file} (re-run the sync instead)`);
      failed = true;
    }
  }

  if (failed) process.exit(1);

  console.log(`✓ ${Object.keys(manifest.files).length} vendored files match ${manifest.repo}@${manifest.ref}`);
  process.exit(0);
}

const refIndex = args.indexOf('--ref');
const previous = fs.existsSync(manifestPath) ? JSON.parse(fs.readFileSync(manifestPath, 'utf8')) : null;
const ref = refIndex >= 0 ? args[refIndex + 1] : (previous?.ref ?? 'v3.35.2');
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'tiptap-'));

execFileSync('git', ['clone', '--quiet', '--depth', '1', '--branch', ref, 'https://github.com/ueberdosis/tiptap', tmp], {
  stdio: 'inherit',
});

const commit = execFileSync('git', ['rev-parse', 'HEAD'], { cwd: tmp }).toString().trim();
const files = {};
const demosDir = path.join(tmp, 'demos');
const sources = [
  ...walk(path.join(demosDir, 'src')).filter((f) => f.endsWith('index.spec.ts')),
  path.join(demosDir, 'test/helpers.ts'),
];

fs.rmSync(path.join(target, 'demos'), { recursive: true, force: true });

for (const source of sources.sort()) {
  const relative = path.join('demos', path.relative(demosDir, source));
  const destination = path.join(target, relative);

  fs.mkdirSync(path.dirname(destination), { recursive: true });
  fs.copyFileSync(source, destination);
  files[relative] = sha256(destination);
}

fs.writeFileSync(
  manifestPath,
  JSON.stringify({ repo: 'ueberdosis/tiptap', ref, commit, files }, null, 2) + '\n',
);
fs.rmSync(tmp, { recursive: true, force: true });

console.log(`vendored ${sources.length} files from ueberdosis/tiptap@${ref} (${commit})`);
