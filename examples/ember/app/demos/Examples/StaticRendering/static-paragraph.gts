import type { TOC } from '@ember/component/template-only';

// The paragraph node mapping: React's `useState` counter becomes a count kept by the parent per
// paragraph position, so it survives re-rendering the output (as React's does).
const StaticParagraph: TOC<{ Args: { text: string; count: number; onClick: () => void } }> = <template>
  <button type="button" {{on "click" @onClick}} class="primary">
    CLICK ME
  </button>
  <p>Count is: {{@count}}</p>
  <p>{{@text}}</p>
</template>;

export default StaticParagraph;
