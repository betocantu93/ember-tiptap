// Port of demos/src/Extensions/UndoRedo (tiptap v3.35.2).
import Component from '@glimmer/component';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { UndoRedo as UndoRedoExtension } from '@tiptap/extensions';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class UndoRedo extends Component {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text, UndoRedoExtension],
    content: `
        <p>
          With the UndoRedo extension the Editor will keep track of your changes. And if you think you made a mistake, you can redo your changes. Try it out, change the content and hit the undo button!
        </p>
        <p>
          And yes, you can also use a keyboard shortcut to undo changes (Control/Cmd Z) or redo changes (Control/Cmd Shift Z).
        </p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      canUndo: ctx.editor.can().chain().focus().undo().run(),
      canRedo: ctx.editor.can().chain().focus().redo().run(),
    }),
  });

  undo = () => this.editor.chain().focus().undo().run();
  redo = () => this.editor.chain().focus().redo().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.undo}} disabled={{if this.editorState.current.canUndo false true}}>
          Undo
        </button>
        <button type="button" {{on "click" this.redo}} disabled={{if this.editorState.current.canRedo false true}}>
          Redo
        </button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
