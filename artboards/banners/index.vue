<script setup lang="ts">
import { Bento, Presenter } from '../@shared';

const doodles = import.meta.glob('#doodles/banners/*/index.ts', {
  eager: true,
  import: 'default',
}) as Record<string, Doodle>;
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
