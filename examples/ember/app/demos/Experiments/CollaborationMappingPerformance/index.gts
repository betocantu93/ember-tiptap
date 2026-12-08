// Port of demos/src/Experiments/CollaborationMappingPerformance (tiptap v3.35.2).
// Difference: upstream also connects the Y.Doc to other browsers with y-webrtc (public signaling
// servers). Here the Y.Doc is local to the page; the experiment (mapping decoration positions
// through Collaboration transactions) is the same. Upstream loads the initial content in an
// effect; here it is loaded right after the editor is created.
import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { isDestroying, registerDestructor } from '@ember/destroyable';
import Collaboration from '@tiptap/extension-collaboration';
import Document from '@tiptap/extension-document';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { Placeholder } from '@tiptap/extensions';
import { EditorContent, useEditor } from 'ember-tiptap';
import * as Y from 'yjs';

import {
  CONTENT_SIZES,
  DECORATION_COUNTS,
  DecorationsExtension,
  DecorationsPluginKey,
  setPerformanceCallback,
  type ContentSize,
  type DecorationCount,
  type DecorationsMeta,
} from './decorations.ts';
import './styles.scss';

/**
 * Performance logging entry.
 */
interface PerformanceEntry {
  timestamp: number;
  action: string;
  duration: number;
}

const formatNumber = (value: number) => value.toLocaleString();
const formatTime = (timestamp: number) => new Date(timestamp).toLocaleTimeString();
const formatDuration = (duration: number) => duration.toFixed(2);
const isSelected = (a: unknown, b: unknown) => String(a) === String(b);

export default class CollaborationMappingPerformance extends Component {
  ydoc = new Y.Doc();

  @tracked contentSize: ContentSize = 'small';
  @tracked decorationCount: DecorationCount = 5;
  @tracked performanceLog: PerformanceEntry[] = [];
  @tracked currentDecorationCount = 0;
  @tracked docSize = 0;

  transactionStartTime: number | null = null;
  pendingAction: string | null = null;

  editor = useEditor(this, {
    extensions: [
      Document,
      Paragraph,
      Text,
      Collaboration.configure({
        document: this.ydoc,
      }),
      Placeholder.configure({
        placeholder: 'Content will be loaded here...',
      }),
      DecorationsExtension,
    ],
    onCreate: ({ editor }) => {
      // Upstream's mount effects, after the first render.
      queueMicrotask(() => {
        if (isDestroying(this)) {
          return;
        }

        if (editor.isEmpty) {
          this.loadContent();
        }

        this.docSize = editor.state.doc.content.size;
      });
    },
    onTransaction: () => {
      if (this.transactionStartTime !== null && this.pendingAction !== null) {
        const duration = performance.now() - this.transactionStartTime;

        this.logPerformance(this.pendingAction, duration);
        this.transactionStartTime = null;
        this.pendingAction = null;
      }
    },
    onUpdate: ({ editor }) => {
      this.docSize = editor.state.doc.content.size;
    },
  });

  constructor(owner: Owner, args: object) {
    super(owner, args);

    setPerformanceCallback(this.logPerformance);
    registerDestructor(this, () => {
      setPerformanceCallback(null);
      this.ydoc.destroy();
    });
  }

  /**
   * Logs a performance measurement.
   */
  logPerformance = (action: string, duration: number) => {
    this.performanceLog = [
      { timestamp: Date.now(), action, duration },
      ...this.performanceLog.slice(0, 99),
    ];
  };

  /**
   * Starts timing a measured action.
   */
  startTiming(action: string) {
    this.transactionStartTime = performance.now();
    this.pendingAction = action;
  }

  /**
   * Loads content of the selected size into the editor.
   */
  loadContent = () => {
    const { editor, contentSize } = this;

    this.startTiming(`Load ${contentSize} content`);

    editor.commands.command(({ tr }) => {
      tr.setMeta(DecorationsPluginKey, { type: 'clear' });

      return true;
    });

    editor.commands.setContent(CONTENT_SIZES[contentSize]);
    this.currentDecorationCount = 0;
  };

