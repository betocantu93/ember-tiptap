import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  clearRender,
  render,
  settled,
  type RenderingTestContext,
} from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Bold from '@tiptap/extension-bold';

import {
  Editor,
  EditorContent,
  EditorProvider,
  Tiptap,
  useEditor,
  useEditorState,
  type UseEditorOptions,
} from '#src/index.ts';

const extensions = [Document, Paragraph, Text, Bold];

// `{{editor.getText}}` would call the method without `this`: use a helper.
const getText = (editor: Editor) => editor.getText();

module('Integration | useEditor', function (hooks) {
  setupRenderingTest(hooks);

  test('the options function is re-read when tracked state changes', async function (this: RenderingTestContext, assert) {
    class State {
      @tracked editable = true;
      @tracked updates: string[] = [];
      @tracked label = 'first';
    }

    const state = new State();
    let editor!: Editor;

    class Host extends Component {
      editor = useEditor(this, () => ({
        extensions,
        content: '<p>Hello</p>',
        editable: state.editable,
        onUpdate: ({ editor: e }) => {
          // the latest callback is always called
          state.updates = [...state.updates, `${state.label}:${e.getText()}`];
        },
      }));

      constructor(owner: Owner, args: object) {
        super(owner, args);
        editor = this.editor;
      }

      <template><EditorContent @editor={{this.editor}} /></template>
    }

    await render(<template><Host /></template>);

    assert.true(editor.isEditable);
    assert.dom('.tiptap').hasAttribute('contenteditable', 'true');

    state.editable = false;
    await settled();

    assert.false(editor.isEditable);
    assert.dom('.tiptap').hasAttribute('contenteditable', 'false');

    state.label = 'second';
    await settled();
    editor.commands.insertContent('!');

    assert.deepEqual(state.updates, ['second:!Hello']);
  });

  test('immediatelyRender: false creates the view when <EditorContent> renders', async function (this: RenderingTestContext, assert) {
    let editor!: Editor;

    class Host extends Component {
      editor = useEditor(this, {
        extensions,
        content: '<p>Lazy</p>',
        immediatelyRender: false,
      } satisfies UseEditorOptions);

      constructor(owner: Owner, args: object) {
        super(owner, args);
        editor = this.editor;
        // usable without a view: state, commands, serialization
        assert.strictEqual(this.editor.getText(), 'Lazy');
      }

      <template>
        <EditorContent @editor={{this.editor}} class="lazy" />
      </template>
    }

    await render(<template><Host /></template>);

    assert.dom('.lazy .tiptap').hasText('Lazy');
    editor.commands.setContent('<p>Mounted</p>');
    assert.dom('.lazy .tiptap').hasText('Mounted');
  });

  test('the editor survives <EditorContent> unmounting and can render again', async function (this: RenderingTestContext, assert) {
    const editor = new Editor({ extensions, content: '<p>Persistent</p>' });

    class State {
      @tracked show = true;
    }

    const state = new State();

    await render(
      <template>
        {{#if state.show}}<EditorContent
            @editor={{editor}}
            class="first"
          />{{/if}}
        {{#unless state.show}}<EditorContent
            @editor={{editor}}
            class="second"
          />{{/unless}}
      </template>,
    );

    assert.dom('.first .tiptap').hasText('Persistent');

    state.show = false;
    await settled();

    assert.dom('.first').doesNotExist();
    assert.dom('.second .tiptap').hasText('Persistent');
    assert.false(editor.isDestroyed);

    await clearRender();
    editor.destroy();
  });

  test('<Tiptap> yields the editor and a bound Content component', async function (this: RenderingTestContext, assert) {
    const editor = new Editor({ extensions, content: '<p>Yielded</p>' });

    await render(
      <template>
        <Tiptap @editor={{editor}} as |tiptap|>
          <span class="same">{{if tiptap.editor "has editor"}}</span>
          <tiptap.Content class="content" />
        </Tiptap>
      </template>,
    );

    assert.dom('.same').hasText('has editor');
    assert.dom('.content .tiptap').hasText('Yielded');

    await clearRender();
    editor.destroy();
  });

  test('<EditorProvider> creates an editor and yields it to every block', async function (this: RenderingTestContext, assert) {
    const options = { extensions, content: '<p>Provided</p>' };

    await render(
      <template>
        <EditorProvider @options={{options}} class="provided">
          <:slotBefore as |editor|><span
              class="before"
            >{{editor.isEditable}}</span></:slotBefore>
          <:default as |editor|><span class="default">{{getText
                editor
              }}</span></:default>
          <:slotAfter><span class="after">after</span></:slotAfter>
        </EditorProvider>
      </template>,
    );

    assert.dom('.before').hasText('true');
    assert.dom('.provided .tiptap').hasText('Provided');
    assert.dom('.default').hasText('Provided');
    assert.dom('.after').hasText('after');
  });
});

module('Integration | reactivity', function (hooks) {
  setupRenderingTest(hooks);

  test('templates reading the autotracked editor update after transactions', async function (this: RenderingTestContext, assert) {
    const editor = new Editor({ extensions, content: '<p>Hello</p>' });

    class Toolbar extends Component {
      get isBold(): boolean {
        return editor.isActive('bold');
      }

      <template>
        <span class="bold">{{if this.isBold "bold" "normal"}}</span>
      </template>
    }

    await render(
      <template><Toolbar /><EditorContent @editor={{editor}} /></template>,
    );
    assert.dom('.bold').hasText('normal');

    editor.chain().selectAll().toggleBold().run();
    await settled();
    assert.dom('.bold').hasText('bold');

    await clearRender();
    editor.destroy();
  });

  test('useEditorState re-renders only when the selected value changes', async function (this: RenderingTestContext, assert) {
    const editor = new Editor({ extensions, content: '<p>Hello</p>' });
    let renders = 0;

    const countRender = (value: unknown) => {
      renders += 1;

      return value ? 'bold' : 'normal';
    };

    class Toolbar extends Component {
      state = useEditorState(this, {
        editor,
        selector: ({ editor: e }) => ({ isBold: e.isActive('bold') }),
      });

      <template>
        <span class="bold">{{countRender this.state.current.isBold}}</span>
      </template>
    }

    await render(
      <template><Toolbar /><EditorContent @editor={{editor}} /></template>,
    );
    assert.strictEqual(renders, 1);

    // typing doesn't change the selected value
    for (const char of 'abcdefghij') {
      editor.commands.insertContent(char);
      await settled();
    }

    assert.strictEqual(renders, 1, 'no re-render while typing');

    editor.chain().selectAll().toggleBold().run();
    await settled();

    assert.strictEqual(renders, 2);
    assert.dom('.bold').hasText('bold');

    await clearRender();
    editor.destroy();
  });

  test('useEditorState follows an editor passed as a function', async function (this: RenderingTestContext, assert) {
    const first = new Editor({ extensions, content: '<p>first</p>' });
    const second = new Editor({ extensions, content: '<p>second</p>' });

    class State {
      @tracked editor = first;
    }

    const state = new State();

    class Text extends Component {
      text = useEditorState(this, {
        editor: () => state.editor,
        selector: ({ editor: e }) => e.getText(),
      });

      <template>
        <span class="text">{{this.text.current}}</span>
      </template>
    }

    await render(<template><Text /></template>);
    assert.dom('.text').hasText('first');

    state.editor = second;
    await settled();
    assert.dom('.text').hasText('second');

    first.commands.setContent('<p>ignored</p>');
    second.commands.setContent('<p>followed</p>');
    await settled();
    assert.dom('.text').hasText('followed');

    first.destroy();
    second.destroy();
  });
});
