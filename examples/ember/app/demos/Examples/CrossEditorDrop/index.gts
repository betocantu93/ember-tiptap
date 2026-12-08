// Port of demos/src/Examples/CrossEditorDrop (tiptap v3.35.2).
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, Mark, markPasteRule, useEditor } from 'ember-tiptap';

const PasteMark = Mark.create({
  name: 'pasteMark',
  addPasteRules() {
    return [markPasteRule({ find: /==(.*?)==/g, type: this.type })];
  },
});

const extensions = [StarterKit, PasteMark];

export default class CrossEditorDrop extends Component {
  source = useEditor(this, {
    extensions,
    content: '<p>Select and drag this text into the other editor.</p>',
  });

  target = useEditor(this, { extensions, content: '<p>Drop the text here.</p>' });

  <template>
    <div>
      <p>Select text in the first editor and drag it into the second editor.</p>
      <EditorContent @editor={{this.source}} />
      <EditorContent @editor={{this.target}} />
    </div>
  </template>
}
