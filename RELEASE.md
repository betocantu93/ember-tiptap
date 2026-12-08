# Release process

Only `packages/ember-tiptap` is published (npm: `ember-tiptap`). Every other workspace package is
private (`ember-examples`, `docs`, `playwright`).

## How to release

1. Bump `version` in `packages/ember-tiptap/package.json` and push to `main`.
2. When CI passes on that commit, `.github/workflows/publish.yml` sees the version is not on npm yet,
   stages it on npm with provenance, and creates the `v<version>` tag and GitHub release (notes
   generated from the commits).
3. Approve the staged version: npmjs.com → Staged Packages → Approve, or from a terminal
   `npm stage list ember-tiptap` then `npm stage approve <stage-id>` (asks for 2FA). Until then
   `latest` stays on the previous version. A push that reaches main before you approve fails the
   Publish job (that version is already staged); approve and it settles.

Pushes that don't change the version publish nothing. To retry a failed publish, run the Publish
workflow by hand (Actions → Publish → Run workflow).

## One-time setup (the maintainer does this)

1. **Create the repository** `betocantu93/ember-tiptap` on GitHub and push `main`.
2. **npm trusted publisher.** `ember-tiptap` is not on npm yet, and npm only lets you configure a
   trusted publisher on an existing package. So the first version goes up by hand:
   `cd packages/ember-tiptap && pnpm build && npm publish --access public` (from your machine, with 2FA).
   Then on npmjs.com → ember-tiptap → Settings → Trusted publishing → GitHub Actions: repository
   `betocantu93/ember-tiptap`, workflow `publish.yml`, environment `release`, permission: stage publish.
   (Or skip the manual publish if npm now supports pending trusted publishers for new packages.)
3. **GitHub environment** named `release` (Settings → Environments → New environment). Optionally add
   yourself as a required reviewer.
4. **GitHub Pages**: Settings → Pages → Source: GitHub Actions. `docs.yml` deploys the docs to
   `https://betocantu93.github.io/ember-tiptap/` on every push to `main`.

## Auth

npm trusted publishing (OIDC), no token. The trusted publisher on npmjs.com for `ember-tiptap` names
this repository, the `publish.yml` workflow and the `release` GitHub environment (the job declares
`environment: release`; both must match). Its permission is stage publish, so the workflow runs
`npm stage publish` (a plain `npm publish` is refused) and the version goes public only after a
maintainer approves it.

## Checks

```sh
pnpm build && pnpm --filter ember-tiptap lint           # eslint, prettier, ember-tsc, publint
pnpm test && node scripts/parity.mjs --check            # QUnit + upstream test parity
node scripts/tree-shaking-check.mjs                     # unused exports are dropped
pnpm test:e2e                                           # vendored Tiptap demo specs (Playwright)
pnpm dlx @embroider/try apply ember-lts-6.12 --cwd packages/ember-tiptap   # one Ember version
```

## Bumping Tiptap

`node scripts/sync-tiptap-specs.mjs --ref v3.x.y` re-vendors the demo specs; `node scripts/parity.mjs
--upstream <tiptap checkout>` lists adapter tests the manifest doesn't know yet. Update the
`@tiptap/*` ranges in `packages/ember-tiptap/package.json` (peers) and `examples/ember/package.json`.
