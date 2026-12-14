#version 300 es
precision highp float;
in vec2 vUV;
out vec4 outColor;
uniform sampler2D uPage;
uniform vec2  uRes;     // CSS px
uniform float uDpr;
uniform vec2  uDir;     // the band's travel, a unit vector
uniform vec2  uPerp;    // across the travel, a unit vector
uniform vec4  uFrame;   // where the box starts along the travel, its length; the same across it
uniform float uScale;   // 0..1, how hard the content moves, by box size
uniform float uFront;   // the band's crest, CSS px along the travel axis
uniform float uWidth;   // crest half-width, CSS px
uniform float uRing;    // 0..1, ripple strength (fades as it travels)
uniform float uCurve;   // the band's curve, as a fraction of the travel length
uniform float uSpan;    // 0..1, share of the cross axis the band covers
uniform float uCenter;  // where the curve and span centre on the cross axis, 0..1
uniform float uActive;

vec4 page(vec2 p, float lod) {
  vec2 uv = clamp(p / uRes, vec2(0.0), vec2(1.0));
  return textureLod(uPage, uv, lod);
}

vec4 soft(vec2 p, float r) {
  if (r < 0.4) return page(p, 0.0);
  float lod = max(0.0, log2(r * uDpr / 5.0));
  vec4 acc = page(p, lod);
  for (int i = 1; i < 16; i++) {
    float fi = float(i);
    float a = fi * 2.39996;
    acc += page(p + vec2(cos(a), sin(a)) * sqrt(fi / 16.0) * r, lod);
  }
  return acc / 16.0;
}

void main() {
  if (uActive < 0.5) { outColor = texture(uPage, vUV); return; }
  vec2 px = vUV * uRes;
  vec2 sp = px;
  float blur = 0.0;

  // Along and across the band's travel
  vec2 dir = uDir;
  float L = uFrame.y;
  // Distance travelled from the edge (or corner) the band enters by
  float al = dot(px, dir) - uFrame.x;
  float ac = dot(px, uPerp) - uFrame.z;
  float A = uFrame.w;

  // The crest pushes the content on as it passes and a weaker trough
  // behind it pulls back, so the surface ripples and springs flat.
  // Follows the band's curve and span: the ends trail the middle, and the
  // effect fades out towards the ends of the span.
  float c = (ac / A - uCenter) / (0.5 * uSpan);
  float cc = clamp(c, -1.0, 1.0);
  float spanMask = uSpan >= 1.0 ? 1.0 : 1.0 - smoothstep(0.45, 1.0, abs(c));
  float lag = uCurve * cc * cc * L;
  float front = uFront - lag;
  // Square to the band, as the band is drawn: the slanted ends of a curved
  // band move the content as far as its middle does
  float bend = 2.0 * uCurve * cc / (0.5 * uSpan) * step(abs(c), 1.0) * L / A;
  float u = (al - front) / uWidth / sqrt(1.0 + bend * bend);
  float crest = exp(-u * u);
  float trough = exp(-pow((u + 2.6) / 1.4, 2.0));
  float push = (crest * 22.0 - trough * 8.0) * uRing * spanMask * uScale;
  sp -= dir * push;
  // Our progressive blur: heaviest just behind the crest, easing out ahead
  // of it and over a longer run behind, as in the band.
  float bu = u * 0.5;
  blur += 14.0 * uScale * uRing * spanMask * exp(-pow((bu + 0.2) / 0.9, 2.0));

  // The only source is the current live HTML texture.
  vec4 col = soft(sp, blur);

  // A hairline of colour either side of the crest, as soft as the content
  // around it: sharp channels over a blurred one fringe small details.
  float split = crest * uRing * spanMask * 2.0 * uScale;
  if (split > 0.3) {
    float lod = max(0.0, log2(blur * uDpr / 5.0));
    col.r = page(sp + dir * split, lod).r;
    col.b = page(sp - dir * split, lod).b;
  }

  // Premultiplied, so a box taller than its content stays clear below it
  outColor = vec4(min(col.rgb, vec3(col.a)), col.a);
}
