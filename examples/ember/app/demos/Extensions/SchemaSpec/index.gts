// Port of demos/src/Extensions/SchemaSpec (tiptap v3.35.2).
import Component from '@glimmer/component';
import Bold from '@tiptap/extension-bold';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import type { SchemaSpec as ProseMirrorSchemaSpec } from '@tiptap/pm/model';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import { CustomNode } from './custom-node.ts';

const schemaSpec: ProseMirrorSchemaSpec = {
  nodes: {
    doc: { content: 'block+' },
    text: { group: 'inline' },
    paragraph: {
      group: 'block',
      content: 'inline*',
      marks: 'bold',
      attrs: { tone: { default: 'newsletter', validate: 'string' } },
    },
    customNode: {
      group: 'block',
      atom: true,
      attrs: { highlighted: { default: false, validate: 'boolean' } },
    },
  },
  marks: { bold: {} },
};

const LocalParagraph = Paragraph.extend({
  marks: '',
  addAttributes() {
    return {
      tone: {
        default: 'local',
        parseHTML: (element) => element.getAttribute('data-tone'),
        renderHTML: (attributes) => ({ 'data-tone': attributes['tone'] as string }),
      },
    };
  },
});

export default class SchemaSpec extends Component {
  editor = useEditor(this, {
    extensions: [Document, Text, LocalParagraph, Bold, CustomNode],
    schemaSpec,
    content: '<p>Edit this newsletter.</p><aside data-type="custom-node"></aside>',
  });

  state = useEditorState(this, {
    editor: () => this.editor,
    selector: ({ editor: current }) => ({
      bold: current.isActive('bold') ?? false,
      json: current.getJSON(),
    }),
  });

  get json(): string {
    return JSON.stringify(this.state.current?.json, null, 2);
  }

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  reloadHtml = () => this.editor.commands.setContent(this.editor.getHTML());
  reloadJson = () => this.editor.commands.setContent(this.editor.getJSON());

  <template>
    <div class="control-group">
      <p>
        The schema spec sets the tone to "newsletter" and allows bold text. Local extensions
        render the content.
      </p>
      <p>
        CustomNode defines only HTML parsing, rendering and a click plugin. Its group, atom flag
        and highlighted attribute come from the schema spec. Click the custom node to toggle its
        highlighted attribute.
      </p>
      <div class="button-group">
        <button
          type="button"
          class={{if this.state.current.bold "is-active"}}
          {{on "click" this.toggleBold}}
        >
          Bold
        </button>
        <button type="button" {{on "click" this.reloadHtml}}>
          Reload HTML
        </button>
        <button type="button" {{on "click" this.reloadJson}}>
          Reload JSON
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
    <div class="output-group">
      <pre data-testid="json-output">{{this.json}}</pre>
    </div>
  </template>
}
