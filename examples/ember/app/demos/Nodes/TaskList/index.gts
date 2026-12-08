// Port of demos/src/Nodes/TaskList (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import { TaskItem, TaskList } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class TaskListDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      TaskList,
      TaskItem.configure({
        nested: true,
      }),
    ],
    content: `
        <ul data-type="taskList">
          <li data-type="taskItem" data-checked="true">A list item</li>
          <li data-type="taskItem" data-checked="false">And another one</li>
        </ul>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isTaskList: ctx.editor.isActive('taskList') ?? false,
      canSplitListItem: ctx.editor.can().splitListItem('taskItem') ?? false,
      canSinkListItem: ctx.editor.can().sinkListItem('taskItem') ?? false,
      canLiftListItem: ctx.editor.can().liftListItem('taskItem') ?? false,
    }),
  });

  get state() {
    return this.editorState.current;
  }

  toggleTaskList = () => this.editor.chain().focus().toggleTaskList().run();
  split = () => this.editor.chain().focus().splitListItem('taskItem').run();
  sink = () => this.editor.chain().focus().sinkListItem('taskItem').run();
  lift = () => this.editor.chain().focus().liftListItem('taskItem').run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.toggleTaskList}} class={{if this.state.isTaskList "is-active"}}>
          Toggle task list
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

    <p>Place the cursor before the text of the checked task, then press Enter.</p>
    <EditorContent @editor={{this.editor}} />
  </template>
}
