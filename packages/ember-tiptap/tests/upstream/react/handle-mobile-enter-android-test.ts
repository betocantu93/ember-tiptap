// Port of packages/react/src/handleMobileEnter.test.ts (tiptap v3.35.2). Test names are upstream's
// (`it.each` names expanded). Ember nests the content element inside <NodeViewContent> like React,
// so the same Android/iOS Enter handling applies, keyed on `data-node-view-content-ember`.
import { module, test } from 'qunit';
import { Editor, type EditorOptions } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import HardBreak from '@tiptap/extension-hard-break';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import type { EditorView } from '@tiptap/pm/view';

import { handleMobileEnter } from '#src/handle-mobile-enter.ts';

// Runs on tests/android/index.html, which sets Android's user agent before ProseMirror loads
// (upstream does it with `vi.hoisted`). Tests switch it per test like upstream's `vi.stubGlobal`.
const ANDROID = [
  'Android',
  'Mozilla/5.0 (Linux; Android 14) Chrome/140.0.0.0',
] as const;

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
  stubNavigator(...ANDROID);
}

function spy<T extends (...args: any[]) => any>(impl: T) {
  const calls: Parameters<T>[] = [];
  const fn = ((...args: Parameters<T>) => {
    calls.push(args);

    return impl(...args) as ReturnType<T>;
  }) as T & { calls: Parameters<T>[] };

  fn.calls = calls;

  return fn;
}

