// Proof Atlas — instanced point sprites: one TRIANGLE_STRIP quad per node from
// gl_InstanceID, all per-node data fetched from the node textures.
//
// VS: p = mix(sun, strata, smoothstep(u_t)); alive = birth <= u_session (bedrock
// birth 0 always alive); statusAt = (has sorry record ∧ proved > u_session)
// ? SORRY_OPEN : status; radius from the fan-in law
// r = clamp(1 + 0.9·log2(1+fanIn), 1, 9) wu → screen px clamped [1.5, 28].
// FS: procedural SDF glyphs — disc, hollow ring (SORRY_PERMANENT), square
// (DEF/STRUCTURE/OPAQUE), diamond (INSTANCE), 4-ray star (AXIOM), 6-ray star
// (BEDROCK_STAR), crossed circle (VACUOUS), dashed ring (SORRY_TAINTED), disc +
// outer ring (AXIOM_DISCHARGED), notch (CONDITIONAL_FORM), ember (SORRY_OPEN);
// gaussian glow skirt (~3× radius); colour from the 64-entry LUT; mask →
// brightness + travelling pulse; premultiplied output for ONE, ONE_MINUS_SRC_ALPHA.
// Pick mode: id+1 in RGB, no glow, +3 px slop.
import { createProgram, GLSL_HEADER, GLSL_TEXEL } from './program.js';
import { STATUS } from '../data/format.js';

