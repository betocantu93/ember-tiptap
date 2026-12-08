/**
 * The bridge between VitePress (Vue) and Ember: everything that touches Ember at runtime lives here
 * and in the demo components (examples/ember/app/demos, shared with the examples app), and is only
 * loaded in the browser (see EmberMount.vue).
 *
 * Demos render with `renderComponent` (public in `@ember/renderer`) into the page. Its default
 * owner is a plain `{}`, which has no `lookup`: demos that inject services (node views reading a
 * service, the provide/inject example) need a real owner. So the docs boot one application instance
 * with the examples app's services and pass it as the owner of every demo.
 */
import { renderComponent } from '@ember/renderer';
import EmberApp from 'ember-strict-application-resolver';

import '../../../examples/ember/app/demos/demo.scss';

class DocsApp extends EmberApp {
  modules = {
    ...import.meta.glob('../../../examples/ember/app/services/**/*', { eager: true }),
  };
}

let ownerPromise: Promise<object> | undefined;

function owner(): Promise<object> {
  ownerPromise ??= (async () => {
    const app = DocsApp.create({ autoboot: false });

    await app.boot();

    const instance = app.buildInstance();

    await instance.boot();

    return instance;
  })();

  return ownerPromise;
}

export async function mount(component: object, into: Element): Promise<{ destroy(): void }> {
  return renderComponent(component, { into, owner: await owner() });
}
