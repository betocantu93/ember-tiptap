import { defineConfig } from 'vitepress';
import type { Plugin } from 'vite';
import { ember, extensions } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';

// GitHub Pages serves the site from /ember-tiptap/; local dev and preview use /.
const base = process.env.DOCS_BASE ?? '/';

/**
 * Vue owns `.md`/`.vue`; Ember compiles `.gjs`/`.gts` (the demos, which live in examples/ember and are
 * shared with the examples app) and the addon's dist through `@embroider/vite` and the Babel chain in
 * `docs/babel.config.cjs` (same setup as examples/ember).
 * Babel skips VitePress, Vue and Markdown modules: they need none of the Ember transforms.
 *
 * Do not add `@glimmer/tracking` to docs/package.json: with it declared, the demos' imports resolve
 * to the npm package (1.x, with its own copy of `@glimmer/validator`) instead of ember-source's, and
 * `@tracked` fields in demos stop re-rendering. Undeclared, Embroider resolves it to ember-source.
 */
const notEmber = [
  /\.vue($|\?)/,
  /\.md($|\?)/,
  /[\\/]node_modules[\\/](\.pnpm[\\/][^\\/]+[\\/]node_modules[\\/])?(vitepress|vue|@vue|@vueuse|shiki|@shikijs|@docsearch|minisearch|mark\.js|focus-trap|tabbable)[\\/]/,
];

/**
 * In `build`, Embroider's resolver always emits `@embroider/virtual/vendor.{js,css}` (classic-addon
 * vendor files, empty here). VitePress links the first CSS asset of the client bundle as the site
 * stylesheet, so the empty vendor.css would replace the theme's CSS. Nothing imports these files.
 */
function dropEmbroiderVirtualAssets(): Plugin {
  return {
    name: 'docs:drop-embroider-virtual-assets',
    enforce: 'post',
    generateBundle(_options, bundle) {
      for (const [fileName, output] of Object.entries(bundle)) {
        if (output.type === 'asset' && /(^|\/)embroider-virtual-/.test(fileName)) {
          delete bundle[fileName];
        }
      }
    },
  };
}

/**
 * The demos only ever run in the browser (EmberMount.vue loads them in `onMounted`), but VitePress
 * also builds an SSR bundle, where Node export conditions pick server entries (e.g. `@tiptap/html`'s,
 * which needs happy-dom). Replace demo modules and the Ember mount with empty modules in SSR.
 */
function clientOnlyDemos(): Plugin {
  const empty = '\0docs:client-only';

  return {
    name: 'docs:client-only-demos',
    enforce: 'pre',
    resolveId(id, importer, options) {
      if (options?.ssr && (/examples[\\/]ember[\\/]app[\\/]demos[\\/]/.test(id) || id.endsWith('mount-ember'))) {
        return empty;
      }

      return null;
    },
    load(id) {
      return id === empty ? 'export default {}; export const mount = () => undefined;' : null;
    },
  };
}

