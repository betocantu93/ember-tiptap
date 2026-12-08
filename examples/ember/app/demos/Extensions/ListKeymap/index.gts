// Port of demos/src/Extensions/ListKeymap (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import { BulletList, ListItem, ListKeymap as ListKeymapExtension } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class ListKeymap extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, BulletList, ListItem, ListKeymapExtension],
    content: `
        <ul>
          <li>A list item</li>
          <li>And another one</li>
        </ul>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
      canSplitListItem: ctx.editor.can().splitListItem('listItem') ?? false,
      canSinkListItem: ctx.editor.can().sinkListItem('listItem') ?? false,
      canLiftListItem: ctx.editor.can().liftListItem('listItem') ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggleBulletList = () => this.editor.chain().focus().toggleBulletList().run();
  split = () => this.editor.chain().focus().splitListItem('listItem').run();
  sink = () => this.editor.chain().focus().sinkListItem('listItem').run();
  lift = () => this.editor.chain().focus().liftListItem('listItem').run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggleBulletList}} class={{if this.state.isBulletList "is-active"}}>
          Toggle bullet list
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
