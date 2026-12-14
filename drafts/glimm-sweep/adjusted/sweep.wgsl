struct VSOut {
  @builtin(position) position : vec4f,
  @location(0) uv : vec2f,
};

struct SweepUniforms {
  resTime : vec4f, // x=resX px, y=resY px, z=time, w=unused
  progressAlphaTightStart : vec4f, // x=progress y=alpha z=bandTight w=posStart
  posEndHueVerticalAxisFeather : vec4f, // x=posEnd y=hueShift z=vertical w=axisFeather
  rippleSpeedBrightSwell : vec4f, // x=rippleAmount y=waveSpeed z=brightness w=swellAmount
  shapeCrossFeather : vec4f, // x=curve y=span z=center w=crossFeather
  dirPerp : vec4f, // x=dir.x y=dir.y z=perp.x w=perp.y
  axisCrossRange : vec4f, // x=axisMin y=axisLen z=crossMin w=crossLen
  palA : vec4f,
  palB : vec4f,
  palC : vec4f,
  palD : vec4f,
};

@group(0) @binding(0) var<uniform> u : SweepUniforms;

const PI : f32 = 3.14159265359;

fn smoothstepf(edge0 : f32, edge1 : f32, x : f32) -> f32 {
  let t = clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
  return t * t * (3.0 - 2.0 * t);
}

fn pal(t : f32, a : vec3f, b : vec3f, c : vec3f, d : vec3f) -> vec3f {
  return a + b * cos(2.0 * PI * (c * t + d));
}

@fragment
fn fsMain(in : VSOut) -> @location(0) vec4f {
  let fragCoord = in.position.xy;
  let res = u.resTime.xy;
  let uv = fragCoord / res;

  let dirV = u.dirPerp.xy;
  let perpV = u.dirPerp.zw;
  let axisRange = u.axisCrossRange.xy;
  let crossRange = u.axisCrossRange.zw;

  let axis = (dot(fragCoord, dirV) - axisRange.x) / axisRange.y;
  let cross = (dot(fragCoord, perpV) - crossRange.x) / crossRange.y;
  let hueAxis = mix(uv.x, uv.y, u.posEndHueVerticalAxisFeather.z);

  let progress = u.progressAlphaTightStart.x;
  let pos = u.progressAlphaTightStart.w + progress * (u.posEndHueVerticalAxisFeather.x - u.progressAlphaTightStart.w);
  let tw = u.resTime.z * u.rippleSpeedBrightSwell.y;

  var waveX = sin(cross * 4.2 + tw * 0.08 + 0.3) * 0.004;
  waveX *= 0.0;

  let span = max(0.5 * u.shapeCrossFeather.y, 0.001);
  let c = (cross - u.shapeCrossFeather.z) / span;
  let cc = clamp(c, -1.0, 1.0);
  let lag = u.shapeCrossFeather.x * cc * cc;
  let spanMask = select(1.0 - smoothstepf(0.45, 1.0, abs(c)), 1.0, u.shapeCrossFeather.y >= 1.0);

  var d = (axis - pos) - waveX + lag;
  let bend = 2.0 * u.shapeCrossFeather.x * cc / span * select(0.0, 1.0, abs(c) <= 1.0) * axisRange.y / crossRange.y;
  d /= sqrt(1.0 + bend * bend);
  let band = exp(-d * d * u.progressAlphaTightStart.z);

  let dhDaxis = -2.0 * d * u.progressAlphaTightStart.z * band;
  let slope = dhDaxis * dirV;
  let N = normalize(vec3f(-slope.x * 0.18, slope.y * 0.18, 1.0));

  let behind = max(-d, 0.0);
  let trail = smoothstepf(0.0, 0.08, behind) * (1.0 - smoothstepf(0.12, 0.65, behind)) * 0.10;
  let midpointFocus = 4.0 * progress * (1.0 - progress);
  let halo = exp(-d * d * 2.5) * 0.05 * midpointFocus;
  var intensity = max(band, trail) * spanMask;
  intensity = clamp(intensity + halo * (1.0 - band), 0.0, 1.0);
  let vfade = 1.0;

  let ripple = sin(cross * 12.0 + hueAxis * 3.0 + tw * 0.40) * 0.015 * u.rippleSpeedBrightSwell.x;
  let t = N.x * 0.12 + N.y * 0.08 + hueAxis * 0.90 + cross * 0.16 + ripple + u.posEndHueVerticalAxisFeather.y + u.resTime.z * 0.04;
  var col = pal(t, u.palA.xyz, u.palB.xyz, u.palC.xyz, u.palD.xyz) * 0.50;
  col += pal(t - 0.18, u.palA.xyz, u.palB.xyz, u.palC.xyz, u.palD.xyz) * 0.25;
  col += pal(t + 0.18, u.palA.xyz, u.palB.xyz, u.palC.xyz, u.palD.xyz) * 0.25;
  col *= u.rippleSpeedBrightSwell.z;

  let V = vec3f(0.0, 0.0, 1.0);
  let L = normalize(vec3f(0.35, 0.55, 0.9));
  let H = normalize(L + V);
  let NdotH = clamp(dot(N, H), 0.0, 1.0);
  let NdotV = clamp(dot(N, V), 0.0, 1.0);
  let fresnel = pow(1.0 - NdotV, 3.0);
  let spec = pow(NdotH, 80.0);

  let entryFade = mix(0.2, 1.0, 4.0 * progress * (1.0 - progress));
  let bodyA = intensity * vfade * u.progressAlphaTightStart.y * entryFade;
  let bodyPM = col * bodyA;

  let highMask = band * spanMask * vfade * u.progressAlphaTightStart.y * entryFade * u.rippleSpeedBrightSwell.w;
  let highEmit = (col * fresnel * 0.55 + vec3f(spec) * 1.1) * highMask;
  let highA = (fresnel * 0.4 + spec * 0.9) * highMask;

  let axisPx = dot(fragCoord, dirV) - axisRange.x;
  let crossPx = dot(fragCoord, perpV) - crossRange.x;
  let axisEdgeDist = min(axisPx, axisRange.y - axisPx);
  let crossEdgeDist = min(crossPx, crossRange.y - crossPx);
  let axisFade = select(1.0, smoothstepf(0.0, u.posEndHueVerticalAxisFeather.w, axisEdgeDist), u.posEndHueVerticalAxisFeather.w > 0.0);
  let crossFade = select(1.0, smoothstepf(0.0, u.shapeCrossFeather.w, crossEdgeDist), u.shapeCrossFeather.w > 0.0);
  let edgeFade = axisFade * crossFade;

  return vec4f(bodyPM + highEmit, min(bodyA + highA, 1.0)) * edgeFade;
}
