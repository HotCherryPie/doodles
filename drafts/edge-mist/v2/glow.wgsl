// Glimm-inspired cosine palette and inner glow.
// Energy noise adapted from "glow shader test 2" by remonvv:
// https://www.shadertoy.com/view/4dSfDK (source supplied in HAR).
struct GlowUniforms {
    resolution: vec4f, // canvas device width/height, CSS width/height
    block: vec4f,      // half-size and center relative to canvas, CSS px
    effect: vec4f,     // max reach, growth, wave time, opacity falloff
    palA: vec4f,
    palB: vec4f,
    palC: vec4f,
    palD: vec4f,
    options: vec4f,    // smoothing sigma (CSS px), energy strength, heat strength (CSS px), unused
};
@group(0) @binding(0) var<uniform> u: GlowUniforms;
@group(0) @binding(1) var content: texture_2d<f32>;
@group(0) @binding(2) var rawField: texture_2d<f32>;
@group(0) @binding(3) var smoothField: texture_2d<f32>;

const PI: f32 = 3.14159265359;
fn square(x: f32) -> f32 { return x * x; }
fn palette(t: f32) -> vec3f {
    return u.palA.xyz + u.palB.xyz * cos(2.0 * PI * (u.palC.xyz * t + u.palD.xyz));
}

// Integer lattice hash avoids the precision loss of sin(x) * large_constant.
// Keep the Shadertoy value-noise interpolation and octave weights.
fn hash(n: vec2f) -> f32 {
    let cell = bitcast<vec2u>(vec2i(n));
    var h = (cell.x * 0x9e3779b9u) ^ (cell.y * 0x85ebca6bu) ^ 0x165667b1u;
    h = (h ^ (h >> 16u)) * 0x7feb352du;
    h = (h ^ (h >> 15u)) * 0x846ca68bu;
    h = h ^ (h >> 16u);
    return f32(h >> 8u) * (1.0 / 16777216.0);
}
fn noise(n: vec2f) -> f32 {
    let b = floor(n);
    let f = smoothstep(vec2f(0.0), vec2f(1.0), fract(n));
    return mix(mix(hash(b), hash(b + vec2f(1.0, 0.0)), f.x),
               mix(hash(b + vec2f(0.0, 1.0)), hash(b + vec2f(1.0, 1.0)), f.x), f.y);
}
fn fire(n: vec2f) -> f32 {
    return noise(n) + noise(n * 2.1) * 0.6 + noise(n * 5.4) * 0.42;
}

// Spatial domain warp only. No independent x/y time translation, and no
// contour-depth term that can collapse the lattice along the lower edge.
fn energySample(uv: vec2f) -> vec2f {
    let q = fire(uv) / 2.0;
    let warp = vec2f(
        fire(uv + vec2f(q / 2.0 - uv.x - uv.y)),
        fire(uv + vec2f(q))
    );
    let f = clamp(fire(uv + warp * 0.68) / 2.02, 0.0, 1.0);
    let crest = pow(clamp(warp.y / 2.02, 0.0, 1.0), 4.0);
    return vec2f(f, crest);
}

const ENERGY_FLOW_SPEED: f32 = 24.0; // CSS px per animation second at 1x
const ENERGY_FLOW_PERIOD: f32 = 4.0; // seconds between hidden resets
const ENERGY_NOISE_SCALE: f32 = 27.0; // CSS px per noise unit
const ENERGY_CENTER_SOFTNESS: f32 = 18.0; // regularize the radial vector at the center

fn energyField(p: vec2f, time: f32) -> vec2f {
    // p is measured in CSS pixels from the target's bounding-box center.
    // Backtrace OUTWARD to make the sampled pattern travel INWARD.
    let outward = p / sqrt(dot(p, p) + square(ENERGY_CENTER_SOFTNESS));
    let phaseA = fract(time / ENERGY_FLOW_PERIOD);
    let phaseB = fract(phaseA + 0.5);
    let travel = ENERGY_FLOW_SPEED * ENERGY_FLOW_PERIOD;
    let uvA = (p + outward * (travel * phaseA)) / ENERGY_NOISE_SCALE;
    let uvB = (p + outward * (travel * phaseB)) / ENERGY_NOISE_SCALE;
    // Stagger two bounded advection windows. Each resets only at zero weight.
    // A fixed spatial offset decorrelates their noise without adding drift.
    let weightA = square(sin(PI * phaseA));
    let a = energySample(uvA);
    let b = energySample(uvB + vec2f(17.31, 31.73));
    return mix(b, a, weightA);
}