export default defineConfig({
  title: 'ember-tiptap',
  description: 'Tiptap for Ember: the headless rich-text editor framework, with Glimmer node views, menus and suggestions.',
  base,
  cleanUrls: true,
  lastUpdated: false,
  head: [['link', { rel: 'icon', href: `${base}favicon.svg`, type: 'image/svg+xml' }]],

  themeConfig: {
    logo: '/favicon.svg',
    nav: [
      { text: 'Guide', link: '/getting-started/overview' },
      { text: 'Examples', link: '/examples/' },
      { text: 'API', link: '/api/' },
      { text: 'Tiptap', link: 'https://tiptap.dev' },
    ],
    socialLinks: [{ icon: 'github', link: 'https://github.com/betocantu93/ember-tiptap' }],
    sidebar: {
      '/examples/': [
        {
          text: 'Basics',
          items: [
            { text: 'Overview', link: '/examples/' },
            { text: 'Default text editor', link: '/examples/default-text-editor' },
            { text: 'Text formatting', link: '/examples/formatting' },
            { text: 'Tables', link: '/examples/tables' },
            { text: 'Tasks', link: '/examples/tasks' },
            { text: 'Images', link: '/examples/images' },
            { text: 'Long texts', link: '/examples/long-texts' },
            { text: 'Markdown shortcuts', link: '/examples/markdown-shortcuts' },
            { text: 'Minimal setup', link: '/examples/minimal-setup' },
            { text: 'Text direction', link: '/examples/text-direction' },
          ],
        },
        {
          text: 'Advanced',
          items: [
            { text: 'Clever editor', link: '/examples/clever-editor' },
            { text: 'Collaborative editing', link: '/examples/collaborative-editing' },
            { text: 'Drawing', link: '/examples/drawing' },
            { text: 'Forced content structure', link: '/examples/forced-content-structure' },
            { text: 'Interactive node views', link: '/examples/interactive-node-views' },
            { text: 'Mentions', link: '/examples/mentions' },
            { text: 'Menus', link: '/examples/menus' },
            { text: 'Performance', link: '/examples/performance' },
            { text: 'Syntax highlighting', link: '/examples/syntax-highlighting' },
            { text: 'Drag handle', link: '/examples/drag-handle' },
            { text: 'Character count', link: '/examples/character-count' },
            { text: 'Markdown', link: '/examples/markdown' },
          ],
        },
        {
          text: 'Experiments',
          items: [
            { text: 'Slash commands', link: '/examples/slash-commands' },
            { text: 'Linting', link: '/examples/linting' },
            { text: 'iframe embeds', link: '/examples/iframe' },
            { text: 'Collaborative fields', link: '/examples/collaborative-fields' },
            { text: 'Figure', link: '/examples/figure' },
            { text: 'Generic figure', link: '/examples/generic-figure' },
          ],
        },
        {
          text: 'All demos',
          items: [
            { text: 'Bugs (1)', link: '/examples/all-bugs' },
            { text: 'Commands (4)', link: '/examples/all-commands' },
            { text: 'Demos (2)', link: '/examples/all-demos' },
            { text: 'Examples (39)', link: '/examples/all-examples' },
            { text: 'Experiments (18)', link: '/examples/all-experiments' },
            { text: 'Extensions (36)', link: '/examples/all-extensions' },
            { text: 'GuideContent (8)', link: '/examples/all-guidecontent' },
            { text: 'GuideGettingStarted (1)', link: '/examples/all-guidegettingstarted' },
            { text: 'GuideMarkViews (2)', link: '/examples/all-guidemarkviews' },
            { text: 'GuideNodeViews (9)', link: '/examples/all-guidenodeviews' },
            { text: 'Markdown (4)', link: '/examples/all-markdown' },
            { text: 'Marks (11)', link: '/examples/all-marks' },
            { text: 'Nodes (23)', link: '/examples/all-nodes' },
            { text: 'Overview (1)', link: '/examples/all-overview' },
            { text: 'Tutorials (4)', link: '/examples/all-tutorials' },
          ],
          collapsed: true,
        },
      ],
      '/': [
        {
          text: 'Getting started',
          items: [
            { text: 'Overview', link: '/getting-started/overview' },
            { text: 'Install', link: '/getting-started/install' },
            { text: 'Configure', link: '/getting-started/configure' },
            { text: 'Styling', link: '/getting-started/styling' },
            { text: 'Custom menus', link: '/getting-started/custom-menus' },
          ],
        },
        {
          text: 'Guides',
          items: [
            { text: 'The editor and reactivity', link: '/guides/editor' },
            { text: 'Performance', link: '/guides/performance' },
            { text: 'Output: HTML, JSON, text', link: '/guides/output' },
            { text: 'Server-side rendering', link: '/guides/ssr' },
            { text: 'Coming from React or Vue', link: '/guides/differences' },
          ],
        },
        {
          text: 'Node views',
          items: [
            { text: 'Overview', link: '/node-views/' },
            { text: 'Ember components', link: '/node-views/ember' },
            { text: 'Editable content', link: '/node-views/content' },
            { text: 'Services in node views', link: '/node-views/services' },
            { text: 'Mark views', link: '/node-views/mark-views' },
            { text: 'Widget decorations', link: '/node-views/widgets' },
          ],
        },
        {
          text: 'Menus and UI',
          items: [
            { text: 'Bubble menu', link: '/menus/bubble-menu' },
            { text: 'Floating menu', link: '/menus/floating-menu' },
            { text: 'Drag handle', link: '/menus/drag-handle' },
            { text: 'Suggestion', link: '/menus/suggestion' },
          ],
        },
        {
          text: 'API reference',
          items: [
            { text: 'ember-tiptap', link: '/api/' },
            { text: 'ember-tiptap/menus', link: '/api/menus' },
            { text: 'ember-tiptap/drag-handle', link: '/api/drag-handle' },
          ],
        },
        {
          text: 'Project',
          items: [
            { text: 'Parity with upstream', link: '/project/parity' },
            { text: 'Out of scope', link: '/project/out-of-scope' },
          ],
        },
      ],
    },
    search: { provider: 'local' },
    outline: { level: [2, 3] },
    footer: {
      message: 'MIT licensed. Built on @tiptap/core. Tiptap is a trademark of Tiptap GmbH; this is a community port.',
    },
  },

  vite: {
    plugins: [
      clientOnlyDemos(),
      ember(),
      babel({
        babelHelpers: 'inline',
        extensions,
        exclude: notEmber,
      }),
      dropEmbroiderVirtualAssets(),
    ],
    // ember() turns Vite's esbuild TypeScript transform off (Babel compiles Ember's TS so decorators
    // work). Turn it back on for the Vue side only: `<script lang="ts">` blocks and the theme's .ts.
    esbuild: {
      include: [/\.vue\?vue&.*lang\.ts$/, /[\\/]\.vitepress[\\/].*\.m?ts$/],
    },
    resolve: {
      // ember() replaces Vite's default extension list; keep Vue's.
      extensions: [...extensions, '.vue'],
    },
    css: {
      preprocessorOptions: { scss: { api: 'modern-compiler' } },
    },
    build: {
      // ember() asks for terser in production builds; esbuild is what VitePress uses and needs no extra dep.
      minify: 'esbuild',
    },
    server: {
      port: 5173,
      // Rebuilds of the addon's dist/ (rollup --watch) should reach the dev server.
      watch: { ignored: ['!**/node_modules/ember-tiptap/**'] },
      // the demos live in examples/ember
      fs: { allow: ['..'] },
    },
  },
});
