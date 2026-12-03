<script setup lang="ts">
import { Cell } from '../../doodles/@shared';
import { Bento } from '../@shared';

const raw = import.meta.glob('../../doodles/web-things/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);

const scale = '2rem';
const gap = '0.5rem';
</script>

<template>
  <Bento :class="$style.root" :gap :scale>
    <Cell
      v-for="it in doodles"
      :key="it.name"
      :w="it.size?.[0] ?? 1"
      :h="it.size?.[1] ?? 1"
      cover
    >
      <figure>
        <!-- eslint-disable-next-line vue/no-v-html -->
        <figcaption v-html="it.name" />
        <iframe :src="it.source.toString()" loading="lazy" />
      </figure>
    </Cell>
  </Bento>
</template>

<style module>
@import url('../../assets/fonts/common.css');

.root {
  figure {
    display: flex;
    flex-direction: column;
  }

  figcaption {
    font-size: 0.6rem;
    font-family: 'Allo', system-ui, sans-serif;
    color: #0008;
    padding-block: 1px;
  }

  iframe {
    contain: size;
    flex-basis: 0;
    flex: 1;
    border-radius: 0.75rem;
    corner-shape: superellipse(1.6);
    background-color: hsl(240 20% 96%);
  }

  code {
    font-family: 'JetBrains Mono', monospace;
  }
}
</style>
