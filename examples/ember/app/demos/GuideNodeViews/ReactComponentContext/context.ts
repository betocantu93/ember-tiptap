import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';

/**
 * The Ember counterpart of upstream's `React.createContext(…)`: a service holds the shared value.
 * The demo "provides" it by setting `value`; node views read it with `@service`.
 */
export default class NodeViewContextService extends Service {
  @tracked value = 'this is the default value which should not show up';
}

export const SERVICE_NAME = 'guide-node-views-ember-component-context';
