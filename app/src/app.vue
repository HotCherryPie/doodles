<script setup lang="ts">
import { RouterLink, RouterView } from 'vue-router';

import { artboards } from './artboards';

const sortedArtboards = artboards.toSorted((a, b) => {
  if (a.name === 'index') return b.name === 'index' ? 0 : -1;
  if (b.name === 'index') return 1;
  return a.name.localeCompare(b.name);
});
</script>

<template>
  <div :class="$style.root">
    <nav :class="$style.navigation">
      <RouterLink
        v-for="it in sortedArtboards"
        :key="it.name"
        :activeClass="$style.active"
        :to="it.path"
      >
        {{ it.name }}
      </RouterLink>
    </nav>

    <div :class="$style.view">
      <RouterView />
    </div>
  </div>
</template>

<!-- eslint-disable-next-line vue/enforce-style-attribute -->
<style lang="css">
@import url('https://fonts.googleapis.com/css2?family=Nunito:ital,wght@0,200..1000;1,200..1000&display=swap');

html {
  font-size: 1.25rem; /* 20px most likely */
}

body {
  min-height: 100svh;
  display: flex;
  flex-direction: column;
}

#app {
  display: contents;
}
</style>

<style lang="css" module>
.root {
  display: flex;
  min-height: 100dvh;
}

.view {
  contain: inline-size;
  flex-grow: 1;
  border-inline-start: 1px solid #eee;
}

.navigation {
  font-family: 'Allo';
  font-variation-settings: 'ROND' 100;
  display: flex;
  flex-direction: column;
  padding: 1rem;
  position: sticky;
  top: 0;
  height: max-content;
  text-underline-offset: 0.2em;
  line-height: 1.25;

  > a {
    user-select: none;
    cursor: pointer;
    color: #555;

    &:hover {
      /* color: #fff; */
      /* background-color: #000; */
      text-decoration: underline;
    }

    &.active {
      color: #000;
      text-decoration: underline;
    }
  }
}
</style>
