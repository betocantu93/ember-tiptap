import type { Node as ProseMirrorNode } from '@tiptap/pm/model';
import type { EditorState, Transaction } from '@tiptap/pm/state';
import { Transform } from '@tiptap/pm/transform';
import type { Step } from '@tiptap/pm/transform';

/**
 * The documents an editor moved through recently, and the steps that took it from each one to the
 * next. Enough to rebase a transaction built on one of those documents.
 */
export interface DocHistory {
  entries: { before: ProseMirrorNode; steps: Step[] }[];
}

const MAX_ENTRIES = 20;

export function recordTransactions(
  history: DocHistory,
  transactions: readonly Transaction[],
): void {
  for (const tr of transactions) {
    if (tr.docChanged) {
      history.entries.push({ before: tr.before, steps: tr.steps });
    }
  }

  if (history.entries.length > MAX_ENTRIES) {
    history.entries.splice(0, history.entries.length - MAX_ENTRIES);
  }
}

/**
 * Rebases `tr` onto `state` when it was built on a document the editor has since moved past
 * through its own transactions, the way `prosemirror-collab` rebases local steps. Returns `null`
 * when `tr` is current or its document isn't in the recent history.
 *
 * Why: a command chain builds one transaction from the state at the start of the chain. If
 * something dispatches in the middle of the chain, applying the chain's transaction throws
 * "Applying a mismatched transaction". In Safari, `focus()` focuses the DOM synchronously,
 * `FocusEvents` dispatches a focus transaction right away, and a plugin's `appendTransaction`
 * (StarterKit's TrailingNode, for one) can change the document in response:
 * `editor.chain().focus().setContent(…).run()` then throws.
 */
export function rebaseTransaction(
  history: DocHistory,
  state: EditorState,
  tr: Transaction,
): Transaction | null {
  if (tr.before.eq(state.doc)) {
    return null;
  }

  const start = history.entries.findIndex(
    (entry) => entry.before === tr.before,
  );

  if (start === -1) {
    return null;
  }

  const over = history.entries.slice(start).flatMap((entry) => entry.steps);

  // Undo tr's steps, apply what happened since, then redo tr's steps mapped over both.
  const transform = new Transform(tr.doc);

  for (let i = tr.steps.length - 1; i >= 0; i--) {
    transform.step(tr.steps[i]!.invert(tr.docs[i]!));
  }

  for (const step of over) {
    if (transform.maybeStep(step).failed) {
      return null;
    }
  }

  if (!transform.doc.eq(state.doc)) {
    return null;
  }

  const rebased = state.tr;

  for (let i = 0, mapFrom = tr.steps.length; i < tr.steps.length; i++) {
    const mapped = tr.steps[i]!.map(transform.mapping.slice(mapFrom));

    mapFrom--;

    if (mapped && !transform.maybeStep(mapped).failed) {
      // `setMirror` is public at runtime but marked internal in the typings; prosemirror-collab uses it.
      (
        transform.mapping as unknown as {
          setMirror(n: number, m: number): void;
        }
      ).setMirror(mapFrom, transform.steps.length - 1);
      rebased.step(mapped);
    }
  }

  if (tr.selectionSet) {
    rebased.setSelection(tr.selection.map(rebased.doc, transform.mapping));
  }

  if (tr.storedMarksSet) {
    rebased.setStoredMarks(tr.storedMarks);
  }

  if (tr.scrolledIntoView) {
    rebased.scrollIntoView();
  }

  // Transaction keeps its metadata in a private field; copy it so plugins see the same meta.
  const meta = (tr as unknown as { meta: Record<string, unknown> }).meta;

  for (const key of Object.keys(meta)) {
    rebased.setMeta(key, meta[key]);
  }

  rebased.setTime(tr.time);

  return rebased;
}
