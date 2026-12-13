<script setup lang="ts">
import A from './variants/a.vue';
import B from './variants/b.vue';
import C from './variants/c.vue';
import D from './variants/d.vue';
</script>

<template>
  <div :class="$style.root">
    <A />
    <B />
    <C />
    <D />
  </div>
</template>

<style module>
.root {
  display: contents;
  > * {
    grid-column: 1/-1;
  }
}
</style>
