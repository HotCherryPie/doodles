<script setup lang="ts">
import type { Slot } from 'vue';

defineSlots<{
  default: Slot;
}>();

defineProps<{
  gap: CSSValueType.Length;
  scale: CSSValueType.Length;
  rulers?: 'outline' | undefined;
}>();
</script>

<template>
  <div :class="[$style.it, rulers && $style[rulers]]">
    <slot />
  </div>
</template>

<style lang="css" module>
.it {
  display: grid;
  grid-auto-flow: row dense;
  grid-template-columns: repeat(auto-fill, v-bind(scale));
  /* grid-template-rows: repeat(auto-fill, v-bind(scale)); */
  grid-template-rows: repeat(30, v-bind(scale));
  justify-content: center;

  gap: v-bind(gap);
  padding: calc(v-bind(gap) / 2);
  width: calc-size(
    stretch,
    max(v-bind(scale), round(down, size, v-bind(scale) + v-bind(gap)))
  );
  height: calc-size(
    stretch,
    max(v-bind(scale), round(down, size, v-bind(scale) + v-bind(gap)))
  );

  &.outline {
    outline: 1px solid #0001;
    rule: 1px solid #0001;
    rule-break: intersection;
    rule-visibility-items: around;
    rule-inset-junction: calc(v-bind(gap) / -2);
    rule-inset-cap: calc(v-bind(gap) / -2);
  }
}
</style>
