/* eslint-disable unicorn/no-top-level-side-effects */

import { artboards as raw } from '../../../artboards';

export const artboards = raw.map((it) => {
  return {
    ...it,
    path: it.name === 'index' ? '/' : `/${it.name}`,
  };
});
