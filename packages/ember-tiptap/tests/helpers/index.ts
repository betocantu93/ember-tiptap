import { settled } from '@ember/test-helpers';

/**
 * Resolves after pending microtasks and the renders they cause (React tests' `flushMicrotasks`,
 * which wraps `Promise.resolve()` in `act`).
 */
export async function flushMicrotasks(): Promise<void> {
  await Promise.resolve();
  await settled();
}

/**
 * Resolves after the next animation frame and the renders it causes.
 */
export async function flushAnimationFrame(): Promise<void> {
  await new Promise<void>((resolve) => requestAnimationFrame(() => resolve()));
  await settled();
}

/**
 * Two animation frames (Vue's `Editor` debounce, used by the vue-3 tests).
 */
export async function flushTwoAnimationFrames(): Promise<void> {
  await new Promise<void>((resolve) =>
    requestAnimationFrame(() => requestAnimationFrame(() => resolve())),
  );
  await settled();
}

import { modifier } from 'ember-modifier';

let captured: Element | null = null;

/**
 * Captures the element it is attached to, for content rendered into detached elements (menus,
 * drag handles) that `document.querySelector` can't reach.
 */
export const capture = modifier((element: Element) => {
  captured = element;
});

export function lastCaptured<T extends Element = HTMLElement>(): T {
  return captured as T;
}
