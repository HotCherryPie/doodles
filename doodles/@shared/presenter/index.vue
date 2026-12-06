<script setup lang="ts">
import { h } from 'vue';
import type { Component, FunctionalComponent, Slot } from 'vue';

interface Props {
  doodle: Doodle;
}

interface Slots {
  default: Slot<{ Wrapper: Component }>;
}

defineSlots<Slots>();
const props = defineProps<Props>();

const Wrapper: FunctionalComponent = () => {
  const doodle = props.doodle;
  return typeof doodle.source === 'string' ?
      h('iframe', { src: doodle.source })
    : h('component', { is: doodle.source });
};
</script>

<template>
  <slot :Wrapper>
    <template v-if="typeof doodle.source === 'string'">
      <iframe
        :src="doodle.source"
        :style="{
          contain: 'size',
          placeSelf: 'stretch',
          gridColumnEnd: `span ${doodle.size?.[0]}`,
          gridRowEnd: `span ${doodle.size?.[1]}`,
        }"
      />
    </template>

    <template v-else>
      <component :is="doodle.source" />
    </template>
  </slot>
</template>
