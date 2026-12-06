<script setup lang="ts">
import { onClickOutside } from '@vueuse/core';
import { ref, useTemplateRef } from 'vue';

import Preview from './preview.vue';

interface Props {
  source: string;
}

defineProps<Props>();

const $root = useTemplateRef('root');
const expanded = ref(false);

// eslint-disable-next-line sonar/no-nested-assignment
onClickOutside($root, () => void (expanded.value = false), { capture: true });
</script>

<template>
  <div ref="root" :class="[$style.root]" @click="expanded = !expanded">
    <div :class="$style.anchorRest" />

    <div :class="[$style.card, expanded && $style.expanded]">
      <div :class="$style.contentStub">
        <div :class="$style.anchorHero" />
      </div>
    </div>

    <Preview :source :expanded />
  </div>
</template>

<style lang="css" module>
.root {
  /* outline: 3px solid color(display-p3 1 0.87 0); */

  position: relative;
  anchor-scope:
    var(--preview-anchor-rest-name from './shared.module.css'),
    var(--preview-anchor-hero-name from './shared.module.css');

  display: grid;

  > * {
    grid-area: 1/1;
  }
}

.card {
  /* outline: 2px solid palegreen; */

  transition-duration: var(--transition-duration from './shared.module.css');
  transition-property: width, height;
  will-change: width, height;

  position: absolute;
  width: 100%;
  height: 100%;
  justify-self: center;
  overflow: hidden;

  &.expanded {
    width: 300px;
    height: 400px;
  }
}

.anchorRest {
  /* outline: 4px solid lightsalmon; */
  /* z-index: 10; */

  position: absolute;
  anchor-name: var(--preview-anchor-rest-name from './shared.module.css');
  place-self: center;
}

.anchorHero {
  /* outline: 4px solid palegreen; */
  /* z-index: 10; */

  position: absolute;
  anchor-name: var(--preview-anchor-hero-name from './shared.module.css');
  place-self: center;

  right: 50px;
  top: 70px;
}

.contentStub {
  height: 400px;
  width: 300px;

  /* background-color: azure; */
  justify-self: center;
  position: relative;
}
</style>
