// Port of demos/src/Nodes/Audio (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Audio from '@tiptap/extension-audio';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import './styles.scss';

const DEFAULT_AUDIO_SRC = 'https://www.w3schools.com/html/horse.ogg';

type Preload = 'auto' | 'metadata' | 'none' | '';
type CrossOrigin = '' | 'anonymous' | 'use-credentials';

const value = (event: Event) => (event.target as HTMLInputElement | HTMLSelectElement).value;
const checked = (event: Event) => (event.target as HTMLInputElement).checked;

export default class AudioDemo extends Component {
  @tracked src = DEFAULT_AUDIO_SRC;
  @tracked autoplay = false;
  @tracked loop = true;
  @tracked muted = false;
  @tracked controls = true;
  @tracked preload: Preload = 'metadata';
  @tracked controlsList = 'nodownload';
  @tracked crossorigin: CrossOrigin = '';
  @tracked disableRemotePlayback = false;

  editor = useEditor(this, {
    extensions: [
      // Upstream passes `history: false`, which StarterKit v3 ignores (the option is `undoRedo`).
      StarterKit.configure({
        history: false,
      } as Parameters<typeof StarterKit.configure>[0]),
      Audio.configure({
        controls: true,
        preload: 'metadata',
      }),
    ],
    content: `
      <p>Use the controls above to insert audio tracks with native elements.</p>
      <audio src="${DEFAULT_AUDIO_SRC}" controls loop preload="metadata"></audio>
    `,
    editorProps: {
      attributes: {
        spellcheck: 'false',
      },
    },
  });

  insertAudio = () => {
    if (!this.src) {
      return;
    }

    this.editor
      .chain()
      .focus()
      .setAudio({
        src: this.src,
        controls: this.controls,
        autoplay: this.autoplay,
        loop: this.loop,
        muted: this.muted,
        preload: this.preload || null,
        controlslist: this.controlsList || undefined,
        crossorigin: this.crossorigin || undefined,
        disableremoteplayback: this.disableRemotePlayback || undefined,
      })
      .run();
  };

  setSrc = (e: Event) => (this.src = value(e));
  setPreload = (e: Event) => (this.preload = value(e) as Preload);
  setControlsList = (e: Event) => (this.controlsList = value(e));
  setCrossorigin = (e: Event) => (this.crossorigin = value(e) as CrossOrigin);
  setControls = (e: Event) => (this.controls = checked(e));
  setAutoplay = (e: Event) => (this.autoplay = checked(e));
  setLoop = (e: Event) => (this.loop = checked(e));
  setMuted = (e: Event) => (this.muted = checked(e));
  setDisableRemotePlayback = (e: Event) => (this.disableRemotePlayback = checked(e));

  <template>
    <div style="display: flex; flex-wrap: wrap; gap: 0.75rem; align-items: center; padding: 1.5rem;">
      <input
        type="text"
        style="flex-grow: 1;"
        value={{this.src}}
        {{on "input" this.setSrc}}
        placeholder="https://.../audio.mp3"
        aria-label="Audio source"
      />

      <button type="button" class="primary" {{on "click" this.insertAudio}}>
        Insert audio
      </button>

      <button type="button" popovertarget="audio-options">
        Additional Options
      </button>
    </div>

    <div id="audio-options" popover="auto" class="additional-options-popover">
      <div class="control-group additional-options-group">
        <div class="control">
          <label for="preload">Preload</label>
          <select id="preload" {{on "change" this.setPreload}}>
            <option value="metadata" selected={{eq this.preload "metadata"}}>metadata</option>
            <option value="auto" selected={{eq this.preload "auto"}}>auto</option>
            <option value="none" selected={{eq this.preload "none"}}>none</option>
            <option value="" selected={{eq this.preload ""}}>(empty)</option>
          </select>
        </div>

        <div class="control">
          <label for="controlsList">controlslist</label>
          <input
            id="controlsList"
            type="text"
            value={{this.controlsList}}
            {{on "input" this.setControlsList}}
            placeholder="nodownload noplaybackrate"
          />
        </div>

        <div class="control">
          <label for="crossorigin">crossorigin</label>
          <select id="crossorigin" {{on "change" this.setCrossorigin}}>
            <option value="" selected={{eq this.crossorigin ""}}>(unset)</option>
            <option value="anonymous" selected={{eq this.crossorigin "anonymous"}}>anonymous</option>
            <option value="use-credentials" selected={{eq this.crossorigin "use-credentials"}}>use-credentials</option>
          </select>
        </div>

        <div class="control">
          <label>
            <input type="checkbox" checked={{this.controls}} {{on "change" this.setControls}} />
            Show controls
          </label>
        </div>
        <div class="control">
          <label>
            <input type="checkbox" checked={{this.autoplay}} {{on "change" this.setAutoplay}} />
            Autoplay
          </label>
        </div>
        <div class="control">
          <label>
            <input type="checkbox" checked={{this.loop}} {{on "change" this.setLoop}} />
            Loop
          </label>
        </div>
        <div class="control">
          <label>
            <input type="checkbox" checked={{this.muted}} {{on "change" this.setMuted}} />
            Muted
          </label>
        </div>
        <div class="control">
          <label>
            <input
              type="checkbox"
              checked={{this.disableRemotePlayback}}
              {{on "change" this.setDisableRemotePlayback}}
            />
            Disable remote playback
          </label>
        </div>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />
  </template>
}
