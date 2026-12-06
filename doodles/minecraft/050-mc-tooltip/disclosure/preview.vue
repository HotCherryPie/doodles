<script setup lang="ts">
defineProps<{ expanded: boolean; source: string }>();
</script>

<template>
  <img :class="[$style.preview, expanded && $style.expanded]" :src="source" />
</template>

<style lang="css" module>
@property --rest-hero-shift {
  syntax: '<number>';
  inherits: false;
  initial-value: 0;
}

.preview {
  /* outline: 1px solid deeppink; */

  /* Otherwise lightningcss doesn't resolve this variables */
  --rhs: --rest-hero-shift;
  --par: var(--preview-anchor-rest-name from './shared.module.css');
  --pah: var(--preview-anchor-hero-name from './shared.module.css');
  --td: var(--transition-duration from './shared.module.css');

  filter: drop-shadow(6px 6px 2px #0002);

  transition-timing-function: ease-in-out;
  transition-duration: var(--td);
  transition-property: scale, filter, translate, var(--rhs);
  will-change: top, left, scale, translate, filter;

  z-index: 1;
  contain: size;

  position: absolute;
  width: 100%;
  height: 100%;

  position-anchor: var(--par);
  position-visibility: always; /* To be visible even when anchor is hidden under overflow */

  top: calc(
    anchor(var(--par) top) * (1 - var(--rest-hero-shift)) +
      anchor(var(--pah) top) * var(--rest-hero-shift) - 50%
  );
  left: calc(
    anchor(var(--par) left) * (1 - var(--rest-hero-shift)) +
      anchor(var(--pah) left) * var(--rest-hero-shift) - 50%
  );

  &.expanded {
    --rest-hero-shift: 1;

    transition-delay: calc(var(--td) / 10);
    position-anchor: var(--pah);
    scale: 2;
    filter: drop-shadow(8px 8px 3px #0002);
  }

  &:not(.expanded):hover {
    scale: 1.05;
    translate: -2px -2px;
    filter: drop-shadow(8px 8px 3px #0002);
  }
}
</style>
