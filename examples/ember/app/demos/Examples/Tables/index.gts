// Port of demos/src/Examples/Tables (tiptap v3.35.2).
import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import { TableCell, TableKit } from '@tiptap/extension-table';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, type EditorStateSnapshot, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

const CustomTableCell = TableCell.extend({
  addAttributes() {
    return {
      // extend the existing attributes …
      ...this.parent?.(),

      // and add a new one …
      backgroundColor: {
        default: null,
        parseHTML: (element) => element.getAttribute('data-background-color'),
        renderHTML: (attributes) => {
          return {
            'data-background-color': attributes['backgroundColor'] as string | null,
            style: `background-color: ${attributes['backgroundColor']}`,
          };
        },
      },
    };
  },
});

export const tableHTML = `
  <table style="width:100%">
    <tr>
      <th>Firstname</th>
      <th>Lastname</th>
      <th>Age</th>
    </tr>
    <tr>
      <td>Jill</td>
      <td>Smith</td>
      <td>50</td>
    </tr>
    <tr>
      <td>Eve</td>
      <td>Jackson</td>
      <td>94</td>
    </tr>
    <tr>
      <td>John</td>
      <td>Doe</td>
      <td>80</td>
    </tr>
  </table>
`;

const menuBarStateSelector = (ctx: EditorStateSnapshot<Editor>) => ({
  canAddColumnBefore: ctx.editor.can().addColumnBefore() ?? false,
  canAddColumnAfter: ctx.editor.can().addColumnAfter() ?? false,
  canDeleteColumn: ctx.editor.can().deleteColumn() ?? false,
  canAddRowBefore: ctx.editor.can().addRowBefore() ?? false,
  canAddRowAfter: ctx.editor.can().addRowAfter() ?? false,
  canDeleteRow: ctx.editor.can().deleteRow() ?? false,
  canDeleteTable: ctx.editor.can().deleteTable() ?? false,
  canMergeCells: ctx.editor.can().mergeCells() ?? false,
  canSplitCell: ctx.editor.can().splitCell() ?? false,
  canToggleHeaderColumn: ctx.editor.can().toggleHeaderColumn() ?? false,
  canToggleHeaderRow: ctx.editor.can().toggleHeaderRow() ?? false,
  canToggleHeaderCell: ctx.editor.can().toggleHeaderCell() ?? false,
  canMergeOrSplit: ctx.editor.can().mergeOrSplit() ?? false,
  canSetCellAttribute: ctx.editor.can().setCellAttribute('backgroundColor', '#FAF594') ?? false,
  canFixTables: ctx.editor.can().fixTables() ?? false,
  canGoToNextCell: ctx.editor.can().goToNextCell() ?? false,
  canGoToPreviousCell: ctx.editor.can().goToPreviousCell() ?? false,
});

type Command = (editor: Editor) => void;

