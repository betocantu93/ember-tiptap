import Component from '@glimmer/component';
import type { TOC } from '@ember/component/template-only';
import { htmlSafe } from '@ember/template';
import type { TableOfContentData, TableOfContentDataItem } from '@tiptap/extension-table-of-contents';
import { TextSelection } from '@tiptap/pm/state';
import type { Editor } from 'ember-tiptap';

const itemClass = (item: TableOfContentDataItem) =>
  `${item.isActive && !item.isScrolledOver ? 'is-active' : ''} ${item.isScrolledOver ? 'is-scrolled-over' : ''}`;

const levelStyle = (item: TableOfContentDataItem) => htmlSafe(`--level: ${item.level}`);

const ToCItem = <template>
  <div class={{itemClass @item}} style={{levelStyle @item}}>
    <a href="#{{@item.id}}" {{on "click" (fn @onItemClick @item.id)}} data-item-index={{@item.itemIndex}}>
      {{@item.textContent}}
    </a>
  </div>
</template> satisfies TOC<{
  Args: { item: TableOfContentDataItem; onItemClick: (id: string, event: MouseEvent) => void };
}>;

const ToCEmptyState = <template>
  <div class="empty-state">
    <p>Start editing your document to see the outline.</p>
  </div>
</template>;

export default class ToC extends Component<{ Args: { items: TableOfContentData; editor: Editor } }> {
  onItemClick = (id: string, event: MouseEvent) => {
    event.preventDefault();

    const { editor } = this.args;
    const element = editor.view.dom.querySelector(`[data-toc-id="${id}"`);

    if (!element) {
      return;
    }

    const pos = editor.view.posAtDOM(element, 0);

    // set focus
    const tr = editor.view.state.tr;

    tr.setSelection(new TextSelection(tr.doc.resolve(pos)));

    editor.view.dispatch(tr);

    editor.view.focus();

    if (history.pushState) {
      history.pushState(null, '', `#${id}`);
    }

    window.scrollTo({
      top: element.getBoundingClientRect().top + window.scrollY,
      behavior: 'smooth',
    });
  };

  <template>
    {{#each @items key="id" as |item|}}
      <ToCItem @item={{item}} @onItemClick={{this.onItemClick}} />
    {{else}}
      <ToCEmptyState />
    {{/each}}
  </template>
}
