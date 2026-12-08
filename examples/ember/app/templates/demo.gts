import type { TOC } from '@ember/component/template-only';
import type { ComponentLike } from '@glint/template';

import type { DemoModel } from '#app/routes/demo.ts';

const asComponent = (component: object) => component as ComponentLike;

const Demo: TOC<{ Args: { model: DemoModel } }> = <template>
  {{#if @model.component}}
    {{! keyed by id: navigating between demos builds a fresh one }}
    {{#each (array @model.id) key="@identity"}}
      {{#let (asComponent @model.component) as |DemoComponent|}}
        <div class="tiptap-demo" data-demo={{@model.id}}><DemoComponent /></div>
      {{/let}}
    {{/each}}
  {{else}}
    <p>No Ember port of {{@model.id}} yet.</p>
  {{/if}}
</template>;

export default Demo;