export const POINT_VS = GLSL_HEADER + GLSL_TEXEL + `
uniform sampler2D u_pos; uniform usampler2D u_attr; uniform usampler2D u_aux; uniform sampler2D u_mask;
uniform mat3 u_mat; uniform vec2 u_viewport; uniform float u_scale;
uniform float u_t; uniform float u_session;
uniform int u_hasSel; uniform int u_sel; uniform int u_hover;
uniform float u_time; uniform float u_pulseT0; uniform int u_pulseOn; uniform float u_selDepth; uniform float u_motion;
uniform float u_sizeMul; uniform float u_alphaMul; uniform float u_glowMul;
uniform int u_lens; uniform vec3 u_lut[64];
uniform float u_sessionMin; uniform float u_sessionMax;
uniform int u_pickMode; uniform int u_nDecl; uniform int u_isolate; uniform int u_isolateKind;
out vec2 v_p;            // px offset from centre (css px)
flat out float v_r;      // core radius px
flat out float v_q;      // quad half-size px
flat out int v_glyph;
flat out vec4 v_col;     // premultiplied-ready rgb + alpha
flat out float v_glow;
flat out int v_id;
flat out float v_ring;   // 0 none, 1 hover, 2 selected
flat out float v_ember;  // ember pulse phase strength

void main() {
  int i = gl_InstanceID;
  ivec2 t = nodeTexel(i);
  vec4 pos4 = texelFetch(u_pos, t, 0);
  uvec4 a = texelFetch(u_attr, t, 0);
  uvec4 x = texelFetch(u_aux, t, 0);
  float m = texelFetch(u_mask, t, 0).r;
  int kind = int(a.r & 255u); int status = int(a.r >> 8u);
  int region = int(a.g & 255u); int trust = int(a.g >> 8u);
  float birth = float(a.b); float proved = float(a.a);
  float fanLog = float(x.r) / 16.0; int depth = int(x.g); int flags = int(x.b);
  bool bedrock = i >= u_nDecl;
  bool alive = bedrock || birth <= u_session;
  int statusAt = status;
  if ((flags & 32) != 0 && proved > 0.0 && proved > u_session) statusAt = 1;
  // isolate (legend click): 0 none, 1 by status, 2 by kind, 3 by region
  if (u_isolate == 1 && statusAt != u_isolateKind && !(u_isolateKind == 7 && statusAt == 7)) alive = false;
  if (u_isolate == 2 && kind != u_isolateKind) alive = false;
  if (u_isolate == 3 && region != u_isolateKind) alive = false;
  if (!alive) { gl_Position = vec4(4.0, 4.0, 4.0, 1.0); v_p = vec2(0.0); v_r = 0.0; v_q = 0.0; v_glyph = 0; v_col = vec4(0.0); v_glow = 0.0; v_id = -1; v_ring = 0.0; v_ember = 0.0; return; }

  vec2 p = mix(pos4.xy, pos4.zw, smoothstep(0.0, 1.0, u_t));
  float rwu = clamp(1.0 + 0.9 * fanLog, 1.0, 9.0);
  float rpx = clamp(rwu * u_scale, 1.5, 28.0);
  if (bedrock) rpx = clamp((1.5 + 0.35 * fanLog) * max(1.0, sqrt(u_scale)), 1.5, 14.0);
  rpx *= u_sizeMul;

  // glyph
  int g = 0;
  if (statusAt == 2) g = 1;
  else if (statusAt == 10 || statusAt == 11 || statusAt == 13) g = 2;
  else if (statusAt == 12) g = 3;
  else if (statusAt == 0) g = 4;
  else if (statusAt == 15) g = 5;
  else if (statusAt == 4) g = 6;
  else if (statusAt == 3) g = 7;
  else if (statusAt == 5) g = 8;
  else if (statusAt == 16) g = 9;
  else if (statusAt == 1) g = 10;
  else if (statusAt == 6) g = 11;
  if (kind == 2 || kind == 3 || kind == 4 || kind == 5 || kind == 8 || kind == 9) { if (g == 0) g = 2; }
  if (kind == 6 && g == 0) g = 3;
  // definitions / instances are the scaffolding, not the honesty story: a touch quieter than theorems
  float defDim = (g == 2 || g == 3) ? 0.78 : 1.0;

  // colour by lens
  vec3 col;
  if (u_lens == 0) {
    int idx = statusAt;
    if (statusAt == 7) idx = 20 + ((trust >= 1 && trust <= 4) ? trust : 0);
    col = u_lut[idx];
  } else if (u_lens == 1) {
    col = u_lut[32 + min(kind, 12)];
  } else if (u_lens == 2) {
    col = bedrock ? u_lut[15] : u_lut[48 + min(region, 12)];
  } else {
    float u = clamp((birth - u_sessionMin) / max(1.0, u_sessionMax - u_sessionMin), 0.0, 1.0);
    col = bedrock ? u_lut[15] : mix(u_lut[61], u_lut[62], u);
  }
  if (bedrock && !(u_hover == i)) col = u_lut[15];
  if (bedrock && u_hover == i) col = u_lut[18];

  float alpha = u_alphaMul * defDim;
  float glow = u_glowMul * defDim;
  float ring = 0.0;
  if (u_hasSel == 1) {
    if (m <= 0.0) { col = mix(col, u_lut[63], 0.7); alpha *= 0.32; glow *= 0.25; }
    else {
      col *= 1.0 + 0.55 * m;
      alpha = min(1.0, alpha * 1.25);
      glow *= 1.6;
      if (u_pulseOn == 1) {
        float dt = u_time - u_pulseT0;
        float d = bedrock ? -1.0 : float(depth);
        // one wavefront per depth level, travelling inward from the selection
        float front = u_selDepth - dt * 9.0;
        float w = exp(-pow((d - front) * 0.9, 2.0));
        float cone = clamp(dt * 4.0, 0.0, 1.0);
        if (u_motion < 0.5) { w = 0.0; cone = 1.0; }
        col = mix(col, u_lut[19], 0.75 * w) * (1.0 + 1.5 * w) * cone + col * (1.0 - cone) * 0.5;
        glow *= 1.0 + 3.0 * w;
        rpx *= 1.0 + 0.5 * w;
      }
    }
  }
  if (i == u_sel) { ring = 2.0; rpx = max(rpx, 4.0); }
  else if (i == u_hover) { ring = 1.0; rpx = max(rpx, 3.0); }

  float ember = 0.0;
  if (statusAt == 1) {
    ember = (u_motion > 0.5) ? 0.5 + 0.5 * sin(u_time * 5.0 + float(i) * 0.37) : 0.5;
    glow *= 1.5 + ember;
  }

  float q = rpx * ((u_pickMode == 1) ? 1.0 : 3.2) + ((u_pickMode == 1) ? 3.0 : 2.0);
  if (ring > 0.0) q = max(q, rpx + 8.0);
  vec2 corner = vec2(((gl_VertexID & 1) == 0) ? -1.0 : 1.0, ((gl_VertexID & 2) == 0) ? -1.0 : 1.0);
  vec3 clip = u_mat * vec3(p, 1.0);
  clip.xy += corner * q * 2.0 / u_viewport;
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_p = corner * q;
  v_r = rpx; v_q = q; v_glyph = g;
  v_col = vec4(col, alpha);
  v_glow = glow;
  v_id = i;
  v_ring = ring;
  v_ember = ember;
}
`;

