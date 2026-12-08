import Component from '@glimmer/component';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';
import { BubbleMenu } from 'ember-tiptap/menus';

interface ToolbarState {
  isBold: boolean;
  isItalic: boolean;
  isStrike: boolean;
}

const activeClass = (active: boolean) => (active ? 'is-active' : '');

/**
 * React counts how often the component function runs. Glimmer has no component re-render: a
 * template only re-evaluates what changed. The equivalent of "a render" here is the toolbar
 * state being recomputed, which re-renders the bubble menu's buttons, so that is what we count.
 */
export default class EditorInstance extends Component<{ Args: { shouldOptimizeRendering: boolean } }> {
  renderCount = 0;

  editor = useEditor(this, {
    /**
     * This option gives us the control to enable the default behavior of rendering the editor immediately.
     */
    immediatelyRender: true,
    extensions: [StarterKit],
    content: `
    <p>
      A highly optimized editor that only re-renders when it’s necessary.
    </p>
    `,
  });

  /**
   * This allows us to select the editor state we want to use in our component.
   */
  currentEditorState = useEditorState(this, {
    /**
     * The editor instance we want to use.
     */
    editor: this.editor,
    /**
     * This selector allows us to select the data we want to use in our component.
     * It is evaluated on every editor transaction and compared to it's previously returned value.
     */
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold'),
      isItalic: ctx.editor.isActive('italic'),
      isStrike: ctx.editor.isActive('strike'),
    }),
    /**
     * This function allows us to customize the equality check for the selector.
     * By default it is a deep-equal check.
     */
    equalityFn: (prev, next) => {
      // A deep-equal function would probably be more maintainable here, but, we use a shallow one to show that it can be customized.
      if (!next) {
        return false;
      }
      return prev.isBold === next.isBold && prev.isItalic === next.isItalic && prev.isStrike === next.isStrike;
    },
  });

  /**
   * "Optimize rendering" reads the selected state, which only changes when the marks change.
   * "Render every transaction" (React's `shouldRerenderOnTransaction: true`) reads the editor
   * directly: the editor is autotracked, so this recomputes on every transaction.
   */
  get toolbarState(): ToolbarState {
    if (this.args.shouldOptimizeRendering) {
      return this.currentEditorState.current;
    }

    return {
      isBold: this.editor.isActive('bold'),
      isItalic: this.editor.isActive('italic'),
      isStrike: this.editor.isActive('strike'),
    };
  }

  // Re-evaluated by the template whenever `toolbarState` is invalidated.
  countRender = (_state: ToolbarState) => {
    this.renderCount += 1;

    return this.renderCount;
  };

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.editor.chain().focus().toggleItalic().run();
  toggleStrike = () => this.editor.chain().focus().toggleStrike().run();

  <template>
    <div>
      <div class="control-group">
        <div>
          Number of renders: <span id="render-count">{{this.countRender this.toolbarState}}</span>
        </div>
      </div>
      <BubbleMenu class="bubble-menu" @editor={{this.editor}}>
        <button type="button" {{on "click" this.toggleBold}} class={{activeClass this.toolbarState.isBold}}>
          Bold
        </button>
        <button type="button" {{on "click" this.toggleItalic}} class={{activeClass this.toolbarState.isItalic}}>
          Italic
        </button>
        <button type="button" {{on "click" this.toggleStrike}} class={{activeClass this.toolbarState.isStrike}}>
          Strike
        </button>
      </BubbleMenu>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
