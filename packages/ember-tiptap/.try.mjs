// Ember versions ember-tiptap supports (DESIGN.md §6): `ember-source >= 6.8`.
// `pnpm dlx @embroider/try apply <name>` then `pnpm install --no-frozen-lockfile && pnpm test`.
export default {
  scenarios: [
    {
      name: 'ember-lts-6.8',
      npm: { devDependencies: { 'ember-source': 'npm:ember-source@~6.8.0' } },
    },
    {
      name: 'ember-lts-6.12',
      npm: { devDependencies: { 'ember-source': 'npm:ember-source@~6.12.0' } },
    },
    {
      name: 'ember-latest',
      npm: { devDependencies: { 'ember-source': 'npm:ember-source@latest' } },
    },
    {
      name: 'ember-beta',
      npm: { devDependencies: { 'ember-source': 'npm:ember-source@beta' } },
    },
    {
      name: 'ember-alpha',
      npm: { devDependencies: { 'ember-source': 'npm:ember-source@alpha' } },
    },
  ],
};
