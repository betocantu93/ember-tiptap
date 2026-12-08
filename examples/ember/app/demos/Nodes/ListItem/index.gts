// Port of demos/src/Nodes/ListItem (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import { BulletList, ListItem, OrderedList } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class ListItemDemo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, BulletList, OrderedList, ListItem],
    content: `
        <p>
          I like lists. Let’s add one:
        </p>
        <ul>
          <li>This is a bullet list.</li>
          <li>And it has three list items.</li>
          <li>Here is the third one.</li>
        </ul>
        <p>
          Do you want to see one more? I bet! Here is another one:
        </p>
        <ol>
          <li>That’s a different list, actually it’s an ordered list.</li>
          <li>It also has three list items.</li>
          <li>And all of them are numbered.</li>
        </ol>
        <p>
          Lists would be nothing without list items.
        </p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
      isOrderedList: ctx.editor.isActive('orderedList') ?? false,
      canSplitListItem: ctx.editor.can().splitListItem('listItem') ?? false,
      canSinkListItem: ctx.editor.can().sinkListItem('listItem') ?? false,
      canLiftListItem: ctx.editor.can().liftListItem('listItem') ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggleBulletList = () => this.editor.chain().focus().toggleBulletList().run();
  toggleOrderedList = () => this.editor.chain().focus().toggleOrderedList().run();
  split = () => this.editor.chain().focus().splitListItem('listItem').run();
  sink = () => this.editor.chain().focus().sinkListItem('listItem').run();
  lift = () => this.editor.chain().focus().liftListItem('listItem').run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggleBulletList}} class={{if this.state.isBulletList "is-active"}}>
          Toggle bullet list
        </button>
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
