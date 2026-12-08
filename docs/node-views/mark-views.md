# Mark views

Marks can render through a component too:

```ts
import { Mark } from '@tiptap/core';
import { EmberMarkViewRenderer } from 'ember-tiptap';
import Highlight from './highlight.gts';

export default Mark.create({
  name: 'highlight',
  parseHTML: () => [{ tag: 'mark' }],
  renderHTML: () => ['mark', 0],
  addMarkView() {
    return EmberMarkViewRenderer(Highlight);
  },
});
```

```gts
import type { TOC } from '@ember/component/template-only';
import { MarkViewContent, type EmberMarkViewSignature } from 'ember-tiptap';

const Highlight: TOC<EmberMarkViewSignature> = <template>
  <mark class="fancy"><MarkViewContent /></mark>
</template>;
```

Args: `@editor @mark @view @inline @extension @HTMLAttributes @updateAttributes`. Options: `as`
(default `span`), `className`, `attrs`.

<EmberDemo name="GuideMarkViews/ReactComponent" />
