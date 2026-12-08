import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { SuggestionKeyDownProps } from '@tiptap/suggestion';
import type { EmberRendererRefArgs } from 'ember-tiptap';

import type { CommandItem } from './commands.ts';
import './commands-list.scss';

export interface CommandsListArgs extends EmberRendererRefArgs {
  items: CommandItem[];
  command: (item: CommandItem) => void;
}

export default class CommandsList extends Component<{ Args: CommandsListArgs }> {
  // Vue's `watch: { items() { this.selectedIndex = 0 } }`: the index belongs to one items array.
  @tracked private selection: { items: unknown; index: number } = { items: undefined, index: 0 };

  constructor(owner: Owner, args: CommandsListArgs) {
    super(owner, args);
    // Exposes `onKeyDown` as `renderer.ref` (Vue's `component.ref`).
    this.args.ref?.(this);
  }

  get selectedIndex() {
    return this.selection.items === this.args.items ? this.selection.index : 0;
  }

  set selectedIndex(index: number) {
    this.selection = { items: this.args.items, index };
  }

  onKeyDown = ({ event }: SuggestionKeyDownProps) => {
    if (event.key === 'ArrowUp') {
      this.upHandler();
      return true;
    }

    if (event.key === 'ArrowDown') {
      this.downHandler();
      return true;
    }

    if (event.key === 'Enter') {
      this.enterHandler();
      return true;
    }

    return false;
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

  selectItem = (index: number) => {
    const item = this.args.items[index];

    if (item) {
      this.args.command(item);
    }
  };

  <template>
    <div class="dropdown-menu">
      {{#if @items.length}}
        {{#each @items as |item index|}}
          <button
            type="button"
            class={{if (eq index this.selectedIndex) "is-selected"}}
            {{on "click" (fn this.selectItem index)}}
          >
            {{item.title}}
          </button>
        {{/each}}
      {{else}}
        <div class="item">No result</div>
      {{/if}}
    </div>
  </template>
}
