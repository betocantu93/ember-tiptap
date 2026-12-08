// Port of demos/src/Nodes/OrderedList (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import { ListItem, OrderedList } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class OrderedListDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, OrderedList, ListItem],
    content: `
        <ol>
          <li>A list item</li>
          <li>And another one</li>
        </ol>

        <ol start="5">
          <li>This item starts at 5</li>
          <li>And another one</li>
        </ol>

        <ol type="a">
          <li>Lowercase alphabetical list</li>
          <li>Second item</li>
        </ol>

        <ol type="I">
          <li>Uppercase roman numerals</li>
          <li>Second item</li>
        </ol>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isOrderedList: ctx.editor.isActive('orderedList') ?? false,
      canSplitListItem: ctx.editor.can().splitListItem('listItem') ?? false,
      canSinkListItem: ctx.editor.can().sinkListItem('listItem') ?? false,
      canLiftListItem: ctx.editor.can().liftListItem('listItem') ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggleOrderedList = () => this.editor.chain().focus().toggleOrderedList().run();
  split = () => this.editor.chain().focus().splitListItem('listItem').run();
  sink = () => this.editor.chain().focus().sinkListItem('listItem').run();
  lift = () => this.editor.chain().focus().liftListItem('listItem').run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggleOrderedList}} class={{if this.state.isOrderedList "is-active"}}>
          Toggle ordered list
        </button>
        <button type="button" {{on "click" this.split}} disabled={{if this.state.canSplitListItem false true}}>
          Split list item
        </button>
        <button type="button" {{on "click" this.sink}} disabled={{if this.state.canSinkListItem false true}}>
          Sink list item
        </button>
        <button type="button" {{on "click" this.lift}} disabled={{if this.state.canLiftListItem false true}}>
          Lift list item
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
