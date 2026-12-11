<script setup lang="ts">
import { Carton } from '#bits/carton';

import { Cell } from '../../@shared';

import Back from './side-back.vue';
import Front from './side-front.vue';
import Left from './side-left.vue';
import Right from './side-right.vue';

// https://icons8.com/icons/set/ecommerce--style-color
// https://icons8.com/icons/set/ecommerce--style-pulsar-line
// https://www.gwp.co.uk/guides/transit-packaging-symbols/

const w = '6rem';
const h = '4rem';
const l = '6rem';
const fill = '#ffedd0';
const cutout = ['40px', '16px', '8px'] as const;
</script>

<template>
  <Cell w="4" h="4">
    <Carton :w :h :l :class="$style.box">
      <template #front>
        <Carton.Face :fill>
          <Front />
        </Carton.Face>
      </template>
      <template #back>
        <Carton.Face :fill>
          <Back />
        </Carton.Face>
      </template>
      <template #left>
        <Carton.Face :fill :cutout>
          <Left />
        </Carton.Face>
      </template>
      <template #right>
        <Carton.Face :fill :cutout>
          <Right />
        </Carton.Face>
      </template>
    </Carton>
  </Cell>
</template>

<style module>
.box {
  transform: rotateX(-30deg) rotateY(-45deg);
  font-family: Tactic Round;
  user-select: none;
}
</style>
