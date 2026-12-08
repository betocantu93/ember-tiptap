// Port of demos/src/Commands/SetContent (tiptap v3.35.2).
import Mentions from '@tiptap/extension-mention';
import { Color, TextStyle } from '@tiptap/extension-text-style';
import StarterKit from '@tiptap/starter-kit';
import { EditorProvider } from 'ember-tiptap';

import './styles.scss';

const options = {
  extensions: [Color, TextStyle, StarterKit, Mentions],
  content: '',
};

<template><EditorProvider @options={{options}} /></template>
