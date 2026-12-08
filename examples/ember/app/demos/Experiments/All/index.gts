// Port of demos/src/Experiments/All (tiptap v3.35.2, Vue only upstream).
// The toolbar reads the editor directly (autotracked), like the Vue template.
import Component from '@glimmer/component';
import Blockquote from '@tiptap/extension-blockquote';
import Bold from '@tiptap/extension-bold';
import Code from '@tiptap/extension-code';
import CodeBlockLowlight from '@tiptap/extension-code-block-lowlight';
import Document from '@tiptap/extension-document';
import HardBreak from '@tiptap/extension-hard-break';
import Heading from '@tiptap/extension-heading';
import Highlight from '@tiptap/extension-highlight';
import HorizontalRule from '@tiptap/extension-horizontal-rule';
import Image from '@tiptap/extension-image';
import Italic from '@tiptap/extension-italic';
import Link from '@tiptap/extension-link';
import { BulletList, ListItem, OrderedList, TaskItem, TaskList } from '@tiptap/extension-list';
import Mention from '@tiptap/extension-mention';
import Paragraph from '@tiptap/extension-paragraph';
import Strike from '@tiptap/extension-strike';
import Subscript from '@tiptap/extension-subscript';
import Superscript from '@tiptap/extension-superscript';
import { TableKit } from '@tiptap/extension-table';
import Text from '@tiptap/extension-text';
import TextAlign from '@tiptap/extension-text-align';
import { Color, TextStyle } from '@tiptap/extension-text-style';
import Underline from '@tiptap/extension-underline';
import { Dropcursor, Gapcursor, Placeholder, UndoRedo } from '@tiptap/extensions';
import { EditorContent, useEditor, type Editor } from 'ember-tiptap';
import { all, createLowlight } from 'lowlight';

import './styles.scss';

const lowlight = createLowlight(all);

type Command = (editor: Editor) => void;

const commands = {
  bold: (e) => e.chain().focus().toggleBold().run(),
  italic: (e) => e.chain().focus().toggleItalic().run(),
  strike: (e) => e.chain().focus().toggleStrike().run(),
  code: (e) => e.chain().focus().toggleCode().run(),
  clearMarks: (e) => e.chain().focus().unsetAllMarks().run(),
  clearNodes: (e) => e.chain().focus().clearNodes().run(),
  paragraph: (e) => e.chain().focus().setParagraph().run(),
  h1: (e) => e.chain().focus().toggleHeading({ level: 1 }).run(),
  h2: (e) => e.chain().focus().toggleHeading({ level: 2 }).run(),
  h3: (e) => e.chain().focus().toggleHeading({ level: 3 }).run(),
  h4: (e) => e.chain().focus().toggleHeading({ level: 4 }).run(),
  h5: (e) => e.chain().focus().toggleHeading({ level: 5 }).run(),
  h6: (e) => e.chain().focus().toggleHeading({ level: 6 }).run(),
  bulletList: (e) => e.chain().focus().toggleBulletList().run(),
  orderedList: (e) => e.chain().focus().toggleOrderedList().run(),
  codeBlock: (e) => e.chain().focus().toggleCodeBlock().run(),
  blockquote: (e) => e.chain().focus().toggleBlockquote().run(),
  horizontalRule: (e) => e.chain().focus().setHorizontalRule().run(),
  hardBreak: (e) => e.chain().focus().setHardBreak().run(),
  undo: (e) => e.chain().focus().undo().run(),
  redo: (e) => e.chain().focus().redo().run(),
} satisfies Record<string, Command>;

const active = (editor: Editor, name: string, level?: number) =>
  editor.isActive(name, level === undefined ? {} : { level }) ? 'is-active' : '';

