import Component from '@glimmer/component';

import type { Editor } from '../editor.ts';
import { useEditor } from '../use-editor.ts';
import type { UseEditorOptions } from '../use-editor.ts';
import EditorContent from './editor-content.gts';

export interface EditorProviderSignature {
  Args: {
    /**
     * The editor options, as for `useEditor`. Changes are applied with `setOptions`.
     */
    options?: UseEditorOptions;
  };
  /**
   * Applied to the `<EditorContent>` element (React's `editorContainerProps`).
   */
  Element: HTMLDivElement;
  Blocks: {
    slotBefore: [Editor];
    default: [Editor];
    slotAfter: [Editor];
  };
}

/**
 * Creates an editor and renders it, with blocks before and after the content.
 * Port of `<EditorProvider>` from `@tiptap/react`; the editor is yielded to every block.
 *
 * @example
 * <EditorProvider @options={{this.options}} class="editor">
 *   <:slotBefore as |editor|><MenuBar @editor={{editor}} /></:slotBefore>
 * </EditorProvider>
 */
export default class EditorProvider extends Component<EditorProviderSignature> {
  editor = useEditor(this, () => this.args.options ?? {});

  <template>
    {{yield this.editor to="slotBefore"}}
    <EditorContent @editor={{this.editor}} ...attributes />
    {{yield this.editor}}
    {{yield this.editor to="slotAfter"}}
  </template>
}
