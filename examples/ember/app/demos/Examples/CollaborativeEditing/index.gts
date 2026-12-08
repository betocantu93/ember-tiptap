// Port of demos/src/Examples/CollaborativeEditing (tiptap v3.35.2).
// Difference: upstream connects to a hosted Tiptap Collab (Hocuspocus) room shared with every
// visitor. Here the "room" is local: the editor's Y.Doc and Awareness are kept in sync in the page
// with a second Y.Doc (./local-sync.ts), edited by a second editor below that stands in for another
// visitor, so collaboration carets, the user count and undo/redo per user still work. The status
// is always "connected" (there is no network), and nothing is persisted across reloads.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Collaboration from '@tiptap/extension-collaboration';
import CollaborationCaret from '@tiptap/extension-collaboration-caret';
import Highlight from '@tiptap/extension-highlight';
import { TaskItem, TaskList } from '@tiptap/extension-list';
import { CharacterCount } from '@tiptap/extensions';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { createLocalPeers, type LocalPeer } from './local-sync.ts';
import MenuBar from './menu-bar.gts';
import './styles.scss';

interface User {
  name: string;
  color: string;
}

const colors = ['#958DF1', '#F98181', '#FBBC88', '#FAF594', '#70CFF8', '#94FADB', '#B9F18D'];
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

const getRandomElement = <T,>(list: T[]): T => list[Math.floor(Math.random() * list.length)]!;

const getRandomRoom = () => getRandomElement([10, 11, 12].map((number) => `rooms.${number}`));
const getRandomColor = () => getRandomElement(colors);
const getRandomName = () => getRandomElement(names);

const getInitialUser = (): User => {
  try {
    const stored = localStorage.getItem('currentUser');

    if (stored) {
      return JSON.parse(stored) as User;
    }
  } catch {
    // no storage: fall through
  }

  return { name: getRandomName(), color: getRandomColor() };
};

const extensions = (peer: LocalPeer, user: User) => [
  StarterKit.configure({
    undoRedo: false,
  }),
  Highlight,
  TaskList,
  TaskItem,
  CharacterCount.configure({
    limit: 10000,
  }),
  Collaboration.configure({
    document: peer.doc,
  }),
  CollaborationCaret.configure({
    provider: peer.provider,
    user,
  }),
];

export default class CollaborativeEditing extends Component {
  room = getRandomRoom();
  status = 'connected';
  peers = createLocalPeers(this);

  @tracked currentUser = getInitialUser();
  @tracked userCount = 0;

  otherUser: User = { name: getRandomName(), color: getRandomColor() };

  editor = useEditor(this, {
    extensions: extensions(this.peers[0], this.currentUser),
    onCreate: ({ editor }) => {
      const awareness = this.peers[0].provider.awareness;
      const updateUserCount = () => {
        this.userCount = (editor.storage.collaborationCaret.users as unknown[]).length;
      };

      updateUserCount();
      awareness.on('update', updateUserCount);
    },
  });

  // The second visitor of the room, simulated in this page.
  otherEditor = useEditor(this, {
    extensions: extensions(this.peers[1], this.otherUser),
  });

  get statusText(): string {
    return this.status === 'connected'
      ? `${this.userCount} user${this.userCount === 1 ? '' : 's'} online in ${this.room}`
      : 'offline';
  }

  saveUser(user: User) {
    this.currentUser = user;

    try {
      localStorage.setItem('currentUser', JSON.stringify(user));
    } catch {
      // ignore
    }

    this.editor.chain().focus().updateUser(user).run();
  }

  setName = () => {
    const name = (window.prompt('Name') || '').trim().substring(0, 32);

    if (name) {
      this.saveUser({ ...this.currentUser, name });
    }
  };

  <template>
    <div class="editor">
      <MenuBar @editor={{this.editor}} />
      <EditorContent class="editor__content" @editor={{this.editor}} />
      <div class="editor__footer">
        <div class="editor__status editor__status--{{this.status}}">
          {{this.statusText}}
        </div>
        <div class="editor__name">
          <button type="button" {{on "click" this.setName}}>{{this.currentUser.name}}</button>
        </div>
      </div>
    </div>

    <p class="collab-peer-label">
      Another visitor of {{this.room}} ({{this.otherUser.name}}), simulated in this page with a second Y.Doc:
    </p>
    <div class="editor">
      <EditorContent class="editor__content" @editor={{this.otherEditor}} />
    </div>
  </template>
}
