// Port of useMenubarNav.ts as a modifier on the menu bar container.
import type { Editor } from '@tiptap/core';
import { modifier } from 'ember-modifier';

export type MenubarNavCallback = (event: KeyboardEvent, ctx: { editor: Editor; element: HTMLElement }) => void;

export function getFocusableElements(container: HTMLElement | null | undefined): HTMLElement[] {
  if (!container) {
    return [];
  }

  return Array.from(
    container.querySelectorAll<HTMLElement>('button, [role="button"], [tabindex="0"]'),
  ).filter((el) => !el.hasAttribute('disabled'));
}

const defaultOnEscape: MenubarNavCallback = (e, ctx) => {
  e.preventDefault();
  ctx.editor.commands.focus();
};

/**
 * Handle arrow navigation within a menu bar container, and allow to escape to the editor.
 *
 * @example <div role="toolbar" {{menubarNav editor=@editor onKeydown=this.onKeydown}}>
 */
export const menubarNav = modifier<{
  Element: HTMLElement;
  Args: {
    Named: {
      editor: Editor;
      /** Callback when the user presses the escape key */
      onEscape?: MenubarNavCallback;
      /**
       * Callback when a keyboard event occurs
       * @note Call `event.preventDefault()` to prevent the default behavior
       */
      onKeydown?: MenubarNavCallback;
    };
  };
}>((element, _positional, { editor, onEscape = defaultOnEscape, onKeydown }) => {
  const handleKeyDown = (event: KeyboardEvent) => {
    onKeydown?.(event, { editor, element });
    if (event.defaultPrevented) {
      return;
    }

    const elements = getFocusableElements(element);
    const isWithinContainer = element.contains(event.target as HTMLElement);

    if (!isWithinContainer) {
      return;
    }

    // Allow to escape to the editor
    if (event.key === 'Escape') {
      onEscape(event, { editor, element });
      if (event.defaultPrevented) {
        return;
      }
    }

    // Move to the first element in the menu bar
    if (event.key === 'Home') {
      event.preventDefault();
      elements[0]?.focus();
      return;
    }

    // Move to the last element in the menu bar
    if (event.key === 'End') {
      event.preventDefault();
      elements[elements.length - 1]?.focus();
      return;
    }

    // Move forward in the menu bar
    if (event.key === 'ArrowRight' || event.key === 'ArrowDown') {
      const index = elements.indexOf(event.target as HTMLElement);

      elements[(index + 1) % elements.length]?.focus();
      event.preventDefault();
    }

    // Move backward in the menu bar
    if (event.key === 'ArrowLeft' || event.key === 'ArrowUp') {
      const index = elements.indexOf(event.target as HTMLElement);

      elements[(index - 1 + elements.length) % elements.length]?.focus();
      event.preventDefault();
    }
  };

  window.addEventListener('keydown', handleKeyDown);

  return () => {
    window.removeEventListener('keydown', handleKeyDown);
  };
});

/**
 * When the menu container itself receives focus (tabbing into it), focus its first enabled
 * button-like element.
 */
export function focusFirstOnContainerFocus(event: FocusEvent) {
  const container = event.currentTarget as HTMLElement;

  if (event.target === container) {
    getFocusableElements(container)[0]?.focus();
  }
}
