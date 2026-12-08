// Port of demos/src/Nodes/Twitch (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Heading from '@tiptap/extension-heading';
import { ListKit } from '@tiptap/extension-list';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Twitch from '@tiptap/extension-twitch';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  @tracked height: number | string = 480;
  @tracked width: number | string = 640;

  add = () => {
    const url = prompt('Enter Twitch video URL');

    if (url) {
      this.args.editor.commands.setTwitchVideo({
        src: url,
        width: Math.max(320, parseInt(String(this.width), 10)) || 640,
        height: Math.max(180, parseInt(String(this.height), 10)) || 480,
      });
    }
  };

  setWidth = (event: Event) => (this.width = (event.target as HTMLInputElement).value);
  setHeight = (event: Event) => (this.height = (event.target as HTMLInputElement).value);

  <template>
    <div class="control-group">
      <div class="button-group">
        <input
          id="width"
          type="number"
          min="320"
          max="1024"
          placeholder="width"
          value={{this.width}}
          {{on "input" this.setWidth}}
        />
        <input
          id="height"
          type="number"
          min="180"
          max="720"
          placeholder="height"
          value={{this.height}}
          {{on "input" this.setHeight}}
        />
        <button type="button" id="add" {{on "click" this.add}}>
          Add Twitch video
        </button>
      </div>
    </div>
  </template>
}

export default class TwitchDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Heading,
      Paragraph,
      ListKit,
      Text,
      Twitch.configure({
        parent: window.location.hostname,
        allowFullscreen: true,
      }),
    ],
    content: `
      <p>Tiptap now supports Twitch embeds! Awesome!</p>
      <p>It supports</p>
      <ul>
        <li>
          <p>Different types of content</p>
          <ul>
            <li>Channels</li>
            <li>Videos</li>
            <li>& Clips</li>
          </ul>
        </li>
        <li>
          <p>Customizable parameters</p>
          <ul>
            <li>Muted</li>
            <li>Autoplay</li>
            <li>Start time</li>
          </ul>
        </li>
      </ul>
      <h2>Channel</h2>
      <div data-twitch-video>
        <iframe src="https://www.twitch.tv/LofiGirl" muted="true"></iframe>
      </div>
      <h2>Videos</h2>
      <div data-twitch-video>
        <iframe src="https://www.twitch.tv/videos/2409205759" muted="true"></iframe>
      </div>
      <h2>Clips</h2>
      <div data-twitch-video>
        <iframe src="https://www.twitch.tv/nasa/clip/CooperativeBrainyJellyfishPJSugar-0TPiyjN_MNkrcErt" muted="true"></iframe>
      </div>

    `,
    editorProps: {
      attributes: {
        spellcheck: 'false',
      },
    },
  });

  <template>
    <MenuBar @editor={{this.editor}} />
    <EditorContent @editor={{this.editor}} />
  </template>
}
