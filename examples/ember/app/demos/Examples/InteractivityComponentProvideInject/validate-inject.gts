import Component from '@glimmer/component';
import { service } from '@ember/service';

import type ProvideInjectValues from './inject-values.ts';

// Vue: `inject: ['appValue', 'indexValue', 'editorValue']` (+ the global property).
export default class ValidateInject extends Component {
  @service('provide-inject-values') declare values: ProvideInjectValues;

  <template>
    <div class="validate-inject">
      <p>{{this.values.globalValue}}</p>
      <p>{{this.values.appValue}}</p>
      <p>{{this.values.indexValue}}</p>
      <p>{{this.values.editorValue}}</p>
    </div>
  </template>
}
