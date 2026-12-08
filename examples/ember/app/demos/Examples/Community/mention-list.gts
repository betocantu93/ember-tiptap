import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import type { SuggestionKeyDownProps } from '@tiptap/suggestion';
import type { EmberRendererRefArgs } from 'ember-tiptap';

import './mention-list.scss';

export interface MentionListArgs extends EmberRendererRefArgs {
  items: string[];
  command: (attrs: { id: string }) => void;
}

/** Port of MentionList.jsx: `ref` exposes `onKeyDown`, like React's `useImperativeHandle`. */
export default class MentionList extends Component<{ Args: MentionListArgs }> {
  @tracked private index = 0;
  @tracked private indexFor: string[] | undefined;

  constructor(owner: Owner, args: MentionListArgs) {
    super(owner, args);
    this.args.ref?.(this);
  }

  // React resets the selection with `useEffect(() => setSelectedIndex(0), [props.items])`.
  get selectedIndex(): number {
    return this.indexFor === this.args.items ? this.index : 0;
  }

  set selectedIndex(value: number) {
    this.index = value;
    this.indexFor = this.args.items;
  }

  selectItem = (index: number) => {
    const item = this.args.items[index];

    if (item) {
      this.args.command({ id: item });
    }
  };

  upHandler() {
    const { length } = this.args.items;

    this.selectedIndex = (this.selectedIndex + length - 1) % length;
  }

  downHandler() {
    this.selectedIndex = (this.selectedIndex + 1) % this.args.items.length;
  }

  enterHandler() {
    this.selectItem(this.selectedIndex);
  }

  onKeyDown({ event }: SuggestionKeyDownProps): boolean {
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
  }

  isSelected = (index: number) => (index === this.selectedIndex ? 'is-selected' : '');

  <template>
    <div class="dropdown-menu">
      {{#each @items as |item index|}}
        <button type="button" class={{this.isSelected index}} {{on "click" (fn this.selectItem index)}}>
          {{item}}
        </button>
      {{else}}
        <div class="item">No result</div>
      {{/each}}
    </div>
  </template>
}
