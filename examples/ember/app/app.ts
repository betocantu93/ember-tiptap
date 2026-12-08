import EmberApp from 'ember-strict-application-resolver';
import EmberRouter from '@ember/routing/router';

import './demos/demo.scss';

class Router extends EmberRouter {
  location = 'history';
  rootURL = '/';
}

Router.map(function () {
  // The upstream e2e specs visit /src/<Category>/<Demo>/<Framework>/ (React, Vue, Svelte); every
  // framework segment, and Ember, serves the Ember port.
  this.route('demo', { path: '/src/*path' });
});

export class App extends EmberApp {
  modules = {
    './router': Router,
    ...import.meta.glob('./routes/**/*', { eager: true }),
    ...import.meta.glob('./templates/**/*', { eager: true }),
    ...import.meta.glob('./services/**/*', { eager: true }),
  };
}
