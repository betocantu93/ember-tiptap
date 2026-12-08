// Port of demos/src/GuideNodeViews/ReactComponentContext (tiptap v3.35.2).
// React context becomes an Ember service: the demo registers it on the app's owner (when nobody
// has yet) and "provides" the value by setting it; the node view reads it with `@service`.
import Component from '@glimmer/component';
import { getOwner, type default as Owner } from '@ember/owner';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import NodeViewContextService, { SERVICE_NAME } from './context.ts';
import EmberComponent from './extension.ts';
import './styles.scss';

const contextValue = {
  value: 'Hi from an Ember service!',
};

export default class ReactComponentContext extends Component {
  constructor(owner: Owner, args: object) {
    super(owner, args);

    const appOwner = getOwner(this)!;
    const fullName = `service:${SERVICE_NAME}` as const;

    if (!appOwner.factoryFor(fullName)) {
      appOwner.register(fullName, NodeViewContextService);
    }

    // Upstream: `<Context.Provider value={contextValue}>`.
    (appOwner.lookup(fullName) as NodeViewContextService).value = contextValue.value;
  }

  editor = useEditor(this, {
    extensions: [StarterKit, EmberComponent],
    content: `
    <p>
      This is still the text editor you’re used to, but enriched with node views.
    </p>
    <react-component count="0"></react-component>
    <p>
      Did you see that? That’s an Ember component. We are really living in the future.
    </p>
    `,
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
