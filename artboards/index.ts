/* eslint-disable unicorn/no-top-level-side-effects */
import type { Component } from 'vue';

interface ArtboardModule {
  default: Component;
}

// eslint-disable-next-line ts/no-unnecessary-type-assertion
const raw = import.meta.glob('./[^@]*/index.ts', {
  eager: true,
}) as Record<string, ArtboardModule>;

console.log('>>>X', raw);

export const artboards = Object.entries(raw).map(([k, module]) => {
  const name = k
    // eslint-disable-next-line sonar/super-linear-regex
    .replace(/.+\/(?=[\w-]+\/index\.ts$)/, '')
    .replace(/\/index\.ts$/, '');

  return {
    name,
    component: module.default,
  };
});
