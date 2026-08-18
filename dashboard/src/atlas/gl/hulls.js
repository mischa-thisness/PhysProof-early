// Proof Atlas — continent density hulls at ¼ resolution.
//
// Pass 1 (into FBO A, additive): every alive decl as a soft disc in its
// region colour, radius in world units so hulls scale with the camera.
// Pass 2: separable 9-tap blur A→B→A. Pass 3 (composite into the main
// framebuffer, under points): colour = rgb/ρ, alpha = smoothstep(lo,hi,ρ)·k,
// fading out in band 2. Rebuilt only when dirty (camera / layout / session /
// theme / isolate); composited every frame (one full-screen quad).
import { createProgram, GLSL_HEADER, GLSL_TEXEL } from './program.js';

const SPLAT_VS = GLSL_HEADER + GLSL_TEXEL + `
uniform sampler2D u_pos; uniform usampler2D u_attr; uniform mat3 u_mat; uniform vec2 u_viewport;
uniform float u_t; uniform float u_session; uniform float u_radius; uniform int u_nDecl; uniform vec3 u_lut[64];
uniform int u_isolate; uniform int u_isolateKind;
out vec2 v_uv; flat out vec3 v_col;
void main() {
  int i = gl_InstanceID;
  ivec2 t = nodeTexel(i);
  vec4 pos4 = texelFetch(u_pos, t, 0);
  uvec4 a = texelFetch(u_attr, t, 0);
  int region = int(a.g & 255u);
  int status = int(a.r >> 8u); int kind = int(a.r & 255u);
  float birth = float(a.b);
  bool alive = i < u_nDecl && birth <= u_session && region < 255;
  if (u_isolate == 3 && region != u_isolateKind) alive = false;
  if (u_isolate == 1 && status != u_isolateKind) alive = false;
  if (u_isolate == 2 && kind != u_isolateKind) alive = false;
  if (!alive) { gl_Position = vec4(4.0, 4.0, 4.0, 1.0); v_uv = vec2(0.0); v_col = vec3(0.0); return; }
  vec2 p = mix(pos4.xy, pos4.zw, smoothstep(0.0, 1.0, u_t));
  vec2 corner = vec2(((gl_VertexID & 1) == 0) ? -1.0 : 1.0, ((gl_VertexID & 2) == 0) ? -1.0 : 1.0);
  vec3 clip = u_mat * vec3(p, 1.0);
  clip.xy += corner * u_radius * 2.0 / u_viewport;
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_uv = corner;
  v_col = u_lut[48 + min(region, 12)];
}
`;
const SPLAT_FS = GLSL_HEADER + `
in vec2 v_uv; flat in vec3 v_col; uniform float u_strength; out vec4 o;
void main() {
  float d = dot(v_uv, v_uv);
  float a = exp(-d * 3.0) * u_strength;
  o = vec4(v_col * a, a);
}
`;
const QUAD_VS = GLSL_HEADER + `
out vec2 v_uv;
void main() {
  vec2 corner = vec2(((gl_VertexID & 1) == 0) ? -1.0 : 1.0, ((gl_VertexID & 2) == 0) ? -1.0 : 1.0);
  gl_Position = vec4(corner, 0.0, 1.0);
  v_uv = corner * 0.5 + 0.5;
}
`;
const BLUR_FS = GLSL_HEADER + `
in vec2 v_uv; uniform sampler2D u_tex; uniform vec2 u_dir; out vec4 o;
void main() {
  vec4 s = texture(u_tex, v_uv) * 0.2270270270;
  s += texture(u_tex, v_uv + u_dir * 1.3846153846) * 0.3162162162;
  s += texture(u_tex, v_uv - u_dir * 1.3846153846) * 0.3162162162;
  s += texture(u_tex, v_uv + u_dir * 3.2307692308) * 0.0702702703;
  s += texture(u_tex, v_uv - u_dir * 3.2307692308) * 0.0702702703;
  o = s;
}
`;
const COMP_FS = GLSL_HEADER + `
in vec2 v_uv; uniform sampler2D u_tex; uniform float u_lo; uniform float u_hi; uniform float u_k; out vec4 o;
void main() {
  vec4 s = texture(u_tex, v_uv);
  float rho = s.a;
  vec3 col = s.rgb / max(rho, 1e-4);
  float a = smoothstep(u_lo, u_hi, rho) * u_k;
  // rim: brighter near the threshold
  float rim = smoothstep(u_lo, u_lo + 0.05, rho) * (1.0 - smoothstep(u_lo + 0.05, u_hi, rho));
  col = mix(col, col * 1.6 + 0.08, rim * 0.6);
  o = vec4(col * a, a);
}
`;

