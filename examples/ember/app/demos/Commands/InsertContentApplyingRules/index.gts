// Port of demos/src/Commands/InsertContentApplyingRules (tiptap v3.35.2).
// React's `useCurrentEditor()` becomes the editor yielded by `<EditorProvider>`'s `slotBefore` block.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import StarterKit from '@tiptap/starter-kit';
import { EditorProvider, type Editor } from 'ember-tiptap';

import './styles.scss';

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  @tracked useInputRules = true;
  @tracked usePasteRules = false;

  toggleInputRules = () => {
    this.useInputRules = !this.useInputRules;
  };

  togglePasteRules = () => {
    this.usePasteRules = !this.usePasteRules;
  };

  insert = (value: string) => {
    this.args.editor
      .chain()
      .insertContent(value, {
        applyInputRules: this.useInputRules,
        applyPasteRules: this.usePasteRules,
      })
      .focus()
      .run();
  };

  <template>
    <div class="control-group">
      <div>
        <label>
          <input type="checkbox" checked={{this.useInputRules}} {{on "change" this.toggleInputRules}} />
          Apply input rules
        </label>
        <label>
          <input type="checkbox" checked={{this.usePasteRules}} {{on "change" this.togglePasteRules}} />
          Apply paste rules
        </label>
      </div>

      <div class="button-group">
        <button type="button" {{on "click" (fn this.insert "-")}} data-test-1>
          Insert "-"
        </button>
        <button type="button" {{on "click" (fn this.insert " ")}} data-test-2>
          Insert " "
        </button>
        <button type="button" {{on "click" (fn this.insert "A")}} data-test-3>
          Insert "A"
        </button>

        <br />

        <button type="button" {{on "click" (fn this.insert "*this is")}} data-test-4>
          Insert "*this is"
        </button>
        <button type="button" {{on "click" (fn this.insert " a test*")}} data-test-5>
          Insert " a test*"
        </button>
        <button type="button" {{on "click" (fn this.insert " a test*, whooho")}} data-test-6>
          Insert " a test*, whooho."
        </button>
        <button type="button" {{on "click" (fn this.insert "*this is a test*, whooho.")}} data-test-7>
          Insert "*this is a test*, whooho."
        </button>
        <button type="button" {{on "click" (fn this.insert "*this is a test*")}} data-test-8>
          Insert "*this is a test*"
        </button>
      </div>
    </div>
  </template>
}

const options = {
  extensions: [StarterKit],
  content: '',
};

<template>
  <EditorProvider @options={{options}}>
    <:slotBefore as |editor|><MenuBar @editor={{editor}} /></:slotBefore>
  </EditorProvider>
</template>
