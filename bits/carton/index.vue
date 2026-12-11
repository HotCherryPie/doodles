<script setup lang="ts">
import type { Slot } from 'vue';

import Face from './face.vue';

defineSlots<{
  front: Slot;
  back: Slot;
  left: Slot;
  right: Slot;
}>();

defineProps<{
  w: CSSValueType.Length;
  h: CSSValueType.Length;
  l: CSSValueType.Length;
}>();
</script>

<template>
  <div :class="$style.pivot">
    <template v-for="side in ['front', 'back', 'left', 'right']" :key="side">
      <div :class="[$style.director, $style[side]]">
        <slot :name="side">
          <Face />
        </slot>
      </div>
    </template>
  </div>
</template>

<style module>
.pivot {
  --box-width: v-bind(w);
  --box-height: v-bind(h);
  --box-length: v-bind(l);

  position: relative;
  transform-style: preserve-3d;
}

.director {
  display: contents;

  &.front > * {
    width: var(--box-width);
    height: var(--box-height);
    translate: -50% -50% calc(var(--box-length) / 2);
  }

  &.back > * {
    width: var(--box-width);
    height: var(--box-height);
    rotate: y 180deg;
    translate: -50% -50% calc(var(--box-length) / -2);
  }

  &.right > * {
    width: var(--box-length);
    height: var(--box-height);
    rotate: y 90deg;
    translate: calc(-50% + (var(--box-width) / 2)) -50%;
  }

  &.left > * {
    width: var(--box-length);
    height: var(--box-height);
    rotate: y -90deg;
    translate: calc(-50% - (var(--box-width) / 2)) -50%;
  }
}
</style>
