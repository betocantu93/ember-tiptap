import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import Service from '@ember/service';

/**
 * The Ember equivalent of the values upstream provides with Vue's `provide`/`inject` (and
 * `app.config.globalProperties`): a service, which node-view components can inject like any
 * other component. `globalValue` and `appValue` are app-wide; the demo's components fill in
 * `indexValue` and `editorValue`, as upstream's index and editor components provide them.
 */
export default class ProvideInjectValues extends Service {
  globalValue = 'globalValue';
  appValue = 'appValue';
  @tracked indexValue?: string;
  @tracked editorValue?: string;
}

export const SERVICE_NAME = 'provide-inject-values';

declare module '@ember/service' {
  interface Registry {
    'provide-inject-values': ProvideInjectValues;
  }
}

/**
 * Registers the service on `owner` unless it is there already. The examples app only resolves
 * services from `app/services/`, so the demo registers its own at runtime.
 */
export function registerValuesService(owner: Owner): void {
  if (!owner.factoryFor(`service:${SERVICE_NAME}`)) {
    owner.register(`service:${SERVICE_NAME}`, ProvideInjectValues);
  }
}
