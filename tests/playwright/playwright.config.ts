import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig, devices } from '@playwright/test';

const here = path.dirname(fileURLToPath(import.meta.url));
const demosApp = path.resolve(here, '../../examples/ember/app/demos');
const specsDir = path.join(here, 'demos/src');

/**
 * Upstream's specs visit /src/<Category>/<Demo>/<Framework>/ for each framework they list.
 * The examples app serves the Ember port at every framework path, so each spec runs once:
 * its React tests when it has them (Vue and Svelte variants are filtered out by title), or
 * the whole file for demos upstream only has in Vue.
 *
 * Only specs whose demo is ported (examples/ember/app/demos/<Category>/<Demo>/index.gts) run;
 * EXAMPLES.json and PARITY.md list the rest. Specs are never edited (scripts/sync-tiptap-specs.mjs
 * --check).
 */
function specFor(demoId: string): { file: string; vueOnly: boolean } | undefined {
  const dir = path.join(specsDir, demoId);
  const candidates = [path.join(dir, 'index.spec.ts'), path.join(dir, 'React/index.spec.ts')];
  const file = candidates.find((candidate) => fs.existsSync(candidate));

  if (!file) {
    return undefined;
  }

  const source = fs.readFileSync(file, 'utf8');
  const vueOnly = !source.includes("'React'") && !source.includes('/React/') && source.includes("'Vue'");

  return { file: path.relative(here, file), vueOnly };
}

const ported = fs.existsSync(demosApp)
  ? fs
      .readdirSync(demosApp, { withFileTypes: true })
      .filter((category) => category.isDirectory())
      .flatMap((category) =>
        fs
          .readdirSync(path.join(demosApp, category.name), { withFileTypes: true })
          .filter((demo) => fs.existsSync(path.join(demosApp, category.name, demo.name, 'index.gts')))
          .map((demo) => `${category.name}/${demo.name}`),
      )
  : [];

const specs = ported.map(specFor).filter((spec): spec is NonNullable<typeof spec> => Boolean(spec));
const reactSpecs = specs.filter((spec) => !spec.vueOnly).map((spec) => spec.file);
const vueOnlySpecs = specs.filter((spec) => spec.vueOnly).map((spec) => spec.file);

const port = Number(process.env["PORT"] ?? 4080);
const browsers = [
  { name: 'chromium', use: devices['Desktop Chrome'] },
  { name: 'firefox', use: devices['Desktop Firefox'] },
  { name: 'webkit', use: devices['Desktop Safari'] },
];

export default defineConfig({
  testDir: '.',
  fullyParallel: true,
  forbidOnly: !!process.env['CI'],
  retries: process.env['CI'] ? 2 : 0,
  reporter: process.env['CI'] ? [['github'], ['list']] : [['line']],
  use: {
    baseURL: `http://127.0.0.1:${port}`,
    trace: 'off',
  },
  projects: browsers.flatMap((browser) => [
    {
      name: browser.name,
      use: browser.use,
      testMatch: reactSpecs,
      // One framework per spec: the React variant; Vue and Svelte variants hit the same Ember demo.
      grepInvert: /(^| )(Vue|Svelte)( |$)/,
    },
    ...(vueOnlySpecs.length
      ? [{ name: `${browser.name}-vue-only`, use: browser.use, testMatch: vueOnlySpecs }]
      : []),
  ]),
  // A production build served by `vite preview`: deterministic, unlike the dev server, which
  // optimizes dependencies on the fly and reloads pages mid-test. E2E_DEV=1 uses the dev server.
  webServer: {
    command: process.env['E2E_DEV']
      ? `pnpm --filter ember-examples exec vite --port ${port} --strictPort --host 127.0.0.1`
      : `pnpm --filter ember-examples build && pnpm --filter ember-examples exec vite preview --port ${port} --strictPort --host 127.0.0.1`,
    url: `http://127.0.0.1:${port}/src/Examples/Default/Ember/`,
    reuseExistingServer: !process.env['CI'],
    timeout: 300_000,
  },
});
