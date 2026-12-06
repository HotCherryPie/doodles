<script setup lang="ts">
import type { Slot } from 'vue';

withDefaults(
  defineProps<{
    color?:
      | 'blue'
      | 'cyan'
      | 'green'
      | 'magenta'
      | 'orange'
      | 'red'
      | 'white'
      | 'yellow'
      | undefined;
  }>(),
  {
    color: 'white',
  },
);

defineSlots<{
  default: Slot;
}>();
</script>

<template>
  <span :class="[$style.it, $style[`color-${color}`]]">
    <slot />
  </span>
</template>

<style lang="css" module>
.it {
  position: relative;
  text-box: trim-both ex alphabetic;
  display: inline-block;

  width: max-content;
  height: max-content;
  text-shadow: 0.1em 0.1em rgb(from currentColor r g b / 0.15);

  &::before {
    position: absolute;
    inset: -0.35em;
    content: '';
    image-rendering: pixelated;
  }

  &.color-blue {
    color: blue;
    background-image: url('./sparks/blue.gif?url');
  }

  &.color-cyan {
    color: dodgerblue;
    background-image: url('./sparks/cyan.gif');
  }

  &.color-green {
    color: lime;
    background-image: url('./sparks/green.gif');
  }

  &.color-magenta {
    color: #fc54d8;
    background-image: url('./sparks/magenta.gif');
  }

  &.color-orange {
    color: orange;
    background-image: url('./sparks/orange.gif');
  }

  &.color-red {
    color: red;
    background-image: url('./sparks/red.gif');
  }

  &.color-white {
    color: white;
    background-image: url('./sparks/white.gif');
  }

  &.color-yellow {
    color: #ffe900;
    background-image: url('./sparks/yellow.gif');
  }
}
</style>
