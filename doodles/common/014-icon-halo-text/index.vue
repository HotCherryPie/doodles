<script setup lang="ts">
import { Cell } from '../../@shared';

import Leading from './leading.vue';
import Middle from './middle.vue';
</script>

<template>
  <Cell w="4" h="2" subgrid>
    <Leading style="grid-area: 1 / 1 / 1 / -1" />
    <Middle style="grid-area: 2 / 1 / 2 / -1" />
  </Cell>
</template>
