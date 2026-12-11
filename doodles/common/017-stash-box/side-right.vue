<template>
  <div :class="$style.barcode">BCode1</div>
</template>

<style lang="css" module>
.a {
  font-size: 14px;
  position: absolute;
  top: 10px;
  left: 10px;
}

.barcode {
  text-box: trim-both cap alphabetic;
  font-family: 'Libre Barcode 128';
  font-size: 16px;
  position: absolute;
  bottom: 5px;
  right: 5px;
}
</style>
