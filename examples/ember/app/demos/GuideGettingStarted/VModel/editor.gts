import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { modifier } from 'ember-modifier';
import { EditorContent, useEditor } from 'ember-tiptap';

export interface EditorSignature {
  Args: {
    /** The content (HTML), like Vue's `modelValue` prop. */
    value?: string;
    /** Called with the new content (HTML), like Vue's `update:modelValue` event. */
    onUpdate?: (value: string) => void;
  };
}

/**
 * The Ember counterpart of upstream's `Editor.vue` with `v-model`: data down (`@value`),
 * actions up (`@onUpdate`).
 */
export default class Editor extends Component<EditorSignature> {
  editor = useEditor(this, {
    extensions: [StarterKit],
    content: this.args.value ?? '',
    onUpdate: () => {
      // HTML
      this.args.onUpdate?.(this.editor.getHTML());

      // JSON
      // this.args.onUpdate?.(this.editor.getJSON())
    },
  });

  // Vue's `watch: { modelValue }`: runs again whenever `@value` changes.
  syncValue = modifier((_element: Element, [value]: [string | undefined]) => {
    // HTML
    const isSame = this.editor.getHTML() === value;

    // JSON
    // const isSame = JSON.stringify(this.editor.getJSON()) === JSON.stringify(value)

    if (isSame) {
      return;
    }

    this.editor.commands.setContent(value ?? '');
  });

  <template>
    <div {{this.syncValue @value}}>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
