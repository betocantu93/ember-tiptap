// Port of demos/src/Demos/SingleRoomCollab (tiptap v3.35.2).
// Difference: upstream connects to Tiptap Cloud (TiptapCollabProvider, room "room-1"). Here the
// editor has a local Y.Doc and a y-protocols Awareness standing in for the provider, so the
// status is always "connected" and the only user online is this one.
import type Owner from '@ember/owner';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { isDestroying, registerDestructor } from '@ember/destroyable';
import Collaboration from '@tiptap/extension-collaboration';
import CollaborationCaret from '@tiptap/extension-collaboration-caret';
import { CharacterCount } from '@tiptap/extensions';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';
import { Awareness } from 'y-protocols/awareness';
import * as Y from 'yjs';

import './styles.scss';

const room = 'room-1';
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

const getRandomColor = () => getRandomElement(colors);
const getRandomName = () => getRandomElement(names);

interface User {
  name: string;
  color: string;
}

const getInitialUser = (): User => {
  const stored = localStorage.getItem('currentUser');

  return (
    (stored ? (JSON.parse(stored) as User | null) : null) || {
      name: getRandomName(),
      color: getRandomColor(),
    }
  );
};

export default class SingleRoomCollab extends Component {
  ydoc = new Y.Doc();
  // Stands in for TiptapCollabProvider: CollaborationCaret only needs its `awareness`.
  provider = { awareness: new Awareness(this.ydoc) };

  status = 'connected';
  @tracked currentUser: User = getInitialUser();
  @tracked userCount = 0;

  editor = useEditor(this, {
    extensions: [
      StarterKit.configure({
        undoRedo: false,
      }),
      CharacterCount.configure({
        limit: 10000,
      }),
      Collaboration.configure({
        document: this.ydoc,
      }),
      CollaborationCaret.configure({
        provider: this.provider,
      }),
    ],
    onCreate: ({ editor }) => {
      this.updateUserCount();
      localStorage.setItem('currentUser', JSON.stringify(this.currentUser));
      editor.chain().focus().updateUser(this.currentUser).run();
    },
  });

  constructor(owner: Owner, args: object) {
    super(owner, args);

    const { awareness } = this.provider;

    awareness.on('update', this.updateUserCount);
    registerDestructor(this, () => {
      awareness.off('update', this.updateUserCount);
      awareness.destroy();
      this.ydoc.destroy();
    });
  }

  get statusText() {
    const { userCount } = this;

    return this.status === 'connected'
      ? `${userCount} user${userCount === 1 ? '' : 's'} online in ${room}`
      : 'offline';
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
    const name = (window.prompt('Name') || '').trim().substring(0, 32);

    if (name) {
      this.currentUser = { ...this.currentUser, name };
      localStorage.setItem('currentUser', JSON.stringify(this.currentUser));
      this.editor.chain().focus().updateUser(this.currentUser).run();
    }
  };

  <template>
    <div class="editor">
      <div class="editor__header">
        <div class="dots">
          <span class="dot"></span>
          <span class="dot"></span>
          <span class="dot"></span>
        </div>
        <div class="editor__users">
          <div class="editor__status editor__status--{{this.status}}">
            {{this.statusText}}
          </div>
          <div class="editor__name">
            <button type="button" {{on "click" this.setName}}>{{this.currentUser.name}}</button>
          </div>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} class="editor__content" />
    </div>
  </template>
}
