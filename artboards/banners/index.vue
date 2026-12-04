<script setup lang="ts">
import { Bento } from '../@shared';

const raw = import.meta.glob('../../doodles/banners/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);

const scale = '2rem';
const gap = '0.5rem';
</script>

<template>
  <Bento :class="$style.root" :gap :scale rulers="outline">
    <template v-for="it in Object.values(doodles)" :key="it.name">
      <component :is="it.source" />
    </template>
  </Bento>
</template>

<style module>
@import url('../../assets/fonts/common.css');

.root {
  margin: 1rem;
  justify-self: center;
  user-select: none;
}
</style>
