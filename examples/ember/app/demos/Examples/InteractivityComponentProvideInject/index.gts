// Port of demos/src/Examples/InteractivityComponentProvideInject (tiptap v3.35.2), from the Vue
// version (there is no React one). Upstream injects values into a node view with Vue's
// provide/inject; Ember has no component-tree injection, so the values live in a service
// (`inject-values.ts`) that the node view's component injects with `@service` (services work in
// node views: they render with the app's owner). The service is app-wide, not scoped to a
// component subtree like Vue's provide; the index and editor components fill in their values.
import Component from '@glimmer/component';
import { getOwner } from '@ember/owner';
import type Owner from '@ember/owner';

import Editor from './editor.gts';
import { registerValuesService, SERVICE_NAME } from './inject-values.ts';
import type ProvideInjectValues from './inject-values.ts';
import './styles.scss';

export default class InteractivityComponentProvideInject extends Component {
  constructor(owner: Owner, args: object) {
    super(owner, args);
    registerValuesService(owner);

    // Vue: `provide() { return { indexValue: 'indexValue' } }`
    const values = getOwner(this)!.lookup(`service:${SERVICE_NAME}`) as ProvideInjectValues;

    values.indexValue = 'indexValue';
  }

  <template><Editor /></template>
}
