<script setup lang="ts">
import { computed, h, ref } from 'vue';
import type { Component, FunctionalComponent, Slot, StyleValue } from 'vue';

interface Props {
  doodle: Doodle;
  titled?: boolean;
}

interface Slots {
  default: Slot<{ Wrapper: Component; style: StyleValue }>;
}

defineSlots<Slots>();
const props = defineProps<Props>();

const key = ref(1);

const Wrapper: FunctionalComponent = () => {
  const doodle = props.doodle;
  return typeof doodle.source === 'string' ?
      h('iframe', { src: doodle.source })
    : h('component', { is: doodle.source });
};

const style = computed(() => {
  const doodle = props.doodle;
  const result: StyleValue = {
    gridColumnEnd: `span ${doodle.size?.[0]}`,
    gridRowEnd: `span ${doodle.size?.[1]}`,
    gridColumnStart: doodle.position?.[0],
    gridRowStart: doodle.position?.[0],
    zIndex: doodle.zIndex,
  };

  // Out early if this is iframe.
  if (typeof doodle.source === 'string') {
    result.contain = 'strict';
    result.placeSelf = 'stretch';
    return result;
  }

  result.position = 'relative';
  result.isolation = 'isolate';
  result.placeItems = doodle.align === 'stretch' ? undefined : 'center';
  result.display = 'grid';

  if (doodle.subgrid) {
    // Watch for `contain` property here:
    //  `contain:layout` don't work at all;
    //  `contain:size` works, but element becomes 0 in height;
    result.gridTemplateColumns = 'subgrid';
    result.gridTemplateRows = 'subgrid';
  }

  return result;
});

function handleClick() {
  if (props.doodle.onClick === 'remount') key.value += 1;
}
</script>

<template>
  <slot :Wrapper :style>
    <template v-if="typeof doodle.source === 'string'">
      <iframe
        :key
        :src="doodle.source"
        :style
        :title="titled ? doodle.name : undefined"
        @click="handleClick()"
      />
    </template>

    <template v-else>
      <div
        :key
        :style
        :title="titled ? doodle.name : undefined"
        @click="handleClick()"
      >
        <component :is="doodle.source" />
      </div>
    </template>
  </slot>
</template>
