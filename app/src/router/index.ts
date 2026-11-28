/* eslint-disable unicorn/no-top-level-side-effects */

import { createWebHistory, createRouter } from 'vue-router';
import type { RouteRecordRaw } from 'vue-router';

import Atoms from '../pages/atoms.vue';
import Home from '../pages/home.vue';

const routes: RouteRecordRaw[] = [
  { path: '/', component: Home },
  { path: '/atoms', component: Atoms },
];

export const router = createRouter({
  history: createWebHistory(),
  routes,
});
