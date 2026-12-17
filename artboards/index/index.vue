<script setup lang="ts">
import { Bento, Presenter } from '../@shared';

const doodles = import.meta.glob('#doodles/common/*/index.ts', {
  eager: true,
  import: 'default',
}) as Record<string, Doodle>;
</script>

<template>
  <Bento scale="2rem" gap="0.5rem" :class="$style.bento" rulers="outline">
    <template v-for="(doodle, i) in Object.values(doodles)" :key="i.toString()">
      <Presenter :doodle titled />
    </template>
  </Bento>
</template>

<style lang="css" module>
@import url('#assets/fonts/common.css');

.bento {
  margin: 1rem;
  justify-self: center;
  user-select: none;
  background-color: #f9f9fb;
}
</style>
