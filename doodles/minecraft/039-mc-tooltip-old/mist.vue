<script setup lang="ts">
import { useTemplateRef } from 'vue';

const props = defineProps<{
  enabled: boolean;
}>();

const $canvas = useTemplateRef('canvas');
// watchEffect(() => {
//   if (props.enabled) container.value?.play();
//   else container.value?.pause();
// });
</script>

<template>
  <div :class="$style.it">
    <canvas ref="canvas" />
  </div>
</template>

<style lang="css" module>
.it {
  contain: layout;
}
</style>
