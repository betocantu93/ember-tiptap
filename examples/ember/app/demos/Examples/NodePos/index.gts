// Port of demos/src/Examples/NodePos (tiptap v3.35.2).
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import Image from '@tiptap/extension-image';
import StarterKit from '@tiptap/starter-kit';
import { EditorContent, type NodePos, useEditor } from 'ember-tiptap';

import './styles.scss';

const mapNodePosToString = (nodePos: NodePos) =>
  `[${nodePos.node.type.name} ${nodePos.range.from}-${nodePos.range.to}] ${nodePos.textContent} | ${JSON.stringify(nodePos.node.attrs)}`;

export default class NodePosDemo extends Component {
  editor = useEditor(this, {
    extensions: [
      StarterKit.configure({
        trailingNode: false,
      }),
      Image,
    ],
    content: `
      <h1>This is an example document to play around with the NodePos implementation of Tiptap.</h1>
      <p>
        This is a <strong>simple</strong> paragraph.
      </p>
      <img src="https://placehold.co/200x200" alt="A 200x200 square thumbnail from placehold.co." />
      <p>
        Here is another paragraph inside this document.
      </p>
      <blockquote>
        <p>Here we have a paragraph inside a blockquote.</p>
      </blockquote>
      <ul>
        <li>
          <p>Unsorted 1</p>
        </li>
        <li>
          <p>Unsorted 2</p>
          <ul>
            <li>
              <p>Unsorted 2.1</p>
            </li>
            <li>
              <p>Unsorted 2.2</p>
            </li>
            <li>
              <p>Unsorted 2.3</p>
            </li>
          </ul>
        </li>
        <li>
          <p>Unsorted 3</p>
        </li>
      </ul>
      <ol>
        <li>
          <p>Sorted 1</p>
        </li>
        <li>
          <p>Sorted 2</p>
          <ul>
            <li>
              <p>Sorted 2.1</p>
            </li>
            <li>
              <p>Sorted 2.2</p>
            </li>
            <li>
              <p>Sorted 2.3</p>
            </li>
          </ul>
        </li>
        <li>
          <p>Sorted 3</p>
        </li>
      </ol>
      <blockquote>
        <p>Here we have another paragraph inside a blockquote.</p>
        <blockquote>
          <img src="https://placehold.co/260x200" alt="A 260x200 landscape thumbnail from placehold.co." />
          <img src="https://placehold.co/100x200" alt="A 100x200 portrait thumbnail from placehold.co." />
        </blockquote>
      </blockquote>
      <img src="https://placehold.co/260x200" alt="A 260x200 landscape thumbnail from placehold.co." />
    `,
  });

  @tracked foundNodes: NodePos[] | null = null;

  get $doc(): NodePos {
    return this.editor.$doc;
  }

  // Each finder returns what upstream passes to `setFoundNodes`.
  show = (find: () => NodePos[] | NodePos | null | undefined) => {
    const result = find();

    if (!result) {
      this.foundNodes = null;

      return;
    }

    this.foundNodes = Array.isArray(result) ? result : [result];
  };

  findParagraphs = () => this.show(() => this.$doc.querySelectorAll('paragraph'));
  findListItems = () => this.show(() => this.$doc.querySelectorAll('listItem'));
  findBulletList = () => this.show(() => this.$doc.querySelectorAll('bulletList'));
  findOrderedList = () => this.show(() => this.$doc.querySelectorAll('orderedList'));
  findBlockquote = () => this.show(() => this.$doc.querySelectorAll('blockquote'));
  findImages = () => this.show(() => this.$doc.querySelectorAll('image'));
  findFirstBlockquote = () => this.show(() => this.$doc.querySelector('blockquote'));
  findSquaredImage = () =>
    this.show(() => this.$doc.querySelector('image', { src: 'https://placehold.co/200x200' }));
  findLandscapeImage = () =>
    this.show(() => this.$doc.querySelector('image', { src: 'https://placehold.co/260x200' }));
  findAllLandscapeImages = () =>
    this.show(() => this.$doc.querySelectorAll('image', { src: 'https://placehold.co/260x200' }));
  findFirstLandscapeImageWithAllQuery = () =>
    this.show(() =>
      this.$doc.querySelectorAll('image', { src: 'https://placehold.co/260x200' }, true),
    );
  findPortraitImageInBlockquote = () =>
    this.show(() => this.$doc.querySelector('image', { src: 'https://placehold.co/100x200' }));
  findFirstNode = () => this.show(() => this.$doc.firstChild);
  findLastNode = () => this.show(() => this.$doc.lastChild);
  findLastNodeOfFirstBulletList = () =>
    this.show(() => this.$doc.querySelector('bulletList')?.lastChild);
  findNonexistentNode = () => this.show(() => this.$doc.querySelector('nonexistent'));

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" data-testid="find-paragraphs" {{on "click" this.findParagraphs}}>
          Find paragraphs
        </button>
        <button type="button" data-testid="find-listitems" {{on "click" this.findListItems}}>
          Find list items
        </button>
        <button type="button" data-testid="find-bulletlists" {{on "click" this.findBulletList}}>
          Find bullet lists
        </button>
        <button type="button" data-testid="find-orderedlists" {{on "click" this.findOrderedList}}>
          Find ordered lists
        </button>
        <button type="button" data-testid="find-blockquotes" {{on "click" this.findBlockquote}}>
          Find blockquotes
        </button>
        <button type="button" data-testid="find-images" {{on "click" this.findImages}}>
          Find images
        </button>
      </div>
      <div class="button-group">
        <button type="button" data-testid="find-first-blockquote" {{on "click" this.findFirstBlockquote}}>
          Find first blockquote
        </button>
        <button type="button" data-testid="find-squared-image" {{on "click" this.findSquaredImage}}>
          Find squared image
        </button>
        <button type="button" data-testid="find-landscape-image" {{on "click" this.findLandscapeImage}}>
          Find landscape image
        </button>
        <button type="button" data-testid="find-all-landscape-images" {{on "click" this.findAllLandscapeImages}}>
          Find all landscape images
        </button>
        <button
          type="button"
          data-testid="find-first-landscape-image-with-all-query"
          {{on "click" this.findFirstLandscapeImageWithAllQuery}}
        >
          Find first landscape image with all query
        </button>
        <button
          type="button"
          data-testid="find-portrait-image-inside-blockquote"
          {{on "click" this.findPortraitImageInBlockquote}}
        >
          Find portrait image in blockquote
        </button>
      </div>
      <div class="button-group">
        <button type="button" data-testid="find-first-node" {{on "click" this.findFirstNode}}>
          Find first node
        </button>
        <button type="button" data-testid="find-last-node" {{on "click" this.findLastNode}}>
          Find last node
        </button>
        <button
          type="button"
          data-testid="find-last-node-of-first-bullet-list"
          {{on "click" this.findLastNodeOfFirstBulletList}}
        >
          Find last node of first bullet list
        </button>
        <button type="button" data-testid="find-nonexistent-node" {{on "click" this.findNonexistentNode}}>
          Find nonexistent node
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
    {{#if this.foundNodes}}
      <div class="output-group" data-testid="found-nodes">
        {{#each this.foundNodes key="pos" as |n|}}
          <div data-testid="found-node">
            {{mapNodePosToString n}}
          </div>
        {{/each}}
      </div>
    {{/if}}
  </template>
}
