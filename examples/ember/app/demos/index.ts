/**
 * The demo registry, shared by the examples app and the docs: one module per upstream demo,
 * `app/demos/<Category>/<Demo>/index.gts` for upstream's `demos/src/<Category>/<Demo>/`. Each module's
 * default export is the demo component. Loaded lazily, so a page only pays for its demo.
 */
const modules = import.meta.glob<{ default: object }>('./*/*/index.gts');

export const demoIds: string[] = Object.keys(modules)
  .map((key) => key.slice(2, -'/index.gts'.length))
  .sort();

export async function loadDemo(id: string): Promise<object | undefined> {
  const load = modules[`./${id}/index.gts`];

  return load ? (await load()).default : undefined;
}

/**
 * `Examples/Default/React/` → `Examples/Default`.
 */
export function demoIdFromPath(path: string): string {
  const [category, name] = path.split('/').filter(Boolean);

  return `${category}/${name}`;
}
