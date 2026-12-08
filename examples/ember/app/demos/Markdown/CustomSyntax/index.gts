// Port of demos/src/Markdown/CustomSyntax (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Image from '@tiptap/extension-image';
import { TableKit } from '@tiptap/extension-table';
import { Markdown } from '@tiptap/markdown';
import StarterKit from '@tiptap/starter-kit';
import {
  createAtomBlockMarkdownSpec,
  createBlockMarkdownSpec,
  createInlineMarkdownSpec,
  EditorContent,
  Mark,
  type MarkdownParseResult,
  Node,
  useEditor,
} from 'ember-tiptap';

import './styles.scss';

const CustomNode = Node.create({
  name: 'custom',
  group: 'block',
  content: 'block*',

  renderHTML() {
    return ['div', { 'data-type': 'custom' }, 0];
  },

  parseHTML() {
    return [
      {
        tag: 'div[data-type="custom"]',
      },
    ];
  },

  ...createBlockMarkdownSpec({
    nodeName: 'custom',
    content: 'block',
  }),
});

const CustomAtom = Node.create({
  name: 'customAtom',
  group: 'block',
  atom: true,

  renderHTML() {
    return ['div', { 'data-type': 'atom' }];
  },

  parseHTML() {
    return [
      {
        tag: 'div[data-type="atom"]',
      },
    ];
  },

  addNodeView() {
    return () => {
      const el = document.createElement('div');

      el.setAttribute('data-type', 'atom');
      el.textContent = 'This is an atom node.';

      return {
        dom: el,
      };
    };
  },

  ...createAtomBlockMarkdownSpec({
    nodeName: 'atom',
  }),
});

const CustomInline = Node.create({
  name: 'customInline',
  group: 'inline',
  inline: true,
  content: 'inline*',

  renderHTML() {
    return ['span', { 'data-type': 'inline' }, 0];
  },

  parseHTML() {
    return [
      {
        tag: 'span[data-type="inline"]',
      },
    ];
  },

  ...createInlineMarkdownSpec({
    nodeName: 'customInline',
    // upstream also passes `content: 'inline'`, which createInlineMarkdownSpec does not take
  }),
});

const CustomMark = Mark.create({
  name: 'customMark',

  renderHTML() {
    return ['span', { 'data-type': 'mark' }, 0];
  },

  parseHTML() {
    return [
      {
        tag: 'span[data-type="mark"]',
      },
    ];
  },

  renderMarkdown(node, helpers) {
    return `=>${helpers.renderChildren(node)}<=`;
  },

  parseMarkdown(token, helpers) {
    // As upstream; `applyMark` returns a mark result, which the typings do not expect as `content`.
    return {
      type: this.name,
      content: helpers.applyMark('customMark', helpers.parseInline(token.tokens || [])),
    } as unknown as MarkdownParseResult;
  },

  markdownTokenizer: {
    name: 'customMark',
    level: 'inline',
    start(src) {
      return src.indexOf('=>');
    },
    tokenize(src, _tokens, lexer) {
      const rule = /^(=>)([\s\S]+?)(<=)/;
      const match = rule.exec(src);

      if (!match) {
        return undefined;
      }

      const innerContent = (match[2] ?? '').trim();

      return {
        type: 'customMark',
        raw: match[0],
        text: innerContent,
        tokens: lexer.inlineTokens(innerContent),
      };
    },
  },
});

export default class CustomSyntax extends Component {
  @tracked serializedContent = '';

  editor = useEditor(this, {
    extensions: [Markdown, StarterKit, Image, TableKit, CustomNode, CustomAtom, CustomInline, CustomMark],
    content: `
      <p>In this demo, you can see how to define custom syntax for Markdown.</p>
      <div data-type="custom">
        <p>This is a custom node.</p>
      </div>
      <div data-type="custom">
        <p>We also support nested nodes.</p>

        <div data-type="custom">
          <p>This is a custom node.</p>
        </div>
      </div>
      <div data-type="atom"></div>
      <p>
        This is a <span data-type="mark">paragraph</span> with a <span data-type="inline">custom inline node</span>.
      </p>
      <p>Feel free to edit this document to see the live-changes.</p>
    `,
    onUpdate: ({ editor: currentEditor }) => {
      this.serializedContent = currentEditor.getMarkdown();
    },
    onCreate: ({ editor: currentEditor }) => {
      this.serializedContent = currentEditor.getMarkdown();
    },
  });

  <template>
    <div class="grid">
      <EditorContent class="editor-wrapper" @editor={{this.editor}} />
      <div class="preview">
        <pre>{{this.serializedContent}}</pre>
      </div>
    </div>
  </template>
}
