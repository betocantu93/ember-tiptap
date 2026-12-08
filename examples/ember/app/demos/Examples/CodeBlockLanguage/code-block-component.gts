import Component from '@glimmer/component';
import type { createLowlight } from 'lowlight';
import { NodeViewContent, NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';

import './code-block-component.scss';

type Lowlight = ReturnType<typeof createLowlight>;

export default class CodeBlockComponent extends Component<EmberNodeViewSignature> {
  // React's `defaultValue`: the language the node had when the view was created.
  defaultLanguage = String(this.args.node.attrs['language'] ?? 'null');

  get languages(): string[] {
    return (this.args.extension.options as { lowlight: Lowlight }).lowlight.listLanguages();
  }

  onChange = (event: Event) => {
    this.args.updateAttributes({ language: (event.target as HTMLSelectElement).value });
  };

  <template>
    <NodeViewWrapper class="code-block">
      <select contenteditable="false" {{on "change" this.onChange}}>
        <option value="null" selected={{eq this.defaultLanguage "null"}}>auto</option>
        <option disabled>—</option>
        {{#each this.languages as |lang|}}
          <option value={{lang}} selected={{eq this.defaultLanguage lang}}>
            {{lang}}
          </option>
        {{/each}}
      </select>
      <pre><NodeViewContent @as="code" /></pre>
    </NodeViewWrapper>
  </template>
}
