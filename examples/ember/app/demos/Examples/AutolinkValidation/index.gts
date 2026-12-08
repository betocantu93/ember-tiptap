// Port of demos/src/Examples/AutolinkValidation (tiptap v3.35.2).
import Component from '@glimmer/component';
import Link from '@tiptap/extension-link';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class AutolinkValidation extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      Link.configure({
        validate: (link) => /^https?:\/\//.test(link),
      }),
    ],
    content: `
      <p>Hey! Try to type in url with and without a http/s protocol. - Links without a protocol should not get auto linked</p>
    `,
    editorProps: {
      attributes: {
        spellcheck: 'false',
      },
    },
  });

  editorState = useEditorState(this, {
    editor: this.editor,
    selector: (ctx) => ({
      isLink: ctx.editor.isActive('link'),
    }),
  });

  get isLink(): boolean {
    return this.editorState.current.isLink;
  }

  setLink = () => {
    const previousUrl = this.editor.getAttributes('link')['href'] as string | undefined;
    const url = window.prompt('URL', previousUrl);

    // cancelled
    if (url === null) {
      return;
    }

    // empty
    if (url === '') {
      this.editor.chain().focus().extendMarkRange('link').unsetLink().run();

      return;
    }

    // update link
    this.editor.chain().focus().extendMarkRange('link').setLink({ href: url }).run();
  };

  unsetLink = () => {
    this.editor.chain().focus().unsetLink().run();
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.setLink}} class={{if this.isLink "is-active"}} data-testid="setLink">
          Set link
        </button>
        <button type="button" {{on "click" this.unsetLink}} disabled={{if this.isLink false true}} data-testid="unsetLink">
          Unset link
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
