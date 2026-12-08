import { buildWaiter } from '@ember/test-waiters';

const waiter = buildWaiter('ember-tiptap:microtask');

/**
 * Runs `callback` on the next microtask, tracked by a test waiter so `settled()` waits for it.
 *
 * Tiptap emits events synchronously from inside transactions, and a transaction can run while
 * Glimmer renders (a component that calls `setContent` in its constructor, for example). Writing
 * tracked state that the same render already read throws Glimmer's backtracking assertion, so
 * every tracked write driven by an editor event goes through here, like React's `queueMicrotask`
 * in `createContentComponent`.
 */
export function scheduleMicrotask(callback: () => void): void {
  const token = waiter.beginAsync();

  queueMicrotask(() => {
    try {
      callback();
    } finally {
      waiter.endAsync(token);
    }
  });
}
