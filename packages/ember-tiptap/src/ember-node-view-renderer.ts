import { tracked } from '@glimmer/tracking';
import type { ComponentLike } from '@glint/template';
import type {
  DecorationWithType,
  NodeViewRenderer,
  NodeViewRendererOptions,
  NodeViewRendererProps,
} from '@tiptap/core';
import { getRenderedAttributes, NodeView } from '@tiptap/core';
import type { Node as ProseMirrorNode } from '@tiptap/pm/model';
import type { Decoration, DecorationSource } from '@tiptap/pm/view';

import { getTextSelectionAncestorPositions } from './-private/get-text-selection-ancestor-positions.ts';
import { EditorPortal, registerView } from './-private/portal-renderer.ts';
import { scheduleMicrotask } from './-private/schedule.ts';
import { getNodeViewSelectionTracker } from './-private/selection-tracker.ts';
import { captureDOMSelection } from './capture-dom-selection.ts';
import type { AnyEditor } from './editor.ts';
import type { EmberNodeViewSignature } from './types.ts';

export interface EmberNodeViewRendererOptions extends NodeViewRendererOptions {
  /**
   * @deprecated Read `@selectionInside` from the node view args instead.
   */
  selectedOnTextSelection?: boolean;
  /**
   * This function is called when the node view is updated.
   * It allows you to compare the old node with the new node and decide if the component should update.
   */
  update:
    | ((props: {
        oldNode: ProseMirrorNode;
        oldDecorations: readonly Decoration[];
        oldInnerDecorations: DecorationSource;
        newNode: ProseMirrorNode;
        newDecorations: readonly Decoration[];
        innerDecorations: DecorationSource;
        updateProps: () => void;
      }) => boolean)
    | null;
  /**
   * The tag name of the element wrapping the component.
   */
  as?: string;
  /**
   * The class name of the element wrapping the component.
   */
  className?: string;
  /**
   * Attributes that should be applied to the element wrapping the component.
   * If this is a function, it will be called each time the node view is updated.
   * If this is an object, it will be applied once when the node view is mounted.
   */
  attrs?:
    | Record<string, string>
    | ((props: {
        node: ProseMirrorNode;
        HTMLAttributes: Record<string, unknown>;
      }) => Record<string, string>);
}

/**
 * A component that can render a node view: a class or template-only component whose args are
 * `EmberNodeViewProps`.
 */
export type EmberNodeViewComponent = ComponentLike<
  EmberNodeViewSignature<Element>
>;

/**
 * Node views and the args `<EmberNodeViewRenderer>`'s portal passes to the component.
 * Port of `ReactNodeView` from `@tiptap/react`: the component renders through `<EditorContent>`'s
 * portals into `this.dom`, so it runs in the app's render tree, with its owner (services) and
 * without re-entering Glimmer from a ProseMirror callback.
 */
export class EmberNodeView<
  NodeEditor extends AnyEditor = AnyEditor,
  Options extends EmberNodeViewRendererOptions = EmberNodeViewRendererOptions,
