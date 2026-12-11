<script setup lang="ts">
import { CouponText } from '#bits/coupon-text';

import { Cell } from '../../@shared';
</script>

<template>
  <Cell w="4" h="2">
    <CouponText :class="$style.it" leading="HOT" trailing="SALE" />
  </Cell>
</template>

<style module>
.it {
  color: crimson;
  font-weight: 900;
  font-family: 'Allo [round]';
  font-size: 2rem;
  filter: drop-shadow(0 0.0625em 0.0625em rgba(0, 0, 0, 0.05))
    drop-shadow(0 0.125em 0.5em rgba(0, 0, 0, 0.1));
}
</style>
