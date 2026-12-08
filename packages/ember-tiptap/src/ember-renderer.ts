import { registerDestructor } from '@ember/destroyable';
import { destroy as destroyDestroyable } from '@ember/destroyable';
import type Owner from '@ember/owner';
import { getOwner } from '@ember/owner';
import { trackedObject } from '@ember/reactive/collections';
import { renderComponent } from '@ember/renderer';
import type { ComponentLike } from '@glint/template';
import type { Editor } from '@tiptap/core';

export interface EmberRendererOptions<
  TProps extends object = Record<string, unknown>,
> {
  /**
   * The editor instance. The component gets the editor's owner (set by `useEditor` or
   * `<EditorContent>`), so services work.
   */
  editor: Editor;
  /**
   * The props for the component: each key is a named arg.
   * @default {}
   */
  props?: TProps;
  /**
   * The tag name of the element.
   * @default 'div'
   */
  as?: string;
  /**
   * The class name of the element.
   * @default ''
   * @example 'foo bar'
   */
  className?: string;
}

/**
 * The extra arg every component rendered by `EmberRenderer` receives: call it with the component
 * instance (or any object) to expose it as `renderer.ref`, the equivalent of a React ref.
 */
export interface EmberRendererRefArgs {
  ref?: (value: unknown) => void;
}

type RenderResult = ReturnType<typeof renderComponent>;

// Ember keeps one renderer per owner, and a renderer queues a root added while it renders (a
// host app or test-helpers' `render()` may be rendering with the same owner). Rendering with a
// child of the app's owner gives views their own renderer, while lookups (services) still go to
// the app's owner. Approach credited to @acsi/tiptap-ember (MIT).
const viewOwners = new WeakMap<Owner, Owner>();

function viewOwnerFor(owner: Owner): Owner {
  let viewOwner = viewOwners.get(owner);

  if (!viewOwner) {
    viewOwner = Object.create(owner) as Owner;
    viewOwners.set(owner, viewOwner);
    viewOwners.set(viewOwner, viewOwner);

    const child = viewOwner;

    try {
      registerDestructor(owner, () => destroyDestroyable(child));
    } catch {
      // A plain-object owner is not destroyable.
    }
  }

  return viewOwner;
}

// A plain object: `renderComponent`'s own default when there is no owner.
const fallbackOwner = {} as Owner;

// eslint-disable-next-line @typescript-eslint/no-explicit-any -- any props shape
type AnyEmberRenderer = EmberRenderer<unknown, any>;

const liveRenderers = new WeakMap<Editor, Set<AnyEmberRenderer>>();

/**
 * The renderers of `editor` that are not destroyed yet. Destroying the editor destroys them.
 */
export function getLiveRenderers(
  editor: Editor,
): ReadonlySet<AnyEmberRenderer> {
  return liveRenderers.get(editor) ?? new Set();
}

function track(renderer: AnyEmberRenderer): void {
  const { editor } = renderer;
  let set = liveRenderers.get(editor);

  if (!set) {
    const renderers = new Set<AnyEmberRenderer>();

    set = renderers;
    liveRenderers.set(editor, renderers);
    editor.on('destroy', () => {
      [...renderers].forEach((item) => item.destroy());
    });
  }

  set.add(renderer);
}

/**
 * Renders a Glimmer component into an element created here, outside of the editor's content.
 * Use it for suggestion popups, widgets and anything else Tiptap asks a framework to render.
 *
 * Port of `ReactRenderer` / `VueRenderer`: each key of `props` is a named arg, `updateProps`
 * changes them (only what reads a changed arg re-renders), `destroy` tears the component down
 * and removes `element` from the document.
 *
 * @example
 * const renderer = new EmberRenderer(MentionList, {
 *   editor: props.editor,
 *   props: { items: props.items, command: props.command },
 * });
 *
 * document.body.appendChild(renderer.element);
 * renderer.updateProps({ items: nextItems });
 * renderer.destroy();
 */
export class EmberRenderer<
  R = unknown,
  TProps extends object = Record<string, unknown>,
> {
  id: string;

  editor: Editor;

  component: ComponentLike<{ Args: TProps & EmberRendererRefArgs }>;

  /**
   * The element the component renders into. Stable for the renderer's lifetime.
   */
  element: HTMLElement;

  /**
   * The current props, as a tracked object.
   */
  props: TProps;

  /**
   * What the component passed to its `@ref` arg, if anything.
   */
  ref: R | null = null;

  /**
   * Flag to track if the renderer has been destroyed, preventing queued or asynchronous renders
   * from executing after teardown.
   */
  destroyed = false;

  private result: RenderResult | null = null;

  private renderedKeys = new Set<string>();

  /**
   * Immediately creates element and renders the provided component.
   */
  constructor(
    component: ComponentLike<{ Args: TProps & EmberRendererRefArgs }>,
    {
      editor,
      props = {} as TProps,
      as = 'div',
      className = '',
    }: EmberRendererOptions<TProps>,
  ) {
    this.id = Math.floor(Math.random() * 0xffffffff).toString();
    this.component = component;
    this.editor = editor;
    this.props = trackedObject<TProps>({ ...props });
    this.element = document.createElement(as);
    this.element.classList.add('ember-renderer');

    if (className) {
      this.element.classList.add(...className.split(' ').filter(Boolean));
    }

    track(this);
    this.render();
  }

  /**
   * Render the component.
   */
  render(): void {
    if (this.destroyed) {
      return;
    }

    this.result?.destroy();

    const props = this.props as Record<string, unknown>;
    const args: Record<string, unknown> = {};

    this.renderedKeys = new Set(Object.keys(props));

    // One getter per prop, so each arg is read from the tracked props on demand.
    for (const key of this.renderedKeys) {
      Object.defineProperty(args, key, {
        enumerable: true,
        get: () => props[key],
      });
    }

    if (!('ref' in args)) {
      args['ref'] = (value: R) => {
        this.ref = value;
      };
    }

    const appOwner = getOwner(this.editor);
    const owner = appOwner ? viewOwnerFor(appOwner) : fallbackOwner;

    this.result = renderComponent(this.component, {
      into: this.element,
      owner,
      args,
    });
  }

  /**
   * Re-renders the component with new props.
   * Skips keys whose value did not change.
   */
  updateProps(props: Partial<TProps> = {}): void {
    if (this.destroyed) {
      return;
    }

    const bag = this.props as Record<string, unknown>;
    let addsKeys = false;

    for (const [key, value] of Object.entries(props)) {
      if (!this.renderedKeys.has(key)) {
        addsKeys = true;
      }

      if (bag[key] !== value) {
        bag[key] = value;
      }
    }

    // Glimmer can't add named args to a rendered component: render again with the new set.
    if (addsKeys) {
      this.render();
    }
  }

  /**
   * Destroy the component.
   */
  destroy(): void {
    if (this.destroyed) {
      return;
    }

    this.destroyed = true;
    liveRenderers.get(this.editor)?.delete(this);
    this.result?.destroy();
    this.result = null;

    // If the consumer appended the element to the document (for example
    // suggestion popups append the renderer element to document.body), make sure
    // we remove it here to avoid leaking DOM nodes.
    this.element.remove();
  }

  /**
   * Update the attributes of the element that holds the component.
   */
  updateAttributes(attributes: Record<string, string>): void {
    for (const [key, value] of Object.entries(attributes)) {
      this.element.setAttribute(key, value);
    }
  }
}
