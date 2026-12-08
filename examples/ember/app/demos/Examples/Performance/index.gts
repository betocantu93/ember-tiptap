// Port of demos/src/Examples/Performance (tiptap v3.35.2).
// React counts component renders and toggles `shouldRerenderOnTransaction`. ember-tiptap's
// editor is autotracked (that option is ignored), so the two modes here are the two ways a
// toolbar can read state: through `useEditorState` (recomputed only when the selected value
// changes) or straight from the editor (recomputed on every transaction). The counter shows how
// often the toolbar state was recomputed. See editor-instance.gts.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import EditorInstance from './editor-instance.gts';
import './styles.scss';

export default class Performance extends Component {
  @tracked shouldOptimizeRendering = true;

  @tracked rendered = true;

  optimize = () => {
    this.shouldOptimizeRendering = true;
  };

  renderEveryTransaction = () => {
    this.shouldOptimizeRendering = false;
  };

  toggleRendered = () => {
    this.rendered = !this.rendered;
  };

  <template>
    <div class="control-group">
      <div class="switch-group">
        <label>
          <input
            type="radio"
            name="option-switch"
            {{on "change" this.optimize}}
            checked={{this.shouldOptimizeRendering}}
          />
          Optimize rendering
        </label>
        <label>
          <input
            type="radio"
            name="option-switch"
            {{on "change" this.renderEveryTransaction}}
            checked={{if this.shouldOptimizeRendering false true}}
          />
          Render every transaction (default behavior)
        </label>
      </div>
      <button type="button" {{on "click" this.toggleRendered}}>Toggle rendered</button>
    </div>
    {{#if this.rendered}}
      <EditorInstance @shouldOptimizeRendering={{this.shouldOptimizeRendering}} />
    {{/if}}
  </template>
}