// Heat haze is a separate, smoothly evolving refractive vector field.
// Its spatial envelope shares the exact turbulent reach of the glow.
const HEAT_REACH_SCALE: f32 = 1.30;
const HEAT_NOISE_SCALE: f32 = 18.0; // CSS px per noise unit
const HEAT_FLOW_SPEED: f32 = 38.0;  // CSS px per animation second
const HEAT_FLOW_PERIOD: f32 = 2.6;

fn heatSample(uv: vec2f) -> vec2f {
    // Two scales of decorrelated, continuous displacement noise.
    let coarse = vec2f(noise(uv), noise(uv + vec2f(19.7, 43.1)));
    let fine = vec2f(noise(uv * 2.35 + vec2f(31.3, 7.9)),
                     noise(uv * 2.35 + vec2f(11.1, 53.7)));
    let v = (mix(coarse, fine, 0.30) * 2.0 - 1.0);
    // Bound the total displacement, not each component separately.
    return v / max(1.0, length(v));
}

fn heatField(p: vec2f, time: f32) -> vec2f {
    let outward = p / sqrt(dot(p, p) + square(ENERGY_CENTER_SOFTNESS));
    let phaseA = fract(time / HEAT_FLOW_PERIOD);
    let phaseB = fract(phaseA + 0.5);
    let travel = HEAT_FLOW_SPEED * HEAT_FLOW_PERIOD;
    let uvA = (p + outward * travel * phaseA) / HEAT_NOISE_SCALE;
    let uvB = (p + outward * travel * phaseB) / HEAT_NOISE_SCALE;
    let a = heatSample(uvA + vec2f(7.2, 13.9));
    let b = heatSample(uvB + vec2f(37.1, 59.3));
    return mix(b, a, square(sin(PI * phaseA)));
}

// Bilinear sampling in device-pixel coordinates. The source is premultiplied.
// textureLoad avoids a new sampler binding or a separate refraction pass.
fn sampleContent(position: vec2f) -> vec4f {
    let limit = vec2i(textureDimensions(content)) - vec2i(1);
    let p = clamp(position - vec2f(0.5), vec2f(0.0), vec2f(limit));
    let a = vec2i(floor(p));
    let b = min(a + vec2i(1), limit);
    let f = fract(p);
    let top = mix(textureLoad(content, a, 0), textureLoad(content, vec2i(b.x, a.y), 0), f.x);
    let bottom = mix(textureLoad(content, vec2i(a.x, b.y), 0), textureLoad(content, b, 0), f.x);
    return mix(top, bottom, f.y);
}

fn refractContent(base: vec4f, position: vec2f, p: vec2f, raw: f32,
                  d: f32, reach: f32, time: f32, growth: f32, strength: f32) -> vec4f {
    let heatReach = reach * HEAT_REACH_SCALE;
    if (strength <= 0.0 || d >= heatReach || raw <= 0.0) { return base; }
    // Fade at the actual silhouette, and smoothly across the extended heat envelope.
    let edgeGuard = smoothstep(0.0, max(2.0, strength * 1.25), raw);
    let envelope = 1.0 - smoothstep(0.15, 1.0, d / max(heatReach, 0.001));
    let displacement = heatField(p, time) * strength * growth * edgeGuard * envelope;
    let deviceDisplacement = displacement * u.resolution.xy / u.resolution.zw;
    let refracted = sampleContent(position + deviceDisplacement);
    // Unpremultiply the sample then premultiply by the ORIGINAL alpha. Avoid
    // dark fringes and transparent holes when refracting across a CSS mask.
    let rgb = clamp(refracted.rgb / max(refracted.a, 0.00001), vec3f(0.0), vec3f(1.0));
    let coverage = smoothstep(0.05, 0.95, refracted.a);
    return vec4f(mix(base.rgb, rgb * base.a, coverage), base.a);
}

