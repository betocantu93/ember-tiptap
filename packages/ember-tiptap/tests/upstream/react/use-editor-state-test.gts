// Port of packages/react/src/useEditorState.test.ts (tiptap v3.35.2). Test names are upstream's.
import Component from '@glimmer/component';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { Editor, Mark } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { TextSelection } from '@tiptap/pm/state';

import { useEditorState } from '#src/index.ts';

const createTestEditor = () => {
  return new Editor({
    extensions: [Document, Paragraph, Text],
    content: '<p>Hello</p>',
  });
};

interface IndicatorSignature {
  Args: { editor: Editor };
}

class EditableIndicator extends Component<IndicatorSignature> {
  isEditable = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => ctx.editor.isEditable,
  });

  <template>
    <div data-testid="editable-state">{{if
        this.isEditable.current
        "true"
        "false"
      }}</div>
  </template>
}

class ContentIndicator extends Component<IndicatorSignature> {
  text = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => ctx.editor.getText(),
  });

  <template>
    <div data-testid="content-state">{{this.text.current}}</div>
  </template>
}

class TransactionCountIndicator extends Component<IndicatorSignature> {
  transactionNumber = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => ctx.transactionNumber,
  });

  <template>
    <div data-testid="tx-number">{{this.transactionNumber.current}}</div>
  </template>
}

const text = (testId: string) =>
  document.querySelector(`[data-testid="${testId}"]`)!.textContent.trim();

module('react | useEditorState', function (hooks) {
  setupRenderingTest(hooks);

  test('re-renders when editor.setEditable() toggles the editable state', async function (assert) {
    const editor = createTestEditor();

    await render(<template><EditableIndicator @editor={{editor}} /></template>);

    assert.strictEqual(text('editable-state'), 'true');

    editor.setEditable(false);
    await settled();

    assert.strictEqual(text('editable-state'), 'false');

    editor.setEditable(true);
    await settled();

    assert.strictEqual(text('editable-state'), 'true');

    editor.destroy();
  });

  test('still re-renders on a normal content-changing transaction (regression)', async function (assert) {
    const editor = createTestEditor();

    await render(<template><ContentIndicator @editor={{editor}} /></template>);

    assert.strictEqual(text('content-state'), 'Hello');

    editor.commands.setContent('<p>World</p>');
    await settled();

    assert.strictEqual(text('content-state'), 'World');

    editor.destroy();
  });

  test('notifies once per document change (transaction + update are deduped)', async function (assert) {
    const editor = createTestEditor();

    await render(
      <template><TransactionCountIndicator @editor={{editor}} /></template>,
    );

    const before = Number(text('tx-number'));

    // A single doc-changing transaction emits both `transaction` and `update`.
    editor.view.dispatch(editor.state.tr.insertText('!'));
    await settled();

    const after = Number(text('tx-number'));

    assert.strictEqual(after - before, 1);

    editor.destroy();
  });

  test('still notifies on selection-only transactions (which emit no update event)', async function (assert) {
    const editor = createTestEditor();

    await render(
      <template><TransactionCountIndicator @editor={{editor}} /></template>,
    );

    const before = Number(text('tx-number'));

    editor.view.dispatch(
      editor.state.tr.setSelection(TextSelection.atStart(editor.state.doc)),
    );
    await settled();

    const after = Number(text('tx-number'));

    assert.strictEqual(after - before, 1);

    editor.destroy();
  });

  test('does not overflow the stack when the selected state holds circular references', async function (assert) {
    const Bold = Mark.create({
      name: 'bold',
      parseHTML: () => [{ tag: 'strong' }],
      renderHTML: () => ['strong', 0],
    });
    const Code = Mark.create({
      name: 'code',
      excludes: '_',
      parseHTML: () => [{ tag: 'code' }],
      renderHTML: () => ['code', 0],
    });
    const editor = new Editor({
      extensions: [Document, Paragraph, Text, Bold, Code],
      content: '<p>Hello</p>',
    });

    class StateIndicator extends Component {
      state = useEditorState(this, {
        editor,
        selector: (ctx) => ctx.editor.state,
      });

      get count(): string {
        return String(this.state.current.storedMarks?.length ?? 0);
      }

      <template>
        <div data-testid="stored-marks">{{this.count}}</div>
      </template>
    }

    await render(<template><StateIndicator /></template>);

    editor.chain().setTextSelection(3).toggleMark('bold').run();
    await settled();
    editor.chain().toggleMark('code').run();
    await settled();

    assert.strictEqual(text('stored-marks'), '1');

    editor.destroy();
  });
});
