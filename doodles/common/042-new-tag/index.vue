<script setup lang="ts">
import { Cell } from '../../@shared';
</script>

<template>
  <Cell w="2" h="1">
    <div :class="$style.pill">
      <svg viewBox="0 0 8 13">
        <path
          d="M8.16639 0.5H9C10.933 0.5 12.5 2.067 12.5 4V9C12.5 10.933 10.933 12.5 9 12.5H8.16639C7.23921 12.5 6.34992 12.1321 5.69373 11.4771L0.707739 6.5L5.69373 1.52292C6.34992 0.86789 7.23921 0.5 8.16639 0.5Z"
        />
      </svg>

      <span>NEW</span>
    </div>
  </Cell>
</template>

<style module>
.pill {
  --fill: #f04747;

  position: relative;
  display: grid;
  grid-template-columns: max-content max-content;
  grid-template-rows: 1fr;
  user-select: none;

  span {
    font-family: 'Allo', sans-serif;
    font-variation-settings: 'ROND' 100;
    font-weight: 800;
    color: #fff;
    text-box: trim-both cap alphabetic;
    width: calc-size(auto, round(up, size, 1px));
    height: calc-size(auto, round(up, size, 1px));
    background-color: var(--fill);
    padding-block: 0.3em;
    padding-inline: 0 0.35em;
    border-radius: 0 0.4em 0.4em 0;
  }

  svg {
    inset-inline-start: 0;
    contain: size;
    height: 100%;
    aspect-ratio: 8 / 12;
  }

  path {
    color: var(--fill);
    fill: currentcolor;
    stroke: currentcolor;
  }
}
</style>
