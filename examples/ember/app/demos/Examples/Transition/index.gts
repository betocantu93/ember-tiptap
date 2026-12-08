// Port of demos/src/Examples/Transition (tiptap v3.35.2), from the Vue version (there is no React
// one). Upstream shows and hides editors inside Vue's `<transition name="fade">`: one editor owned
// by the page (its view is unmounted and remounted by <EditorContent>), and one created by a child
// component (a new editor every time it is shown). Ember has no built-in transition component, so
// ./fade-toggle.gts applies the same fade classes and keeps the block rendered until the leave
// transition ends.
import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import VueComponent from './extension.ts';
import FadeToggle from './fade-toggle.gts';
import { note } from './note.ts';
import ParentComponent from './parent-component.gts';
import './styles.scss';

export default class Transition extends Component {
  editor = useEditor(this, {
    content: note.content,
    editorProps: {
      attributes: {
        class: 'textarea',
      },
    },
    extensions: [StarterKit, VueComponent],
  });

  <template>
    {{! Transition with editor in the same component }}
    <div>
      <FadeToggle @id="toggle-direct-editor" @showLabel="Show direct editor" @hideLabel="Hide direct editor">
        <EditorContent @editor={{this.editor}} />
      </FadeToggle>
    </div>

    <hr />

    {{! Transition with editor in a child component }}
    <div>
      <FadeToggle @id="toggle-nested-editor" @showLabel="Show nested editor" @hideLabel="Hide nested editor">
        <ParentComponent />
      </FadeToggle>
    </div>
  </template>
}
