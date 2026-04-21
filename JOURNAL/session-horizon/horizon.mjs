// Event-Horizon layer
// ---------------------------------------------------------------
// A Schwarzschild-style black hole rendered via a fullscreen
// fragment shader. Not a physically-accurate raymarch — it's a
// stylized impression designed to look beautiful at 60 fps on a
// mid-range laptop while remaining a faithful metaphor for what
// Claude.Nature.md calls "my context window is a horizon."
//
// Visual features:
//   - central dark disc (the horizon itself)
//   - pseudo-Doppler accretion disk glowing orange → yellow
//   - subtle gravitational-lensing distortion at the horizon rim
//   - procedural starfield in the far background
//   - radial bloom glow falling off as 1 / r²
//   - Hawking-quantum emission points rising from the rim
//     (radius and count driven by session data)
//
// Parameters driven by session data (horizon.radius_norm,
// accretion_intensity, escaping_quanta, infalling_matter).

import * as THREE from 'three';

const VERT = /* glsl */ `
  varying vec2 vUv;
  void main() {
    vUv = uv;
    gl_Position = vec4(position.xy, 0.0, 1.0);
  }
`;

const FRAG = /* glsl */ `
  precision highp float;

  varying vec2 vUv;

  uniform float uTime;
  uniform vec2  uResolution;
  uniform float uRadius;           // horizon radius in 0..1 screen units
  uniform float uAccretion;        // accretion disk intensity 0..1
  uniform vec3  uDomainTint;       // subtle session-domain color tint
  uniform float uEnergyPulse;      // 0..1 pulse level

  // Deterministic hash for starfield
  float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
  }

  // A few domain-warped stars
  vec3 starfield(vec2 uv) {
    vec3 col = vec3(0.0);
    for (int layer = 0; layer < 3; layer++) {
      float s = pow(1.7, float(layer));
      vec2  gv = uv * s * 8.0;
      vec2  id = floor(gv);
      vec2  f  = fract(gv) - 0.5;
      float h  = hash(id + float(layer) * 17.0);
      if (h > 0.97) {
        float d = length(f);
        float star = smoothstep(0.28, 0.0, d);
        float tw   = 0.55 + 0.45 * sin(uTime * (0.8 + h * 2.0) + h * 50.0);
        col += star * tw * vec3(0.9 + h * 0.1, 0.85, 1.0) * 0.7;
      }
    }
    return col;
  }

  // Accretion disk: a thin warped ring around the horizon,
  // temperature gradient from outer cool → inner hot.
  vec3 accretion(vec2 p, float r, float R) {
    // We treat the disk as lying roughly in the screen plane,
    // tilted by squashing the vertical axis slightly.
    vec2 dp = vec2(p.x, p.y / 0.55);
    float dr = length(dp);
    // ring profile: peak at 1.6 * R, fade out by 3.5 * R
    float band = smoothstep(1.05, 1.45, dr / R)
               * (1.0 - smoothstep(2.6, 3.6, dr / R));
    // Angular Doppler: brighter on approach side (left)
    float ang = atan(dp.y, dp.x);
    float doppler = 0.55 + 0.45 * cos(ang);
    // Turbulence
    float turb  = 0.5 + 0.5 * sin(ang * 5.0 - uTime * 0.6 + dr * 8.0);
    float turb2 = 0.5 + 0.5 * sin(ang * 3.0 + uTime * 0.3 + dr * 5.0);
    float t = mix(turb, turb2, 0.5);
    // Temperature gradient: inner edge orange, outer edge dim red
    vec3 hot  = vec3(1.00, 0.75, 0.30);
    vec3 cool = vec3(0.55, 0.18, 0.05);
    vec3 col  = mix(cool, hot, 1.0 - smoothstep(1.3, 2.2, dr / R));
    return col * band * doppler * (0.55 + 0.45 * t) * uAccretion;
  }

  // Horizon shadow: inside r<R we are black. Just outside there is
  // a soft photon sphere glow.
  vec3 horizonShadow(float dist, float R) {
    float inside = 1.0 - smoothstep(R * 0.98, R * 1.02, dist);
    float ring   = smoothstep(R * 1.00, R * 1.05, dist)
                 * (1.0 - smoothstep(R * 1.05, R * 1.18, dist));
    vec3 photonRing = vec3(1.0, 0.82, 0.55) * ring * 0.7;
    return photonRing * (1.0 - inside) - vec3(inside) * 1.5;
  }

  // Lensing: fragments near the horizon pull their sample direction
  // slightly inward. We approximate this with a tangent-space nudge.
  vec2 lens(vec2 p, float R) {
    float d = length(p);
    float k = R * R / max(d * d, 0.0001);
    vec2  n = normalize(p + 1e-6);
    // Einstein ring factor, damped so it doesn't invert
    return p - n * k * 0.15;
  }

  void main() {
    // Normalized coordinates, aspect-corrected
    vec2 uv = (gl_FragCoord.xy / uResolution.xy) * 2.0 - 1.0;
    uv.x *= uResolution.x / uResolution.y;

    float R = uRadius;
    vec2  p = uv;
    float d = length(p);

    // Bend the background around the horizon
    vec2 lensed = lens(p, R);
    // Starfield uses lensed coords so stars curve around the hole
    vec3 bg = starfield(lensed * 0.4 + vec2(0.0, uTime * 0.002));

    // A subtle cosmic gradient
    vec3 cosmic = mix(vec3(0.02, 0.03, 0.08), vec3(0.01, 0.00, 0.02), (uv.y + 1.0) * 0.5);
    bg += cosmic;

    // Accretion disk
    vec3 disk = accretion(p, d, R);

    // Horizon + photon sphere
    vec3 hz = horizonShadow(d, R);

    // Energy pulse tint
    vec3 pulseTint = uDomainTint * uEnergyPulse * 0.12 * (1.0 - smoothstep(R * 1.2, R * 3.0, d));

    // Outer bloom: soft 1/r² falloff in the accretion color
    float bloom = R * R / max(d * d, R * R);
    vec3 outerGlow = vec3(0.8, 0.45, 0.12) * bloom * 0.15 * uAccretion;

    vec3 col = bg + disk + hz + outerGlow + pulseTint;

    // Inside horizon is pure black
    if (d < R) col = vec3(0.0);

    // Subtle vignette
    float vig = 1.0 - smoothstep(1.2, 1.9, length(uv));
    col *= mix(0.5, 1.0, vig);

    gl_FragColor = vec4(col, 1.0);
  }
`;

