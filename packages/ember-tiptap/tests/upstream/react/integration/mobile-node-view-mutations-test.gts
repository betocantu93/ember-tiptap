// Port of packages/react/tests/integration/mobileNodeViewMutations.test.ts (tiptap v3.35.2).
// Test names are upstream's (`it.each` expanded). Like upstream, the user agent is stubbed per
// test after ProseMirror loaded, so ProseMirror's own browser detection stays desktop and only
// Tiptap's runtime checks (isiOS/isAndroid) see the stub.
import type { TOC } from '@ember/component/template-only';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { Editor } from '@tiptap/core';
import type { NodeViewRendererProps } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import HardBreak from '@tiptap/extension-hard-break';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Plugin } from '@tiptap/pm/state';
import type { ViewMutationRecord } from '@tiptap/pm/view';

import {
  EditorContent,
  EmberNodeViewRenderer,
  NodeViewContent,
  NodeViewWrapper,
  type EmberNodeViewSignature,
} from '#src/index.ts';

const ParagraphView: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper><NodeViewContent @as="p" /></NodeViewWrapper>
</template>;

function stubNavigator(platform: string, userAgent: string): void {
  Object.defineProperty(navigator, 'platform', {
    configurable: true,
    value: platform,
  });
  Object.defineProperty(navigator, 'userAgent', {
    configurable: true,
    value: userAgent,
  });
}

function restoreNavigator(): void {
  delete (navigator as unknown as Record<string, unknown>)['platform'];
  delete (navigator as unknown as Record<string, unknown>)['userAgent'];
}

module(
  'react | React node view portal mutations after Enter',
  function (hooks) {
    setupRenderingTest(hooks);

    let editor: Editor | undefined;

    hooks.afterEach(function () {
      editor?.destroy();
      editor = undefined;
      restoreNavigator();
    });

    (
      [
        [
          'iOS',
          'iPhone',
          'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)',
        ],
        [
          'Android',
          'Linux armv8l',
          'Mozilla/5.0 (Linux; Android 14) Chrome/140.0.0.0',
        ],
        [
          'desktop',
          'Linux x86_64',
          'Mozilla/5.0 (X11; Linux x86_64) Chrome/140.0.0.0',
        ],
      ] as const
    ).forEach(([device, platform, userAgent]) => {
      test(`ignores portal mounting and contentDOM moves on ${device}`, async function (assert) {
        stubNavigator(platform, userAgent);

        const mutations: Array<{
          mutation: ViewMutationRecord;
          ignored: boolean;
        }> = [];
        const EmberParagraph = Paragraph.extend({
          addNodeView() {
            const renderer = EmberNodeViewRenderer(ParagraphView);

            return (props: NodeViewRendererProps) => {
              const nodeView = renderer(props);
              const ignoreMutation = nodeView.ignoreMutation?.bind(nodeView);

              nodeView.ignoreMutation = (mutation) => {
                const ignored = ignoreMutation?.(mutation) ?? false;

                if (
                  mutation.type === 'childList' &&
                  !nodeView.contentDOM?.contains(mutation.target)
                ) {
                  mutations.push({ mutation, ignored });

                  // Bound the regression so a redraw loop cannot hang the test runner.
                  return true;
                }

                return ignored;
              };

              return nodeView;
            };
          },
        });

        editor = new Editor({
          extensions: [Document, EmberParagraph, Text, HardBreak],
          content: '<p>Hello</p>',
        });

        const currentEditor = editor;

        await render(
          <template><EditorContent @editor={{currentEditor}} /></template>,
        );
        await settled();

        let nextBeforeInputCalls = 0;

        currentEditor.registerPlugin(
          new Plugin({
            props: {
              handleDOMEvents: {
                beforeinput: () => {
                  nextBeforeInputCalls += 1;

                  return false;
                },
              },
            },
          }),
        );
        mutations.length = 0;

        currentEditor.commands.setTextSelection(6);
        currentEditor.view.focus();

        if (device === 'desktop') {
          assert.true(currentEditor.commands.keyboardShortcut('Enter'));
        } else {
          const event = new InputEvent('beforeinput', {
            inputType: 'insertParagraph',
            bubbles: true,
            cancelable: true,
          });

          currentEditor.view.dom.dispatchEvent(event);
          assert.true(event.defaultPrevented);
          assert.strictEqual(nextBeforeInputCalls, 0);
        }

        await settled();
        await new Promise((resolve) => setTimeout(resolve, 20));

        const contentMoves = mutations.filter(({ mutation }) =>
          [
            ...(mutation as MutationRecord).addedNodes,
            ...(mutation as MutationRecord).removedNodes,
          ].some(
            (node) =>
              node instanceof HTMLElement &&
              node.hasAttribute('data-node-view-content-ember'),
          ),
        );

        assert.true(
          contentMoves.some(
            ({ mutation }) =>
              (mutation as MutationRecord).addedNodes.length > 0,
          ),
        );
        assert.true(
          contentMoves.some(
            ({ mutation }) =>
              (mutation as MutationRecord).removedNodes.length > 0,
          ),
        );
        assert.true(mutations.every(({ ignored }) => ignored));
        assert.deepEqual(currentEditor.getJSON().content as unknown, [
          { type: 'paragraph', content: [{ type: 'text', text: 'Hello' }] },
          { type: 'paragraph' },
        ]);
        assert.strictEqual(currentEditor.state.selection.from, 8);

        if (device === 'desktop') {
          return;
        }

        const event = new InputEvent('beforeinput', {
          inputType: 'insertLineBreak',
          bubbles: true,
          cancelable: true,
        });

        currentEditor.view.dom.dispatchEvent(event);
        assert.true(event.defaultPrevented);
        assert.strictEqual(nextBeforeInputCalls, 0);
        await settled();

        assert.deepEqual(currentEditor.getJSON().content as unknown, [
          { type: 'paragraph', content: [{ type: 'text', text: 'Hello' }] },
          { type: 'paragraph', content: [{ type: 'hardBreak' }] },
        ]);
        assert.strictEqual(currentEditor.state.selection.from, 9);
      });
    });
  },
);
