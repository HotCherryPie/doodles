<script setup lang="ts">
import { Cell } from '../../doodles/@shared';
import { Bento } from '../@shared';

const raw = import.meta.glob('#doodles/web-things/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);

const scale = '2rem';
const gap = '0rem';
</script>

<template>
  <Bento :class="$style.root" :gap :scale rulers="outline">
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
@import url('#assets/fonts/common.css');

.root {
  margin: 1rem;
  justify-self: center;
  user-select: none;

  figure {
    display: flex;
    flex-direction: column;
  }

  figcaption {
    font-size: 0.6rem;
    font-family: 'Allo', system-ui, sans-serif;
    color: #0008;
    padding: 1px 2px;
    border-bottom: 1px solid #eee;
    text-align: center;
    height: calc-size(auto, round(up, size, 20px));
    align-content: center;
  }

  iframe {
    contain: size;
    flex: 1;
  }

  code {
    font-family: monospace;
  }

  em {
    color: deeppink;
  }
}
</style>
