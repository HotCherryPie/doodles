<script setup lang="ts">
import { ref } from 'vue';

import { Bento } from '../@shared';

const raw = import.meta.glob('../../doodles/common/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);

const withRulers = ref(false);
const withPlates = ref(false);
const scale = '2rem';
const gap = '0.5rem';
</script>

<template>
  <Bento
    :gap
    :scale
    :class="[
      $style.bento,
      withRulers && $style.rulers,
      withPlates && $style.plates,
    ]"
  >
    <template v-for="(it, i) of doodles" :key="i">
      <component :is="it.source" />
    </template>
  </Bento>
</template>

<style lang="css" module>
@import url('../../assets/fonts/common.css');

.bento {
  margin: 1rem;
  justify-self: center;
  user-select: none;

  background-color: #f9f9fb;
  outline: 1px solid #0001;

  &.rulers {
    rule: 1px solid #0001;
    rule-break: none;
    /* rule-break: intersection; */
    /* rule-inset: 10px; */
    rule-visibility-items: all;
    rule-visibility-items: around;
    /* rule-visibility-items: between; */
    rule-inset-junction: calc(v-bind(gap) / -2);
    /* rule-inset-cap: -100px; */
    rule-inset-cap: -100px;
  }

  &.plates {
    > * {
      background-color: #eef;
      border-radius: 0.25rem;
    }
  }
}
</style>
