// Port of packages/extension-drag-handle-react/src/DragHandle.test.ts (tiptap v3.35.2).
// Test names are upstream's. Upstream mocks DragHandlePlugin; Ember can't mock ES modules, so these
// run against a real editor and spy on registerPlugin / unregisterPlugin.
import { tracked } from '@glimmer/tracking';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { PluginKey } from '@tiptap/pm/state';
import type { Plugin } from '@tiptap/pm/state';

import { DragHandle } from '#src/drag-handle/index.ts';
import { capture, lastCaptured } from '../../helpers/index.ts';

function createEditor() {
  const editor = new Editor({
    extensions: [Document, Paragraph, Text],
    content: '<p>hello</p>',
  });
  const registered: Plugin[] = [];
  const unregistered: unknown[] = [];
  const registerPlugin = editor.registerPlugin.bind(editor);
  const unregisterPlugin = editor.unregisterPlugin.bind(editor);

  editor.registerPlugin = (plugin, handle) => {
    registered.push(plugin);

    return registerPlugin(plugin, handle);
  };
  editor.unregisterPlugin = (key) => {
    unregistered.push(key);

    return unregisterPlugin(key);
  };

  return { editor, registered, unregistered };
}

function handleElement(): HTMLElement {
  return lastCaptured().closest('.drag-handle-content')!.parentElement!;
}

module('drag-handle-react | DragHandle', function (hooks) {
  setupRenderingTest(hooks);

  test('survives the React 19 strict-mode double mount with a stable portal element', async function (assert) {
    // Ember has no strict-mode double mount. The equivalent: tearing down and re-registering
    // the plugin (here, by changing the plugin key) reuses the same element.
    const { editor, registered, unregistered } = createEditor();

    class State {
      @tracked pluginKey = new PluginKey('first');
    }

    const state = new State();

    await render(
      <template>
        <DragHandle @editor={{editor}} @pluginKey={{state.pluginKey}}>
          <button type="button" data-test-handle {{capture}}>Drag</button>
        </DragHandle>
      </template>,
    );

    const firstElement = handleElement();

    state.pluginKey = new PluginKey('second');
    await settled();

    assert.true(registered.length > 1);
    assert.ok(firstElement instanceof HTMLDivElement);
    assert.strictEqual(handleElement(), firstElement);
    assert.strictEqual(unregistered.length, 1);
    assert.ok(firstElement.textContent?.includes('Drag'));

    await clearRender();

    assert.strictEqual(unregistered.length, 2);
    assert.strictEqual(unregistered[1], state.pluginKey);

    editor.destroy();
  });

  test('updates className without re-registering the plugin', async function (assert) {
    const { editor, registered, unregistered } = createEditor();

    class State {
      @tracked className = 'drag-handle';
    }

    const state = new State();

    await render(
      <template>
        <DragHandle @editor={{editor}} @class={{state.className}}>
          <span data-test-handle {{capture}}>Handle</span>
        </DragHandle>
      </template>,
    );

    const registerCount = registered.length;
    const unregisterCount = unregistered.length;
    const element = handleElement();

    assert.strictEqual(element.className, 'drag-handle');

    state.className = 'drag-handle-updated';
    await settled();

    assert.strictEqual(element.className, 'drag-handle-updated');
    assert.strictEqual(registered.length, registerCount);
    assert.strictEqual(unregistered.length, unregisterCount);

    editor.destroy();
  });
});
