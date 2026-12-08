// Port of demos/src/Nodes/Table (tiptap v3.35.2).
import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import { Table, TableKit } from '@tiptap/extension-table';
import Text from '@tiptap/extension-text';
import { Gapcursor } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

const CustomTable = Table.extend({
  addAttributes() {
    return {
      ...this.parent?.(),
      noBorder: {
        default: false,
        parseHTML: (element) => element.hasAttribute('data-no-border'),
        renderHTML: (attributes) => (attributes['noBorder'] ? { 'data-no-border': 'true' } : {}),
      },
    };
  },
});

const commands = {
  insertTable: (e) => e.chain().focus().insertTable({ rows: 3, cols: 3, withHeaderRow: true }).run(),
  addColumnBefore: (e) => e.chain().focus().addColumnBefore().run(),
  addColumnAfter: (e) => e.chain().focus().addColumnAfter().run(),
  deleteColumn: (e) => e.chain().focus().deleteColumn().run(),
  addRowBefore: (e) => e.chain().focus().addRowBefore().run(),
  addRowAfter: (e) => e.chain().focus().addRowAfter().run(),
  deleteRow: (e) => e.chain().focus().deleteRow().run(),
  deleteTable: (e) => e.chain().focus().deleteTable().run(),
  removeTableBorders: (e) => e.chain().focus().updateAttributes('table', { noBorder: true }).run(),
  restoreTableBorders: (e) => e.chain().focus().updateAttributes('table', { noBorder: false }).run(),
  mergeCells: (e) => e.chain().focus().mergeCells().run(),
  splitCell: (e) => e.chain().focus().splitCell().run(),
  toggleHeaderColumn: (e) => e.chain().focus().toggleHeaderColumn().run(),
  toggleHeaderRow: (e) => e.chain().focus().toggleHeaderRow().run(),
  toggleHeaderCell: (e) => e.chain().focus().toggleHeaderCell().run(),
  mergeOrSplit: (e) => e.chain().focus().mergeOrSplit().run(),
  setCellAttribute: (e) => e.chain().focus().setCellAttribute('colspan', 2).run(),
  fixTables: (e) => e.chain().focus().fixTables().run(),
  goToNextCell: (e) => e.chain().focus().goToNextCell().run(),
  goToPreviousCell: (e) => e.chain().focus().goToPreviousCell().run(),
} satisfies Record<string, (editor: Editor) => boolean>;

export default class TableDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Gapcursor,
      CustomTable.configure({ resizable: true }),
      TableKit.configure({
        table: false,
      }),
    ],
    content: `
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
          </tbody>
        </table>
      `,
  });

  run = (name: keyof typeof commands) => commands[name](this.editor);

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" (fn this.run "insertTable")}}>Insert table</button>
        <button type="button" {{on "click" (fn this.run "addColumnBefore")}}>Add column before</button>
        <button type="button" {{on "click" (fn this.run "addColumnAfter")}}>Add column after</button>
        <button type="button" {{on "click" (fn this.run "deleteColumn")}}>Delete column</button>
        <button type="button" {{on "click" (fn this.run "addRowBefore")}}>Add row before</button>
        <button type="button" {{on "click" (fn this.run "addRowAfter")}}>Add row after</button>
        <button type="button" {{on "click" (fn this.run "deleteRow")}}>Delete row</button>
        <button type="button" {{on "click" (fn this.run "deleteTable")}}>Delete table</button>
        <button type="button" {{on "click" (fn this.run "removeTableBorders")}}>Remove table borders</button>
        <button type="button" {{on "click" (fn this.run "restoreTableBorders")}}>Restore table borders</button>
        <button type="button" {{on "click" (fn this.run "mergeCells")}}>Merge cells</button>
        <button type="button" {{on "click" (fn this.run "splitCell")}}>Split cell</button>
        <button type="button" {{on "click" (fn this.run "toggleHeaderColumn")}}>Toggle header column</button>
        <button type="button" {{on "click" (fn this.run "toggleHeaderRow")}}>Toggle header row</button>
        <button type="button" {{on "click" (fn this.run "toggleHeaderCell")}}>Toggle header cell</button>
        <button type="button" {{on "click" (fn this.run "mergeOrSplit")}}>Merge or split</button>
        <button type="button" {{on "click" (fn this.run "setCellAttribute")}}>Set cell attribute</button>
        <button type="button" {{on "click" (fn this.run "fixTables")}}>Fix tables</button>
        <button type="button" {{on "click" (fn this.run "goToNextCell")}}>Go to next cell</button>
        <button type="button" {{on "click" (fn this.run "goToPreviousCell")}}>Go to previous cell</button>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
