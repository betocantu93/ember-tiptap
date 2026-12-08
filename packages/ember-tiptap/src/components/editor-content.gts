// `@HTMLAttributes` is upstream's arg name (NodeViewProps / MarkViewProps).
/* eslint-disable ember/template-no-capital-arguments */
import Component from '@glimmer/component';
import { getOwner, setOwner } from '@ember/owner';
import type { ComponentLike } from '@glint/template';
import { modifier } from 'ember-modifier';
import { Plugin, PluginKey } from '@tiptap/pm/state';

import { ContentComponent } from '../-private/content-component.ts';
import type { PortalRenderer } from '../-private/content-component.ts';
import { syncEditorOptions } from '../-private/editor-options.ts';
import { scheduleMicrotask } from '../-private/schedule.ts';
import { isEditorDisposed, untrackedEditorRead } from '../editor.ts';
import type { AnyEditor } from '../editor.ts';
import { handleMobileEnter } from '../handle-mobile-enter.ts';
import type {
  EmberMarkViewSignature,
  EmberNodeViewSignature,
} from '../types.ts';

const mobileEnterPluginKey = new PluginKey('emberMobileEnter');

export interface EditorContentSignature {
  Args: {
    /**
     * The editor to render. `null` renders an empty element.
     */
    editor: AnyEditor | null | undefined;
  };
  Element: HTMLDivElement;
}

type NodeViewComponent = ComponentLike<EmberNodeViewSignature<Element>>;
type MarkViewComponent = ComponentLike<EmberMarkViewSignature<Element>>;

function isNodeView(renderer: PortalRenderer): boolean {
  return renderer.kind === 'node';
}

function asNodeView(renderer: PortalRenderer): NodeViewComponent {
  return renderer.component as NodeViewComponent;
}

function asMarkView(renderer: PortalRenderer): MarkViewComponent {
  return renderer.component as MarkViewComponent;
}

// Args are read through these so the template stays typed: the props bag is a tracked object
// whose values `EmberNodeView` / `EmberMarkView` keep current.
type NodeArgs = EmberNodeViewSignature['Args'];
type MarkArgs = EmberMarkViewSignature['Args'];

function nodeArgs(renderer: PortalRenderer): NodeArgs {
  return renderer.props as unknown as NodeArgs;
}

function markArgs(renderer: PortalRenderer): MarkArgs {
  return renderer.props as unknown as MarkArgs;
}

/**
 * Mounts the editor into this component's element, and renders the editor's node and mark views
 * through `{{in-element}}` portals. Port of `<EditorContent>` from `@tiptap/react`
 * (`PureEditorContent` + `Portals`).
 *
 * @example
 * <EditorContent @editor={{this.editor}} class="editor" />
 */
export default class EditorContent extends Component<EditorContentSignature> {
  /**
   * The node and mark views this component renders. Assigned to `editor.contentComponent` while
   * the editor is mounted here.
   */
  contentComponent = new ContentComponent();

  mount = modifier<{
    Element: HTMLDivElement;
    Args: { Positional: [AnyEditor | null | undefined] };
  }>((element, [editor]) => {
    if (!editor || isEditorDisposed(editor)) {
      return;
    }

    let active = true;

    // Untracked: the modifier must only re-run when @editor changes, not on every transaction.
    const tryInit = (): void => {
      if (!active || isEditorDisposed(editor)) {
        return;
      }

      if (
        editor.contentComponent &&
        editor.contentComponent !== this.contentComponent
      ) {
        // Still rendered by another <EditorContent> whose teardown hasn't run yet (Glimmer
        // installs the new modifier before destroying the old one): try again after it.
        scheduleMicrotask(tryInit);

        return;
      }

      untrackedEditorRead(editor, () => this.mountEditor(element, editor));
    };

    tryInit();

    return () => {
      active = false;
      untrackedEditorRead(editor, () => this.unmountEditor(editor));
    };
  });

