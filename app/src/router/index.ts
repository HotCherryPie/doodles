/* eslint-disable unicorn/no-top-level-side-effects */

import { createRouter } from 'vue-router';
import type { RouteRecordRaw } from 'vue-router';
import { createNavigationHistory } from 'vue-router/experimental';

import { artboards } from '../artboards';

const routes: RouteRecordRaw[] = artboards.map((it) => ({
  path: it.path,
  component: it.component,
}));

export const router = createRouter({
  history: createNavigationHistory(import.meta.env.BASE_URL),
  routes,
});
