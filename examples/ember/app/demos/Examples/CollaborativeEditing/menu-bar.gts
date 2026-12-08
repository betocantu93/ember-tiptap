import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import { useEditorState } from 'ember-tiptap';

import MenuItem from './menu-item.gts';
import './menu-bar.scss';

type Item =
  | { type: 'divider' }
  | { type?: undefined; icon: string; title: string; action: () => void; isActive?: boolean };

export default class MenuBar extends Component<{ Args: { editor: Editor } }> {
  editorState = useEditorState(this, {
    editor: () => this.args.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
      isStrike: ctx.editor.isActive('strike') ?? false,
      isCode: ctx.editor.isActive('code') ?? false,
      isHighlight: ctx.editor.isActive('highlight') ?? false,
      isHeading1: ctx.editor.isActive('heading', { level: 1 }) ?? false,
      isHeading2: ctx.editor.isActive('heading', { level: 2 }) ?? false,
      isParagraph: ctx.editor.isActive('paragraph') ?? false,
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
      isOrderedList: ctx.editor.isActive('orderedList') ?? false,
      isTaskList: ctx.editor.isActive('taskList') ?? false,
      isCodeBlock: ctx.editor.isActive('codeBlock') ?? false,
      isBlockquote: ctx.editor.isActive('blockquote') ?? false,
    }),
  });

  get items(): Item[] {
    const editor = this.args.editor;
    const state = this.editorState.current;

    return [
      { icon: 'bold', title: 'Bold', action: () => editor.chain().focus().toggleBold().run(), isActive: state.isBold },
      { icon: 'italic', title: 'Italic', action: () => editor.chain().focus().toggleItalic().run(), isActive: state.isItalic },
      { icon: 'strikethrough', title: 'Strike', action: () => editor.chain().focus().toggleStrike().run(), isActive: state.isStrike },
      { icon: 'code-view', title: 'Code', action: () => editor.chain().focus().toggleCode().run(), isActive: state.isCode },
      { icon: 'mark-pen-line', title: 'Highlight', action: () => editor.chain().focus().toggleHighlight().run(), isActive: state.isHighlight },
      { type: 'divider' },
      { icon: 'h-1', title: 'Heading 1', action: () => editor.chain().focus().toggleHeading({ level: 1 }).run(), isActive: state.isHeading1 },
      { icon: 'h-2', title: 'Heading 2', action: () => editor.chain().focus().toggleHeading({ level: 2 }).run(), isActive: state.isHeading2 },
      { icon: 'paragraph', title: 'Paragraph', action: () => editor.chain().focus().setParagraph().run(), isActive: state.isParagraph },
      { icon: 'list-unordered', title: 'Bullet list', action: () => editor.chain().focus().toggleBulletList().run(), isActive: state.isBulletList },
      { icon: 'list-ordered', title: 'Ordered list', action: () => editor.chain().focus().toggleOrderedList().run(), isActive: state.isOrderedList },
      { icon: 'list-check-2', title: 'Task list', action: () => editor.chain().focus().toggleTaskList().run(), isActive: state.isTaskList },
      { icon: 'code-box-line', title: 'Code block', action: () => editor.chain().focus().toggleCodeBlock().run(), isActive: state.isCodeBlock },
      { type: 'divider' },
      { icon: 'double-quotes-l', title: 'Blockquote', action: () => editor.chain().focus().toggleBlockquote().run(), isActive: state.isBlockquote },
      { icon: 'separator', title: 'Horizontal rule', action: () => editor.chain().focus().setHorizontalRule().run() },
      { type: 'divider' },
      { icon: 'text-wrap', title: 'Hard break', action: () => editor.chain().focus().setHardBreak().run() },
      { icon: 'format-clear', title: 'Clear format', action: () => editor.chain().focus().clearNodes().unsetAllMarks().run() },
      { type: 'divider' },
      { icon: 'arrow-go-back-line', title: 'Undo', action: () => editor.chain().focus().undo().run() },
      { icon: 'arrow-go-forward-line', title: 'Redo', action: () => editor.chain().focus().redo().run() },
    ];
  }

  <template>
    <div class="editor__header">
      {{#each this.items as |item|}}
        {{#if item.type}}
          <div class="divider"></div>
        {{else}}
          <MenuItem @icon={{item.icon}} @title={{item.title}} @action={{item.action}} @isActive={{item.isActive}} />
        {{/if}}
      {{/each}}
    </div>
  </template>
}
