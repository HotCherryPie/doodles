<script setup lang="ts" generic="TItem extends string">
export interface Props<T> {
  items: readonly T[];
}

defineProps<Props<TItem>>();

const [model] = defineModel<TItem>({ required: true });
</script>

<template>
  <div :class="$style.root" focusgroup="menubar nomemory">
    <button
      v-for="it of items"
      :key="it"
      type="button"
      :class="[$style.item, model === it && $style.active]"
      :focusgroupstart="model === it ? true : undefined"
      @click="model = it"
    >
      <span>
        {{ it }}
      </span>
    </button>
  </div>
</template>

<style module>
.root {
  display: grid;
  grid-auto-flow: column;
  gap: 0.5em;
  place-items: center;

  contain: layout;
  font-family: system-ui, sans-serif;
}

.item {
  box-sizing: content-box; /* Fix for Chrome ??? */
  interpolate-size: allow-keywords;
  width: max-content;
  height: 1.5em;
  padding-inline: 0.4em;
  border-radius: 0.4em;
  background-color: #ccc;
  color: #333;

  overflow: hidden;
  white-space: nowrap;
  display: flex;
  align-items: center;
  justify-content: center;
  user-select: none;
  cursor: pointer;

  transition-property: height, width;
  transition-duration: 0.35s;
  transition-timing-function: cubic-bezier(0.155, 0.01, 0.03, 1);

  > span {
    pointer-events: none;
    display: block;
    text-box: trim-both cap alphabetic;

    will-change: scale;
    transition-property: opacity, scale;
    transition-duration: 0.35s;
    transition-timing-function: cubic-bezier(0.155, 0.01, 0.03, 1);
  }

  &:not(.active) {
    height: 0.8em;
    width: 0;

    > span {
      opacity: 0;
      scale: 0.8;
    }
  }

  &:focus-visible {
    outline: 0.25em solid #0074e5c9;
  }
}
</style>
