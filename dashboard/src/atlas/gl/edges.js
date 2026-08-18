// Proof Atlas — instanced quadratic edge strips (S = 6 segments → 14 vertices
// TRIANGLE_STRIP per instance). Per-instance (src, dst) u16 pairs built from
// the CSR (EOFF/ETGT); endpoints via texelFetch(u_pos); control point bent
// toward the centre in the sun layout (mid + 0.18·len toward the origin) and
// nearly straight in strata; per-band alpha; ×0.25 unmasked / ×2.5 both-masked
// when a selection exists; hidden when max(birth) > u_session.
// Star edges (SOFF/STGT) are a SEPARATE instance buffer drawn only when a
// selection / hover exists (they converge on the core: the hairball).
import { createProgram, GLSL_HEADER, GLSL_TEXEL } from './program.js';

export const EDGE_SEG = 6;

export const EDGE_VS = GLSL_HEADER + GLSL_TEXEL + `
uniform sampler2D u_pos; uniform usampler2D u_attr; uniform sampler2D u_mask;
uniform mat3 u_mat; uniform vec2 u_viewport; uniform float u_t; uniform float u_session;
uniform int u_hasSel; uniform int u_sel; uniform int u_hover; uniform float u_alpha; uniform float u_width;
uniform vec3 u_col; uniform vec3 u_colLit; uniform int u_isStar; uniform int u_seg;
uniform int u_isolate; uniform int u_isolateKind; uniform float u_maskScale;
in uvec2 a_edge;
out float v_side; flat out vec4 v_col;

void main() {
  int s = int(a_edge.x), d = int(a_edge.y);
  ivec2 ts = nodeTexel(s), td = nodeTexel(d);
  vec4 ps4 = texelFetch(u_pos, ts, 0), pd4 = texelFetch(u_pos, td, 0);
  uvec4 as = texelFetch(u_attr, ts, 0), ad = texelFetch(u_attr, td, 0);
  float ms = texelFetch(u_mask, ts, 0).r, md = texelFetch(u_mask, td, 0).r;
  float bs = float(as.b), bd = float(ad.b);
  bool alive = max(bs, bd) <= u_session;
  if (u_isolate == 1) { if (int(as.r >> 8u) != u_isolateKind || int(ad.r >> 8u) != u_isolateKind) alive = false; }
  else if (u_isolate == 2) { if (int(as.r & 255u) != u_isolateKind || int(ad.r & 255u) != u_isolateKind) alive = false; }
  else if (u_isolate == 3) { if (int(as.g & 255u) != u_isolateKind || int(ad.g & 255u) != u_isolateKind) alive = false; }
  float alpha = u_alpha;
  vec3 col = u_col;
  if (u_hasSel == 1) {
    // u_maskScale tames the "everything rests on Real" case: the more nodes are
    // lit, the fainter each lit thread (the cone still reads as a whole)
    if (ms > 0.0 && md > 0.0) { alpha *= 2.5 * u_maskScale; col = u_colLit; }
    else if (ms > 0.0 || md > 0.0) { alpha *= 0.9 * u_maskScale; }
    else { alpha *= 0.15; }
    if (u_isStar == 1) {
      if (!(ms > 0.0 && md > 0.0)) alive = false;
      else if (s == u_sel || d == u_sel || s == u_hover || d == u_hover) { alpha = min(0.7, u_alpha * 3.0 * u_maskScale); col = u_colLit; }
      else { alpha = u_alpha * 0.6 * u_maskScale; col = u_colLit; }
    }
  } else if (u_isStar == 1) {
    if (!(s == u_hover || d == u_hover)) alive = false; else { alpha = min(0.7, u_alpha * 3.0 * u_maskScale); col = u_colLit; }
  }
  if (!alive) { gl_Position = vec4(4.0, 4.0, 4.0, 1.0); v_side = 0.0; v_col = vec4(0.0); return; }
  float k = smoothstep(0.0, 1.0, u_t);
  vec2 P0 = mix(ps4.xy, ps4.zw, k), P2 = mix(pd4.xy, pd4.zw, k);
  vec2 mid = 0.5 * (P0 + P2);
  float len = length(P2 - P0);
  vec2 toC = -mid; float lm = length(toC);
  vec2 bendSun = (lm > 1e-3) ? toC / lm * 0.18 * len : vec2(0.0);
  vec2 dir = P2 - P0; vec2 perp = (len > 1e-3) ? vec2(-dir.y, dir.x) / len : vec2(0.0);
  vec2 bendStrata = perp * 0.05 * len;
  vec2 P1 = mid + mix(bendSun, bendStrata, k);
  int vi = gl_VertexID;
  float u = float(vi >> 1) / float(u_seg);
  float side = float(vi & 1) * 2.0 - 1.0;
  vec2 B = (1.0 - u) * (1.0 - u) * P0 + 2.0 * (1.0 - u) * u * P1 + u * u * P2;
  vec2 T = 2.0 * (1.0 - u) * (P1 - P0) + 2.0 * u * (P2 - P1);
  float tl = length(T); vec2 n = (tl > 1e-6) ? vec2(-T.y, T.x) / tl : vec2(0.0, 1.0);
  vec3 clip = u_mat * vec3(B, 1.0);
  // offset in css px → clip; account for the y flip of the matrix
  vec2 npx = n * side * u_width * 0.5;
  clip.xy += vec2(npx.x, -npx.y) * 2.0 / u_viewport;
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_side = side;
  v_col = vec4(col, alpha);
}
`;

