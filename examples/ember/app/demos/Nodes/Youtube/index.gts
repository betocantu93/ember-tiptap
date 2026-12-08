// Port of demos/src/Nodes/Youtube (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { Editor } from '@tiptap/core';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import Youtube from '@tiptap/extension-youtube';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

class MenuBar extends Component<{ Args: { editor: Editor } }> {
  @tracked height: number | string = 480;
  @tracked width: number | string = 640;

  add = () => {
    const url = prompt('Enter YouTube URL');

    if (url) {
      this.args.editor.commands.setYoutubeVideo({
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
          Add YouTube video
        </button>
      </div>
    </div>
  </template>
}

export default class YoutubeDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Youtube.configure({
        controls: false,
        nocookie: true,
      }),
    ],
    content: `
      <p>Tiptap now supports YouTube embeds! Awesome!</p>
      <div data-youtube-video>
        <iframe src="https://www.youtube.com/watch?v=3lTUAWOgoHs"></iframe>
      </div>
      <p>Try adding your own video to this editor!</p>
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