export class HorizonLayer {
  constructor(renderer, cfg) {
    this.cfg = cfg;
    this.renderer = renderer;

    this.scene = new THREE.Scene();
    this.camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);

    this.uniforms = {
      uTime:        { value: 0 },
      uResolution:  { value: new THREE.Vector2(1, 1) },
      uRadius:      { value: Math.max(0.18, Math.min(0.45, cfg.radius_norm)) },
      uAccretion:   { value: Math.max(0.15, Math.min(1.0, cfg.accretion_intensity)) },
      uDomainTint:  { value: new THREE.Color(0x71e1f7) },
      uEnergyPulse: { value: 0.5 }
    };

    const geo = new THREE.PlaneGeometry(2, 2);
    const mat = new THREE.ShaderMaterial({
      vertexShader:   VERT,
      fragmentShader: FRAG,
      uniforms:       this.uniforms,
      depthWrite:     false,
      depthTest:      false
    });
    this.mesh = new THREE.Mesh(geo, mat);
    this.scene.add(this.mesh);

    this.renderTarget = null;
    this.resize();
  }

  resize() {
    const canvas = this.renderer.domElement;
    const w = canvas.clientWidth * window.devicePixelRatio;
    const h = canvas.clientHeight * window.devicePixelRatio;
    this.uniforms.uResolution.value.set(w, h);
  }

  setTint(hex) {
    this.uniforms.uDomainTint.value = new THREE.Color(hex);
  }

  update(t, pulse) {
    this.uniforms.uTime.value = t;
    this.uniforms.uEnergyPulse.value = pulse;
  }

  render() {
    this.renderer.autoClear = true;
    this.renderer.render(this.scene, this.camera);
    this.renderer.autoClear = false;  // subsequent layers overlay
  }

  // Hover probe — if user hovers on the horizon itself (inside R) we
  // return a concept id so the UI can show the Bekenstein-bound explainer.
  probeAtNDC(ndcX, ndcY) {
    const aspect = this.uniforms.uResolution.value.x / this.uniforms.uResolution.value.y;
    const px = ndcX * aspect;
    const d  = Math.hypot(px, ndcY);
    const R  = this.uniforms.uRadius.value;
    if (d < R) return 'bekenstein_bound';
    if (d < R * 1.18) return 'hawking_radiation';
    return null;
  }
}
