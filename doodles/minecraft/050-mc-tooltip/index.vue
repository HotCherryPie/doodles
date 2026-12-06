<script setup lang="ts">
import { Cell } from '../../@shared';

import source from './assets/the-pink-scoundrel.png?url';
import { Disclosure } from './disclosure';
</script>

<template>
  <Cell w="2" h="2" cover style="z-index: 1">
    <Disclosure :source="source" />
  </Cell>
</template>