export const POINT_FS = GLSL_HEADER + `
in vec2 v_p; flat in float v_r; flat in float v_q; flat in int v_glyph; flat in vec4 v_col; flat in float v_glow; flat in int v_id; flat in float v_ring; flat in float v_ember;
uniform int u_pickMode; uniform float u_aa; uniform float u_time; uniform vec3 u_lut[64];
out vec4 o;

float sdStar(vec2 p, float r, float rays, float inner) {
  float ang = atan(p.y, p.x);
  float rr = r * (inner + (1.0 - inner) * pow(abs(cos(rays * 0.5 * ang)), 6.0));
  return length(p) - rr;
}
void main() {
  if (v_id < 0) discard;
  float len = length(v_p);
  float r = v_r;
  if (u_pickMode == 1) {
    if (len > r + 3.0) discard;
    int id = v_id + 1;
    o = vec4(float(id & 255) / 255.0, float((id >> 8) & 255) / 255.0, float((id >> 16) & 255) / 255.0, 1.0);
    return;
  }
  float aa = max(0.6, u_aa);
  float d;
  vec2 p = v_p;
  float ringMul = 1.0;
  if (v_glyph == 1) { d = abs(len - r * 0.72) - r * 0.28; }
  else if (v_glyph == 2) { d = max(abs(p.x), abs(p.y)) - r * 0.85; }
  else if (v_glyph == 3) { d = (abs(p.x) + abs(p.y)) * 0.85 - r; }
  else if (v_glyph == 4) { d = sdStar(p, r * 1.6, 4.0, 0.22); }
  else if (v_glyph == 5) { d = sdStar(p, r * 1.5, 6.0, 0.30); }
  else if (v_glyph == 6) { d = len - r; float bar = min(abs(p.x - p.y), abs(p.x + p.y)) * 0.7071 - max(0.6, r * 0.14); d = min(d, max(bar, len - r * 1.45)); }
  else if (v_glyph == 7) { d = abs(len - r * 0.72) - r * 0.28; float ang = atan(p.y, p.x); if (sin(ang * 6.0) < 0.0 && len > r * 0.45) d = 1e3; }
  else if (v_glyph == 8) { d = len - r * 0.8; float outer = abs(len - r * 1.35) - max(0.6, r * 0.12); d = min(d, outer); }
  else if (v_glyph == 9) { d = abs(len - r * 0.8) - r * 0.2; }
  else if (v_glyph == 11) { d = len - r; float notch = length(p - vec2(r * 0.9, 0.0)) - r * 0.45; d = max(d, -notch); }
  else { d = len - r; }
  float core = 1.0 - smoothstep(-aa, aa, d);
  float glow = exp(-(len * len) / (2.0 * pow(r * 1.05 + 0.5, 2.0))) * 0.42 * v_glow;
  glow += exp(-(len * len) / (2.0 * pow(r * 2.2 + 1.0, 2.0))) * 0.10 * v_glow;
  glow *= 1.0 - smoothstep(0.62, 1.0, len / max(v_q, 1.0));   // window: no visible quad edge
  if (v_glyph == 10) { glow *= 1.0 + 0.8 * v_ember; }
  float cover = core + glow * (1.0 - core * 0.6);
  vec3 rgb = v_col.rgb;
  if (v_glyph == 5 && core > 0.0) rgb = mix(rgb, vec3(1.0), 0.5 * core);
  if (v_glyph == 8) { float outerMask = 1.0 - smoothstep(-aa, aa, abs(len - r * 1.35) - max(0.6, r * 0.12)); rgb = mix(rgb, u_lut[21], outerMask); }
  float a = clamp(cover, 0.0, 1.0) * v_col.a;
  // hover / selection ring
  if (v_ring > 0.0) {
    float rr = r + (v_ring > 1.5 ? 4.0 : 3.0);
    float ringD = abs(len - rr) - 1.0;
    float rk = 1.0 - smoothstep(-aa, aa, ringD);
    vec3 rc = v_ring > 1.5 ? u_lut[19] : vec3(1.0);
    rgb = mix(rgb, rc, rk);
    a = max(a, rk * 0.95);
  }
  o = vec4(rgb * a, a);
}
`;

export function createPoints(gl) {
  const prog = createProgram(gl, POINT_VS, POINT_FS, 'points');
  const vao = gl.createVertexArray();
  return {
    prog, vao,
    // u: {mat, viewport:[w,h], scale, t, session, hasSel, sel, hover, time, pulseT0, pulseOn, selDepth, motion,
    //     sizeMul, alphaMul, glowMul, lens, lut, sessionMin, sessionMax, pickMode, nDecl, isolate, isolateKind, aa}
    draw(textures, N, u) {
      prog.use();
      gl.bindVertexArray(vao);
      textures.bind(prog, 0);
      prog.m3('u_mat', u.mat);
      prog.v2('u_viewport', u.viewport[0], u.viewport[1]);
      prog.f('u_scale', u.scale);
      prog.f('u_t', u.t);
      prog.f('u_session', u.session);
      prog.i('u_hasSel', u.hasSel ? 1 : 0);
      prog.i('u_sel', u.sel);
      prog.i('u_hover', u.hover);
      prog.f('u_time', u.time);
      prog.f('u_pulseT0', u.pulseT0);
      prog.i('u_pulseOn', u.pulseOn ? 1 : 0);
      prog.f('u_selDepth', u.selDepth);
      prog.f('u_motion', u.motion ? 1 : 0);
      prog.f('u_sizeMul', u.sizeMul);
      prog.f('u_alphaMul', u.alphaMul);
      prog.f('u_glowMul', u.glowMul);
      prog.i('u_lens', u.lens);
      prog.fv3('u_lut', u.lut);
      prog.f('u_sessionMin', u.sessionMin);
      prog.f('u_sessionMax', u.sessionMax);
      prog.i('u_pickMode', u.pickMode ? 1 : 0);
      prog.i('u_nDecl', u.nDecl);
      prog.i('u_isolate', u.isolate | 0);
      prog.i('u_isolateKind', u.isolateKind | 0);
      prog.f('u_aa', u.aa);
      gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, N);
      gl.bindVertexArray(null);
    },
    destroy() { prog.destroy(); gl.deleteVertexArray(vao); },
  };
}

export { STATUS };
