// Cylindrical projection of the HTML reel row.
//
// MAX_REELS is not declared here: index.html appends
//   const MAX_REELS: u32 = <n>u;
// when it loads this file, so the uniform array size and the JS buffer size
// come from one place. WGSL allows module-scope declarations in any order.
//
// The layout of `Params` must match the uniform writer in index.html
// (HEADER_FLOATS / FLOATS_PER_REEL).

const MAX_TAPS: i32 = 64;

struct Params {
  k: f32,                // perspective: radius / camera distance
  silhouetteAngle: f32,  // visible half-angle of the reel (radians)
  radius: f32,           // reel radius (CSS px)
  arcScale: f32,         // visible arc length / row height (about 1)
  viewSize: vec2<f32>,   // canvas size (CSS px)
  reelCount: f32,
  unused: f32,
  reelBounds: array<vec4<f32>, MAX_REELS>, // xy = left/right edge, 0..1
}

@group(0) @binding(0) var<uniform> params: Params;
@group(0) @binding(1) var rowTexture: texture_2d<f32>;
@group(0) @binding(2) var rowSampler: sampler;

struct VertexOutput {
  @builtin(position) position: vec4<f32>,
  @location(0) uv: vec2<f32>,
}

// A single oversized triangle that covers the whole canvas.
@vertex
fn vs(@builtin(vertex_index) index: u32) -> VertexOutput {
  let p = vec2<f32>(f32((index << 1u) & 2u), f32(index & 2u));
  var vertexResult: VertexOutput;
  vertexResult.position = vec4<f32>(p * 2.0 - vec2<f32>(1.0), 0.0, 1.0);
  // NDC +y is up; DOM texture coordinates start at the top left.
  vertexResult.uv = vec2<f32>(p.x, 1.0 - p.y);
  return vertexResult;
}

// Distance from the camera to the paper at reel angle theta, relative
// to the front of the reel: 1 + k * (1 - cos(theta)), written as
// 1 + 2k * sin^2(theta / 2) for precision near theta = 0.
fn depthAt(theta: f32) -> f32 {
  let s = sin(theta * 0.5);
  return 1.0 + 2.0 * params.k * s * s;
}

// Inverse projection: the reel angle visible at canvas height uvY.
// A point at angle theta projects to
//   q = sin(theta) / (1 + k * (1 - cos(theta)))   (in radii from the axis)
// and solving for theta gives
//   theta = asin(q * (1 + k) / sqrt(1 + (qk)^2)) - atan(qk).
fn angleAt(uvY: f32) -> f32 {
  let k = params.k;
  let edge = inverseSqrt(1.0 + 2.0 * k); // q at the silhouette
  let q = clamp((uvY - 0.5) * params.viewSize.y / params.radius, -edge, edge);
  let qk = q * k;
  let s = clamp(q * (1.0 + k) * inverseSqrt(1.0 + qk * qk), -1.0, 1.0);
  let theta = asin(s) - atan(qk);
  return clamp(theta, -params.silhouetteAngle, params.silhouetteAngle);
}

// Samples the row at reel angle theta for canvas column uvX. The
// pixel's horizontal footprint is box-filtered against each reel's
// edges, which anti-aliases them and keeps the gaps between reels
// transparent; texels inside a gap are never read.
// Returns premultiplied RGBA.
fn sampleReels(theta: f32, pixelWidth: f32, uvX: f32) -> vec4<f32> {
  let texSize = vec2<f32>(textureDimensions(rowTexture, 0));
  let d = depthAt(theta);

  // Undo the perspective divide around the camera at x = 0.5.
  let x = 0.5 + (uvX - 0.5) * d;
  // Arc position to texture v: +/- silhouetteAngle maps to the row edges.
  let halfTexel = 0.5 / texSize.y;
  let y = clamp(0.5 + 0.5 * theta / params.silhouetteAngle * params.arcScale,
                halfTexel, 1.0 - halfTexel);

  let footprint = max(pixelWidth * d, 1e-8);
  let lo = x - 0.5 * footprint;
  let hi = x + 0.5 * footprint;

  var result = vec4<f32>(0.0);
  let reelCount = min(u32(params.reelCount), MAX_REELS);
  for (var i = 0u; i < reelCount; i++) {
    let edges = params.reelBounds[i].xy;
    let a = max(lo, edges.x);
    let b = min(hi, edges.y);
    if (b <= a) { continue; }
    let coverage = (b - a) / footprint;

    // Centres of the first and last texels lying wholly inside this
    // reel. Clamping the sample point between them stops bilinear
    // filtering from blending in the transparent gap.
    let first = (ceil(edges.x * texSize.x - 0.0001) + 0.5) / texSize.x;
    let last = (floor(edges.y * texSize.x + 0.0001) - 0.5) / texSize.x;
    var sx = 0.5 * (edges.x + edges.y); // reel narrower than one texel
    if (first <= last) { sx = clamp(0.5 * (a + b), first, last); }

    let rgb = textureSampleLevel(rowTexture, rowSampler, vec2<f32>(sx, y), 0.0).rgb;
    result += vec4<f32>(rgb * coverage, coverage);
  }
  return result;
}

@fragment
fn fs(input: VertexOutput) -> @location(0) vec4<f32> {
  let uv = input.uv;
  // Derivatives must be taken in uniform control flow, before any
  // early return.
  let pixelWidth = fwidth(uv.x);
  let halfPixel = 0.5 * fwidth(uv.y);

  // Clip this pixel's vertical extent to the projected silhouette.
  let extent = params.radius * inverseSqrt(1.0 + 2.0 * params.k) / params.viewSize.y;
  let lo = max(uv.y - halfPixel, 0.5 - extent);
  let hi = min(uv.y + halfPixel, 0.5 + extent);
  if (hi <= lo) { return vec4<f32>(0.0); }
  let yCoverage = clamp((hi - lo) / (2.0 * halfPixel), 0.0, 1.0);

  // Supersample vertically: about two taps per texel row this pixel
  // spans, or per pixel of sideways drift caused by the depth change.
  let thetaLo = angleAt(lo);
  let thetaHi = angleAt(hi);
  let texHeight = f32(textureDimensions(rowTexture, 0).y);
  let texelSpan = (thetaHi - thetaLo) / (2.0 * params.silhouetteAngle)
                  * params.arcScale * texHeight;
  let lateralSpan = abs(depthAt(thetaLo) - depthAt(thetaHi))
                    * abs(uv.x - 0.5) / pixelWidth;
  let taps = clamp(i32(ceil(max(texelSpan, lateralSpan) * 2.0)), 1, MAX_TAPS);

  var result = vec4<f32>(0.0);
  for (var i = 0; i < taps; i++) {
    let sy = mix(lo, hi, (f32(i) + 0.5) / f32(taps));
    result += sampleReels(angleAt(sy), pixelWidth, uv.x);
  }
  return result * (yCoverage / f32(taps)); // premultiplied RGBA
}