export default class All extends Component {
  editor = useEditor(this, {
    extensions: [
      Blockquote,
      Bold,
      BulletList,
      Code,
      CodeBlockLowlight.configure({
        lowlight,
      }),
      Document,
      Dropcursor,
      Gapcursor,
      HardBreak,
      Heading,
      UndoRedo,
      HorizontalRule,
      Italic,
      ListItem,
      OrderedList,
      Paragraph,
      Strike,
      Text,
      Underline,
      Superscript,
      Subscript,
      Link,
      Mention.configure({
        HTMLAttributes: {
          class: 'mention',
        },
      }),
      TableKit.configure({
        table: { resizable: true },
      }),
      Image,
      TaskList,
      TaskItem,
      Placeholder.configure({
        placeholder: 'This is a placeholder …',
        includeChildren: true,
      }),
      TextAlign.configure({
        types: ['heading', 'paragraph'],
      }),
      TextStyle,
      Color,
      Highlight.configure({ multicolor: true }),
    ],
    content: `
      <h2>
        Hi there,
      </h2>
      <p>
        this is a <em>basic</em> example of <strong>Tiptap</strong>. Sure, there are all kind of basic text styles you’d probably expect from a text editor. But wait until you see the lists:
      </p>
      <ul>
        <li>
          That's a bullet list with one …
        </li>
        <li>
          … or two list items.
        </li>
      </ul>
      <p>
        Isn't that great? And all of that is editable. But wait, there's more. Let's try a code block:
      </p>
      <pre><code class="language-javascript">for (var i=1; i <= 20; i++)
{
if (i % 15 == 0)
  console.log("FizzBuzz");
else if (i % 3 == 0)
  console.log("Fizz");
else if (i % 5 == 0)
  console.log("Buzz");
else
  console.log(i);
}</code></pre>
      <p>
        I know, I know, this is impressive. It's only the tip of the iceberg though. Give it a try and click a little bit around. Don’t forget to check the other examples too.
      </p>
      <blockquote>
        Wow, that's amazing. Good work, boy! 👏
        <br />
        — Mom
      </blockquote>
      <h2>Text align</h2>
      <p style="text-align: center">first paragraph</p>
      <p style="text-align: right">second paragraph</p>
      <h2>Color</h2>
      <p><span style="color: #958DF1">Oh, for some reason that's purple.</span></p>
      <h2>Highlight</h2>
      <p>This isn't highlighted.</s></p>
      <p><mark>But that one is.</mark></p>
      <p><mark style="background-color: red;">And this is highlighted too, but in a different color.</mark></p>
      <p><mark data-color="#ffa8a8">And this one has a data attribute.</mark></p>
      <h2>Task list</h2>
      <ul data-type="taskList">
        <li data-type="taskItem" data-checked="true">A list item</li>
        <li data-type="taskItem" data-checked="false">And another one</li>
      </ul>
      <p>Some text with a mention <span data-type="mention" data-id="Mention 1"></span> and another one <span data-type="mention" data-id="Mention 2"></span>. Great.</p>
      <table>
        <tbody>
          <tr>
            <th>Name</th>
            <th colspan="3">Description</th>
          </tr>
          <tr>
            <td>Cyndi Lauper</td>
            <td>Singer</td>
            <td>Songwriter</td>
            <td>Actress</td>
          </tr>
          <tr>
            <td>Marie Curie</td>
            <td>Scientist</td>
            <td>Chemist</td>
            <td>Physicist</td>
          </tr>
          <tr>
            <td>Indira Gandhi</td>
            <td>Prime minister</td>
            <td colspan="2">Politician</td>
          </tr>
        </tbody>
      </table>
      <p>This is a basic example of implementing images. Drag to re-order.</p>
      <img src="https://placehold.co/800x400" />
      <img src="https://placehold.co/800x400/6A00F5/white" />
    `,
  });

  run = (name: keyof typeof commands) => commands[name](this.editor);

  <template>
    <div class="container">
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" (fn this.run "bold")}} class={{active this.editor "bold"}}>Bold</button>
          <button type="button" {{on "click" (fn this.run "italic")}} class={{active this.editor "italic"}}>Italic</button>
          <button type="button" {{on "click" (fn this.run "strike")}} class={{active this.editor "strike"}}>Strike</button>
          <button type="button" {{on "click" (fn this.run "code")}} class={{active this.editor "code"}}>Code</button>
          <button type="button" {{on "click" (fn this.run "clearMarks")}}>Clear marks</button>
          <button type="button" {{on "click" (fn this.run "clearNodes")}}>Clear nodes</button>
          <button type="button" {{on "click" (fn this.run "paragraph")}} class={{active this.editor "paragraph"}}>Paragraph</button>
          <button type="button" {{on "click" (fn this.run "h1")}} class={{active this.editor "heading" 1}}>H1</button>
          <button type="button" {{on "click" (fn this.run "h2")}} class={{active this.editor "heading" 2}}>H2</button>
          <button type="button" {{on "click" (fn this.run "h3")}} class={{active this.editor "heading" 3}}>H3</button>
          <button type="button" {{on "click" (fn this.run "h4")}} class={{active this.editor "heading" 4}}>H4</button>
          <button type="button" {{on "click" (fn this.run "h5")}} class={{active this.editor "heading" 5}}>H5</button>
          <button type="button" {{on "click" (fn this.run "h6")}} class={{active this.editor "heading" 6}}>h6</button>
          <button type="button" {{on "click" (fn this.run "bulletList")}} class={{active this.editor "bulletList"}}>Bullet list</button>
          <button type="button" {{on "click" (fn this.run "orderedList")}} class={{active this.editor "orderedList"}}>Ordered list</button>
          <button type="button" {{on "click" (fn this.run "codeBlock")}} class={{active this.editor "codeBlock"}}>Code block</button>
          <button type="button" {{on "click" (fn this.run "blockquote")}} class={{active this.editor "blockquote"}}>Blockquote</button>
          <button type="button" {{on "click" (fn this.run "horizontalRule")}}>Horizontal rule</button>
          <button type="button" {{on "click" (fn this.run "hardBreak")}}>Hard break</button>
          <button type="button" {{on "click" (fn this.run "undo")}}>Undo</button>
          <button type="button" {{on "click" (fn this.run "redo")}}>Redo</button>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
