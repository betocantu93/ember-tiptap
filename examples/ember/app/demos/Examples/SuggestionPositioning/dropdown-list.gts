import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import type { SuggestionKeyDownProps } from '@tiptap/suggestion';
import type { EmberRendererRefArgs } from 'ember-tiptap';

export interface Item {
  id: string;
  label: string;
}

export interface DropdownListArgs extends EmberRendererRefArgs {
  items: Item[];
  command: (item: Item) => void;
}

const preventDefault = (event: Event) => event.preventDefault();

/** Port of DropdownList.jsx: `ref` exposes `onKeyDown`, like React's `useImperativeHandle`. */
export default class DropdownList extends Component<{ Args: DropdownListArgs }> {
  @tracked private index = 0;
  @tracked private indexFor: Item[] | undefined;

  constructor(owner: Owner, args: DropdownListArgs) {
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

  get isEmpty() {
    return this.args.items.length === 0;
  }

  selectItem = (index: number) => {
    const item = this.args.items[index];

    if (item) {
      this.args.command(item);
    }
  };

  onKeyDown({ event }: SuggestionKeyDownProps): boolean {
    const { length } = this.args.items;

    if (event.key === 'ArrowUp') {
      this.selectedIndex = (this.selectedIndex + length - 1) % length;
      return true;
    }

    if (event.key === 'ArrowDown') {
      this.selectedIndex = (this.selectedIndex + 1) % length;
      return true;
    }

    if (event.key === 'Enter') {
      this.selectItem(this.selectedIndex);
      return true;
    }

    return false;
  }

  isSelected = (index: number) => (index === this.selectedIndex ? 'is-selected' : '');

  <template>
    <div class="dropdown-menu">
      {{#if this.isEmpty}}<div>No items found</div>{{/if}}
      {{#each @items key="id" as |item index|}}
        <button
          type="button"
          class={{this.isSelected index}}
          {{on "mousedown" preventDefault}}
          {{on "click" (fn this.selectItem index)}}
        >
          {{item.label}}
        </button>
      {{/each}}
    </div>
  </template>
}
