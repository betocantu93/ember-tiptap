import Component from '@glimmer/component';
import type { BubbleMenuPluginProps } from '@tiptap/extension-bubble-menu';
import { BubbleMenuPlugin } from '@tiptap/extension-bubble-menu';
import { PluginKey } from '@tiptap/pm/state';
import { modifier } from 'ember-modifier';

import type { AnyEditor } from '../editor.ts';
import { MenuPluginController } from './menu-plugin.ts';

type PluginOptions = Omit<BubbleMenuPluginProps, 'editor' | 'element'>;

export interface BubbleMenuSignature {
  Args: {
    /**
     * The editor to show the menu for.
     */
    editor: AnyEditor | null | undefined;
    /**
     * The plugin key. A unique one is created per menu when omitted.
     */
    pluginKey?: BubbleMenuPluginProps['pluginKey'];
    updateDelay?: BubbleMenuPluginProps['updateDelay'];
    resizeDelay?: BubbleMenuPluginProps['resizeDelay'];
    appendTo?: BubbleMenuPluginProps['appendTo'];
    shouldShow?: BubbleMenuPluginProps['shouldShow'];
    getReferencedVirtualElement?: BubbleMenuPluginProps['getReferencedVirtualElement'];
    /**
     * Floating UI options (placement, offset, flip, shift, …) and `onShow` / `onHide` callbacks.
     */
    options?: BubbleMenuPluginProps['options'];
  };
  /**
   * The menu's content element, inside the element the plugin positions.
   */
  Element: HTMLDivElement;
  Blocks: { default: [] };
}

/**
 * A menu that appears next to the selection. Port of `BubbleMenu` from `@tiptap/react/menus`.
 *
 * @example
 * <BubbleMenu @editor={{this.editor}} class="bubble-menu">
 *   <button type="button" {{on "click" this.toggleBold}}>Bold</button>
 * </BubbleMenu>
 */
export default class BubbleMenu extends Component<BubbleMenuSignature> {
  menu = new MenuPluginController<PluginOptions>(
    this.args.pluginKey ?? new PluginKey('bubbleMenu'),
  );

  get pluginOptions(): PluginOptions {
    return {
      updateDelay: this.args.updateDelay,
      resizeDelay: this.args.resizeDelay,
      appendTo: this.args.appendTo,
      pluginKey: this.menu.pluginKey,
      shouldShow: this.args.shouldShow ?? null,
      getReferencedVirtualElement: this.args.getReferencedVirtualElement,
      options: this.args.options,
    };
  }

  private latestOptions: PluginOptions | undefined;

  // Autotracked: re-runs when an option arg changes, and sends the options to the registered
  // plugin. Installed before `register`, which reads the plain field and so never re-runs for
  // an option change (React keeps the options in a ref for the same reason).
  trackOptions = modifier(() => {
    this.latestOptions = this.pluginOptions;
    this.menu.update(this.latestOptions);
  });

  register = modifier<{ Args: { Positional: [AnyEditor | null | undefined] } }>(
    (_element, [editor]) =>
      this.menu.register(editor, 'BubbleMenu', (element) =>
        BubbleMenuPlugin({ ...this.latestOptions!, editor: editor!, element }),
      ),
  );

  <template>
    {{#in-element this.menu.element insertBefore=null}}
      <div
        ...attributes
        {{this.trackOptions}}
        {{this.register @editor}}
      >{{yield}}</div>
    {{/in-element}}
  </template>
}
