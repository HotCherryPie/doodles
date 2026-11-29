<script setup lang="ts">
import { Bento } from '../@shared';

const raw = import.meta.glob('../../doodles/ui/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);

const scale = '2rem';
const gap = '0.5rem';
</script>

<template>
  <Bento :class="[$style.root, false && $style.rulers]" :gap :scale>
    <template v-for="it in Object.values(doodles)" :key="it.name">
      <component :is="it.source" />
    </template>
  </Bento>
</template>

<style module>
@import url('../../assets/fonts/common.css');

.root {
  margin: 1rem 1rem;
  padding: calc(v-bind(gap) / 2);
  /* background-color: #f9f9fb; */
  /* outline: 1px solid #0001; */
  overflow: hidden;

  &.rulers {
    rule: 1px solid #0001;
    rule-break: intersection;
    rule-visibility-items: around;
    rule-inset-junction: calc(v-bind(gap) / -2);
    rule-inset-cap: -2rem;
  }
}
</style>
