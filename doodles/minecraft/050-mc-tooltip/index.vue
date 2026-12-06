<script setup lang="ts">
import { onClickOutside } from '@vueuse/core';
import { ref, useTemplateRef } from 'vue';

import { Cell } from '../../@shared';

const $root = useTemplateRef('root');
const expanded = ref(false);

// eslint-disable-next-line sonar/no-nested-assignment
onClickOutside($root, () => void (expanded.value = false), { capture: true });
</script>

<template>
  <Cell w="2" h="2" cover style="z-index: 1">
    <div ref="root" :class="[$style.root]" @click="expanded = !expanded">
      <div :class="$style.anchorRest" />

      <div :class="[$style.card, expanded && $style.expanded]">
        <div :class="$style.contentStub">
          <div :class="$style.anchorHero" />
        </div>
      </div>

      <img
        :class="[$style.preview, expanded && $style.expanded]"
        src="./assets/the-pink-scoundrel.png"
      />
    </div>
  </Cell>
</template>

<style module>
.root {
  outline: 10px solid color(display-p3 1 0.87 0);

  position: relative;
  anchor-scope: --preview-anchor-rest, --preview-anchor-hero;

  display: grid;

  > * {
    grid-area: 1/1;
  }
}

@property --rest-hero-shift {
  syntax: '<number>';
  inherits: false;
  initial-value: 0;
}
.preview {
  transition-delay: 25ms;
  transition-duration: 0.5s;
  transition-property: scale, --rest-hero-shift;
  transition-timing-function: ease-in-out;
  will-change: top, left, scale;

  z-index: 1;
  contain: size;

  position: absolute;
  width: 100%;
  height: 100%;

  position-anchor: --preview-anchor-rest;
  position-visibility: always; /* To be visible even when anchor is hidden under overflow */

  top: calc(
    anchor(--preview-anchor-rest top) * (1 - var(--rest-hero-shift)) +
      anchor(--preview-anchor-hero top) * var(--rest-hero-shift) - 50%
  );
  left: calc(
    anchor(--preview-anchor-rest left) * (1 - var(--rest-hero-shift)) +
      anchor(--preview-anchor-hero left) * var(--rest-hero-shift) - 50%
  );

  &.expanded {
    --rest-hero-shift: 1;

    position-anchor: --preview-anchor-hero;
    scale: 2;
  }
}

.card {
  transition-duration: 0.5s;
  transition-property: width, height;
  will-change: width, height;

  outline: 5px solid palegreen;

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
  z-index: 10;

  outline: 4px solid lightsalmon;
  position: absolute;
  anchor-name: --preview-anchor-rest;
  place-self: center;
}

.anchorHero {
  z-index: 10;

  outline: 4px solid palegreen;
  position: absolute;
  anchor-name: --preview-anchor-hero;
  place-self: center;

  right: 50px;
  top: 70px;
}

.contentStub {
  height: 400px;
  width: 300px;

  background-color: azure;
  justify-self: center;
  position: relative;
}
</style>
