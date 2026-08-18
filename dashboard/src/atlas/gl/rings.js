// Proof Atlas — depth gridlines, the bedrock core glow, and "tower" strokes.
//
// Gridlines at depths 5/10/20/30/40/50 (those ≤ maxDepth) from RING; each is
// a 256-segment loop in polar coordinates that morphs with u_t between a
// circle (sun) and a horizontal line (strata). The core is one soft disc at
// R_CORE. Towers: a thin radial stroke from RING[20] to every decl at depth ≥ 20
// (band 0 makes the tallest chains visible as prominences). Tick labels are
// drawn by labels.js from rings().
import { createProgram, GLSL_HEADER } from './program.js';

export const GRID_DEPTHS = [5, 10, 20, 30, 40, 50];
const SEGS = 256;

const RING_VS = GLSL_HEADER + `
uniform mat3 u_mat; uniform float u_t; uniform float u_rmax; uniform vec2 u_viewport;
in vec2 a_rt;   // (r, theta)
in float a_kind; // 0 grid, 1 tower
out float v_kind;
void main() {
  float r = a_rt.x, th = a_rt.y;
  vec2 sun = vec2(r * cos(th), r * sin(th));
  vec2 strata = vec2((mod(th + 1.5707963, 6.283185307) / 6.283185307 - 0.5) * 2.0 * u_rmax, -r); // seam at 12 o'clock, as loader.strataXY
  vec2 p = mix(sun, strata, smoothstep(0.0, 1.0, u_t));
  vec3 clip = u_mat * vec3(p, 1.0);
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_kind = a_kind;
}
`;
const RING_FS = GLSL_HEADER + `
in float v_kind; uniform vec3 u_col; uniform float u_alpha; uniform float u_towerAlpha; uniform vec3 u_towerCol; out vec4 o;
void main() {
  float a = v_kind > 0.5 ? u_towerAlpha : u_alpha;
  vec3 c = v_kind > 0.5 ? u_towerCol : u_col;
  o = vec4(c * a, a);
}
`;
const CORE_VS = GLSL_HEADER + `
uniform mat3 u_mat; uniform vec2 u_viewport; uniform float u_rcore; uniform float u_t; uniform float u_rmax;
out vec2 v_uv;
void main() {
  vec2 corner = vec2(((gl_VertexID & 1) == 0) ? -1.0 : 1.0, ((gl_VertexID & 2) == 0) ? -1.0 : 1.0);
  // in strata the core becomes a band along y in [0, R_CORE]: draw as a wide flat quad
  float k = smoothstep(0.0, 1.0, u_t);
  vec2 centre = mix(vec2(0.0), vec2(0.0, -u_rcore * 0.5), k);
  vec2 halfSize = mix(vec2(u_rcore * 1.6), vec2(u_rmax * 1.05, u_rcore * 0.9), k);
  vec2 p = centre + corner * halfSize;
  vec3 clip = u_mat * vec3(p, 1.0);
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_uv = corner;
}
`;
const CORE_FS = GLSL_HEADER + `
in vec2 v_uv; uniform vec3 u_col; uniform float u_alpha; uniform float u_t; out vec4 o;
void main() {
  float k = smoothstep(0.0, 1.0, u_t);
  float dSun = length(v_uv);
  float dStrata = abs(v_uv.y);
  float d = mix(dSun, dStrata, k);
  float a = exp(-d * d * 3.2) * u_alpha;
  o = vec4(u_col * a, a);
}
`;

export function createRings(gl, atlas) {
  const prog = createProgram(gl, RING_VS, RING_FS, 'rings');
  const coreProg = createProgram(gl, CORE_VS, CORE_FS, 'core');
  const ring = atlas.ring, maxDepth = atlas.maxDepth;
  const grid = [];
  for (const d of GRID_DEPTHS) if (d <= maxDepth && d < ring.length) grid.push({ depth: d, r: ring[d] });
  // grid loops as GL_LINES
  const verts = [];
  const kinds = [];
  for (const g of grid) {
    for (let s = 0; s < SEGS; s++) {
      const t0 = s / SEGS * Math.PI * 2, t1 = (s + 1) / SEGS * Math.PI * 2;
      verts.push(g.r, t0, g.r, t1); kinds.push(0, 0);
    }
  }
  const gridCount = verts.length / 2;
  // towers: decls with depth >= 20
  const S = atlas.S;
  const towerBase = ring.length > 20 ? ring[20] : ring[Math.max(0, ring.length - 2)];
  const towers = [];
  const R_MAX = atlas.world.R_MAX, TWO_PI = Math.PI * 2;
  for (let i = 0; i < atlas.nDecl; i++) {
    const d = S.DPTH[i];
    if (d !== 255 && d >= 20) {
      const r = S.POLR[2 * i] / 65535 * R_MAX, th = S.POLR[2 * i + 1] / 65535 * TWO_PI;
      verts.push(towerBase, th, r, th); kinds.push(1, 1);
      towers.push(i);
    }
  }
  const total = verts.length / 2;
  const vao = gl.createVertexArray();
  gl.bindVertexArray(vao);
  const buf = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buf);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(verts), gl.STATIC_DRAW);
  const la = prog.a('a_rt');
  gl.enableVertexAttribArray(la); gl.vertexAttribPointer(la, 2, gl.FLOAT, false, 0, 0);
  const kbuf = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, kbuf);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(kinds), gl.STATIC_DRAW);
  const lk = prog.a('a_kind');
  if (lk >= 0) { gl.enableVertexAttribArray(lk); gl.vertexAttribPointer(lk, 1, gl.FLOAT, false, 0, 0); }
  gl.bindVertexArray(null);
  const coreVao = gl.createVertexArray();

  return {
    grid, towers, gridCount, total,
    // u: {mat, viewport, t, col, alpha, towerAlpha, towerCol, coreCol, coreAlpha}
    draw(u) {
      coreProg.use();
      gl.bindVertexArray(coreVao);
      coreProg.m3('u_mat', u.mat);
      coreProg.v2('u_viewport', u.viewport[0], u.viewport[1]);
      coreProg.f('u_rcore', atlas.world.R_CORE);
      coreProg.f('u_rmax', atlas.world.R_MAX);
      coreProg.f('u_t', u.t);
      coreProg.v3('u_col', u.coreCol[0], u.coreCol[1], u.coreCol[2]);
      coreProg.f('u_alpha', u.coreAlpha);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      gl.bindVertexArray(null);
      if (total === 0) return;
      prog.use();
      gl.bindVertexArray(vao);
      prog.m3('u_mat', u.mat);
      prog.v2('u_viewport', u.viewport[0], u.viewport[1]);
      prog.f('u_t', u.t);
      prog.f('u_rmax', atlas.world.R_MAX);
      prog.v3('u_col', u.col[0], u.col[1], u.col[2]);
      prog.f('u_alpha', u.alpha);
      prog.f('u_towerAlpha', u.towerAlpha);
      prog.v3('u_towerCol', u.towerCol[0], u.towerCol[1], u.towerCol[2]);
      gl.drawArrays(gl.LINES, 0, total);
      gl.bindVertexArray(null);
    },
    destroy() { prog.destroy(); coreProg.destroy(); gl.deleteBuffer(buf); gl.deleteBuffer(kbuf); gl.deleteVertexArray(vao); gl.deleteVertexArray(coreVao); },
  };
}
