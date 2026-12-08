// Port of demos/src/Examples/StaticRendering (tiptap v3.35.2).
// Deliberate difference: the "React" tab (`renderToReactElement`) is an "Ember" tab. It renders the
// JSON to DOM with static-renderer's generic `renderToElement` (render-to-dom.ts), and the
// paragraph mapping is a host element that a Glimmer component (with its click counter) is
// rendered into with `{{#in-element}}`. Only React-free entry points of
// @tiptap/static-renderer are imported (its root entry imports React).
import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { htmlSafe } from '@ember/template';
import type { JSONContent } from '@tiptap/core';
import StarterKit from '@tiptap/starter-kit';
import { renderToMarkdown } from '@tiptap/static-renderer/pm/markdown';
import { renderToHTMLString } from '@tiptap/static-renderer/pm/html-string';
import { EditorProvider, type UseEditorOptions } from 'ember-tiptap';
import { modifier } from 'ember-modifier';

import MenuBar from './menu-bar.gts';
import { renderToDOM } from './render-to-dom.ts';
import StaticParagraph from './static-paragraph.gts';
import './styles.scss';

const extensions = [StarterKit];

const content = `
<h2>
  Hi there,
</h2>
<p>
  this is a <em>basic</em> example of <strong>Tiptap</strong>. Sure, there are all kind of basic text styles you’d probably expect from a text editor. But wait until you see the lists:
</p>
<ul>
  <li>
    That’s a bullet list with one …
  </li>
  <li>
    … or two list items.
  </li>
</ul>
<p>
  Isn’t that great? And all of that is editable. But wait, there’s more. Let’s try a code block:
</p>
<pre><code class="language-css">body {
  display: none;
}</code></pre>
<p>
  I know, I know, this is impressive. It’s only the tip of the iceberg though. Give it a try and click a little bit around. Don’t forget to check the other examples too.
</p>
<blockquote>
  Wow, that’s amazing. Good work, boy! 👏
  <br />
  — Mom
</blockquote>
`;

type Tab = 'ember' | 'html' | 'html-element' | 'markdown';

interface ParagraphHost {
  host: HTMLElement;
  text: string;
}

const insertNode = modifier((element: HTMLElement, [node]: [Node | undefined]) => {
  element.replaceChildren(...(node ? [node] : []));
});

const at = (counts: number[], index: number) => counts[index] ?? 0;

/**
 * This example demonstrates how to render a Prosemirror Node (or JSON Content) to an Ember
 * component tree. It will use your extensions to render the content based on each Node's/Mark's
 * `renderHTML` method. This can be useful if you want to render content without having an
 * actual editor instance.
 *
 * You have complete control over the rendering process. And can replace how each Node/Mark is rendered.
 */
export default class StaticRendering extends Component {
  @tracked tab: Tab = 'ember';

  @tracked currentJSON: JSONContent | null = null;

  @tracked counts: number[] = [];

  editorOptions: UseEditorOptions = {
    extensions,
    content,
    onUpdate: ({ editor }) => {
      this.currentJSON = editor.getJSON();
    },
  };

  setTab = (tab: Tab) => {
    this.tab = tab;
  };

  increment = (index: number) => {
    const counts = [...this.counts];

    counts[index] = (counts[index] ?? 0) + 1;
    this.counts = counts;
  };

  @cached
  get emberOutput(): { root: Node; paragraphs: ParagraphHost[] } | null {
    if (!this.currentJSON) {
      return null;
    }

    const paragraphs: ParagraphHost[] = [];
    const root = renderToDOM({
      content: this.currentJSON,
      extensions,
      options: {
        nodeMapping: {
          paragraph: ({ node }) => {
            const host = document.createElement('div');

            host.style.display = 'contents';
            paragraphs.push({ host, text: node.textContent });

            return host;
          },
        },
      },
    });

    return { root, paragraphs };
  }

  get html(): string {
    return this.currentJSON ? renderToHTMLString({ content: this.currentJSON, extensions }) : '';
  }

  get htmlElement() {
    return htmlSafe(this.html);
  }

  get markdown(): string {
    return this.currentJSON ? renderToMarkdown({ content: this.currentJSON, extensions }) : '';
  }

  <template>
    <div>
      <EditorProvider @options={{this.editorOptions}}>
        <:slotBefore as |editor|><MenuBar @editor={{editor}} /></:slotBefore>
      </EditorProvider>

      <div class="control-group">
        <h1>Rendered as:</h1>
        <div class="switch-group">
          <label>
            <input type="radio" name="option-switch" {{on "change" (fn this.setTab "ember")}} checked={{eq this.tab "ember"}} />
            Ember
          </label>
          <label>
            <input type="radio" name="option-switch" {{on "change" (fn this.setTab "html")}} checked={{eq this.tab "html"}} />
            HTML
          </label>
          <label>
            <input
              type="radio"
              name="option-switch"
              {{on "change" (fn this.setTab "html-element")}}
              checked={{eq this.tab "html-element"}}
            />
            HTML Element
          </label>
          <label>
            <input type="radio" name="option-switch" {{on "change" (fn this.setTab "markdown")}} checked={{eq this.tab "markdown"}} />
            Markdown
          </label>
        </div>
      </div>
      {{#if (eq this.tab "ember")}}
        <div class="output-group tiptap">
          <h2>Ember Component</h2>
          <p>
            This example renders the JSON content directly into Ember components without using an editor instance.
          </p>
          <p class="hint">Notice that every paragraph now has a button counter</p>
          <div class="tiptap" {{insertNode this.emberOutput.root}}></div>
          {{#each this.emberOutput.paragraphs as |paragraph index|}}
            {{#in-element paragraph.host}}
              <StaticParagraph @text={{paragraph.text}} @count={{at this.counts index}} @onClick={{fn this.increment index}} />
            {{/in-element}}
          {{/each}}
        </div>
      {{/if}}
      {{#if (eq this.tab "html")}}
        <div class="output-group tiptap">
          <h2>HTML String</h2>
          <p>
            This example renders the JSON content into an HTML string without using an editor instance or document parser.
          </p>
          <pre><code>{{this.html}}</code></pre>
        </div>
      {{/if}}
      {{#if (eq this.tab "html-element")}}
        <div class="output-group tiptap">
          <h2>To HTML Element (via triple curlies)</h2>
          <p>
            This example renders the JSON content into an HTML string without using an editor instance or document parser,
            and places that result directly into the HTML using <code>htmlSafe</code> and triple curlies.
          </p>
          <div class="tiptap">{{{this.htmlElement}}}</div>
        </div>
      {{/if}}
      {{#if (eq this.tab "markdown")}}
        <div class="output-group tiptap">
          <h2>Markdown</h2>
          <p>
            This example renders the JSON content into a markdown without using an editor instance, document parser or markdown library.
          </p>
          <pre><code>{{this.markdown}}</code></pre>
        </div>
      {{/if}}
    </div>
  </template>
}
