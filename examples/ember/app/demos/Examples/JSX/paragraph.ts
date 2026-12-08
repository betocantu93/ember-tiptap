// Port of demos/src/Examples/JSX/React/Paragraph.tsx.
//
// Upstream writes renderHTML in JSX with `/** @jsxImportSource @tiptap/core */`. The examples app's
// Babel config has no JSX transform, so this calls Tiptap's JSX runtime function directly, exactly
// as the automatic transform compiles
//   <p {...mergeAttributes(HTMLAttributes, { style: 'color: red' })}><slot /></p>
// `h` is the runtime's `jsx` (`@tiptap/core/jsx-runtime` exports it as `jsx`, but its typings are
// type-only, so the value is imported from `@tiptap/core`).
import { h as jsx, mergeAttributes } from '@tiptap/core';
import { Paragraph as BaseParagraph } from '@tiptap/extension-paragraph';
import type { DOMOutputSpec } from '@tiptap/pm/model';

export const Paragraph = BaseParagraph.extend({
  renderHTML({ HTMLAttributes }) {
    return jsx('p', {
      ...mergeAttributes(HTMLAttributes, { style: 'color: red' }),
      children: jsx('slot', {}),
    }) as DOMOutputSpec;
  },
});
