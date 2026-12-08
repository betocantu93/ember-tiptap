// Port of demos/src/Nodes/Emoji (tiptap v3.35.2).
// The suggestion list is a Glimmer component rendered with EmberRenderer (React: ReactRenderer).
import Component from '@glimmer/component';
import Emoji, { gitHubEmojis } from '@tiptap/extension-emoji';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import suggestion from './suggestion.ts';
import './styles.scss';

export default class EmojiDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      Emoji.configure({
        emojis: gitHubEmojis,
        enableEmoticons: true,
        suggestion,
      }),
    ],
    content: `
      <p>
        These <span data-type="emoji" data-name="smiley"></span>
        are <span data-type="emoji" data-name="fire"></span>
        some <span data-type="emoji" data-name="smiley_cat"></span>
        emojis <span data-type="emoji" data-name="exploding_head"></span>
        rendered <span data-type="emoji" data-name="ghost"></span>
        as <span data-type="emoji" data-name="massage"></span>
        inline <span data-type="emoji" data-name="v"></span>
        nodes.
      </p>
      <p>
        Type <code>:</code> to open the autocomplete.
      </p>
      <p>
        Even <span data-type="emoji" data-name="octocat"></span>
        custom <span data-type="emoji" data-name="trollface"></span>
        emojis <span data-type="emoji" data-name="neckbeard"></span>
        are <span data-type="emoji" data-name="rage1"></span>
        supported.
      </p>
      <p>
        And unsupported emojis (without a fallback image) are rendered as just the shortcode <span data-type="emoji" data-name="this_does_not_exist"></span>.
      </p>
      <pre><code>In code blocks all emojis are rendered as plain text. 👩‍💻👨‍💻</code></pre>
      <p>
        There is also support for emoticons. Try typing <code><3</code>.
      </p>
    `,
  });

  insertZap = () => this.editor.chain().focus().setEmoji('zap').run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.insertZap}}>Insert ⚡</button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
