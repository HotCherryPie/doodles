/* eslint-disable unicorn/no-top-level-side-effects */

import { createWebHistory, createRouter } from 'vue-router';
import type { RouteRecordRaw } from 'vue-router';

import { artboards } from '../artboards';

const routes: RouteRecordRaw[] = artboards.map((it) => ({
  path: it.path,
  component: it.component,
}));

export const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});
