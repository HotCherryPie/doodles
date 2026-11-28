/* eslint-disable unicorn/no-top-level-side-effects */

import { directory } from 'virtual:file-meta';

interface AtomModule {
  src: string;
  name: string;
  size: readonly [width: number, height: number];
}

// eslint-disable-next-line ts/no-unnecessary-type-assertion
const imports = import.meta.glob('./*/index.ts', { eager: true }) as Record<
  string,
  AtomModule
>;

export const atoms = Object.entries(imports).map(([location, it]) => ({
  src: it.src,
  name: it.name,
  size: it.size,
  location: `${directory}/${location.replace('./', '').replace(/index\.ts$/, '')}`,
}));
