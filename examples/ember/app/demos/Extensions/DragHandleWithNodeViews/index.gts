// Port of demos/src/Extensions/DragHandleWithNodeViews (tiptap v3.35.2), with `DragHandle` from
// `ember-tiptap/drag-handle` and an Ember node view.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';
import { DragHandle } from 'ember-tiptap/drag-handle';

import { Recommendation } from './recommendation.ts';
import './styles.scss';

export default class DragHandleWithNodeViews extends Component {
  editor = useEditor(this, {
    extensions: [StarterKit, Recommendation],
    content: `
      <h1>
        Drag to reorder — watch the position update instantly
      </h1>
      <p>
        Drag any recommendation block below to a new position. The <code>pos:</code> value should update immediately.
      </p>
      <div class="node-recommendation" data-id="1"></div>
      <div class="node-recommendation" data-id="2"></div>
      <div class="node-recommendation" data-id="3"></div>
      <div class="node-recommendation" data-id="4"></div>
      <div class="node-recommendation" data-id="5"></div>
    `,
  });

  <template>
    <DragHandle @editor={{this.editor}}>
      <svg
        xmlns="http://www.w3.org/2000/svg"
        fill="none"
        viewBox="0 0 24 24"
        stroke-width="1.5"
        stroke="currentColor"
      >
        <path stroke-linecap="round" stroke-linejoin="round" d="M3.75 9h16.5m-16.5 6.75h16.5" />
      </svg>
    </DragHandle>
    <EditorContent @editor={{this.editor}} />
  </template>
}