module('react | handleMobileEnter', function (hooks) {
  let editor: Editor | undefined;

  function createEditor(options: Partial<EditorOptions> = {}) {
    stubNavigator('Android', 'Android 14');
    editor = new Editor({
      extensions: [
        Document,
        Paragraph.extend({
          addNodeView() {
            return () => {
              const dom = document.createElement('p');

              dom.dataset['nodeViewContentEmber'] = '';

              return {
                dom,
                contentDOM: dom,
                ignoreMutation: (mutation) => mutation.type === 'attributes',
              };
            };
          },
        }),
        Text,
        HardBreak,
      ],
      content: '<p>Hello</p>',
      ...options,
    });
    document.body.append(editor.view.dom);

    const contentDOM = editor.view.dom.firstElementChild as HTMLElement;

    editor.commands.setTextSelection(6);
    editor.view.focus();

    return contentDOM;
  }

  function beforeInput(options: InputEventInit = {}) {
    const event = new InputEvent('beforeinput', {
      inputType: 'insertParagraph',
      cancelable: true,
      ...options,
    });

    handleMobileEnter(editor!, event);

    return event;
  }

  hooks.afterEach(function () {
    const dom = editor && !editor.isDestroyed ? editor.view.dom : null;

    editor?.destroy();
    dom?.remove();
    editor = undefined;
    restoreNavigator();
  });

  function queueSelectionChange(contentDOM: HTMLElement) {
    const view = editor!.view as EditorView & {
      domObserver: { flush: () => void; onSelectionChange: () => void };
    };

    view.domObserver.flush();
    // Keep the selectionchange pending until beforeinput.
    document.removeEventListener(
      'selectionchange',
      view.domObserver.onSelectionChange,
    );
    document.getSelection()!.collapse(contentDOM.firstChild, 3);
    view.dispatchEvent(
      new KeyboardEvent('keydown', { key: 'Enter', keyCode: 13 }),
    );
  }

  (
    [
      ['insertParagraph', '<p>Hel</p><p>lo</p>', 6],
      ['insertLineBreak', '<p>Hel<br>lo</p>', 5],
    ] as const
  ).forEach(([inputType, html, position]) => {
    test(`handles ${inputType} once at the pending DOM caret`, function (assert) {
      const contentDOM = createEditor();

      queueSelectionChange(contentDOM);

      assert.strictEqual(editor!.state.selection.from, 6);
      assert.true(beforeInput({ inputType }).defaultPrevented);
      assert.strictEqual(editor!.getHTML(), html);
      assert.strictEqual(editor!.state.selection.from, position);
    });
  });

  test('calls custom Enter handlers once with the updated selection', function (assert) {
    const handleKeyDown = spy((view: EditorView) => {
      assert.strictEqual(view.state.selection.from, 4);

      return true;
    });
    const contentDOM = createEditor({ editorProps: { handleKeyDown } });

    queueSelectionChange(contentDOM);

    assert.true(beforeInput().defaultPrevented);
    assert.strictEqual(handleKeyDown.calls.length, 1);
  });

  test('preserves native Enter detection when no handler accepts it', function (assert) {
    const contentDOM = createEditor({
      enableCoreExtensions: { keymap: false },
    });
    const view = editor!.view as EditorView & {
      input: { lastKeyCode: number | null };
    };

    queueSelectionChange(contentDOM);

    assert.false(beforeInput().defaultPrevented);
    assert.strictEqual(view.input.lastKeyCode, 13);
    assert.strictEqual(editor!.state.selection.from, 4);
    assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
  });

  test('commits pending DOM text and selection before splitting', function (assert) {
    const contentDOM = createEditor();
    const text = contentDOM.firstChild!;

    text.textContent = 'Hello world';
    document.getSelection()!.collapse(text, 11);

    assert.true(beforeInput().defaultPrevented);
    assert.strictEqual(editor!.getHTML(), '<p>Hello world</p><p></p>');
    assert.strictEqual(editor!.state.selection.from, 14);
  });

  test('preserves pending composition text when Enter arrives before compositionend', function (assert) {
    const contentDOM = createEditor();
    const text = contentDOM.firstChild!;

    editor!.view.dispatchEvent(new CompositionEvent('compositionstart'));
    text.textContent = 'Hello world';
    document.getSelection()!.collapse(text, 11);

    assert.true(beforeInput({ isComposing: true }).defaultPrevented);
    editor!.view.dispatchEvent(
      new CompositionEvent('compositionend', { data: 'world' }),
    );
    editor!.commands.insertContent('Next');

    assert.strictEqual(editor!.getHTML(), '<p>Hello world</p><p>Next</p>');
    assert.strictEqual(editor!.state.selection.from, 18);
  });

  (
    [
      ['insertParagraph', false],
      ['insertLineBreak', true],
    ] as const
  ).forEach(([inputType, shiftKey]) => {
    test(`uses custom keyboard handlers for ${inputType}`, function (assert) {
      const handleKeyDown = spy(
        (_view: EditorView, _event: KeyboardEvent) => true,
      );

      createEditor({ editorProps: { handleKeyDown } });

      assert.true(beforeInput({ inputType }).defaultPrevented);
      assert.strictEqual(handleKeyDown.calls.length, 1);

      const [view, event] = handleKeyDown.calls[0]!;

      assert.strictEqual(view, editor!.view);
      assert.strictEqual(event.key, 'Enter');
      assert.strictEqual(event.keyCode, 13);
      assert.strictEqual(event.shiftKey, shiftKey);
      assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
    });
  });

  test('allows native input when no keyboard handler accepts Enter', function (assert) {
    createEditor({ enableCoreExtensions: { keymap: false } });

    assert.false(beforeInput().defaultPrevented);
    assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
  });

  (
    [{ cancelable: false }, { inputType: 'insertText' }] as InputEventInit[]
  ).forEach((options) => {
    test(`leaves unrelated or noncancelable input alone: ${JSON.stringify(options)}`, function (assert) {
      createEditor();

      assert.false(beforeInput(options).defaultPrevented);
      assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
    });
  });

  test('respects an already handled event', function (assert) {
    createEditor();

    const event = new InputEvent('beforeinput', {
      inputType: 'insertParagraph',
      cancelable: true,
    });

    event.preventDefault();
    handleMobileEnter(editor!, event);

    assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
  });

  test('leaves desktop input alone', function (assert) {
    createEditor();
    stubNavigator('Linux', 'Linux');

    assert.false(beforeInput().defaultPrevented);
    assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
  });

  test('leaves ordinary paragraphs alone', function (assert) {
    const contentDOM = createEditor();

    delete contentDOM.dataset['nodeViewContentEmber'];

    assert.false(beforeInput().defaultPrevented);
    assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
  });

  test('leaves read-only editors alone', function (assert) {
    createEditor();
    editor!.setEditable(false);

    assert.false(beforeInput().defaultPrevented);
    assert.strictEqual(editor!.getHTML(), '<p>Hello</p>');
  });
});
