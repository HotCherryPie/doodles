<script setup lang="ts">
import { range } from 'es-toolkit';

// const colors = ['#B2054C', '#D10056', '#FFB900', '#007DCC'];
// const colors = ['#8B1E2D', '#E63946', '#F4D35E', '#457B9D'];
const colors = ['#25a737', '#f4bb14', '#ee6e1a', '#e4191e', '#2291d0'];
const gap = 6; // pixels
const size = 180; // pixels
const repeats = 2;
const angle = -22.5;
const loopDistance = (size + gap) / Math.cos((angle * Math.PI) / 180);

const stops = range(repeats)
  .flatMap(() => colors)
  // eslint-disable-next-line unicorn/no-array-reduce
  .reduce((out, it, index, array) => {
    const gapsCount = array.length - 1;
    const gapsQuota = gapsCount * gap;
    const filledSegmentSize = (size - gapsQuota) / array.length;
    const offset = index * (filledSegmentSize + gap);

    return `
    ${out},
    #0000 ${offset - gap}px,
    #0000 ${offset}px,
    ${it} ${offset}px,
    ${it} ${offset + filledSegmentSize}px
  `.replaceAll(/\s+/g, ' ');
  }, '');
const fill = `repeating-linear-gradient(${angle}deg${stops})`;
</script>

<template>
  <div :class="$style.it" />
</template>

<style module>
@keyframes loop {
  to {
    background-position-y: calc(1px * v-bind(loopDistance));
  }
}

.it {
  position: absolute;
  inset: 0;
  background-image: v-bind(fill);
  background-size: 100% calc(1px * v-bind(loopDistance));
  background-repeat: repeat-y;
  animation: loop 10s linear infinite;
  filter: url("data:image/svg+xml,\
    <svg xmlns='http://www.w3.org/2000/svg'>\
        <filter id='filter'>\
          <feGaussianBlur stdDeviation='3' />\
          <feColorMatrix values='1 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0 0 0 20 -8' result='goo' />\
          <feComposite in='SourceGraphic' in2='goo' operator='atop' />\
        </filter>\
    </svg>#filter");
}
</style>
