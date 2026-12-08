import Component from '@glimmer/component';
import type Owner from '@ember/owner';
import { service } from '@ember/service';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import VueComponent from './extension.ts';
import type ProvideInjectValues from './inject-values.ts';

export default class Editor extends Component {
  @service('provide-inject-values') declare values: ProvideInjectValues;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    // Vue: `provide() { return { editorValue: 'editorValue' } }`
    this.values.editorValue = 'editorValue';
  }

  editor = useEditor(this, {
    extensions: [StarterKit, VueComponent],
    content: `
        <p>
          This is still the text editor you’re used to, but enriched with node views.
        </p>
        <vue-component count="0"></vue-component>
        <p>
          Did you see that? That’s an Ember component. We are really living in the future.
        </p>
      `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
