import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { SuggestionKeyDownProps } from '@tiptap/suggestion';
import type { EmberRendererRefArgs } from 'ember-tiptap';

import './MentionList.scss';

export interface MentionListArgs extends EmberRendererRefArgs {
  items: string[];
  loading: boolean;
  command: (item: { id: string }) => void;
}

export default class MentionList extends Component<{ Args: MentionListArgs }> {
  // React's `useEffect(() => setSelectedIndex(0), [props.items])`: the index belongs to one items array.
  @tracked private selection: { items: unknown; index: number } = { items: undefined, index: 0 };

  constructor(owner: Owner, args: MentionListArgs) {
    super(owner, args);
    // React's useImperativeHandle(props.ref, …): `renderer.ref` is this component.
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
      this.args.command({ id: item });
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

  <template>
    <div class="dropdown-menu">
      {{#if @loading}}
        <div class="item loading">
          <span class="loading-dot"></span>
          Loading…
        </div>
      {{else if @items.length}}
        {{#each @items as |item index|}}
          <button type="button" class={{if (eq index this.selectedIndex) "is-selected"}} {{on "click" (fn this.selectItem index)}}>
            {{item}}
          </button>
        {{/each}}
      {{else}}
        <div class="item">No result</div>
      {{/if}}
    </div>
  </template>
}
