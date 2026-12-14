// Jump flooding and separable Gaussian smoothing in CSS-pixel units.
@group(0) @binding(0) var mask: texture_2d<f32>;
@group(0) @binding(1) var seeds: texture_2d<i32>;
@group(0) @binding(2) var nextSeeds: texture_storage_2d<rg32sint, write>;
@group(0) @binding(3) var outputDistance: texture_storage_2d<r32float, write>;
@group(0) @binding(4) var inputDistance: texture_2d<f32>;
// xy = CSS pixels per texel; z = jump step or Gaussian sigma in texels;
// w = blur direction (0 horizontal, 1 vertical).
@group(0) @binding(5) var<uniform> params: vec4f;

fn inside(p: vec2i, size: vec2i) -> bool {
    if (any(p < vec2i(0)) || any(p >= size)) { return false; }
    return textureLoad(mask, p, 0).a >= 0.5;
}

@compute @workgroup_size(8, 8)
fn init(@builtin(global_invocation_id) id: vec3u) {
    let p = vec2i(id.xy);
    let size = vec2i(textureDimensions(mask));
    if (any(p >= size)) { return; }
    var seed = vec2i(-1);
    // Seed the first interior texel at every contour, including holes and canvas edges.
    if (inside(p, size) && (!inside(p + vec2i(1, 0), size)
        || !inside(p + vec2i(-1, 0), size)
        || !inside(p + vec2i(0, 1), size)
        || !inside(p + vec2i(0, -1), size))) {
        seed = p;
    }
    textureStore(nextSeeds, p, vec4i(seed, 0, 0));
}

@compute @workgroup_size(8, 8)
fn jump(@builtin(global_invocation_id) id: vec3u) {
    let p = vec2i(id.xy);
    let size = vec2i(textureDimensions(seeds));
    if (any(p >= size)) { return; }
    var best = vec2i(-1);
    var bestD = 1e30;
    let step = i32(params.z);
    for (var y = -1; y <= 1; y++) {
        for (var x = -1; x <= 1; x++) {
            let q = p + vec2i(x, y) * step;
            if (any(q < vec2i(0)) || any(q >= size)) { continue; }
            let candidate = textureLoad(seeds, q, 0).xy;
            if (candidate.x < 0) { continue; }
            let delta = vec2f(candidate - p) * params.xy;
            let d = dot(delta, delta);
            if (d < bestD) { bestD = d; best = candidate; }
        }
    }
    textureStore(nextSeeds, p, vec4i(best, 0, 0));
}

@compute @workgroup_size(8, 8)
fn resolve(@builtin(global_invocation_id) id: vec3u) {
    let p = vec2i(id.xy);
    let size = vec2i(textureDimensions(mask));
    if (any(p >= size)) { return; }
    let seed = textureLoad(seeds, p, 0).xy;
    var d = length(vec2f(size) * params.xy);
    if (seed.x >= 0) { d = length(vec2f(seed - p) * params.xy); }
    // Signed distance, positive inside. Negative outside for stable smoothing.
    if (!inside(p, size)) { d = -d; }
    textureStore(outputDistance, p, vec4f(d, 0.0, 0.0, 0.0));
}

@compute @workgroup_size(8, 8)
fn blur(@builtin(global_invocation_id) id: vec3u) {
    let p = vec2i(id.xy);
    let size = vec2i(textureDimensions(inputDistance));
    if (any(p >= size)) { return; }
    let sigma = params.z;
    if (sigma <= 0.001) {
        textureStore(outputDistance, p, textureLoad(inputDistance, p, 0));
        return;
    }
    let direction = select(vec2i(1, 0), vec2i(0, 1), params.w > 0.5);
    let radius = i32(ceil(3.0 * sigma));
    var sum = 0.0;
    var weights = 0.0;
    for (var k = -radius; k <= radius; k++) {
        let q = clamp(p + direction * k, vec2i(0), size - vec2i(1));
        let t = f32(k) / sigma;
        let weight = exp(-0.5 * t * t);
        sum += textureLoad(inputDistance, q, 0).r * weight;
        weights += weight;
    }
    textureStore(outputDistance, p, vec4f(sum / weights, 0.0, 0.0, 0.0));
}
