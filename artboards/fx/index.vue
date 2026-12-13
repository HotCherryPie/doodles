<script setup lang="ts">
import { Bento } from '../@shared';

import { Presenter } from '#doodles/@shared';

const raw = import.meta.glob('#doodles/fx/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);
</script>

<template>
  <Bento :class="$style.root" scale="2rem" gap="0.5rem">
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
