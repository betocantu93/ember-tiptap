// Port of demos/src/Markdown/Full (tiptap v3.35.2).
// The custom node view is a Glimmer component (EmberNodeViewRenderer); its markdown syntax keeps
// upstream's `:::react` name so the shared content parses unchanged.
import 'katex/dist/katex.min.css';

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { TOC } from '@ember/component/template-only';
import { htmlSafe } from '@ember/template';
import { createBlockMarkdownSpec, Node } from '@tiptap/core';
import { Details, DetailsContent, DetailsSummary } from '@tiptap/extension-details';
import { Highlight } from '@tiptap/extension-highlight';
import { Image } from '@tiptap/extension-image';
import { TaskItem, TaskList } from '@tiptap/extension-list';
import { Mathematics } from '@tiptap/extension-mathematics';
import { Mention } from '@tiptap/extension-mention';
import { TableKit } from '@tiptap/extension-table';
import { Twitch } from '@tiptap/extension-twitch';
import { Youtube } from '@tiptap/extension-youtube';
import { Markdown } from '@tiptap/markdown';
import StarterKit from '@tiptap/starter-kit';
import {
  EditorContent,
  EmberNodeViewRenderer,
  NodeViewContent,
  NodeViewWrapper,
  useEditor,
  type EmberNodeViewSignature,
} from 'ember-tiptap';

import { mdContent } from './content.ts';
import './styles.scss';

const boxStyle = htmlSafe(
  'border: 2px solid #3b82f6; border-radius: 8px; padding: 16px; margin: 8px 0; background-color: #eff6ff;',
);
const titleStyle = htmlSafe('margin: 0 0 8px 0; color: #1e40af;');
const textStyle = htmlSafe('margin: 0; color: #374151;');

const or = (value: unknown, fallback: string) => (value ? String(value as string) : fallback);

// Custom Ember component for demonstration
const CustomEmberComponent: TOC<EmberNodeViewSignature> = <template>
  <NodeViewWrapper class="custom-react-node">
    <div style={{boxStyle}}>
      <h4 style={{titleStyle}}>Custom Ember Component</h4>
      <p style={{textStyle}}>
        {{or @node.attrs.content "This is a custom Ember node view!"}}
      </p>
      <div>
        <NodeViewContent />
      </div>
    </div>
  </NodeViewWrapper>
</template>;

// Custom node extension with an Ember node view
const CustomReactNode = Node.create({
  name: 'customReactNode',

  group: 'block',

  content: 'block+',

  addAttributes() {
    return {
      content: {
        default: 'This is a custom Ember node view!',
      },
    };
  },

  parseHTML() {
    return [
      {
        tag: 'div[data-type="custom-react-node"]',
      },
    ];
  },

  renderHTML({ HTMLAttributes }) {
    return ['div', { 'data-type': 'custom-react-node', ...HTMLAttributes }, 0];
  },

  addNodeView() {
    return EmberNodeViewRenderer(CustomEmberComponent);
  },

  markdownTokenName: 'customReactNode',

  ...createBlockMarkdownSpec({
    nodeName: 'customReactNode',
    name: 'react',
  }),
});

export default class Full extends Component {
  @tracked markdownInput = mdContent;
  @tracked error: string | null = null;

  editor = useEditor(this, {
    extensions: [
      Markdown,
      StarterKit,
      Details,
      DetailsSummary,
      DetailsContent,
      TaskList,
      TaskItem.configure({
        nested: true,
      }),
      Youtube.configure({
        inline: false,
        width: 480,
        height: 320,
      }),
      Twitch.configure({
        inline: false,
        width: 480,
        height: 320,
        parent: window.location.hostname,
      }),
      Image,
      TableKit,
      Highlight,
      Mention.configure({
        HTMLAttributes: {
          class: 'mention',
        },
        suggestions: [
          {
            char: '@',
            items: ({ query }) => {
              return [
                'Lea Thompson',
                'Cyndi Lauper',
                'Tom Cruise',
                'Madonna',
                'Jerry Hall',
                'Joan Collins',
                'Winona Ryder',
                'Christina Applegate',
              ]
                .filter((item) => item.toLowerCase().startsWith(query.toLowerCase()))
                .slice(0, 5);
            },
          },
          {
            char: '#',
            items: ({ query }) => {
              return ['bug', 'feature', 'enhancement', 'documentation', 'help-wanted', 'priority-high', 'priority-low']
                .filter((item) => item.toLowerCase().startsWith(query.toLowerCase()))
                .slice(0, 5);
            },
          },
        ],
      }),
      Mathematics,
      CustomReactNode,
    ],
    content: '# Markdown Test\n\nClick **"Parse Markdown"** to load content from the left panel.',
    contentType: 'markdown',
  });

  get cannotParse(): boolean {
    return !this.markdownInput.trim();
  }

  parseMarkdown = () => {
    if (!this.editor.markdown) {
      this.error = 'Editor or MarkdownManager not available';
      return;
    }

    try {
      this.error = null;
      this.editor.commands.setContent(this.markdownInput, { contentType: 'markdown' });
    } catch (err) {
      console.error(err);
      this.error = `Error parsing markdown: ${err instanceof Error ? err.message : String(err)}`;
    }
  };

  getEditorAsMarkdown(): string {
    try {
      return this.editor.getMarkdown();
    } catch {
      return this.editor.getText();
    }
  }

  extractMarkdown = () => {
    this.markdownInput = this.getEditorAsMarkdown();
  };

  toggleBold = () => this.editor.commands.toggleBold();
  toggleItalic = () => this.editor.commands.toggleItalic();

  onInput = (event: Event) => {
    this.markdownInput = (event.target as HTMLTextAreaElement).value;
  };

  <template>
    <div class="markdown-parser-demo">
      <div class="control-group">
        <div class="button-group">
          <button type="button" disabled={{this.cannotParse}} {{on "click" this.parseMarkdown}}>
            Parse Markdown →
          </button>

          <button type="button" {{on "click" this.extractMarkdown}}>
            ← Extract Markdown
          </button>
        </div>
        <div class="button-group">
          <button type="button" {{on "click" this.toggleBold}}>
            Bold
          </button>
          <button type="button" {{on "click" this.toggleItalic}}>
            Italic
          </button>
        </div>
      </div>

      {{#if this.error}}
        <div class="error">{{this.error}}</div>
      {{/if}}

      <div class="split">
        <div class="input-panel">
          <div class="panel-label">Markdown Input</div>
          <textarea
            class="markdown-input"
            value={{this.markdownInput}}
            placeholder="Enter markdown here..."
            {{on "input" this.onInput}}
          ></textarea>
        </div>

        <div class="editor-panel">
          <div class="panel-label">Tiptap Editor</div>
          <div class="editor-container">
            <EditorContent @editor={{this.editor}} />
          </div>
        </div>
      </div>
    </div>
  </template>
}