  /**
   * Generates random positions within the document.
   */
  generateRandomPositions(count: number): number[] {
    const size = this.editor.state.doc.content.size;
    const positions: number[] = [];

    for (let i = 0; i < count; i += 1) {
      const pos = Math.floor(Math.random() * (size - 1)) + 1;

      positions.push(pos);
    }

    return positions.sort((a, b) => a - b);
  }

  /**
   * Adds decorations at random positions in the document.
   */
  addDecorations = () => {
    const { editor, decorationCount } = this;

    this.startTiming(`Add ${decorationCount} decorations`);
    const positions = this.generateRandomPositions(decorationCount);

    editor.commands.command(({ tr }) => {
      const metadata: DecorationsMeta = {
        type: 'set',
        positions: positions.map((position) => editor.utils.createMappablePosition(position)),
      };
      tr.setMeta(DecorationsPluginKey, metadata);

      return true;
    });

    this.currentDecorationCount = decorationCount;
  };

  /**
   * Clears all decorations from the editor.
   */
  clearDecorations = () => {
    this.startTiming('Clear decorations');

    this.editor.commands.command(({ tr }) => {
      tr.setMeta(DecorationsPluginKey, { type: 'clear' });

      return true;
    });

    this.currentDecorationCount = 0;
  };

  /**
   * Runs a typing simulation to test position mapping performance.
   */
  runTypingTest = () => {
    const { editor } = this;

    this.startTiming(`Insert text (${this.currentDecorationCount} decorations)`);
    const testString = 'Testing position mapping performance. ';
    const insertPosition = Math.floor(editor.state.doc.content.size / 2);

    editor.commands.insertContentAt(insertPosition, testString);
  };

  /**
   * Clears the performance log.
   */
  clearLog = () => {
    this.performanceLog = [];
  };

  changeContentSize = (event: Event) => {
    this.contentSize = (event.target as HTMLSelectElement).value as ContentSize;
  };

  changeDecorationCount = (event: Event) => {
    this.decorationCount = Number((event.target as HTMLSelectElement).value) as DecorationCount;
  };

  <template>
    <div class="control-group">
      <div class="button-group">
        <label>Content:</label>
        <select {{on "change" this.changeContentSize}}>
          <option value="small" selected={{isSelected this.contentSize "small"}}>Small (5p)</option>
          <option value="medium" selected={{isSelected this.contentSize "medium"}}>Medium (25p)</option>
          <option value="large" selected={{isSelected this.contentSize "large"}}>Large (100p)</option>
          <option value="veryLarge" selected={{isSelected this.contentSize "veryLarge"}}>Very Large (500p)</option>
        </select>
        <button type="button" {{on "click" this.loadContent}}>Load</button>
      </div>

      <div class="button-group">
        <label>Decorations:</label>
        <select {{on "change" this.changeDecorationCount}}>
          {{#each DECORATION_COUNTS as |count|}}
            <option value={{count}} selected={{isSelected this.decorationCount count}}>
              {{count}}
            </option>
          {{/each}}
        </select>
        <button type="button" {{on "click" this.addDecorations}}>Add</button>
        <button type="button" {{on "click" this.clearDecorations}} disabled={{eq this.currentDecorationCount 0}}>
          Clear
        </button>
      </div>

      <div class="button-group">
        <label>Test:</label>
        <button type="button" {{on "click" this.runTypingTest}}>Insert Text</button>
      </div>

      <div class="button-group">
        <span>Doc: {{formatNumber this.docSize}} chars</span>
        <span>Decorations: {{formatNumber this.currentDecorationCount}}</span>
      </div>
    </div>

    <EditorContent @editor={{this.editor}} />

    {{#if this.performanceLog.length}}
      <div class="performance-log">
        <div style="display: flex; justify-content: space-between; margin-bottom: 8px">
          <strong>Performance Log:</strong>
          <button type="button" {{on "click" this.clearLog}} style="font-size: 11px; padding: 2px 8px">
            Clear
          </button>
        </div>
        {{#each this.performanceLog as |entry|}}
          <div class="performance-log-entry">
            {{formatTime entry.timestamp}}: {{entry.action}} - {{formatDuration entry.duration}}ms
          </div>
        {{/each}}
      </div>
    {{/if}}
  </template>
}