> extends NodeView<EmberNodeViewComponent, NodeEditor, Options> {
  /**
   * The renderer instance.
   */
  // `declare`: assigned by mount(), which the base constructor calls before field initializers run.
  declare renderer: EditorPortal;

  /**
   * The element that holds the rich-text content of the node.
   */
  declare contentDOMElement: HTMLElement | null;

  /**
   * The `class` attributes of the node's decorations; `<NodeViewWrapper>` applies them (Vue does
   * the same through `provide('decorationClasses')`).
   */
  @tracked decorationClasses = '';

  private latestDecorationClasses = '';

  /**
   * Updates `decorationClasses` on the next microtask (it is tracked, and ProseMirror calls
   * `update` inside transactions that can run during a render).
   */
  private setDecorationClasses(classes: string): void {
    if (classes === this.latestDecorationClasses) {
      return;
    }

    this.latestDecorationClasses = classes;

    scheduleMicrotask(() => {
      if (this.decorationClasses !== this.latestDecorationClasses) {
        this.decorationClasses = this.latestDecorationClasses;
      }
    });
  }

  /**
   * The last known position of this node view, used to detect position-only
   * changes that don't produce a new node object reference.
   */
  declare private currentPos: number | undefined;

  private nodeSelected = false;

  /**
   * Fires on editor updates when trackNodeViewPosition is enabled.
   * Detects position shifts where update() is NOT called (e.g. typing above).
   */
  private handlePositionUpdate = (): void => {
    const newPos = this.getPos();

    if (typeof newPos !== 'number' || newPos === this.currentPos) {
      return;
    }

    this.currentPos = newPos;
    this.renderer.updateProps({ getPos: () => this.getPos() });

    if (typeof this.options.attrs === 'function') {
      this.updateElementAttributes();
    }
  };

  constructor(
    component: EmberNodeViewComponent,
    props: NodeViewRendererProps,
    options?: Partial<Options>,
  ) {
    super(component, props, options);

    this.latestDecorationClasses = this.getDecorationClasses();
    this.decorationClasses = this.latestDecorationClasses;

    if (!this.node.isLeaf) {
      if (this.options.contentDOMElementTag) {
        this.contentDOMElement = document.createElement(
          this.options.contentDOMElementTag,
        );
      } else {
        this.contentDOMElement = document.createElement(
          this.node.isInline ? 'span' : 'div',
        );
      }

      this.contentDOMElement.dataset['nodeViewContentEmber'] = '';
      this.contentDOMElement.dataset['nodeViewWrapper'] = '';

      // For some reason the whiteSpace prop is not inherited properly in Chrome and Safari
      // With this fix it seems to work fine
      // See: https://github.com/ueberdosis/tiptap/issues/1197
      this.contentDOMElement.style.whiteSpace = 'inherit';

      const contentTarget = this.dom.querySelector('[data-node-view-content]');

      if (contentTarget) {
        contentTarget.appendChild(this.contentDOMElement);
      } else {
        // ProseMirror maps the selection before the queued portal render, so the content
        // element has to be connected now; <NodeViewContent> moves it once it renders.
        this.dom.appendChild(this.contentDOMElement);
      }
    } else {
      this.contentDOMElement = null;
    }

    if (this.options.trackNodeViewPosition) {
      this.editor.on('update', this.handlePositionUpdate);
    }
  }

  declare private cachedExtensionWithSyncedStorage:
    NodeViewRendererProps['extension'] | undefined;

  /**
   * Returns a proxy of the extension that redirects storage access to the editor's mutable storage.
   * This preserves the original prototype chain (instanceof checks, methods like configure/extend work).
   * Cached to avoid proxy creation on every update.
   */
  get extensionWithSyncedStorage(): NodeViewRendererProps['extension'] {
    if (!this.cachedExtensionWithSyncedStorage) {
      const editor = this.editor;
      const extension = this.extension;

      this.cachedExtensionWithSyncedStorage = new Proxy(extension, {
        get(target, prop, receiver) {
          if (prop === 'storage') {
            return (
              (editor.storage as unknown as Record<string, unknown>)[
                extension.name
              ] ?? {}
            );
          }

          return Reflect.get(target, prop, receiver) as unknown;
        },
      });
    }

    return this.cachedExtensionWithSyncedStorage;
  }

  /**
   * Setup the component's portal.
   * Called on initialization.
   */
  override mount(): void {
    const props: Record<string, unknown> = {
      editor: this.editor,
      node: this.node,
      decorations: this.decorations,
      innerDecorations: this.innerDecorations,
      view: this.view,
      selected: false,
      selectionInside: false,
      extension: this.extensionWithSyncedStorage,
      HTMLAttributes: this.HTMLAttributes,
      getPos: () => this.getPos(),
      updateAttributes: (attributes: Record<string, unknown> = {}) =>
        this.updateAttributes(attributes),
      deleteNode: () => this.deleteNode(),
    };

    let as = this.node.isInline ? 'span' : 'div';

    if (this.options.as) {
      as = this.options.as;
    }

    const { className = '' } = this.options;

    this.renderer = new EditorPortal(this.component, {
      editor: this.editor,
      kind: 'node',
      props,
      as,
      className: `node-${this.node.type.name} ${className}`.trim(),
    });

    registerView(this.renderer.element, this);
    getNodeViewSelectionTracker(this.editor).register(this);
    this.updateElementAttributes();
    this.currentPos = this.getPos();
  }

  /**
   * Return the DOM element.
   * This is the element that will be used to display the node view.
   */
  override get dom(): HTMLElement {
    const first = this.renderer.element.firstElementChild;

    if (
      first &&
      first !== this.contentDOMElement &&
      !first.hasAttribute('data-node-view-wrapper')
    ) {
      throw Error(
        'Please use the NodeViewWrapper component for your node view.',
      );
    }

    return this.renderer.element;
  }

  /**
   * Return the content DOM element.
   * This is the element that will be used to display the rich-text content of the node.
   */
  override get contentDOM(): HTMLElement | null {
    if (this.node.isLeaf) {
      return null;
    }

    return this.contentDOMElement;
  }

  /**
   * Called by `<NodeViewContent>` once it renders: moves the content element into it.
   * Port of the `nodeViewContentRef` callback in `ReactNodeView.mount()`.
   */
  attachContentDOM(element: HTMLElement): void {
    if (
      this.contentDOMElement &&
      element.firstChild !== this.contentDOMElement
    ) {
      // remove the nodeViewWrapper attribute from the element
      if (element.hasAttribute('data-node-view-wrapper')) {
        element.removeAttribute('data-node-view-wrapper');
      }

      // The caret can already be inside here. Moving would lose it.
      const restoreSelection = captureDOMSelection(this.contentDOMElement);

      element.appendChild(this.contentDOMElement);

      restoreSelection?.();
    }
  }

  /**
   * Called by `<NodeViewContent>` when it is torn down: keeps the content element connected to
   * `dom`, so ProseMirror's content survives a `<NodeViewContent>` that re-renders.
   */
  detachContentDOM(element: HTMLElement): void {
    const content = this.contentDOMElement;

    if (content && content.parentNode === element && !this.renderer.destroyed) {
      const restoreSelection = captureDOMSelection(content);

      this.renderer.element.appendChild(content);

      restoreSelection?.();
    }
  }

  /**
   * On update, update the component.
   * To prevent unnecessary updates, the `update` option can be used.
   */
  update(
    node: ProseMirrorNode,
    decorations: readonly Decoration[],
    innerDecorations: DecorationSource,
  ): boolean {
    const rerenderComponent = (props?: Record<string, unknown>) => {
      this.setDecorationClasses(this.getDecorationClasses());
      this.renderer.updateProps(props);

      if (typeof this.options.attrs === 'function') {
        this.updateElementAttributes();
      }
    };

    if (node.type !== this.node.type) {
      return false;
    }

    if (typeof this.options.update === 'function') {
      const oldNode = this.node;
      const oldDecorations = this.decorations;
      const oldInnerDecorations = this.innerDecorations;

      this.node = node;
      this.decorations = decorations;
      this.innerDecorations = innerDecorations;
      this.currentPos = this.getPos();

      return this.options.update({
        oldNode,
        oldDecorations,
        newNode: node,
        newDecorations: decorations,
        oldInnerDecorations,
        innerDecorations,
        updateProps: () =>
          rerenderComponent({
            node,
            decorations,
            innerDecorations,
            extension: this.extensionWithSyncedStorage,
          }),
      });
    }

    const nodeChanged = node !== this.node;

    // Node reference unchanged — only decorations may have changed.
    // ProseMirror renders decorations independently on the contentDOM,
    // and the getPos closure (bound in mount()) calls through to
    // ProseMirror's position function at call time, so it is always
    // current. Update internal refs and skip the re-render.
    // Keep currentPos unchanged here so the editor update listener can
    // still detect and publish a position shift for tracked node views.
    if (!nodeChanged) {
      this.node = node;
      this.decorations = decorations;
      this.innerDecorations = innerDecorations;

      this.setDecorationClasses(this.getDecorationClasses());

      return true;
    }

    const newPos = this.getPos();

    this.node = node;
    this.decorations = decorations;
    this.innerDecorations = innerDecorations;
    this.currentPos = newPos;

    const extraProps: Record<string, unknown> = {
      node,
      decorations,
      innerDecorations,
      extension: this.extensionWithSyncedStorage,
    };

    if (this.options.trackNodeViewPosition) {
      extraProps['getPos'] = () => this.getPos();
    }

    rerenderComponent(extraProps);

    return true;
  }

  /**
   * Select the node.
   * Add the `selected` prop and the `ProseMirror-selectednode` class.
   */
  selectNode(): void {
    this.nodeSelected = true;
    this.updateSelectedState(true);
  }

  /**
   * Deselect the node.
   * Remove the `selected` prop and the `ProseMirror-selectednode` class.
   */
  deselectNode(): void {
    this.nodeSelected = false;
    this.updateSelectedState(
      this.options.selectedOnTextSelection === true &&
        this.isTextSelectionInside(),
    );
  }

  setSelectionInside(selectionInside: boolean): void {
    const selected =
      this.nodeSelected ||
      (this.options.selectedOnTextSelection === true && selectionInside);

    this.renderer.updateProps({ selectionInside, selected });
    this.renderer.element.classList.toggle(
      'ProseMirror-selectednode',
      selected,
    );
  }

  private updateSelectedState(selected: boolean): void {
    this.renderer.updateProps({ selected });
    this.renderer.element.classList.toggle(
      'ProseMirror-selectednode',
      selected,
    );
  }

  private isTextSelectionInside(): boolean {
    const pos = this.getPos();

    return (
      typeof pos === 'number' &&
      getTextSelectionAncestorPositions(this.editor.state.selection).includes(
        pos,
      )
    );
  }

  getDecorationClasses(): string {
    return (this.decorations as DecorationWithType[])
      .flatMap(
        (item) =>
          (item.type as { attrs?: { class?: string } }).attrs?.class ?? [],
      )
      .join(' ');
  }

  /**
   * Destroy the component's portal.
   */
  // ProseMirror's NodeView / MarkView interface, not Ember's classic hook.
  // eslint-disable-next-line ember/classic-decorator-hooks
  destroy(): void {
    this.renderer.destroy();
    getNodeViewSelectionTracker(this.editor).unregister(this);

    if (this.options.trackNodeViewPosition) {
      this.editor.off('update', this.handlePositionUpdate);
    }

    this.contentDOMElement = null;
  }

  /**
   * Update the attributes of the top-level element that holds the component.
   * Applying the attributes defined in the `attrs` option.
   */
  updateElementAttributes(): void {
    if (this.options.attrs) {
      let attrsObj: Record<string, string>;

      if (typeof this.options.attrs === 'function') {
        const extensionAttributes = this.editor.extensionManager.attributes;
        const HTMLAttributes = getRenderedAttributes(
          this.node,
          extensionAttributes,
        );

        attrsObj = this.options.attrs({ node: this.node, HTMLAttributes });
      } else {
        attrsObj = this.options.attrs;
      }

      this.renderer.updateAttributes(attrsObj);
    }
  }
}

/**
 * Create an Ember node view renderer: renders `component` for every node of the extension.
 *
 * @example
 * addNodeView() {
 *   return EmberNodeViewRenderer(Counter);
 * }
 */
export function EmberNodeViewRenderer(
  component: EmberNodeViewComponent,
  options?: Partial<EmberNodeViewRendererOptions>,
): NodeViewRenderer {
  return (props) => {
    // The node view renders through <EditorContent>'s portals, which may not be rendered yet.
    // <EditorContent> calls editor.createNodeViews() once it mounts.
    if (!(props.editor as AnyEditor).contentComponent) {
      // Return a minimal valid NodeView with a placeholder DOM element
      // to prevent ProseMirror from crashing when calling hasAttribute on undefined
      const placeholder = document.createElement('span');

      return {
        dom: placeholder,
        contentDOM: null,
        update: () => false,
        destroy: () => {},
        selectNode: () => {},
        deselectNode: () => {},
        stopEvent: () => false,
        ignoreMutation: () => true,
      };
    }

    return new EmberNodeView(component, props, options);
  };
}
