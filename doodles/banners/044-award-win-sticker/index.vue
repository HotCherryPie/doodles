<script setup lang="ts">
import { useId } from 'vue';

import { Cell } from '../../@shared';

const id = useId();

const overhead = 'PRODUCT HUNT';
const heading = 'Golden Kitty Awards #67';
</script>

<template>
  <Cell w="6" h="2">
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 280 54"
      style="
        height: 54px;
        border-radius: 12px;
        box-shadow: 0 0 0 0.5px #cdcdcd;
        font-family: 'Montserrat';
      "
    >
      <defs>
        <filter :id="`${id}-b`">
          <feGaussianBlur in="SourceGraphic" stdDeviation="3" />
        </filter>
        <mask :id="`${id}-a`">
          <rect width="100%" height="100%" fill="#fff" rx="12" />
        </mask>
      </defs>

      <g :mask="`url(#${id}-a)`">
        <rect width="100%" height="100%" fill="#eaeaea" />
        <rect
          width="calc(100% - 8px)"
          height="calc(100% - 8px)"
          x="4"
          y="4"
          fill="#0000"
          stroke="#bbb"
          rx="8"
        />
        <text x="53" y="20" fill="#666" font-size="9" font-weight="bold">
          {{ overhead }}
        </text>
        <text x="52" y="40" fill="#666" font-size="16" font-weight="bold">
          {{ heading }}
        </text>
        <path
          fill="#666"
          d="M22.96 18.07c.79-3-.18-5.88-.18-5.88s-2.3 1.99-3.08 4.99c-.79 3 .19 5.88.19 5.88s2.25-1.98 3.07-4.98m-4.5 1.98c.79 3-.19 5.89-.19 5.89S16 23.96 15.2 20.96s.19-5.89.19-5.89 2.28 2 3.07 5m.87 10.38s-.6-2.96-2.78-5.18c-2.21-2.17-5.18-2.77-5.18-2.77s.6 2.96 2.78 5.17a11.5 11.5 0 0 0 5.17 2.78m3.3 3.41s-1.98-2.28-4.98-3.07-5.89.19-5.89.19 1.99 2.28 4.99 3.07 5.89-.19 5.89-.19Zm6.75 0s2-2.28 5-3.07c3-.83 5.88.19 5.88.19s-1.99 2.28-4.99 3.07-5.88-.19-5.88-.19ZM40.63 22.5s-2.96.6-5.17 2.77c-2.21 2.22-2.77 5.18-2.77 5.18s2.96-.6 5.17-2.77a11.5 11.5 0 0 0 2.77-5.18m-3.97-7.43s.97 2.9.19 5.9c-.83 3-3.08 4.98-3.08 4.98s-.97-2.89-.18-5.89c.78-3 3.07-4.99 3.07-4.99m-4.5 8s.98-2.9.19-5.9c-.79-3-3.08-4.98-3.08-4.98s-.97 2.88-.18 5.88c.78 3 3.07 5 3.07 5ZM26 35.1c.97-.23 3.11-.6 5.33 0 3 .79 5.06 3.04 5.06 3.04s-2.89.97-5.89.18a13 13 0 0 1-1.43-.52 4.92 4.92 0 0 0 2.3 1.91l-.87 2.06a7.63 7.63 0 0 1-3.67-3.26l-.8-1.05c-.25.3-.46.59-.68.9l-.1.15-.05.07c-.77 1.1-1.64 2.35-3.62 3.2l-.87-2.07A4.91 4.91 0 0 0 23 37.8c-.45.23-.94.38-1.42.53-3 .78-5.9-.2-5.9-.2s2-2.28 5-3.07c2.2-.56 4.35-.19 5.32.04"
        />
        <g style="mix-blend-mode: overlay">
          <path
            fill="#FF3D45"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
          />
          <path
            fill="#FF8000"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(10deg)"
          />
          <path
            fill="#FF0"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(20deg)"
          />
          <path
            fill="#5EFF00"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(30deg)"
          />
          <path
            fill="#3312DF"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(40deg)"
          />
          <path
            fill="#7712DF"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(50deg)"
          />
          <path
            fill="#6B476B"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(60deg)"
          />
          <path
            fill="transparent"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(70deg)"
          />
          <path
            fill="transparent"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(80deg)"
          />
          <path
            fill="#fff"
            d="m0 0 260 54V0L0 54z"
            :filter="`url(#${id}-b)`"
            opacity=".5"
            style="transform-origin: 50% 50%; transform: rotate(90deg)"
          />
        </g>
      </g>
    </svg>
  </Cell>
</template>

<style module>
.it {
}
</style>
