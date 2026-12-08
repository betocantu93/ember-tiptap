import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { isDestroying, registerDestructor } from '@ember/destroyable';
import { htmlSafe } from '@ember/template';
import Collaboration from '@tiptap/extension-collaboration';
import CollaborationCaret from '@tiptap/extension-collaboration-caret';
import Highlight from '@tiptap/extension-highlight';
import { TaskItem, TaskList } from '@tiptap/extension-list';
import { CharacterCount } from '@tiptap/extensions';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import type { LocalPeer } from './local-sync.ts';

const colors = [
  '#958DF1',
  '#F98181',
  '#FBBC88',
  '#FAF594',
  '#70CFF8',
  '#94FADB',
  '#B9F18D',
  '#C3E2C2',
  '#EAECCC',
  '#AFC8AD',
  '#EEC759',
  '#9BB8CD',
  '#FF90BC',
  '#FFC0D9',
  '#DC8686',
  '#7ED7C1',
  '#F3EEEA',
  '#89B9AD',
  '#D0BFFF',
  '#FFF8C9',
  '#CBFFA9',
  '#9BABB8',
  '#E3F4F4',
];
const names = [
  'Lea Thompson',
  'Cyndi Lauper',
  'Tom Cruise',
  'Madonna',
  'Jerry Hall',
  'Joan Collins',
  'Winona Ryder',
  'Christina Applegate',
  'Alyssa Milano',
  'Molly Ringwald',
  'Ally Sheedy',
  'Debbie Harry',
  'Olivia Newton-John',
  'Elton John',
  'Michael J. Fox',
  'Axl Rose',
  'Emilio Estevez',
  'Ralph Macchio',
  'Rob Lowe',
  'Jennifer Grey',
  'Mickey Rourke',
  'John Cusack',
  'Matthew Broderick',
  'Justine Bateman',
  'Lisa Bonet',
];

const defaultContent = `
  <p>Hi 👋, this is a collaborative document.</p>
  <p>Feel free to edit and collaborate in real-time!</p>
`;

const getRandomElement = <T,>(list: T[]): T => list[Math.floor(Math.random() * list.length)]!;

const getRandomColor = () => getRandomElement(colors);
const getRandomName = () => getRandomElement(names);

interface User {
  name: string;
  color: string;
}

const getInitialUser = (): User => ({
  name: getRandomName(),
  color: getRandomColor(),
});

export interface EditorSignature {
  Args: {
    peer: LocalPeer;
    room: string;
  };
}

export default class Editor extends Component<EditorSignature> {
  // The local peers are always "connected" (upstream reflects the provider's `status` event).
  status = 'connected';
  @tracked currentUser: User = getInitialUser();
  @tracked userCount = 0;

  editor = useEditor(this, {
    enableContentCheck: true,
    onContentError: ({ disableCollaboration }) => {
      disableCollaboration();
    },
    onCreate: ({ editor }) => {
      // Upstream does this on the provider's `synced` event; the local peers are synced at once.
      if (editor.isEmpty) {
        editor.commands.setContent(defaultContent);
      }

      this.updateUserCount();
      editor.chain().focus().updateUser(this.currentUser).run();
    },
    extensions: [
      StarterKit.configure({
        undoRedo: false,
      }),
      Highlight,
      TaskList,
      TaskItem,
      CharacterCount.extend().configure({
        limit: 10000,
      }),
      Collaboration.extend().configure({
        document: this.args.peer.doc,
      }),
      CollaborationCaret.extend().configure({
        provider: this.args.peer.provider,
      }),
    ],
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isBold: ctx.editor.isActive('bold') ?? false,
      isItalic: ctx.editor.isActive('italic') ?? false,
      isStrike: ctx.editor.isActive('strike') ?? false,
      isBulletList: ctx.editor.isActive('bulletList') ?? false,
      isCode: ctx.editor.isActive('code') ?? false,
    }),
  });

  constructor(owner: Owner, args: EditorSignature['Args']) {
    super(owner, args);

    const { awareness } = args.peer.provider;

    awareness.on('update', this.updateUserCount);
    registerDestructor(this, () => awareness.off('update', this.updateUserCount));
  }

  get state() {
    return this.editorState.current;
  }

  get statusText() {
    const { userCount, args } = this;

    return this.status === 'connected'
      ? `${userCount} user${userCount === 1 ? '' : 's'} online in ${args.room}`
      : 'offline';
  }

  get buttonStyle() {
    return htmlSafe(`--color: ${this.currentUser.color}`);
  }

  // Awareness updates can fire while the editor is first rendered, so the count is set afterwards.
  updateUserCount = () => {
    queueMicrotask(() => {
      if (isDestroying(this)) {
        return;
      }

      const storage = this.editor.storage as { collaborationCaret?: { users: unknown[] } };

      this.userCount = storage.collaborationCaret?.users.length ?? 0;
    });
  };

  setName = () => {
    const name = (window.prompt('Name', this.currentUser.name) || '').trim().substring(0, 32);

    if (name) {
      this.currentUser = { ...this.currentUser, name };
      localStorage.setItem('currentUser', JSON.stringify(this.currentUser));
      this.editor.chain().focus().updateUser(this.currentUser).run();
    }
  };

  toggleBold = () => this.editor.chain().focus().toggleBold().run();
  toggleItalic = () => this.editor.chain().focus().toggleItalic().run();
  toggleStrike = () => this.editor.chain().focus().toggleStrike().run();
  toggleBulletList = () => this.editor.chain().focus().toggleBulletList().run();
  toggleCode = () => this.editor.chain().focus().toggleCode().run();

  <template>
    <div class="column-half">
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.toggleBold}} class={{if this.state.isBold "is-active"}}>
            Bold
          </button>
          <button type="button" {{on "click" this.toggleItalic}} class={{if this.state.isItalic "is-active"}}>
            Italic
          </button>
          <button type="button" {{on "click" this.toggleStrike}} class={{if this.state.isStrike "is-active"}}>
            Strike
          </button>
          <button type="button" {{on "click" this.toggleBulletList}} class={{if this.state.isBulletList "is-active"}}>
            Bullet list
          </button>
          <button type="button" {{on "click" this.toggleCode}} class={{if this.state.isCode "is-active"}}>
            Code
          </button>
        </div>
      </div>

      <EditorContent @editor={{this.editor}} class="main-group" />

      <div class="collab-status-group" data-state={{if (eq this.status "connected") "online" "offline"}}>
        <label>{{this.statusText}}</label>
        <button type="button" style={{this.buttonStyle}} {{on "click" this.setName}}>
          ✎ {{this.currentUser.name}}
        </button>
      </div>
    </div>
  </template>
}