const commands = {
  insertTable: (e) => e.chain().focus().insertTable({ rows: 3, cols: 3, withHeaderRow: true }).run(),
  insertHTMLTable: (e) =>
    e
      .chain()
      .focus()
      .insertContent(tableHTML, {
        parseOptions: {
          preserveWhitespace: false,
        },
      })
      .run(),
  addColumnBefore: (e) => e.chain().focus().addColumnBefore().run(),
  addColumnAfter: (e) => e.chain().focus().addColumnAfter().run(),
  deleteColumn: (e) => e.chain().focus().deleteColumn().run(),
  addRowBefore: (e) => e.chain().focus().addRowBefore().run(),
  addRowAfter: (e) => e.chain().focus().addRowAfter().run(),
  deleteRow: (e) => e.chain().focus().deleteRow().run(),
  deleteTable: (e) => e.chain().focus().deleteTable().run(),
  mergeCells: (e) => e.chain().focus().mergeCells().run(),
  splitCell: (e) => e.chain().focus().splitCell().run(),
  toggleHeaderColumn: (e) => e.chain().focus().toggleHeaderColumn().run(),
  toggleHeaderRow: (e) => e.chain().focus().toggleHeaderRow().run(),
  toggleHeaderCell: (e) => e.chain().focus().toggleHeaderCell().run(),
  mergeOrSplit: (e) => e.chain().focus().mergeOrSplit().run(),
  setCellAttribute: (e) => e.chain().focus().setCellAttribute('backgroundColor', '#FAF594').run(),
  fixTables: (e) => e.chain().focus().fixTables().run(),
  goToNextCell: (e) => e.chain().focus().goToNextCell().run(),
  goToPreviousCell: (e) => e.chain().focus().goToPreviousCell().run(),
} satisfies Record<string, Command>;

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: menuBarStateSelector,
  });

  get state() {
    return this.editorState.current;
  }

  run = (name: keyof typeof commands) => commands[name](this.args.editor);

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" (fn this.run "insertTable")}}>
          Insert table
        </button>
        <button type="button" {{on "click" (fn this.run "insertHTMLTable")}}>
          Insert HTML table
        </button>
        <button type="button" {{on "click" (fn this.run "addColumnBefore")}} disabled={{if this.state.canAddColumnBefore false true}}>
          Add column before
        </button>
        <button type="button" {{on "click" (fn this.run "addColumnAfter")}} disabled={{if this.state.canAddColumnAfter false true}}>
          Add column after
        </button>
        <button type="button" {{on "click" (fn this.run "deleteColumn")}} disabled={{if this.state.canDeleteColumn false true}}>
          Delete column
        </button>
        <button type="button" {{on "click" (fn this.run "addRowBefore")}} disabled={{if this.state.canAddRowBefore false true}}>
          Add row before
        </button>
        <button type="button" {{on "click" (fn this.run "addRowAfter")}} disabled={{if this.state.canAddRowAfter false true}}>
          Add row after
        </button>
        <button type="button" {{on "click" (fn this.run "deleteRow")}} disabled={{if this.state.canDeleteRow false true}}>
          Delete row
        </button>
        <button type="button" {{on "click" (fn this.run "deleteTable")}} disabled={{if this.state.canDeleteTable false true}}>
          Delete table
        </button>
        <button type="button" {{on "click" (fn this.run "mergeCells")}} disabled={{if this.state.canMergeCells false true}}>
          Merge cells
        </button>
        <button type="button" {{on "click" (fn this.run "splitCell")}} disabled={{if this.state.canSplitCell false true}}>
          Split cell
        </button>
        <button type="button" {{on "click" (fn this.run "toggleHeaderColumn")}} disabled={{if this.state.canToggleHeaderColumn false true}}>
          Toggle header column
        </button>
        <button type="button" {{on "click" (fn this.run "toggleHeaderRow")}} disabled={{if this.state.canToggleHeaderRow false true}}>
          Toggle header row
        </button>
        <button type="button" {{on "click" (fn this.run "toggleHeaderCell")}} disabled={{if this.state.canToggleHeaderCell false true}}>
          Toggle header cell
        </button>
        <button type="button" {{on "click" (fn this.run "mergeOrSplit")}} disabled={{if this.state.canMergeOrSplit false true}}>
          Merge or split
        </button>
        <button type="button" {{on "click" (fn this.run "setCellAttribute")}} disabled={{if this.state.canSetCellAttribute false true}}>
          Set cell attribute
        </button>
        <button type="button" {{on "click" (fn this.run "fixTables")}} disabled={{if this.state.canFixTables false true}}>
          Fix tables
        </button>
        <button type="button" {{on "click" (fn this.run "goToNextCell")}} disabled={{if this.state.canGoToNextCell false true}}>
          Go to next cell
        </button>
        <button type="button" {{on "click" (fn this.run "goToPreviousCell")}} disabled={{if this.state.canGoToPreviousCell false true}}>
          Go to previous cell
        </button>
      </div>
    </div>
  </template>
}

export default class Tables extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      TableKit.configure({
        table: { resizable: true },
        tableCell: false,
      }),
      // Default TableCell
      // TableCell,
      // Custom TableCell with backgroundColor attribute
      CustomTableCell,
    ],
    content: `
      <h3>
        Have you seen our tables? They are amazing!
      </h3>
      <ul>
        <li>Tables with rows, cells and headers (optional)</li>
        <li>Support for <code>colgroup</code> and <code>rowspan</code></li>
        <li>And even resizable columns (optional)</li>
      </ul>
      <p>
        Here is an example:
      </p>
      <table>
        <tbody>
          <tr>
            <th colwidth="200">Name</th>
            <th colspan="3" colwidth="150,100">Description</th>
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
    `,
  });

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
