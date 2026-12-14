// Glimm-inspired cosine palette and soft iridescent lighting.
struct GlowUniforms {
    resolution: vec4f, // canvas device width/height, CSS width/height
    block: vec4f,      // half-size and center relative to canvas (CSS px)
    effect: vec4f,     // maximum reach (CSS px), expansion, seconds, opacity falloff multiplier
    palA: vec4f,
    palB: vec4f,
    palC: vec4f,
    palD: vec4f,
};
@group(0) @binding(0) var<uniform> u: GlowUniforms;

const PI: f32 = 3.14159265359;

fn palette(t: f32) -> vec3f {
    return u.palA.xyz + u.palB.xyz * cos(2.0 * PI * (u.palC.xyz * t + u.palD.xyz));
}

@fragment
fn fsMain(@builtin(position) position: vec4f) -> @location(0) vec4f {
    let growth = u.effect.y;
    if (growth <= 0.0001) { return vec4f(0.0); }

    // Signed distance to a rectangular block, in CSS pixels.
    let p = position.xy / u.resolution.xy * u.resolution.zw - u.block.zw;
    let q = abs(p) - u.block.xy;
    let sd = length(max(q, vec2f(0.0))) + min(max(q.x, q.y), 0.0);

    // Only render inside the block. Distance to the nearest inner edge in CSS pixels.
    if (sd >= 0.0) { return vec4f(0.0); }
    let d = -sd;

    // A continuous phase around the perimeter, with two moving peaks and a smaller secondary modulation.
    let angle = atan2(p.y / max(u.block.y, 1.0), p.x / max(u.block.x, 1.0));
    let phase = angle * 2.0 - u.effect.z * 1.10;
    let waveA = 0.5 + 0.5 * sin(phase);
    let waveB = 0.5 + 0.5 * sin(phase * 1.7 + 1.4);

    // Reach is intentionally varied so the glow is not uniform around the block.
    let reach = u.effect.x * growth * (0.48 + 0.26 * waveA + 0.12 * waveB);
    if (d >= reach) { return vec4f(0.0); }
    let r = d / max(reach, 0.001);

    // Thin luminous rim plus a broader, softer inner body.
    let rim = exp(-pow((r - 0.055) / 0.050, 2.0));
    let body = exp(-pow((r - 0.19) / 0.20, 2.0)) * (1.0 - smoothstep(0.34, 1.0, r));
    let veil = exp(-pow(r / 0.42, 2.0)) * (1.0 - smoothstep(0.55, 1.0, r));

    // Palette-driven color with slow animated phase shifts.
    let colorPhase = angle / PI + 0.030 * sin(phase + r * 4.0) + 0.026 * sin(phase * 0.63 - r * 3.5) + u.effect.z * 0.032;
    var color = palette(colorPhase) * 0.55 + palette(colorPhase - 0.17) * 0.23 + palette(colorPhase + 0.17) * 0.22;
    color = clamp(color, vec3f(0.0), vec3f(1.0));

    // Toward the edge, bias slightly toward white like the reference highlight.
    let edgeWhite = 0.20 * rim + 0.03 * waveB;
    color = mix(color, vec3f(1.0), edgeWhite);

    // Opacity is strongest right at the edge origin, then it falls off quickly inward.
    let edgeCore = exp(-pow(r * u.effect.w / 0.085, 1.05));
    let alpha = clamp(
        growth * (0.84 * edgeCore + 0.10 * rim + 0.04 * body + 0.02 * veil)
            * (0.84 + 0.12 * waveA + 0.04 * waveB),
        0.0, 0.90
    );

    return vec4f(color * alpha, alpha);
}