export const EDGE_FS = GLSL_HEADER + `
in float v_side; flat in vec4 v_col; out vec4 o;
void main() {
  float a = v_col.a * (1.0 - smoothstep(0.55, 1.0, abs(v_side)));
  o = vec4(v_col.rgb * a, a);
}
`;

function buildPairs(off, tgt, N) {
  const E = tgt.length;
  const arr = new Uint16Array(E * 2);
  let k = 0;
  for (let i = 0; i < N; i++) for (let j = off[i]; j < off[i + 1]; j++) { arr[k++] = i; arr[k++] = tgt[j]; }
  return arr;
}

export function createEdges(gl, atlas) {
  const prog = createProgram(gl, EDGE_VS, EDGE_FS, 'edges');
  const S = atlas.S;
  const pairs = buildPairs(S.EOFF, S.ETGT, atlas.N);
  const starPairs = buildPairs(S.SOFF, S.STGT, atlas.N);
  const mk = (data) => {
    const vao = gl.createVertexArray();
    gl.bindVertexArray(vao);
    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(gl.ARRAY_BUFFER, data, gl.STATIC_DRAW);
    const loc = prog.a('a_edge');
    gl.enableVertexAttribArray(loc);
    gl.vertexAttribIPointer(loc, 2, gl.UNSIGNED_SHORT, 0, 0);
    gl.vertexAttribDivisor(loc, 1);
    gl.bindVertexArray(null);
    return { vao, buf, count: data.length / 2 };
  };
  const main = mk(pairs), star = mk(starPairs);
  function drawSet(set, textures, u, isStar) {
    if (!set.count) return;
    prog.use();
    gl.bindVertexArray(set.vao);
    textures.bind(prog, 0);
    prog.m3('u_mat', u.mat);
    prog.v2('u_viewport', u.viewport[0], u.viewport[1]);
    prog.f('u_t', u.t);
    prog.f('u_session', u.session);
    prog.i('u_hasSel', u.hasSel ? 1 : 0);
    prog.i('u_sel', u.sel);
    prog.i('u_hover', u.hover);
    prog.f('u_alpha', isStar ? u.starAlpha : u.alpha);
    prog.f('u_width', u.width);
    prog.v3('u_col', u.col[0], u.col[1], u.col[2]);
    prog.v3('u_colLit', u.colLit[0], u.colLit[1], u.colLit[2]);
    prog.i('u_isStar', isStar ? 1 : 0);
    prog.i('u_seg', EDGE_SEG);
    prog.i('u_isolate', u.isolate | 0);
    prog.i('u_isolateKind', u.isolateKind | 0);
    prog.f('u_maskScale', u.maskScale === undefined ? 1 : u.maskScale);
    gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 2 * (EDGE_SEG + 1), set.count);
    gl.bindVertexArray(null);
  }
  return {
    prog, E: main.count, SE: star.count,
    draw(textures, u) { if (u.alpha > 0.001) drawSet(main, textures, u, false); },
    drawStars(textures, u) { if (u.starAlpha > 0.001) drawSet(star, textures, u, true); },
    destroy() { prog.destroy(); gl.deleteBuffer(main.buf); gl.deleteBuffer(star.buf); gl.deleteVertexArray(main.vao); gl.deleteVertexArray(star.vao); },
  };
}
