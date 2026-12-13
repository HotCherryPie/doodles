<script setup lang="ts">
import { ref } from 'vue';

import { ToggleMenu } from '#bits/toggle-menu';

const items = [
  'Item 1',
  '?!',
  'Some Item 2',
  'Toggle Menu',
  'A',
  'Some Item 3',
  'Some Item 4',
] as const;
const value = ref<(typeof items)[number]>('Toggle Menu');
</script>

<template>
  <ToggleMenu v-model="value" :class="$style.it" :items />
</template>

<style module>
.it {
  font-size: 0.8rem;
}
</style>
