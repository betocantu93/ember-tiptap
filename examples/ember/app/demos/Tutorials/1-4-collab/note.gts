import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import { Collaboration } from '@tiptap/extension-collaboration';
import { StarterKit } from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';
import * as Y from 'yjs';

import { LocalProvider } from './local-provider.ts';
import type { TNote } from './types.ts';

export default class Note extends Component<{ Args: { note: TNote } }> {
  doc = new Y.Doc();

  constructor(owner: Owner, args: { note: TNote }) {
    super(owner, args);

    // Upstream: `new TiptapCollabProvider({ name: note.id, appId, token, document: doc })`.
    const provider = new LocalProvider({
      name: this.args.note.id, // any identifier - all connections sharing the same identifier will be synced
      document: this.doc,
    });

    registerDestructor(this, () => provider.destroy());
  }

  editor = useEditor(this, {
    // make sure that you don't use `content` property anymore!
    // If you want to add default content, feel free to just write text to the Tiptap editor (i.e. editor.setContent (https://tiptap.dev/api/commands/set-content), but make sure that
    // you do this only once per document, otherwise the content will
    // be added again, and again, and again ..
    editorProps: {
      attributes: {
        class: 'textarea',
      },
    },
    extensions: [
      StarterKit.configure({
        undoRedo: false, // important because history will now be handled by Y.js
      }),
      Collaboration.configure({
        document: this.doc,
      }),
    ],
  });

  <template><EditorContent @editor={{this.editor}} /></template>
}
