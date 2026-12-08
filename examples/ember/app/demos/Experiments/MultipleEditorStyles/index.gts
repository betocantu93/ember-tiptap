// Port of demos/src/Experiments/MultipleEditorStyles (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

class EditorComponent extends Component<{ Args: { label?: string } }> {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: '<p>Hello World!</p>',
    editorProps: {
      attributes: {
        style: 'padding: 8px',
      },
    },
  });

  <template>
    <div style="border: 2px solid #f3f3f3; margin: 24px">
      <div style="padding: 4px; font-size: 14px; background-color: #f3f3f3">{{@label}}</div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}

export default class MultipleEditors extends Component {
  @tracked editorA = false;
  @tracked editorB = false;

  toggleA = () => {
    this.editorA = !this.editorA;
  };

  toggleB = () => {
    this.editorB = !this.editorB;
  };

  <template>
    <div>
      <div>
        <button type="button" {{on "click" this.toggleA}}>
          {{if this.editorA "Destroy" "Create"}} Editor A
        </button>
        <button type="button" {{on "click" this.toggleB}}>
          {{if this.editorB "Destroy" "Create"}} Editor B
        </button>
      </div>
      <div>
        {{#if this.editorA}}<EditorComponent @label="Editor A" />{{/if}}
        {{#if this.editorB}}<EditorComponent @label="Editor B" />{{/if}}
      </div>
    </div>
  </template>
}