export function createHulls(gl, atlas) {
  const splat = createProgram(gl, SPLAT_VS, SPLAT_FS, 'hull-splat');
  const blur = createProgram(gl, QUAD_VS, BLUR_FS, 'hull-blur');
  const comp = createProgram(gl, QUAD_VS, COMP_FS, 'hull-comp');
  const vao = gl.createVertexArray();
  let w = 0, h = 0;
  const fbo = [null, null], tex = [null, null];
  function ensure(fw, fh) {
    fw = Math.max(1, fw | 0); fh = Math.max(1, fh | 0);
    if (fw === w && fh === h && fbo[0]) return;
    w = fw; h = fh;
    for (let k = 0; k < 2; k++) {
      if (tex[k]) { gl.deleteTexture(tex[k]); gl.deleteFramebuffer(fbo[k]); }
      tex[k] = gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D, tex[k]);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      fbo[k] = gl.createFramebuffer();
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo[k]);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, tex[k], 0);
    }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  }
  return {
    // rebuild(textures, u): u = {mat, viewport (css), devW, devH, t, session, scale, nDecl, lut, isolate, isolateKind}
    rebuild(textures, u) {
      ensure(Math.ceil(u.devW / 4), Math.ceil(u.devH / 4));
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo[0]);
      gl.viewport(0, 0, w, h);
      gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT);
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE);
      splat.use();
      gl.bindVertexArray(vao);
      textures.bind(splat, 0);
      splat.m3('u_mat', u.mat);
      splat.v2('u_viewport', u.viewport[0], u.viewport[1]);
      splat.f('u_t', u.t);
      splat.f('u_session', u.session);
      // radius in css px: 22 wu, clamped so hulls read at every band
      splat.f('u_radius', Math.min(90, Math.max(6, 22 * u.scale)));
      splat.i('u_nDecl', u.nDecl);
      splat.fv3('u_lut', u.lut);
      splat.i('u_isolate', u.isolate | 0);
      splat.i('u_isolateKind', u.isolateKind | 0);
      splat.f('u_strength', Math.min(0.5, Math.max(0.05, 0.05 + 0.15 / Math.max(0.2, u.scale))));
      gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, u.nDecl);
      // blur A → B → A
      gl.disable(gl.BLEND);
      blur.use();
      for (let pass = 0; pass < 2; pass++) {
        gl.bindFramebuffer(gl.FRAMEBUFFER, fbo[1]);
        blur.tex('u_tex', 0, tex[0]); blur.v2('u_dir', 1 / w, 0);
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
        gl.bindFramebuffer(gl.FRAMEBUFFER, fbo[0]);
        blur.tex('u_tex', 0, tex[1]); blur.v2('u_dir', 0, 1 / h);
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      }
      gl.bindVertexArray(null);
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    },
    // composite(u): u = {devW, devH, k (0..1 strength)}
    composite(u) {
      if (!fbo[0] || u.k <= 0.001) return;
      gl.viewport(0, 0, u.devW, u.devH);
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      comp.use();
      gl.bindVertexArray(vao);
      comp.tex('u_tex', 0, tex[0]);
      comp.f('u_lo', 0.06); comp.f('u_hi', 0.45); comp.f('u_k', 0.34 * u.k);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      gl.bindVertexArray(null);
    },
    destroy() { splat.destroy(); blur.destroy(); comp.destroy(); gl.deleteVertexArray(vao); for (let k = 0; k < 2; k++) { if (tex[k]) { gl.deleteTexture(tex[k]); gl.deleteFramebuffer(fbo[k]); } } },
  };
}
