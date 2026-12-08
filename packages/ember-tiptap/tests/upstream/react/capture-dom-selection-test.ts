// Port of packages/react/src/captureDOMSelection.test.ts (tiptap v3.35.2). Test names are upstream's.
import { module, test } from 'qunit';

import { captureDOMSelection } from '#src/capture-dom-selection.ts';

const roots: HTMLElement[] = [];

const createContent = () => {
  const oldParent = document.createElement('div');
  const newParent = document.createElement('div');
  const content = document.createElement('div');
  const text = document.createTextNode('Alpha');

  content.appendChild(text);
  oldParent.appendChild(content);
  document.body.append(oldParent, newParent);
  roots.push(oldParent, newParent);

  return { content, newParent, text };
};

const selectInside = (node: Node, offset: number) => {
  const selection = document.getSelection()!;

  selection.removeAllRanges();

  const range = document.createRange();

  range.setStart(node, offset);
  range.collapse(true);
  selection.addRange(range);
};

module('react | captureDOMSelection', function (hooks) {
  hooks.afterEach(function () {
    document.getSelection()?.removeAllRanges();
    roots.forEach((root) => root.remove());
    roots.length = 0;
  });

  test('restores a selection that lives inside the element', function (assert) {
    const { content, newParent, text } = createContent();

    selectInside(text, 3);

    const restore = captureDOMSelection(content);

    newParent.appendChild(content);

    // Browsers drop the selection on a move; make sure it is gone before restoring.
    document.getSelection()?.removeAllRanges();

    restore?.();

    const selection = document.getSelection()!;

    assert.strictEqual(typeof restore, 'function');
    assert.strictEqual(selection.anchorNode, text);
    assert.strictEqual(selection.anchorOffset, 3);
  });

  test('returns null when there is no selection', function (assert) {
    const { content } = createContent();

    document.getSelection()?.removeAllRanges();

    assert.strictEqual(captureDOMSelection(content), null);
  });

  test('returns null when the selection is outside of the element', function (assert) {
    const { content } = createContent();
    const outside = document.createElement('div');

    outside.appendChild(document.createTextNode('Beta'));
    document.body.appendChild(outside);
    roots.push(outside);

    selectInside(outside.firstChild!, 2);

    assert.strictEqual(captureDOMSelection(content), null);
  });
});
