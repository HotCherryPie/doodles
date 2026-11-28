<script setup lang="ts">
import { atoms } from '../atoms';
import { Bento } from '../components';

const scale = '2rem';
const gap = '0.5rem';
</script>

<template>
  <Bento.Grid :class="$style.root" :gap :scale>
    <Bento.Cell
      v-for="it in atoms"
      :key="it.name"
      :w="it.size[0]"
      :h="it.size[1]"
      cover
    >
      <figure>
        <!-- eslint-disable-next-line vue/no-v-html -->
        <figcaption v-html="it.name" />
        <iframe :src="it.src" loading="lazy" />
      </figure>
    </Bento.Cell>
  </Bento.Grid>
</template>

<style module>
.root {
  figure {
    display: flex;
    flex-direction: column;
  }

  figcaption {
    font-size: 0.75rem;
    font-family: 'Inter', system-ui, sans-serif;
  }

  iframe {
    contain: size;
    flex-basis: 0;
    flex: 1;
    border-radius: 0.75rem;
    corner-shape: superellipse(1.6);
    /* background-color: rgb(249, 249, 251); */
  }

  code {
    font-family: 'JetBrains Mono', monospace;
  }
}
</style>
