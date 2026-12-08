// Port of demos/src/Experiments/GenericFigure (tiptap v3.35.2, Vue only upstream).
import Component from '@glimmer/component';
import Image from '@tiptap/extension-image';
import { TableKit } from '@tiptap/extension-table';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, useEditor } from 'ember-tiptap';

import { Figcaption } from './figcaption.ts';
import { Figure } from './figure.ts';
import './styles.scss';

const ImageFigure = Figure.extend({
  name: 'capturedImage',
  content: 'figcaption image',
});

const TableFigure = Figure.extend({
  name: 'capturedTable',
  content: 'figcaption table',
});

export default class GenericFigure extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit,
      TableKit.configure({
        table: {
          resizable: true,
        },
      }),
      ImageFigure,
      TableFigure,
      Figcaption,
      Image,
    ],
    content: `
      <p>Some text</p>
      <figure data-type="capturedImage">
        <figcaption>
          Image caption
        </figcaption>
        <img src="https://placehold.co/800x400/black/white" alt="Random photo of something" title="Who’s dat?">
      </figure>
      <p>Some text</p>
      <img src="https://placehold.co/800x400">
      <p>Some text</p>
      <figure data-type="capturedTable">
        <figcaption>
          Table caption
        </figcaption>
        <table>
          <tbody>
            <tr>
              <th>Name</th>
              <th colspan="3">Description</th>
            </tr>
            <tr>
              <td>Cyndi Lauper</td>
              <td>Singer</td>
              <td>Songwriter</td>
              <td>Actress</td>
            </tr>
            <tr>
              <td>Marie Curie</td>
              <td>Scientist</td>
              <td>Chemist</td>
              <td>Physicist</td>
            </tr>
            <tr>
              <td>Indira Gandhi</td>
              <td>Prime minister</td>
              <td colspan="2">Politician</td>
            </tr>
          </tbody>
        </table>
      </figure>
      <p>Some text</p>
      <table>
        <tbody>
          <tr>
            <th>Name</th>
            <th colspan="3">Description</th>
          </tr>
          <tr>
            <td>Cyndi Lauper</td>
            <td>Singer</td>
            <td>Songwriter</td>
            <td>Actress</td>
          </tr>
          <tr>
            <td>Marie Curie</td>
            <td>Scientist</td>
            <td>Chemist</td>
            <td>Physicist</td>
          </tr>
          <tr>
            <td>Indira Gandhi</td>
            <td>Prime minister</td>
            <td colspan="2">Politician</td>
          </tr>
        </tbody>
      </table>
    `,
  });

  addCapturedImage = () => {
    this.editor
      .chain()
      .focus()
      .insertContent({
      type: 'capturedImage',
      content: [
        {
          type: 'figcaption',
          content: [
            {
              type: 'text',
              text: 'Image caption',
            },
          ],
        },
        {
          type: 'image',
          attrs: {
            src: 'https://placehold.co/800x400/orange/white',
          },
        },
      ],
    })
      .run();
  };

  addCapturedTable = () => {
    this.editor
      .chain()
      .focus()
      .insertContent({
      type: 'capturedTable',
      content: [
        {
          type: 'figcaption',
          content: [
            {
              type: 'text',
              text: 'Table caption',
            },
          ],
        },
        {
          type: 'table',
          content: [
            {
              type: 'tableRow',
              content: [
                {
                  type: 'tableCell',
                  content: [
                    {
                      type: 'paragraph',
                      content: [
                        {
                          type: 'text',
                          text: 'Cell 1',
                        },
                      ],
                    },
                  ],
                },
                {
                  type: 'tableCell',
                  content: [
                    {
                      type: 'paragraph',
                      content: [
                        {
                          type: 'text',
                          text: 'Cell 2',
                        },
                      ],
                    },
                  ],
                },
              ],
            },
          ],
        },
      ],
    })
      .run();
  };

  removeCapturedTable = () => {
    this.editor.chain().focus().deleteNode('capturedTable').run();
  };

  removeCapturedImage = () => {
    this.editor.chain().focus().deleteNode('capturedImage').run();
  };

  <template>
    <div class="container">
      <div class="control-group">
        <div class="button-group">
          <button type="button" {{on "click" this.addCapturedTable}}>Add table with caption</button>
          <button type="button" {{on "click" this.addCapturedImage}}>Add image with caption</button>
          <button type="button" {{on "click" this.removeCapturedTable}}>Remove table with caption</button>
          <button type="button" {{on "click" this.removeCapturedImage}}>Remove image with caption</button>
        </div>
      </div>
      <EditorContent @editor={{this.editor}} />
    </div>
  </template>
}
