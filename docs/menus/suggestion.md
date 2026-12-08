# Suggestion: mentions and slash commands

`@tiptap/suggestion` (used by `@tiptap/extension-mention` and slash-command extensions) calls your
`render()` hooks; render the list with a Glimmer component through `EmberRenderer`, like upstream's
React demos do with `ReactRenderer`:

```ts
import { computePosition, flip, shift } from '@floating-ui/dom';
import { EmberRenderer } from 'ember-tiptap';
import MentionList from './mention-list.gts';

export default {
  items: ({ query }) => people.filter((p) => p.toLowerCase().startsWith(query.toLowerCase())).slice(0, 5),

  render: () => {
    let renderer: EmberRenderer<MentionList>;

    const place = (props) => {
      const rect = props.clientRect?.();
      if (!rect) return;
      computePosition({ getBoundingClientRect: () => rect }, renderer.element, {
        placement: 'bottom-start',
        strategy: 'absolute',
        middleware: [shift(), flip()],
      }).then(({ x, y, strategy }) => {
        Object.assign(renderer.element.style, { position: strategy, left: `${x}px`, top: `${y}px` });
      });
    };

    return {
      onStart: (props) => {
        renderer = new EmberRenderer(MentionList, {
          editor: props.editor,
          props: { items: props.items, command: props.command },
        });
        document.body.appendChild(renderer.element);
        place(props);
      },
      onUpdate: (props) => {
        renderer.updateProps({ items: props.items, command: props.command });
        place(props);
      },
      onKeyDown: (props) => {
        if (props.event.key === 'Escape') {
          renderer.destroy();
          return true;
        }
        return renderer.ref?.onKeyDown(props) ?? false;
      },
      onExit: () => renderer.destroy(),
    };
  },
};
```

The list component exposes `onKeyDown` by passing itself to `@ref` (the equivalent of React's
`forwardRef` + `useImperativeHandle`):

```gts
export default class MentionList extends Component<{ Args: { items: string[]; command: Function; ref?: Function } }> {
  @tracked selectedIndex = 0;

  constructor(owner, args) {
    super(owner, args);
    args.ref?.(this);
  }

  onKeyDown = ({ event }) => {
    if (event.key === 'ArrowDown') { /* … */ return true; }
    if (event.key === 'Enter') { this.select(this.selectedIndex); return true; }
    return false;
  };
}
```

`EmberRenderer` renders with the editor's owner, so services work in the popup. `destroy()` also
removes `renderer.element` from the document.

<EmberDemo name="Nodes/Mention" />

## Slash commands

<EmberDemo name="Experiments/Commands" />
