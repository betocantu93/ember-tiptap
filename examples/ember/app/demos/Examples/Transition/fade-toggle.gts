import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';

export interface FadeToggleSignature {
  Args: {
    id: string;
    showLabel: string;
    hideLabel: string;
  };
  Blocks: { default: [] };
}

const nextFrame = () => new Promise<void>((resolve) => requestAnimationFrame(() => resolve()));

/**
 * A toggle button and a stand-in for Vue's `<transition name="fade">` around a `v-if`: the block
 * is rendered while shown and, once hidden, until its leave transition has ended. It sets the
 * same classes as Vue (`fade-enter-from`, `fade-enter-active`, `fade-enter-to`, `fade-leave-…`).
 */
export default class FadeToggle extends Component<FadeToggleSignature> {
  @tracked show = false;
  @tracked rendered = false;

  element?: HTMLElement;
  // Bumped on every toggle, so a stale transition does nothing.
  run = 0;

  toggle = () => {
    this.show = !this.show;

    if (this.show) {
      this.rendered = true;

      if (this.element) {
        // Shown again during the leave transition: enter from where it is.
        void this.transition(this.element, 'enter');
      }
    } else if (this.element) {
      void this.transition(this.element, 'leave');
    }
  };

  async transition(element: HTMLElement, name: 'enter' | 'leave') {
    const run = ++this.run;
    const other = name === 'enter' ? 'leave' : 'enter';

    element.classList.remove(`fade-${other}-from`, `fade-${other}-active`, `fade-${other}-to`);
    element.classList.add(`fade-${name}-from`, `fade-${name}-active`);
    await nextFrame();
    await nextFrame();

    if (run !== this.run) {
      return;
    }

    element.classList.remove(`fade-${name}-from`);
    element.classList.add(`fade-${name}-to`);

    const duration = parseFloat(getComputedStyle(element).transitionDuration) * 1000 || 0;

    await new Promise((resolve) => setTimeout(resolve, duration));

    if (run !== this.run) {
      return;
    }

    element.classList.remove(`fade-${name}-active`, `fade-${name}-to`);

    if (name === 'leave') {
      this.rendered = false;
    }
  }

  enter = modifier<{ Element: HTMLElement }>((element) => {
    this.element = element;
    void this.transition(element, 'enter');

    return () => {
      this.element = undefined;
    };
  });

  <template>
    <button id={{@id}} type="button" style="margin-bottom: 1rem" {{on "click" this.toggle}}>
      {{if this.show @hideLabel @showLabel}}
    </button>

    {{#if this.rendered}}
      <div class="tiptap-wrapper" {{this.enter}}>
        {{yield}}
      </div>
    {{/if}}
  </template>
}
