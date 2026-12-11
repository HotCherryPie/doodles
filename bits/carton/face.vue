<script setup lang="ts">
import { computed } from 'vue';
import type { Slot } from 'vue';

const props = defineProps<{
  cutout?: readonly [
    width: CSSValueType.Length,
    height: CSSValueType.Length,
    radius: CSSValueType.Length,
  ];
  fill?: CSSValueType.Color;
}>();

defineSlots<{ default: Slot }>();

const cutMask = computed(() => {
  if (!props.cutout) return 'none';
  const [w, h, r] = props.cutout;
  const svg = `
    <svg xmlns="http://www.w3.org/2000/svg">
      <rect width="100%" height="100%" fill="#fff" />
      <rect x="calc(50% - calc(${w} / 2))" y="30px" width="${w}" height="${h}" rx="${r}" ry="${r}" fill="#000" />
    </svg>
  `;
  return `url('data:image/svg+xml, ${encodeURIComponent(svg)}')`;
});
</script>

<template>
  <div :class="$style.face">
    <div :class="[$style.foreground, cutout && $style.holed]">
      <slot />
      <div v-if="cutout" :class="$style.cutout" />
    </div>
    <div :class="[$style.background, cutout && $style.holed]">
      <div v-if="cutout" :class="$style.cutout" />
    </div>
  </div>
</template>

<style lang="css" module>
.face {
  --box-color: v-bind(fill);
  --box-corner-thickness: 1px;
  --box-corner-color: #0007;

  position: absolute;
  transform-style: preserve-3d;
  contain: size;
}

.foreground,
.background {
  position: absolute;
  inset: 0;
  outline: calc(0.5 * var(--box-corner-thickness)) solid var(--box-corner-color);
  outline-offset: calc(-0.5 * var(--box-corner-thickness));
  overflow: hidden;
}

.foreground {
  background-color: var(--box-color);
}

.background {
  background-color: hsl(
    from var(--box-color) h calc(l * 0.5) calc(l * 0.8) / alpha
  );
  translate: 0 0 -0.1px;
}

.cutout {
  --w: v-bind(cutout?.[0]);
  --h: v-bind(cutout?.[1]);
  --y: 30px;

  position: absolute;
  left: calc((50% - (var(--w) / 2)) - 1px);
  top: calc(var(--y) - 1px);
  width: calc(var(--w) + 2px);
  height: calc(var(--h) + 2px);
  border: var(--box-corner-thickness) solid var(--box-corner-color);
  border-radius: 999px;
  z-index: calc(infinity);
}

.holed {
  mask-mode: luminance;
  mask-image: v-bind(cutMask);
}
</style>
