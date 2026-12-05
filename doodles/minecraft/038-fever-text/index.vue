<script setup lang="ts">
import { FeverText } from '#bits/fever-text';

import { Cell } from '../../@shared';
</script>

<template>
  <Cell w="5">
    <FeverText :class="$style.it">CROP FEVER!</FeverText>
  </Cell>
</template>

<style module>
.it {
  font-family: 'Minecraft Seven';
  font-size: 1.5rem;
}
</style>
