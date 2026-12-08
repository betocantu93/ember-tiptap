import type { Node } from '@tiptap/pm/model'
import { Plugin, PluginKey } from '@tiptap/pm/state'
import { Decoration, DecorationSet } from '@tiptap/pm/view'
import type { MappablePosition } from 'ember-tiptap'
import { Extension } from 'ember-tiptap'

// Framework-agnostic part of upstream's React/index.tsx, unchanged.

/**
 * Generates HTML content with the specified number of paragraphs.
 * @param paragraphCount - The number of paragraphs to generate.
 * @returns HTML string with the generated content.
 */
function generateContent(paragraphCount: number): string {
  const loremPhrases = [
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
    'Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
    'Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.',
    'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum.',
    'Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia.',
    'Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit.',
    'Neque porro quisquam est, qui dolorem ipsum quia dolor sit amet.',
    'Quis autem vel eum iure reprehenderit qui in ea voluptate velit esse.',
    'At vero eos et accusamus et iusto odio dignissimos ducimus qui blanditiis.',
    'Nam libero tempore, cum soluta nobis est eligendi optio cumque nihil impedit.',
  ]

  const paragraphs: string[] = []

  for (let i = 0; i < paragraphCount; i += 1) {
    const sentenceCount = 3 + Math.floor(Math.random() * 5)
    const sentences: string[] = []

    for (let j = 0; j < sentenceCount; j += 1) {
      sentences.push(loremPhrases[Math.floor(Math.random() * loremPhrases.length)]!)
    }

    paragraphs.push(`<p>${sentences.join(' ')}</p>`)
  }

  return paragraphs.join('\n')
}

/**
 * Content size presets with different amounts of text.
 */
export const CONTENT_SIZES = {
  small: generateContent(5),
  medium: generateContent(25),
  large: generateContent(100),
  veryLarge: generateContent(500),
} as const

export type ContentSize = keyof typeof CONTENT_SIZES

/**
 * Decoration count options.
 */
export const DECORATION_COUNTS = [5, 50, 500, 1000] as const

export type DecorationCount = (typeof DECORATION_COUNTS)[number]

/**
 * Creates a ProseMirror DecorationSet from a list of positions.
 * @param positions - The positions where the decorations should be placed.
 * @param doc - The ProseMirror document node.
 * @returns A ProseMirror DecorationSet.
 */
function createDecorations(positions: number[], doc: Node): DecorationSet {
  const validPositions = positions.filter(pos => pos >= 0 && pos <= doc.content.size)

  return DecorationSet.create(
    doc,
    validPositions.map(position =>
      Decoration.widget(position, () => {
        const element = document.createElement('span')

        element.classList.add('decoration')

        return element
      }),
    ),
  )
}

/**
 * The state of the DecorationsExtension ProseMirror plugin.
 */
interface PluginState {
  positions: MappablePosition[]
  decorations: DecorationSet
}

export const DecorationsPluginKey = new PluginKey<PluginState>('decorations')

/**
 * Metadata for the decorations plugin transactions.
 */
export interface DecorationsMeta {
  type: 'add' | 'set' | 'clear'
  positions?: MappablePosition[]
}

/**
 * Callback type for performance logging from the extension.
 */
type PerformanceCallback = (action: string, duration: number) => void

/**
 * Global ref for the performance callback, set by the component.
 */
let performanceCallback: PerformanceCallback | null = null

/**
 * Sets the performance callback for the decorations extension.
 * @param callback - The callback to invoke with performance data.
 */
export function setPerformanceCallback(callback: PerformanceCallback | null): void {
  performanceCallback = callback
}

/**
 * An extension that allows you to insert decorations into the editor.
 * Tracks decoration positions and remaps them on document changes.
 * Also measures the time taken for position mapping.
 */
export const DecorationsExtension = Extension.create({
  name: 'decorations',
  addProseMirrorPlugins() {
    const editor = this.editor

    return [
      new Plugin<PluginState>({
        key: DecorationsPluginKey,
        state: {
          init: () => ({
            positions: [],
            decorations: DecorationSet.empty,
          }),
          apply(transaction, pluginState, _oldState, newState) {
            let positions = pluginState.positions
            let mappingDuration = 0

            if (transaction.docChanged && positions.length > 0) {
              const startTime = performance.now()

              positions = positions.map(
                position => editor.utils.getUpdatedPosition(position, transaction).position,
              )
              mappingDuration = performance.now() - startTime

              if (performanceCallback) {
                performanceCallback(
                  `Position mapping (${positions.length} positions)`,
                  mappingDuration,
                )
              }
            }

            const metadata = transaction.getMeta(DecorationsPluginKey) as
              | DecorationsMeta
              | undefined

            if (metadata) {
              if (metadata.type === 'clear') {
                positions = []
              } else if (metadata.type === 'set' && metadata.positions) {
                positions = metadata.positions
              } else if (metadata.type === 'add' && metadata.positions) {
                positions = [...positions, ...metadata.positions]
              }
            }

            return {
              positions,
              decorations: createDecorations(
                positions.map(position => position.position),
                newState.doc,
              ),
            }
          },
        },
        props: {
          decorations: state => DecorationsPluginKey.getState(state)?.decorations,
        },
      }),
    ]
  },
})

