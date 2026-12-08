import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import type { TNote } from './types.ts';

export default class Note extends Component<{ Args: { note: TNote } }> {
  @tracked modelValue = this.args.note.content;

  onInput = (event: Event) => {
    this.modelValue = (event.target as HTMLTextAreaElement).value;
  };

  <template>
    <textarea value={{this.modelValue}} {{on "input" this.onInput}}></textarea>
  </template>
}
