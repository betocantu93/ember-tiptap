// Port of demos/src/Experiments/OnUpdateRerender (tiptap v3.35.2).
// The point of the demo: the editor's `onUpdate` always sees the parent's current count after a
// re-render. Here the child forwards to its `@onUpdate` arg, which reads the latest tracked value.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, type EditorEvents } from 'ember-tiptap';

import './styles.scss';

type OnUpdate = (props: EditorEvents['update']) => void;

class TiptapComponent extends Component<{ Args: { onUpdate: OnUpdate } }> {
  editor = useEditor(this, {
    extensions: [Document, Paragraph, Text],
    content: `
      <p>
        This is a radically reduced version of Tiptap. It has support for a document, with paragraphs and text. That’s it. It’s probably too much for real minimalists though.
      </p>
      <p>
        The paragraph extension is not really required, but you need at least one node. Sure, that node can be something different.
      </p>
    `,
    onUpdate: (props) => this.args.onUpdate(props),
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}

export default class OnUpdateRerender extends Component {
  @tracked index = 0;

  inc = () => {
    this.index = this.index + 1;
  };

  handleUpdate: OnUpdate = ({ editor: currentEditor }) => {
    console.log(this.index, 'onUpdate', currentEditor.getHTML()); // oxlint-disable-line no-console
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.inc}}>INC</button> = {{this.index}}
      </div>
    </div>
    <TiptapComponent @onUpdate={{this.handleUpdate}} />
  </template>
}
