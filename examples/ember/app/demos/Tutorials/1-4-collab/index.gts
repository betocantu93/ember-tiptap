// Port of demos/src/Tutorials/1-4-collab (tiptap v3.35.2).
import Note from './note.gts';
import type { TNote } from './types.ts';
import './styles.scss';

const notes: TNote[] = [
  {
    id: 'note-1',
    defaultContent: 'Some random note text',
  },
  {
    id: 'note-2',
    defaultContent: 'Some really random note text',
  },
];

<template>
  {{#each notes key="id" as |note|}}
    <Note @note={{note}} />
  {{/each}}
</template>
