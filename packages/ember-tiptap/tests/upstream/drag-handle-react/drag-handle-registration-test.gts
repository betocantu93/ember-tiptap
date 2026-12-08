// Port of packages/extension-drag-handle-react/src/DragHandle.registration.test.ts (tiptap v3.35.2).
// Test names are upstream's.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';

import { useEditorState } from '#src/index.ts';
import { DragHandle } from '#src/drag-handle/index.ts';

function createRealEditor() {
  const element = document.createElement('div');

  document.body.appendChild(element);

  return new Editor({
    element,
    extensions: [Document, Paragraph, Text],
    content: '<p>hello world</p>',
  });
}

module(
  'drag-handle-react | DragHandle plugin registration stability',
  function (hooks) {
    setupRenderingTest(hooks);

    let editor: Editor | undefined;

    hooks.afterEach(function () {
      const element = editor?.options.element as HTMLElement | undefined;

      editor?.destroy();
      element?.remove();
      editor = undefined;
    });

    // Re-registering mid-drag tears the handle out of the DOM and breaks dragging.
    test('does not re-register the plugin on transactions when onNodeChange is an unstable inline callback', async function (assert) {
      const ed = createRealEditor();

      editor = ed;

      let registers = 0;
      let unregisters = 0;
      const registerPlugin = ed.registerPlugin.bind(ed);
      const unregisterPlugin = ed.unregisterPlugin.bind(ed);

      ed.registerPlugin = (...args) => {
        registers += 1;

        return registerPlugin(...args);
      };
      ed.unregisterPlugin = (...args) => {
        unregisters += 1;

        return unregisterPlugin(...args);
      };

      class Parent extends Component<{ Args: { editor: Editor } }> {
        // Re-render on every transaction, like real apps using useEditorState.
        transaction = useEditorState(this, {
          editor: () => this.args.editor,
          selector: (s) => s.transactionNumber,
        });

        // A fresh function on every render.
        get onNodeChange() {
          void this.transaction.current;

          return () => {};
        }

        <template>
          <DragHandle @editor={{@editor}} @onNodeChange={{this.onNodeChange}}>
            <span>handle</span>
          </DragHandle>
        </template>
      }

      await render(<template><Parent @editor={{ed}} /></template>);

      assert.strictEqual(registers, 1);

      for (let i = 0; i < 5; i += 1) {
        ed.view.dispatch(ed.state.tr.insertText('x', 1));
        await settled();
      }

      assert.strictEqual(registers, 1);
      assert.strictEqual(unregisters, 0);
    });

    // The ref must forward to the newest callback, not the one from the first render.
    test('invokes the most recent onNodeChange after a re-render', async function (assert) {
      const ed = createRealEditor();

      editor = ed;

      const calls: Array<{ tag: string; pos: number }> = [];

      class State {
        @tracked tag = 'first';

        get onNodeChange() {
          const tag = this.tag;

          return (data: { pos: number }) => calls.push({ tag, pos: data.pos });
        }
      }

      const state = new State();

      await render(
        <template>
          <DragHandle @editor={{ed}} @onNodeChange={{state.onNodeChange}}>
            <span>handle</span>
          </DragHandle>
        </template>,
      );

      // Re-render with a new callback identity, then fire the hide event.
      state.tag = 'latest';
      await settled();

      // `hideDragHandle` meta triggers onNodeChange(null, -1) in the plugin.
      ed.view.dispatch(ed.state.tr.setMeta('hideDragHandle', true));
      await settled();

      assert.deepEqual(calls.at(-1), { tag: 'latest', pos: -1 });
    });
  },
);
