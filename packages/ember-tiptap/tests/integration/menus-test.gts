import { tracked } from '@glimmer/tracking';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled, waitUntil } from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Bold from '@tiptap/extension-bold';

import { Editor, EditorContent } from '#src/index.ts';
import { BubbleMenu, FloatingMenu } from '#src/menus/index.ts';

function createEditor() {
  return new Editor({
    extensions: [Document, Paragraph, Text, Bold],
    content: '<p>Hello world</p><p></p>',
  });
}

function menuVisible(selector: string): boolean {
  const content = document.querySelector(selector);
  const element = content?.parentElement;

  return Boolean(
    element?.isConnected && element.style.visibility === 'visible',
  );
}

module('Integration | menus', function (hooks) {
  setupRenderingTest(hooks);

  test('<BubbleMenu> shows for a text selection and hides when it collapses', async function (assert) {
    const editor = createEditor();

    await render(
      <template>
        <EditorContent @editor={{editor}} />
        <BubbleMenu @editor={{editor}} @updateDelay={{0}} class="bubble">
          <button type="button">Bold</button>
        </BubbleMenu>
      </template>,
    );

    editor.commands.focus();
    editor.commands.setTextSelection({ from: 1, to: 6 });
    await waitUntil(() => menuVisible('.bubble'), { timeout: 2000 });
    assert.true(menuVisible('.bubble'), 'visible for a range');
    assert.dom('.bubble button').hasText('Bold');

    editor.commands.setTextSelection(3);
    await waitUntil(() => !menuVisible('.bubble'), { timeout: 2000 });
    assert.false(menuVisible('.bubble'), 'hidden for a caret');

    await clearRender();
    assert.false(
      editor.state.plugins.some((plugin) =>
        (plugin.spec.key as { key?: string })?.key?.startsWith('bubbleMenu'),
      ),
      'the plugin is unregistered',
    );
    editor.destroy();
  });

  test('<BubbleMenu> sends changed options to the plugin', async function (assert) {
    const editor = createEditor();

    class State {
      @tracked shouldShow = () => false;
    }

    const state = new State();

    await render(
      <template>
        <EditorContent @editor={{editor}} />
        <BubbleMenu
          @editor={{editor}}
          @updateDelay={{0}}
          @shouldShow={{state.shouldShow}}
          class="bubble"
        >
          menu
        </BubbleMenu>
      </template>,
    );

    editor.commands.focus();
    editor.commands.setTextSelection({ from: 1, to: 6 });
    await settled();
    await new Promise((resolve) => setTimeout(resolve, 50));
    assert.false(menuVisible('.bubble'), 'shouldShow says no');

    state.shouldShow = () => true;
    await settled();
    editor.commands.setTextSelection({ from: 1, to: 5 });
    await waitUntil(() => menuVisible('.bubble'), { timeout: 2000 });
    assert.true(menuVisible('.bubble'), 'the new shouldShow is used');

    await clearRender();
    editor.destroy();
  });

  test('<FloatingMenu> shows in an empty paragraph', async function (assert) {
    const editor = createEditor();

    await render(
      <template>
        <EditorContent @editor={{editor}} />
        <FloatingMenu @editor={{editor}} class="floating"><button
            type="button"
          >H1</button></FloatingMenu>
      </template>,
    );

    editor.commands.focus();
    editor.commands.setTextSelection(14);
    await waitUntil(() => menuVisible('.floating'), { timeout: 2000 });
    assert.true(menuVisible('.floating'));

    editor.commands.setTextSelection(3);
    await waitUntil(() => !menuVisible('.floating'), { timeout: 2000 });
    assert.false(menuVisible('.floating'));

    await clearRender();
    editor.destroy();
  });
});
