// Port of packages/react/src/menus/FloatingMenu.test.ts (tiptap v3.35.2). Test names are upstream's.
//
// Adapted (DESIGN.md §5.8): Glimmer can't let the plugin re-parent an element it rendered in
// place, so `...attributes` land on the menu's content element, which lives inside the element
// the plugin positions. The assertions check the same attributes, styles, events and updates on
// that element, and that the plugin element keeps the plugin-managed `position: absolute`.
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import { htmlSafe } from '@ember/template';
import { modifier } from 'ember-modifier';
import type { Plugin, PluginKey } from '@tiptap/pm/state';
import type { Editor } from '@tiptap/core';

import { FloatingMenu } from '#src/menus/index.ts';

function createEditor() {
  const registered: Plugin[] = [];
  const unregistered: unknown[] = [];
  const tr = {
    setMeta: () => tr,
  };

  const editor = {
    registered,
    unregistered,
    isDestroyed: false,
    registerPlugin: (plugin: Plugin) => {
      registered.push(plugin);
    },
    unregisterPlugin: (key: unknown) => {
      unregistered.push(key);
    },
    view: {
      dispatch: () => {},
    },
    state: {
      tr,
    },
  };

  // A stand-in for the editor, like upstream's mock.
  return editor as typeof editor & Editor;
}

class State {
  @tracked className = 'floating-menu';
  @tracked testId: string | undefined = 'floating-element';
  @tracked label: string | undefined = 'Floating menu';
  @tracked style = htmlSafe(
    'z-index: 8888; margin-top: 12px; position: relative;',
  );
  @tracked tabIndex: string | undefined = '3';
  @tracked onClick: ((event: MouseEvent) => void) | undefined;
  @tracked onDoubleClick: (() => void) | undefined;
  @tracked action = 'Menu action';
}

const noop = () => {};

// The menu lives in a detached element until the plugin shows it: capture it from its content.
let captured: HTMLElement | null = null;
const capture = modifier((element: Element) => {
  captured = element.parentElement;
});

module('react | FloatingMenu', function (hooks) {
  setupRenderingTest(hooks);

  test('applies html props to the actual menu element', async function (assert) {
    const editor = createEditor();
    const state = new State();
    let handleClick = 0;
    let handleDoubleClick = 0;
    let lastEvent: MouseEvent | undefined;

    state.onClick = (event) => {
      lastEvent = event;
      handleClick += 1;
    };
    state.onDoubleClick = () => (handleDoubleClick += 1);

    const onClick = (event: MouseEvent) => (state.onClick ?? noop)(event);
    const onDoubleClick = () => (state.onDoubleClick ?? noop)();

    await render(
      <template>
        <FloatingMenu
          @editor={{editor}}
          @pluginKey="floatingMenu"
          class={{state.className}}
          data-testid={{state.testId}}
          aria-label={{state.label}}
          style={{state.style}}
          tabindex={{state.tabIndex}}
          {{on "click" onClick}}
          {{on "dblclick" onDoubleClick}}
        ><button
            type="button"
            {{capture}}
          >{{state.action}}</button></FloatingMenu>
      </template>,
    );

    assert.strictEqual(editor.registered.length, 1);

    const plugin = editor.registered[0]!;
    const menuElement = captured as HTMLDivElement;
    const element = menuElement.parentElement as HTMLDivElement;

    assert.ok(element instanceof HTMLDivElement, 'the plugin element exists');
    assert.strictEqual(
      element.style.position,
      'absolute',
      'the plugin manages position',
    );
    assert.strictEqual(element.style.visibility, 'hidden');
    assert.ok(plugin.spec.view, 'the plugin has a view');

    assert.ok(menuElement instanceof HTMLDivElement);
    assert.strictEqual(menuElement.className, 'floating-menu');
    assert.strictEqual(
      menuElement.getAttribute('data-testid'),
      'floating-element',
    );
    assert.strictEqual(menuElement.getAttribute('aria-label'), 'Floating menu');
    assert.strictEqual(menuElement.tabIndex, 3);
    assert.strictEqual(menuElement.style.zIndex, '8888');
    assert.strictEqual(menuElement.style.marginTop, '12px');

    menuElement.dispatchEvent(new MouseEvent('click', { bubbles: true }));
    menuElement.dispatchEvent(new MouseEvent('dblclick', { bubbles: true }));
    menuElement
      .querySelector('button')
      ?.dispatchEvent(new MouseEvent('click', { bubbles: true }));

    assert.strictEqual(handleClick, 2);
    assert.strictEqual(handleDoubleClick, 1);
    assert.ok(lastEvent instanceof MouseEvent);
    assert.strictEqual(
      lastEvent?.currentTarget,
      null,
      'the event finished dispatching',
    );
    assert.ok(element.textContent?.includes('Menu action'));

    state.className = 'floating-menu-updated';
    state.testId = undefined;
    state.label = undefined;
    state.style = htmlSafe(
      'z-index: 1000; margin-top: 16px; position: static;',
    );
    state.tabIndex = undefined;
    state.onClick = undefined;
    state.onDoubleClick = undefined;
    state.action = 'Updated action';
    await settled();

    assert.strictEqual(menuElement.className, 'floating-menu-updated');
    assert.strictEqual(menuElement.getAttribute('data-testid'), null);
    assert.strictEqual(menuElement.getAttribute('aria-label'), null);
    assert.strictEqual(menuElement.tabIndex, -1);
    assert.strictEqual(menuElement.style.zIndex, '1000');
    assert.strictEqual(menuElement.style.marginTop, '16px');
    assert.strictEqual(element.style.position, 'absolute');

    menuElement.dispatchEvent(new MouseEvent('click', { bubbles: true }));
    menuElement.dispatchEvent(new MouseEvent('dblclick', { bubbles: true }));
    menuElement
      .querySelector('button')
      ?.dispatchEvent(new MouseEvent('click', { bubbles: true }));

    assert.strictEqual(handleClick, 2);
    assert.strictEqual(handleDoubleClick, 1);
    assert.ok(element.textContent?.includes('Updated action'));

    await clearRender();

    assert.deepEqual(editor.unregistered, ['floatingMenu']);
  });

  test('creates unique plugin keys when none are provided', async function (assert) {
    const editor = createEditor();
    const shouldShowA = () => true;
    const shouldShowB = () => false;

    await render(
      <template>
        <FloatingMenu @editor={{editor}} @shouldShow={{shouldShowA}}>
          <button type="button">First</button>
        </FloatingMenu>
        <FloatingMenu @editor={{editor}} @shouldShow={{shouldShowB}}>
          <button type="button">Second</button>
        </FloatingMenu>
      </template>,
    );

    assert.strictEqual(editor.registered.length, 2);

    const firstPluginKey = editor.registered[0]!.spec.key as PluginKey;
    const secondPluginKey = editor.registered[1]!.spec.key as PluginKey;

    assert.ok(firstPluginKey);
    assert.ok(secondPluginKey);
    assert.notStrictEqual(firstPluginKey, secondPluginKey);

    await clearRender();

    assert.true(editor.unregistered.some((key) => key === firstPluginKey));
    assert.true(editor.unregistered.some((key) => key === secondPluginKey));
  });
});
