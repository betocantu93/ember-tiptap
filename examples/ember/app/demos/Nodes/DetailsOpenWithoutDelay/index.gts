// Port of demos/src/Nodes/DetailsOpenWithoutDelay (tiptap v3.35.2).
// Upstream measures in a useEffect after the first (empty) render; here the measurement runs in the
// constructor, which is equivalent: both editors are created on an element attached to document.body.
import Component from '@glimmer/component';
import { Editor } from '@tiptap/core';
import { Details, DetailsContent, DetailsSummary } from '@tiptap/extension-details';
import StarterKit from '@tiptap/starter-kit';

const content = `
  <details open>
    <summary>This details is open when it is created</summary>
    <p>Its content is part of the height right after the editor is created.</p>
  </details>
`;

// Creates an editor on an attached element and measures it right away, with no timer in between.
const measureRightAfterCreation = (openWithoutDelay: boolean) => {
  const element = document.createElement('div');

  document.body.appendChild(element);

  const editor = new Editor({
    element,
    extensions: [
      StarterKit,
      Details.configure({
        persist: true,
        openWithoutDelay,
        HTMLAttributes: { class: 'details' },
      }),
      DetailsSummary,
      DetailsContent,
    ],
    content,
  });
  const details = editor.view.dom.querySelector('[data-type="details"]');
  const height = Math.round(details?.getBoundingClientRect().height ?? 0);

  editor.destroy();
  element.remove();

  return height;
};

export default class DetailsOpenWithoutDelayDemo extends Component {
  heights = {
    withDelay: measureRightAfterCreation(false),
    withoutDelay: measureRightAfterCreation(true),
  };

  <template>
    <ul>
      <li>Height right after creation, default: {{this.heights.withDelay}}px</li>
      <li>Height right after creation, openWithoutDelay: {{this.heights.withoutDelay}}px</li>
    </ul>
  </template>
}