@fragment
fn fsMain(@builtin(position) position: vec4f) -> @location(0) vec4f {
    let pixel = vec2i(position.xy);
    let base = textureLoad(content, pixel, 0); // premultiplied HTML raster
    let growth = u.effect.y;
    if (base.a <= 0.0 || growth <= 0.0001) { return base; }
    let css = position.xy / u.resolution.xy * u.resolution.zw;
    let p = css - u.block.zw;
    let signedDistance = textureLoad(rawField, pixel, 0).r;
    if (signedDistance < -1.5 * length(u.resolution.zw / u.resolution.xy)) { return base; }
    let raw = max(0.0, signedDistance);
    let blurred = max(0.0, textureLoad(smoothField, pixel, 0).r);
    let blend = smoothstep(0.0, max(0.001, 2.0 * u.options.x), raw);
    let d = mix(raw, blurred, blend);

    let time = u.effect.z;
    var angle = 0.0;
    if (dot(p, p) > 0.000001) {
        angle = atan2(p.y / max(u.block.y, 1.0), p.x / max(u.block.x, 1.0));
    }
    let phase = angle * 2.0 - time * 1.10;
    let waveA = 0.5 + 0.5 * sin(phase);
    let waveB = 0.5 + 0.5 * sin(angle * 3.0 - time * 1.87 + 1.4);
    let maxReach = u.effect.x * growth;
    let baseReach = maxReach * (0.48 + 0.26 * waveA + 0.12 * waveB);
    let heatStrength = clamp(u.options.z, 0.0, 12.0);
    // Heat can reach past the colored glow, so do not return at the glow boundary.
    let maxEffectReach = maxReach * select(1.0, HEAT_REACH_SCALE, heatStrength > 0.0);
    if (d >= maxEffectReach) { return base; }

    let strength = clamp(u.options.y, 0.0, 2.0);
    var field = vec2f(0.5, 0.0);
    if (strength > 0.0) { field = energyField(p, time); }
    let turbulence = field.x * 2.0 - 1.0;
    // Warp the envelope, not the DOM. Peaks can protrude and shrink locally.
    let reach = min(maxReach, baseReach * clamp(1.0 + strength * (0.95 * turbulence + 0.55 * field.y), 0.22, 2.0));
    let refractedBase = refractContent(base, position.xy, p, raw, d, reach, time, growth, heatStrength);
    if (d >= reach) { return refractedBase; }
    let r = d / max(reach, 0.001);
    // Second warp of normalized depth. Zero displacement at the origin and outer limit.
    let warp = strength * (0.46 * turbulence + 0.28 * field.y);
    let depth = clamp(r + warp * r * (1.0 - r), 0.0, 1.0);

    let rim = exp(-square((depth - 0.055) / 0.050));
    let body = exp(-square((depth - 0.19) / 0.20)) * (1.0 - smoothstep(0.34, 1.0, depth));
    let veil = exp(-square(depth / 0.42)) * (1.0 - smoothstep(0.55, 1.0, depth));
    let colorPhase = angle / PI + 0.030 * sin(phase + depth * 4.0)
        + 0.026 * sin(angle - time * 0.693 - depth * 3.5) + time * 0.032
        + strength * (0.13 * turbulence + 0.10 * field.y);
    var color = palette(colorPhase) * 0.55 + palette(colorPhase - 0.17) * 0.23 + palette(colorPhase + 0.17) * 0.22;
    color = clamp(color, vec3f(0.0), vec3f(1.0));
    color = mix(color, vec3f(1.0), 0.20 * rim + 0.03 * waveB);

    // The existing opaque-origin profile. Turbulence changes the falloff deeper in,
    // but does not randomly punch holes at the actual silhouette edge.
    let edgeCore = exp(-pow(depth * u.effect.w / 0.085, 1.05));
    let alphaBase = (0.84 * edgeCore + 0.10 * rim + 0.04 * body + 0.02 * veil)
        * (0.84 + 0.12 * waveA + 0.04 * waveB);
    // A soft fire-like tail. The extra term fades to zero at origin and reach.
    let energyTail = strength * 0.23 * (0.25 + 0.75 * field.x) * (0.35 + 0.65 * field.y)
        * smoothstep(0.0, 0.07, r) * (1.0 - smoothstep(0.15, 1.0, r));
    // Continuous fade to zero at the reach limit, including low falloff settings.
    let cutoff = mix(1.0, 1.0 - smoothstep(0.85, 1.0, r), min(strength, 1.0));
    let alpha = clamp(growth * (alphaBase + energyTail) * cutoff, 0.0, 0.90);
    // Composite the unchanged glow over the refracted HTML; preserve original alpha.
    return vec4f(mix(refractedBase.rgb, color * base.a, alpha), base.a);
}
