# Services in node views

Node views render through `<EditorContent>`'s portals, in your app's component tree, so they have your
app's owner: `@service` works, like everywhere else. This is the Ember version of React context and
Vue's provide/inject in node views.

```gts
import Component from '@glimmer/component';
import { service } from '@ember/service';
import { NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';
import type CurrentUser from '../services/current-user';

export default class Mention extends Component<EmberNodeViewSignature> {
  @service declare currentUser: CurrentUser;

  <template>
    <NodeViewWrapper @as="span" class={{if this.isMe "me"}}>@{{@node.attrs.label}}</NodeViewWrapper>
  </template>
}
```

Components rendered with `EmberRenderer` (suggestion popups, widgets) get the editor's owner too:
`useEditor(this, …)` records it, and `<EditorContent>` sets it for editors created elsewhere.

<EmberDemo name="Examples/InteractivityComponentProvideInject" />
