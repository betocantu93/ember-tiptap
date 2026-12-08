import Component from '@glimmer/component';
import Bold from '@tiptap/extension-bold';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Placeholder } from '@tiptap/extensions';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';
import { BubbleMenu, FloatingMenu } from 'ember-tiptap/menus';
import type * as Y from 'yjs';

export default class PeerEditor extends Component<{ Args: { document: Y.Doc } }> {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Heading,
      Bold,
      Collaboration.configure({
        document: this.args.document,
      }),
      Placeholder.configure({
        placeholder: 'Write something … It’ll be shared with everyone else looking at this example.',
      }),
    ],
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
    }),
  });

  toggleBold = () => this.editor.chain().focus().toggleBold().run();

  toggleHeading = () => this.editor.chain().focus().toggleHeading({ level: 1 }).run();

  <template>
    <BubbleMenu @editor={{this.editor}}>
      <div class="bubble-menu">
        <button
          type="button"
          {{on "click" this.toggleBold}}
          class={{if this.editorState.current.isBold "is-active"}}
        >
          Bold
        </button>
      </div>
    </BubbleMenu>
    <FloatingMenu @editor={{this.editor}}>
      <div class="floating-menu">
        <button
          type="button"
          {{on "click" this.toggleHeading}}
          class={{if this.editorState.current.isHeading1 "is-active"}}
        >
          H1
        </button>
      </div>
    </FloatingMenu>
    <EditorContent @editor={{this.editor}} />
  </template>
}
