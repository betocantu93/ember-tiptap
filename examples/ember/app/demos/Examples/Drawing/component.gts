import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import * as d3 from 'd3';
import { NodeViewWrapper, type EmberNodeViewSignature } from 'ember-tiptap';
import { modifier } from 'ember-modifier';

interface Line {
  id: string;
  color: string;
  size: number | string;
  path: string | null;
}

type Point = [number, number];

const getRandomElement = <T,>(list: T[]): T => {
  return list[Math.floor(Math.random() * list.length)]!;
};

const uuid = () => crypto.randomUUID();

const notCurrent = (id: string) => (item: Line) => item.id !== id;

export default class Paper extends Component<EmberNodeViewSignature> {
  @tracked color = getRandomElement(['#A975FF', '#FB5151', '#FD9170', '#FFCB6B', '#68CEF8', '#80CBC4', '#9DEF8F']);

  @tracked size: number | string = Math.ceil(Math.random() * Math.floor(10));

  // The id of the line being drawn: it is rendered by d3 while drawing, so the template skips it.
  @tracked id = uuid();

  svg: d3.Selection<SVGSVGElement, unknown, null, undefined> | null = null;

  path: d3.Selection<SVGPathElement, Point[], null, undefined> | null = null;

  points: Point[] = [];

  drawing = false;

  get lines(): Line[] {
    return (this.args.node.attrs['lines'] as Line[]).filter(notCurrent(this.id));
  }

  onStartDrawing = (event: MouseEvent | TouchEvent) => {
    if (!this.svg) {
      return;
    }

    this.drawing = true;
    this.points = [];
    this.path = (this.svg.append('path') as unknown as d3.Selection<SVGPathElement, unknown, null, undefined>)
      .data([this.points])
      .attr('id', `id-${this.id}`)
      .attr('stroke', this.color)
      .attr('stroke-width', this.size) as unknown as d3.Selection<SVGPathElement, Point[], null, undefined>;

    const moveEvent = event.type === 'mousedown' ? 'mousemove' : 'touchmove';

    this.svg.on(moveEvent, this.onMove);
  };

  onMove = (event: MouseEvent | TouchEvent) => {
    event.preventDefault();
    this.points.push(d3.pointers(event)[0] as Point);
    this.tick();
  };

  onEndDrawing = () => {
    this.svg?.on('mousemove', null);
    this.svg?.on('touchmove', null);

    if (!this.drawing) {
      return;
    }

    this.drawing = false;
    this.svg?.select(`#id-${this.id}`).remove();
    this.id = uuid();
  };

  tick() {
    requestAnimationFrame(() => {
      this.path?.attr('d', (points) => {
        const path = d3.line().curve(d3.curveBasis)(points);
        const lines = (this.args.node.attrs['lines'] as Line[]).filter(notCurrent(this.id));

        this.args.updateAttributes({
          lines: [
            ...lines,
            {
              id: this.id,
              color: this.color,
              size: this.size,
              path,
            },
          ],
        });

        return path;
      });
    });
  }

  clear = () => {
    this.args.updateAttributes({
      lines: [],
    });
  };

  // v-model="color" / v-model="size"
  setColor = (event: Event) => {
    this.color = (event.target as HTMLInputElement).value;
  };

  setSize = (event: Event) => {
    this.size = (event.target as HTMLInputElement).value;
  };

  // Vue's `mounted()`: d3 takes over the canvas's pointer events.
  canvas = modifier((element: SVGSVGElement) => {
    this.svg = d3.select(element);

    this.svg
      .on('mousedown', this.onStartDrawing)
      .on('mouseup', this.onEndDrawing)
      .on('mouseleave', this.onEndDrawing)
      .on('touchstart', this.onStartDrawing)
      .on('touchend', this.onEndDrawing)
      .on('touchleave', this.onEndDrawing);

    return () => {
      this.svg = null;
    };
  });

  <template>
    <NodeViewWrapper class="draw">
      <div class="control-group">
        <div class="button-group">
          <input type="color" value={{this.color}} {{on "input" this.setColor}} />
          <input type="number" min="1" max="10" value={{this.size}} {{on "input" this.setSize}} />
          <button type="button" {{on "click" this.clear}}>Clear</button>
        </div>
        <svg viewBox="0 0 500 250" {{this.canvas}}>
          {{#each this.lines key="id" as |item|}}
            <path d={{item.path}} id="id-{{item.id}}" stroke={{item.color}} stroke-width={{item.size}} />
          {{/each}}
        </svg>
      </div>
    </NodeViewWrapper>
  </template>
}
