import Component from '@glimmer/component';
import type { FloatingMenuPluginProps } from '@tiptap/extension-floating-menu';
import { FloatingMenuPlugin } from '@tiptap/extension-floating-menu';
import { PluginKey } from '@tiptap/pm/state';
import { modifier } from 'ember-modifier';

import type { AnyEditor } from '../editor.ts';
import { MenuPluginController } from './menu-plugin.ts';

type PluginOptions = Omit<FloatingMenuPluginProps, 'editor' | 'element'>;

export interface FloatingMenuSignature {
  Args: {
    /**
     * The editor to show the menu for.
     */
    editor: AnyEditor | null | undefined;
    /**
     * The plugin key. A unique one is created per menu when omitted.
     */
    pluginKey?: FloatingMenuPluginProps['pluginKey'];
    updateDelay?: FloatingMenuPluginProps['updateDelay'];
    resizeDelay?: FloatingMenuPluginProps['resizeDelay'];
    appendTo?: FloatingMenuPluginProps['appendTo'];
    shouldShow?: FloatingMenuPluginProps['shouldShow'];
    /**
     * Floating UI options (placement, offset, flip, shift, …) and `onShow` / `onHide` callbacks.
     */
    options?: FloatingMenuPluginProps['options'];
  };
  /**
   * The menu's content element, inside the element the plugin positions.
   */
  Element: HTMLDivElement;
  Blocks: { default: [] };
}

/**
 * A menu that appears in empty lines. Port of `FloatingMenu` from `@tiptap/react/menus`.
 *
 * @example
 * <FloatingMenu @editor={{this.editor}} class="floating-menu">
 *   <button type="button" {{on "click" this.toggleBold}}>Bold</button>
 * </FloatingMenu>
 */
export default class FloatingMenu extends Component<FloatingMenuSignature> {
  menu = new MenuPluginController<PluginOptions>(
    this.args.pluginKey ?? new PluginKey('floatingMenu'),
  );

  get pluginOptions(): PluginOptions {
    return {
      updateDelay: this.args.updateDelay,
      resizeDelay: this.args.resizeDelay,
      appendTo: this.args.appendTo,
      pluginKey: this.menu.pluginKey,
      shouldShow: this.args.shouldShow ?? null,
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
      this.menu.register(editor, 'FloatingMenu', (element) =>
        FloatingMenuPlugin({
          ...this.latestOptions!,
          editor: editor!,
          element,
        }),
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
