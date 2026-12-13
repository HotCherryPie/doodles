<script setup lang="ts">
import { Bento, Presenter } from '../@shared';

const doodles = import.meta.glob('#doodles/minecraft/*/index.ts', {
  eager: true,
  import: 'default',
}) as Record<string, Doodle>;
</script>

<template>
  <Bento :class="$style.root" scale="2rem" gap="0.5rem">
    <template v-for="doodle in Object.values(doodles)" :key="doodle.name">
      <Presenter :doodle />
    </template>
  </Bento>
</template>

<style module>
@import url('#assets/fonts/minecraft.css');

.root {
  margin: 1rem;
  justify-self: center;
  user-select: none;
}
</style>
