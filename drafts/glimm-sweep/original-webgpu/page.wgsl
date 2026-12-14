struct VSOut {
  @builtin(position) position : vec4f,
  @location(0) uv : vec2f,
};

struct PageUniforms {
  resDpr : vec4f,      // x=resX css px, y=resY css px, z=dpr, w=active
  dirPerp : vec4f,     // x=dir.x, y=dir.y, z=perp.x, w=perp.y
  frame : vec4f,       // x=axisMin, y=axisLen, z=crossMin, w=crossLen
  effect : vec4f,      // x=scale, y=front, z=width, w=ring
  shape : vec4f,       // x=curve, y=span, z=center, w=unused
};

@group(0) @binding(0) var<uniform> u : PageUniforms;
@group(0) @binding(1) var pageTex : texture_2d<f32>;
@group(0) @binding(2) var pageSampler : sampler;

fn smoothstepf(edge0 : f32, edge1 : f32, x : f32) -> f32 {
  let t = clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
  return t * t * (3.0 - 2.0 * t);
}

fn pageSample(p : vec2f, lod : f32) -> vec4f {
  let uv = clamp(p / u.resDpr.xy, vec2f(0.0), vec2f(1.0));
  return textureSampleLevel(pageTex, pageSampler, uv, lod);
}

fn soft(p : vec2f, r : f32) -> vec4f {
  if (r < 0.4) {
    return pageSample(p, 0.0);
  }
  let lod = max(0.0, log2(r * u.resDpr.z / 5.0));
  var acc = pageSample(p, lod);
  for (var i : i32 = 1; i < 16; i++) {
    let fi = f32(i);
    let a = fi * 2.39996;
    acc += pageSample(p + vec2f(cos(a), sin(a)) * sqrt(fi / 16.0) * r, lod);
  }
  return acc / 16.0;
}

@fragment
fn fsMain(in : VSOut) -> @location(0) vec4f {
  if (u.resDpr.w < 0.5) {
    return textureSampleLevel(pageTex, pageSampler, in.uv, 0.0);
  }

  let px = in.uv * u.resDpr.xy;
  var sp = px;
  var blur = 0.0;

  let dir = u.dirPerp.xy;
  let perp = u.dirPerp.zw;
  let frame = u.frame;
  let shape = u.shape;
  let effect = u.effect;

  let L = frame.y;
  let al = dot(px, dir) - frame.x;
  let ac = dot(px, perp) - frame.z;
  let A = frame.w;

  let c = (ac / A - shape.z) / (0.5 * shape.y);
  let cc = clamp(c, -1.0, 1.0);
  let spanMask = select(1.0 - smoothstepf(0.45, 1.0, abs(c)), 1.0, shape.y >= 1.0);
  let lag = shape.x * cc * cc * L;
  let front = effect.y - lag;
  let bend = 2.0 * shape.x * cc / (0.5 * shape.y) * select(0.0, 1.0, abs(c) <= 1.0) * L / A;
  let uu = (al - front) / effect.z / sqrt(1.0 + bend * bend);
  let crest = exp(-uu * uu);
  let trough = exp(-pow((uu + 2.6) / 1.4, 2.0));
  let push = (crest * 22.0 - trough * 8.0) * effect.w * spanMask * effect.x;
  sp -= dir * push;

  let bu = uu * 0.5;
  blur += 14.0 * effect.x * effect.w * spanMask * exp(-pow((bu + 0.2) / 0.9, 2.0));

  var col = soft(sp, blur);
  let split = crest * effect.w * spanMask * 2.0 * effect.x;
  if (split > 0.3) {
    let lod = max(0.0, log2(blur * u.resDpr.z / 5.0));
    let r = pageSample(sp + dir * split, lod).r;
    let b = pageSample(sp - dir * split, lod).b;
    col = vec4f(r, col.g, b, col.a);
  }

  return vec4f(min(col.rgb, vec3f(col.a)), col.a);
}
