<script setup lang="ts">
const text =
  'If we’re both going crazy, then we’ll go crazy together, right?'.toLocaleUpperCase(
    'en',
  );
</script>

<template>
  <div :class="$style.it">{{ text }}</div>
</template>

<style module>
.it {
  font-family: 'Mabook';
  font-size: 1.25rem;
  line-height: 1.1;
  text-align: center;
  background-clip: text;
  color: transparent;
  background-image: linear-gradient(to bottom, #161113, #cfd2da);

  /* For black bg */
  filter: url("data:image/svg+xml,\
    <svg xmlns='http://www.w3.org/2000/svg'>\
      <filter id='filter' x='-20%' y='-20%' width='140%' height='140%' color-interpolation-filters='sRGB'>\
        <feColorMatrix in='SourceGraphic' type='matrix' values='1 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0' result='red'/>\
        <feColorMatrix in='SourceGraphic' type='matrix' values='0 0 0 0 0  0 1 0 0 0  0 0 0 0 0  0 0 0 1 0' result='green'/>\
        <feColorMatrix in='SourceGraphic' type='matrix' values='0 0 0 0 0  0 0 0 0 0  0 0 1 0 0  0 0 0 1 0' result='blue'/>\
        <feOffset in='red' dx='-0.5' dy='-0.5' result='redShift'/>\
        <feOffset in='blue' dx='0.5' dy='0.5' result='blueShift'/>\
        <feBlend in='redShift' in2='green' mode='screen' result='rg'/>\
        <feBlend in='rg' in2='blueShift' mode='screen'/>\
      </filter>\
    </svg>#filter");

  /* For white bg */
  filter: url("data:image/svg+xml,\
    <svg xmlns='http://www.w3.org/2000/svg'>\
      <defs>\
        <filter id='filter' x='-20%' y='-20%' width='140%' height='140%' color-interpolation-filters='sRGB'>\
          <feColorMatrix in='SourceGraphic' type='matrix' values='1 0 0 0 0  0 0 0 0 1  0 0 0 0 1  0 0 0 1 0' result='red'/>\
          <feColorMatrix in='SourceGraphic' type='matrix' values='0 0 0 0 1  0 1 0 0 0  0 0 0 0 1  0 0 0 1 0' result='green'/>\
          <feColorMatrix in='SourceGraphic' type='matrix' values='0 0 0 0 1  0 0 0 0 1  0 0 1 0 0  0 0 0 1 0' result='blue'/>\
          <feOffset in='red' dx='-0.25' dy='-0.25' result='redShift'/>\
          <feOffset in='blue' dx='0.25' dy='0.25' result='blueShift'/>\
          <feBlend in='redShift' in2='green' mode='multiply' result='rg'/>\
          <feBlend in='rg' in2='blueShift' mode='multiply'/>\
        </filter>\
      </defs>\
    </svg>#filter");
}
</style>
