<script setup lang="ts">
// @ts-expect-error #imports resolve problem
import { Presenter } from '#doodles/@shared';

import { Bento } from '../@shared';

const raw = import.meta.glob('#doodles/ui/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);

const scale = '2rem';
const gap = '0.5rem';
</script>

<template>
  <Bento :class="$style.root" :gap :scale>
    <template v-for="doodle in Object.values(doodles)" :key="doodle.name">
      <Presenter :doodle />
    </template>
  </Bento>
</template>

<style module>
@import url('#assets/fonts/common.css');

.root {
  margin: 1rem;
  justify-self: center;
  user-select: none;
}
</style>
