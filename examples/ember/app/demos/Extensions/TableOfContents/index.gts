// Port of demos/src/Extensions/TableOfContents (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  getHierarchicalIndexes,
  type TableOfContentData,
  TableOfContents as TableOfContentsExtension,
} from '@tiptap/extension-table-of-contents';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { content as bookContent } from './content.ts';
import ToC from './toc.gts';
import './styles.scss';

export default class TableOfContents extends Component {
  @tracked items: TableOfContentData = [];

  editor = useEditor(this, {
    extensions: [
      StarterKit,
      TableOfContentsExtension.configure({
        getIndex: getHierarchicalIndexes,
        onUpdate: (content) => {
          this.items = content;
        },
      }),
    ],
    content: bookContent,
  });

  <template>
    <div class="col-group">
      <div class="main">
        <EditorContent @editor={{this.editor}} />
      </div>
      <div class="sidebar">
        <div class="sidebar-options">
          <div class="label-large">Table of contents</div>
          <div class="table-of-contents">
            <ToC @editor={{this.editor}} @items={{this.items}} />
          </div>
        </div>
      </div>
    </div>
  </template>
}
