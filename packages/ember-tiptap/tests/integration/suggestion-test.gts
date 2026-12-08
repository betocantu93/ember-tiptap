import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Service, { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import type Owner from '@ember/owner';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  render,
  settled,
  waitFor,
  type RenderingTestContext,
} from '@ember/test-helpers';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Mention from '@tiptap/extension-mention';
import type {
  SuggestionKeyDownProps,
  SuggestionProps,
} from '@tiptap/suggestion';

import { Editor, EditorContent, EmberRenderer, useEditor } from '#src/index.ts';

class PeopleService extends Service {
  people = ['Lea Thompson', 'Cyndi Lauper', 'Tom Cruise', 'Madonna'];
}

interface ListArgs {
  items: string[];
  command: (props: { id: string }) => void;
  ref?: (value: unknown) => void;
}

// The suggestion list: exposes onKeyDown through @ref, like the React demo's useImperativeHandle.
class MentionList extends Component<{ Args: ListArgs }> {
  @service('people') declare people: PeopleService;
  @tracked selectedIndex = 0;

  constructor(owner: Owner, args: ListArgs) {
    super(owner, args);
    args.ref?.(this);
  }

  get count(): number {
    return this.people.people.length;
  }

  selectItem = (index: number) => {
    const item = this.args.items[index];

    if (item) {
      this.args.command({ id: item });
    }
  };

  onKeyDown = ({ event }: SuggestionKeyDownProps): boolean => {
    if (event.key === 'ArrowDown') {
      this.selectedIndex = (this.selectedIndex + 1) % this.args.items.length;

      return true;
    }

    if (event.key === 'Enter') {
      this.selectItem(this.selectedIndex);

      return true;
    }

    return false;
  };

  isSelected = (index: number) => index === this.selectedIndex;

  <template>
    <div class="dropdown-menu" data-known={{this.count}}>
      {{#each @items as |item index|}}
        <button
          type="button"
          class={{if (this.isSelected index) "is-selected"}}
          {{on "click" (fn this.selectItem index)}}
        >{{item}}</button>
      {{/each}}
    </div>
  </template>
}

module('Integration | suggestion', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.owner.register('service:people', PeopleService);
  });

  test('a Glimmer component renders the suggestion list, with services and keyboard handling', async function (this: RenderingTestContext, assert) {
    let editor!: Editor;
    let renderer: EmberRenderer<MentionList, ListArgs> | undefined;
    // Popups usually go to document.body; test helpers only look inside the test root.
    const popupRoot = this.element;

    class Host extends Component {
      editor = useEditor(this, {
        extensions: [
          Document,
          Paragraph,
          Text,
          Mention.configure({
            HTMLAttributes: { class: 'mention' },
            suggestion: {
              items: ({ query }) =>
                [
                  'Lea Thompson',
                  'Cyndi Lauper',
                  'Tom Cruise',
                  'Madonna',
                ].filter((item) =>
                  item.toLowerCase().startsWith(query.toLowerCase()),
                ),
              render: () => ({
                onStart: (props: SuggestionProps<string>) => {
                  renderer = new EmberRenderer<MentionList, ListArgs>(
                    MentionList,
                    {
                      editor: props.editor,
                      props: { items: props.items, command: props.command },
                    },
                  );
                  popupRoot.appendChild(renderer.element);
                },
                onUpdate: (props: SuggestionProps<string>) => {
                  renderer?.updateProps({
                    items: props.items,
                    command: props.command,
                  });
                },
                onKeyDown: (props: SuggestionKeyDownProps) => {
                  if (props.event.key === 'Escape') {
                    renderer?.destroy();

                    return true;
                  }

                  return renderer?.ref?.onKeyDown(props) ?? false;
                },
                onExit: () => {
                  renderer?.destroy();
                },
              }),
            },
          }),
        ],
        content: '<p></p>',
      });

      constructor(owner: Owner, args: object) {
        super(owner, args);
        editor = this.editor;
      }

      <template><EditorContent @editor={{this.editor}} /></template>
    }

    await render(<template><Host /></template>);

    editor.commands.focus();
    editor.commands.insertContent('@');
    await waitFor('.dropdown-menu');

    assert
      .dom('.dropdown-menu')
      .hasAttribute('data-known', '4', 'services work in the popup');
    assert.dom('.dropdown-menu button').exists({ count: 4 });

    editor.commands.insertContent('t');
    await settled();
    assert.dom('.dropdown-menu button').exists({ count: 1 });
    assert.dom('.dropdown-menu button').hasText('Tom Cruise');

    editor.commands.deleteRange({
      from: editor.state.selection.from - 1,
      to: editor.state.selection.from,
    });
    await settled();
    assert.dom('.dropdown-menu button').exists({ count: 4 });

    // keyboard: ArrowDown moves the selection, Enter picks it
    editor.view.dom.dispatchEvent(
      new KeyboardEvent('keydown', { key: 'ArrowDown', bubbles: true }),
    );
    await settled();
    assert.dom('.dropdown-menu button.is-selected').hasText('Cyndi Lauper');

    editor.view.dom.dispatchEvent(
      new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }),
    );
    await settled();

    assert.dom('.tiptap span.mention').hasAttribute('data-id', 'Cyndi Lauper');
    assert.dom('.dropdown-menu').doesNotExist('the popup is removed on exit');
    assert.true(renderer?.destroyed);

    // clicking an item also works
    editor.commands.insertContent('@ma');
    await waitFor('.dropdown-menu');
    await click('.dropdown-menu button');

    assert.dom('.tiptap span.mention[data-id="Madonna"]').exists();
  });
});
