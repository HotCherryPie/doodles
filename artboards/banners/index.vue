<script setup lang="ts">
import { Presenter } from '#doodles/@shared';

import { Bento } from '../@shared';

const raw = import.meta.glob('#doodles/banners/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);
</script>

<template>
  <Bento :class="$style.root" scale="2rem" gap="0.5rem" rulers="outline">
    <template v-for="(doodle, i) in Object.values(doodles)" :key="i.toString()">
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
