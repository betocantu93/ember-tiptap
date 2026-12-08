// Port of demos/src/GuideNodeViews/DragHandle (tiptap v3.35.2).
import StarterKit from '@tiptap/starter-kit';
import { EditorProvider } from 'ember-tiptap';

import DraggableItem from './draggable-item.ts';
import './styles.scss';

const extensions = [StarterKit, DraggableItem];

const content = `
        <p>This is a boring paragraph.</p>
        <div data-type="draggable-item">
          <p>Followed by a fancy draggable item.</p>
        </div>
        <div data-type="draggable-item">
          <p>And another draggable item.</p>
          <div data-type="draggable-item">
            <p>And a nested one.</p>
            <div data-type="draggable-item">
              <p>But can we go deeper?</p>
            </div>
          </div>
        </div>
        <p>Let’s finish with a boring paragraph.</p>
      `;

const options = { extensions, content };

<template>
  <EditorProvider @options={{options}} />
</template>
