<template>
  <div :class="$style.it">
    <span>
      <span>TARGET</span>
      <br />
      <span>IDENTIFIED</span>
    </span>
  </div>
</template>

<style module>
.it {
  color: crimson;
  font-size: 0.75rem;
  text-align: center;
  line-height: 0.9;

  font-family: 'Allo [round]';
  font-weight: 700;

  > span {
    outline: 0.14em solid currentColor;
    border-radius: 0.2em;

    text-box-trim: trim-both;
    text-box-edge: cap alphabetic;

    /* Works for just inline element */
    padding-block: 0.22em 0.2em;
    padding-inline: 0.14em;
    box-decoration-break: clone;
  }
}
</style>
