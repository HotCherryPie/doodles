<script setup lang="ts">
import { Presenter } from '#doodles/@shared';

import { Bento } from '../@shared';

const raw = import.meta.glob('#doodles/web-things/*/index.ts', {
  eager: true,
}) as Record<string, { default: Doodle }>;

const doodles = Object.values(raw).map((it) => it.default);
</script>

<template>
  <Bento :class="$style.root" scale="2rem" gap="0.5rem" rulers="outline">
    <template v-for="(doodle, i) in Object.values(doodles)" :key="i.toString()">
      <Presenter v-slot="{ Wrapper, style }" :doodle>
        <figure :style>
          <!-- eslint-disable-next-line vue/no-v-html -->
          <figcaption v-html="doodle.name" />
          <component :is="Wrapper" />
        </figure>
      </Presenter>
    </template>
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
    height: calc-size(auto, round(up, size, 20px));

    border-bottom: 1px solid #eee;
    align-content: center;
    text-align: center;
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