  syncOptions = modifier<{
    Args: { Positional: [AnyEditor | null | undefined] };
  }>((_element, [editor]) => {
    if (editor) {
      // Autotracked: re-runs when tracked state read by a `useEditor(this, () => options)`
      // thunk changes, and applies the new options with `setOptions`.
      syncEditorOptions(editor);
    }
  });

  private mountEditor(element: HTMLDivElement, editor: AnyEditor): void {
    if (!getOwner(editor)) {
      const owner = getOwner(this);

      if (owner) {
        setOwner(editor, owner);
      }
    }

    editor.contentComponent = this.contentComponent;

    const isMounted = Boolean(editor.options.element) && hasView(editor);

    if (isMounted) {
      const parent = editor.view.dom.parentNode;

      if (parent && parent !== element) {
        element.append(...Array.from(parent.childNodes));
      }

      // The move above may have carried the view into a different document or
      // shadow tree; ProseMirror caches its root node, so make it re-resolve.
      editor.view.updateRoot();

      editor.setOptions({ element });
      editor.createNodeViews();
    } else {
      // `immediatelyRender: false`: the view is created here, on the client.
      editor.setOptions({ element });
      editor.mount(element);
    }

    editor.registerPlugin(
      new Plugin({
        key: mobileEnterPluginKey,
        props: {
          handleDOMEvents: {
            beforeinput: (_view, event) => handleMobileEnter(editor, event),
          },
        },
      }),
    );

    editor.isEditorContentInitialized = true;
  }

  private unmountEditor(editor: AnyEditor): void {
    if (editor.contentComponent !== this.contentComponent) {
      return;
    }

    editor.isEditorContentInitialized = false;

    if (!isEditorDisposed(editor) && hasView(editor)) {
      editor.unregisterPlugin(mobileEnterPluginKey);
      editor.view.setProps({
        nodeViews: {},
        markViews: {},
      });
    }

    editor.contentComponent = null;

    // try to reset the editor element
    // may fail if this editor's view.dom was never initialized/mounted yet
    try {
      if (
        isEditorDisposed(editor) ||
        !hasView(editor) ||
        !editor.view.dom?.parentNode
      ) {
        return;
      }

      const newElement = document.createElement('div');

      newElement.append(...Array.from(editor.view.dom.parentNode.childNodes));

      editor.setOptions({
        element: newElement,
      });
    } catch {
      // do nothing, nothing to reset
    }
  }

  <template>
    <div
      ...attributes
      {{this.mount @editor}}
      {{this.syncOptions @editor}}
    ></div>
    {{#each this.contentComponent.renderers key="id" as |renderer|}}
      {{#in-element renderer.element insertBefore=null}}
        {{#if (isNodeView renderer)}}
          {{#let (asNodeView renderer) (nodeArgs renderer) as |NodeView args|}}
            <NodeView
              @editor={{args.editor}}
              @node={{args.node}}
              @decorations={{args.decorations}}
              @innerDecorations={{args.innerDecorations}}
              @view={{args.view}}
              @selected={{args.selected}}
              @selectionInside={{args.selectionInside}}
              @extension={{args.extension}}
              @HTMLAttributes={{args.HTMLAttributes}}
              @getPos={{args.getPos}}
              @updateAttributes={{args.updateAttributes}}
              @deleteNode={{args.deleteNode}}
            />
          {{/let}}
        {{else}}
          {{#let (asMarkView renderer) (markArgs renderer) as |MarkView args|}}
            <MarkView
              @editor={{args.editor}}
              @mark={{args.mark}}
              @extension={{args.extension}}
              @view={{args.view}}
              @inline={{args.inline}}
              @HTMLAttributes={{args.HTMLAttributes}}
              @updateAttributes={{args.updateAttributes}}
            />
          {{/let}}
        {{/if}}
      {{/in-element}}
    {{/each}}
  </template>
}

function hasView(editor: AnyEditor): boolean {
  try {
    return Boolean(editor.view.dom);
  } catch {
    return false;
  }
}
