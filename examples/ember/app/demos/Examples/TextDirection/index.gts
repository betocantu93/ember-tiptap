// Port of demos/src/Examples/TextDirection (tiptap v3.35.2).
// Upstream re-creates the editor when the global direction changes (`useEditor(…, [globalDirection])`).
// `useEditor` has no deps array; the Ember way to get a new editor is to render a new component, so
// the editor lives in <DirectionEditor>, rendered once per direction (keyed `{{#each}}`).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { type Editor, EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

type Direction = 'ltr' | 'rtl' | 'auto' | undefined;

const extensions = [StarterKit];

const content = `
<h2>Text Direction Support</h2>
<p>This demo showcases the text direction feature in Tiptap. You can set the global text direction for all content, or apply it to specific nodes using commands.</p>

<h3>English Text (LTR)</h3>
<p>This is a paragraph in English, which is a left-to-right language. The text flows naturally from left to right.</p>

<h3>Arabic Text (RTL)</h3>
<p>هذا مثال على نص باللغة العربية. اللغة العربية تُكتب من اليمين إلى اليسار.</p>

<h3>Hebrew Text (RTL)</h3>
<p>זהו דוגמה לטקסט בעברית. עברית נכתבת מימין לשמאל.</p>

<h3>Bidirectional Text</h3>
<p>This paragraph contains both English and Arabic: مرحبا بك في Tiptap! This demonstrates how the auto direction works.</p>
<p>Another example: Hello העולם שלום World!</p>

<h3>Lists</h3>
<ul>
  <li>English list item</li>
  <li>عنصر قائمة عربي</li>
  <li>Mixed: English and عربي together</li>
</ul>

<ol>
  <li>First item</li>
  <li>البند الثاني</li>
  <li>Third item: עברית</li>
</ol>

<blockquote>
  <p>This is a blockquote with مختلط mixed content.</p>
</blockquote>
`;

class MenuBar extends Component<{
  Args: { editor: Editor; globalDirection: Direction; setGlobalDirection: (dir: Direction) => void };
}> {
  activeClass = (dir: Direction) => (this.args.globalDirection === dir ? 'is-active' : '');

  setDirection = (dir: 'ltr' | 'rtl' | 'auto') => this.args.editor.chain().focus().setTextDirection(dir).run();
  unsetDirection = () => this.args.editor.chain().focus().unsetTextDirection().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <strong>Global Direction:</strong>
        <button type="button" {{on "click" (fn @setGlobalDirection undefined)}} class={{this.activeClass undefined}}>
          None
        </button>
        <button type="button" {{on "click" (fn @setGlobalDirection "ltr")}} class={{this.activeClass "ltr"}}>
          LTR
        </button>
        <button type="button" {{on "click" (fn @setGlobalDirection "rtl")}} class={{this.activeClass "rtl"}}>
          RTL
        </button>
        <button type="button" {{on "click" (fn @setGlobalDirection "auto")}} class={{this.activeClass "auto"}}>
          Auto
        </button>
      </div>

      <div class="button-group">
        <strong>Set Direction on Selection:</strong>
        <button type="button" {{on "click" (fn this.setDirection "ltr")}}>
          Set LTR
        </button>
        <button type="button" {{on "click" (fn this.setDirection "rtl")}}>
          Set RTL
        </button>
        <button type="button" {{on "click" (fn this.setDirection "auto")}}>
          Set Auto
        </button>
        <button type="button" {{on "click" this.unsetDirection}}>
          Unset Direction
        </button>
      </div>
    </div>
  </template>
}

class DirectionEditor extends Component<{
  Args: { globalDirection: Direction; setGlobalDirection: (dir: Direction) => void };
}> {
  editor = useEditor(this, {
    extensions,
    textDirection: this.args.globalDirection,
    content,
  });

  <template>
    <MenuBar @editor={{this.editor}} @globalDirection={{@globalDirection}} @setGlobalDirection={{@setGlobalDirection}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}

export default class TextDirection extends Component {
  @tracked globalDirection: Direction = 'auto';

  setGlobalDirection = (dir: Direction) => {
    this.globalDirection = dir;
  };

  // One item per direction: a new direction renders a new <DirectionEditor>, so a new editor.
  get editors(): string[] {
    return [this.globalDirection ?? 'none'];
  }

  <template>
    <div>
      {{#each this.editors key="@identity" as |_key|}}
        <DirectionEditor @globalDirection={{this.globalDirection}} @setGlobalDirection={{this.setGlobalDirection}} />
      {{/each}}
    </div>
  </template>
}
