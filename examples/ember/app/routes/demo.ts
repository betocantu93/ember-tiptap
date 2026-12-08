import Route from '@ember/routing/route';

import { demoIdFromPath, loadDemo } from '#app/demos/index.ts';

export interface DemoModel {
  id: string;
  component: object | undefined;
}

export default class DemoRoute extends Route {
  async model(params: { path: string }): Promise<DemoModel> {
    const id = demoIdFromPath(params.path);

    document.title = id;

    return { id, component: await loadDemo(id) };
  }
}
