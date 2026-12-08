// Not an upstream demo: the harness scripts/perf.mjs measures typing in a long document with a
// 24-button toolbar that reads the editor directly (?mode=direct) or through useEditorState
// (?mode=state, the default). Render counts go to window.__toolbarRenders.
import Component from '@glimmer/component';
import type { Editor } from '@tiptap/core';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

declare global {
  interface Window {
    __toolbarRenders?: number;
  }
}

const marks = ['bold', 'italic', 'strike', 'code'] as const;
const nodes = ['paragraph', 'blockquote', 'codeBlock', 'bulletList', 'orderedList'] as const;
const levels = [1, 2, 3, 4, 5, 6] as const;

function select(editor: Editor) {
  return {
    marks: marks.map((name) => editor.isActive(name)),
    nodes: nodes.map((name) => editor.isActive(name)),
    headings: levels.map((level) => editor.isActive('heading', { level })),
    canUndo: editor.can().undo(),
    canRedo: editor.can().redo(),
  };
}

type Selected = ReturnType<typeof select>;

function countRender(state: Selected): Selected {
  window.__toolbarRenders = (window.__toolbarRenders ?? 0) + 1;

  return state;
}

const Buttons = <template>
  {{#let (countRender @state) as |s|}}
    <div class="control-group"><div class="button-group">
      {{#each s.marks as |active|}}<button type="button" class={{if active "is-active"}}>mark</button>{{/each}}
      {{#each s.nodes as |active|}}<button type="button" class={{if active "is-active"}}>node</button>{{/each}}
      {{#each s.headings as |active|}}<button type="button" class={{if active "is-active"}}>H</button>{{/each}}
      <button type="button" disabled={{if s.canUndo false true}}>Undo</button>
      <button type="button" disabled={{if s.canRedo false true}}>Redo</button>
    </div></div>
  {{/let}}
</template> satisfies import('@ember/component/template-only').TOC<{ Args: { state: Selected } }>;

class StateToolbar extends Component<{ Args: { editor: Editor } }> {
  state = useEditorState(this, { editor: () => this.args.editor, selector: ({ editor }) => select(editor) });

  <template><Buttons @state={{this.state.current}} /></template>
}

class DirectToolbar extends Component<{ Args: { editor: Editor } }> {
  // reads the autotracked editor: re-runs after every transaction
  get state(): Selected {
    return select(this.args.editor);
  }

  <template><Buttons @state={{this.state}} /></template>
}

const paragraph =
  '<p>Lorem ipsum dolor sit amet, <strong>consectetur</strong> adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.</p>';

export default class Typing extends Component {
  mode = new URLSearchParams(window.location.search).get('mode') ?? 'state';

  editor = useEditor(this, {
    extensions: [StarterKit],
    content: Array.from({ length: 1000 }, (_, i) => (i % 25 === 0 ? `<h2>Section ${i / 25 + 1}</h2>` : paragraph)).join(''),
  });

  get direct(): boolean {
    return this.mode === 'direct';
  }

  <template>
    {{#if this.direct}}
      <DirectToolbar @editor={{this.editor}} />
    {{else}}
      <StateToolbar @editor={{this.editor}} />
    {{/if}}
    <EditorContent @editor={{this.editor}} />
  </template>
}
