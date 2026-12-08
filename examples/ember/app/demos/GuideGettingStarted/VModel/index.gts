// Port of demos/src/GuideGettingStarted/VModel (tiptap v3.35.2).
// Vue-only upstream (`v-model`). Ember has no two-way binding: the editor component takes the
// content as `@value` and reports changes with `@onUpdate`, and the demo keeps it in tracked state.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import Editor from './editor.gts';
import './styles.scss';

export default class VModel extends Component {
  @tracked content = '<p>An Ember wrapper component for Tiptap to use <code>@value</code> and <code>@onUpdate</code> (Vue’s <code>v-model</code>).</p>';

  updateContent = (value: string) => {
    this.content = value;
  };

  <template>
    <div>
      <Editor @value={{this.content}} @onUpdate={{this.updateContent}} />

      <div class="output-group">
        <label>Content</label>
        <code>{{this.content}}</code>
      </div>
    </div>
  </template>
}
