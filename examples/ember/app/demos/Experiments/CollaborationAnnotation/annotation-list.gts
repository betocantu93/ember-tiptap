import Component from '@glimmer/component';
import type { Editor } from 'ember-tiptap';

import type { ResolvedAnnotation } from './extension/types/Annotation.ts';

export interface AnnotationListSignature {
  Args: { editor: Editor; annotations: ResolvedAnnotation[] };
}

const isUnresolved = (annotation: ResolvedAnnotation) => annotation.from === null;

const position = (annotation: ResolvedAnnotation) =>
  annotation.from === null ? 'Unresolved' : `Attached at ${annotation.from}-${annotation.to}`;

export default class AnnotationList extends Component<AnnotationListSignature> {
  selectAnnotation = (annotation: ResolvedAnnotation) => {
    if (annotation.from === null) {
      return;
    }

    if (annotation.kind === 'node') {
      this.args.editor.chain().focus().setNodeSelection(annotation.from).run();
      return;
    }

    this.args.editor
      .chain()
      .focus()
      .setTextSelection({ from: annotation.from, to: annotation.to })
      .run();
  };

  remove = (annotation: ResolvedAnnotation) => {
    this.args.editor.commands.deleteAnnotation(annotation.id);
  };

  <template>
    <div class="output-group annotation-list">
      <h3>Annotations</h3>
      {{#if (eq @annotations.length 0)}}
        <p>Select text or an image to add the first annotation.</p>
      {{else}}
        <ul>
          {{#each @annotations key="id" as |annotation|}}
            <li data-annotation-id={{annotation.id}}>
              <p>{{annotation.text}}</p>
              <small>{{annotation.kind}} · {{position annotation}}</small>
              <div class="button-group">
                <button
                  type="button"
                  disabled={{isUnresolved annotation}}
                  {{on "click" (fn this.selectAnnotation annotation)}}
                >
                  Select
                </button>
                <button type="button" {{on "click" (fn this.remove annotation)}}>Remove</button>
              </div>
            </li>
          {{/each}}
        </ul>
      {{/if}}
    </div>
  </template>
}
