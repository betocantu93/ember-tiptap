import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { SuggestionKeyDownProps } from '@tiptap/suggestion';
import type { EmojiItem } from '@tiptap/extension-emoji';
import type { EmberRendererRefArgs } from 'ember-tiptap';

import './EmojiList.scss';

export interface EmojiListArgs extends EmberRendererRefArgs {
  items: EmojiItem[];
  command: (item: { name: string }) => void;
}

export default class EmojiList extends Component<{ Args: EmojiListArgs }> {
  // React's `useEffect(() => setSelectedIndex(0), [props.items])`: the index belongs to one items array.
  @tracked private selection: { items: unknown; index: number } = { items: undefined, index: 0 };

  constructor(owner: Owner, args: EmojiListArgs) {
    super(owner, args);
    // React's useImperativeHandle: `renderer.ref` is this component.
    this.args.ref?.(this);
  }

  get selectedIndex() {
    return this.selection.items === this.args.items ? this.selection.index : 0;
  }

  set selectedIndex(index: number) {
    this.selection = { items: this.args.items, index };
  }

  selectItem = (index: number) => {
    const item = this.args.items[index];

    if (item) {
      this.args.command({ name: item.name });
    }
  };

  upHandler() {
    this.selectedIndex = (this.selectedIndex + this.args.items.length - 1) % this.args.items.length;
  }

  downHandler() {
    this.selectedIndex = (this.selectedIndex + 1) % this.args.items.length;
  }

  enterHandler() {
    this.selectItem(this.selectedIndex);
  }

  onKeyDown = (x: SuggestionKeyDownProps) => {
    if (x.event.key === 'ArrowUp') {
      this.upHandler();
      return true;
    }

    if (x.event.key === 'ArrowDown') {
      this.downHandler();
      return true;
    }

    if (x.event.key === 'Enter') {
      this.enterHandler();
      return true;
    }

    return false;
  };

  <template>
    <div class="dropdown-menu">
      {{#each @items as |item index|}}
        <button type="button" class={{if (eq index this.selectedIndex) "is-selected"}} {{on "click" (fn this.selectItem index)}}>
          {{#if item.fallbackImage}}<img src={{item.fallbackImage}} align="absmiddle" />{{else}}{{item.emoji}}{{/if}}:
          {{item.name}}:
        </button>
      {{/each}}
    </div>
  </template>
}
