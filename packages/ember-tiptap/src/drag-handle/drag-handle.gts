import Component from '@glimmer/component';
import type {
  DragHandlePluginProps,
  NestedOptions,
} from '@tiptap/extension-drag-handle';
import {
  defaultComputePositionConfig,
  DragHandlePlugin,
  dragHandlePluginDefaultKey,
  normalizeNestedOptions,
} from '@tiptap/extension-drag-handle';
import type { Node } from '@tiptap/pm/model';
import { htmlSafe } from '@ember/template';
import { modifier } from 'ember-modifier';

import type { AnyEditor } from '../editor.ts';
import { untrackedEditorRead } from '../editor.ts';

const DISPLAY_CONTENTS = htmlSafe('display: contents;');

export interface DragHandleSignature {
  Args: {
    editor: AnyEditor;
    pluginKey?: DragHandlePluginProps['pluginKey'];
    /**
     * The class of the element the plugin positions.
     * @default 'drag-handle'
     */
    class?: string;
    onNodeChange?: (data: {
      node: Node | null;
      editor: AnyEditor;
      pos: number;
    }) => void;
    onElementDragStart?: DragHandlePluginProps['onElementDragStart'];
    onElementDragEnd?: DragHandlePluginProps['onElementDragEnd'];
    getReferencedVirtualElement?: DragHandlePluginProps['getReferencedVirtualElement'];
    computePositionConfig?: DragHandlePluginProps['computePositionConfig'];
    /**
     * Enable drag handles for nested content (list items, blockquotes, etc.).
     * `true` for sensible defaults, or `NestedOptions` (`edgeDetection`, `allowedContainers`,
     * `rules`).
     * @default false
     */
    nested?: boolean | NestedOptions;
  };
  Blocks: { default: [] };
}

/**
 * A handle next to the hovered block that drags it. Port of `DragHandle` from
 * `@tiptap/extension-drag-handle-react`.
 *
 * @example
 * <DragHandle @editor={{this.editor}}>
 *   <div class="custom-drag-handle"></div>
 * </DragHandle>
 */
export default class DragHandle extends Component<DragHandleSignature> {
  element = document.createElement('div');

  get pluginKey(): NonNullable<DragHandlePluginProps['pluginKey']> {
    return this.args.pluginKey ?? dragHandlePluginDefaultKey;
  }

  get nestedKey(): string {
    return JSON.stringify(this.args.nested ?? false);
  }

  applyClass = modifier(() => {
    this.element.className = this.args.class ?? 'drag-handle';
  });

  // Re-registers when the editor, plugin key, position config or nested options change, like the
  // React effect's dependency list. Callbacks are read at call time, so new ones never re-register.
  register = modifier<{
    Args: { Positional: [AnyEditor, unknown, unknown, string] };
  }>((_host, [editor, pluginKey, computePositionConfig, nestedKey]) => {
    if (editor.isDestroyed) {
      return;
    }

    const element = this.element;

    element.style.visibility = 'hidden';
    element.style.position = 'absolute';
    element.dataset['dragging'] = 'false';

    const nestedOptions = normalizeNestedOptions(
      JSON.parse(nestedKey) as boolean | NestedOptions,
    );
    const key = pluginKey as NonNullable<DragHandlePluginProps['pluginKey']>;

    const handle = DragHandlePlugin({
      editor,
      element,
      pluginKey: key,
      computePositionConfig: {
        ...defaultComputePositionConfig,
        ...(computePositionConfig as DragHandlePluginProps['computePositionConfig']),
      },
      onElementDragStart: (event) => this.args.onElementDragStart?.(event),
      onElementDragEnd: (event) => this.args.onElementDragEnd?.(event),
      onNodeChange: (data) => this.args.onNodeChange?.(data),
      getReferencedVirtualElement: () =>
        this.args.getReferencedVirtualElement?.() ?? null,
      nestedOptions,
    });

    untrackedEditorRead(editor, () => editor.registerPlugin(handle.plugin));

    return () => {
      if (!editor.isDestroyed) {
        untrackedEditorRead(editor, () => editor.unregisterPlugin(key));
      }

      handle.unbind();
    };
  });

  <template>
    {{#in-element this.element insertBefore=null}}
      {{! display: contents keeps the block laid out as direct children of the handle element }}
      <div
        class="drag-handle-content"
        style={{DISPLAY_CONTENTS}}
        {{this.applyClass}}
        {{this.register
          @editor
          this.pluginKey
          @computePositionConfig
          this.nestedKey
        }}
      >{{yield}}</div>
    {{/in-element}}
  </template>
}
