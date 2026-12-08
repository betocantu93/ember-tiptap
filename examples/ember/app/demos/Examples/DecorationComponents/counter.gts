import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { EmberRendererRefArgs, EmberWidgetDecorationProps } from 'ember-tiptap';

interface CounterArgs extends EmberWidgetDecorationProps, EmberRendererRefArgs {
  index: number;
}

const plusOne = (n: number) => n + 1;

/**
 * A small interactive widget rendered into a ProseMirror widget decoration.
 *
 * It keeps its own `count` state. Because the widget is keyed by a stable id,
 * editing the document reuses this exact component instance instead of
 * remounting it — so the count survives while you type.
 */
export default class Counter extends Component<{ Args: CounterArgs }> {
  @tracked count = 0;

  increment = () => {
    this.count += 1;
  };

  <template>
    <button type="button" class="decoration-counter" {{on "click" this.increment}}>
      ¶ {{plusOne @index}} · 👍 {{this.count}}
    </button>
  </template>
}
