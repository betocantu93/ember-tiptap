// Port of demos/src/Experiments/MultipleEditors (tiptap v3.35.2, Vue only upstream).
// Vue's `json` computed becomes a getter that reads the editors (autotracked), so the output
// updates after each change.
import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import Bold from '@tiptap/extension-bold';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import { TaskItem, TaskList } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Dropcursor } from '@tiptap/extensions';
import { yDocToProsemirrorJSON } from '@tiptap/y-tiptap';
import { EditorContent, useEditor } from 'ember-tiptap';
import * as Y from 'yjs';

import './styles.scss';

const HeadingDocument = Document.extend({
  content: 'heading',
});

const TaskListDocument = Document.extend({
  content: 'taskList',
});

const CustomTaskItem = TaskItem.extend({
  content: 'text*',
});

export default class MultipleEditors extends Component {
  ydoc = new Y.Doc();

  title = useEditor(this, {
    extensions: [
      HeadingDocument,
      Heading.configure({
        levels: [2],
      }),
      Text,
      Bold,
      Dropcursor,
      Collaboration.configure({
        document: this.ydoc,
        field: 'title',
      }),
    ],
    content: '<h2>No matter what you do, this will be a single heading.</h2>',
  });

  tasks = useEditor(this, {
    extensions: [
      TaskListDocument,
      Paragraph,
      Text,
      Bold,
      Dropcursor,
      TaskList,
      CustomTaskItem,
      Collaboration.configure({
        document: this.ydoc,
        field: 'tasks',
      }),
    ],
    content: `
      <ul data-type="taskList">
        <li data-type="taskItem" data-checked="true">And this</li>
        <li data-type="taskItem" data-checked="false">is a task list</li>
        <li data-type="taskItem" data-checked="false">and only a task list.</li>
      </ul>
    `,
  });

  description = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Bold,
      Dropcursor,
      Collaboration.configure({
        document: this.ydoc,
        field: 'description',
      }),
    ],
    content: `
      <p>
        <strong>Lengthy text</strong>
      </p>
      <p>
        This can be lengthy text.
      </p>
    `,
  });

  constructor(owner: Owner, args: object) {
    super(owner, args);
    registerDestructor(this, () => this.ydoc.destroy());
  }

  get json() {
    // Consume the editors' state so this re-runs after each change to the shared Y.Doc.
    void [this.title.state, this.tasks.state, this.description.state];

    return JSON.stringify(
      {
        title: yDocToProsemirrorJSON(this.ydoc, 'title'),
        tasks: yDocToProsemirrorJSON(this.ydoc, 'tasks'),
        description: yDocToProsemirrorJSON(this.ydoc, 'description'),
      },
      null,
      2,
    );
  }

  <template>
    <div class="container">
      <div class="multi-editor-group">
        <div class="form">
          <label class="label-large">Title</label>
          <div class="form__item">
            <EditorContent @editor={{this.title}} />
          </div>
        </div>
        <div class="form">
          <label class="label-large">Tasks</label>
          <div class="form__item">
            <EditorContent @editor={{this.tasks}} />
          </div>
        </div>
        <div class="form">
          <label class="label-large">Description</label>
          <div class="form__item">
            <EditorContent @editor={{this.description}} />
          </div>
        </div>
      </div>
    </div>

    <div class="output-group">
      <label>JSON</label>
      <code>{{this.json}}</code>
    </div>
  </template>
}
