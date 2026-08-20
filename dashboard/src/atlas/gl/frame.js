// Proof Atlas — the drawing's frame: neatline, zone ticks, dimension lines,
// the SECTION A–A cutting plane, and the blueprint grid backdrop.
//
// A map has a neatline; an engineering drawing has a frame with a zone grid
// and dimensions. This module draws all of it in world space, so the frame
// belongs to the DRAWING, not to the viewport — pan away and the frame stays
// around the sun where it was struck, which is the whole point of a zone
// reference ("QFT/4" must mean the same place on every screen).
//
// Geometry is static and morphs with u_t exactly as the nodes do: every vertex
// carries both its sun position and its strata position and the shader mixes
// them, so the frame follows the sun ⇄ cross-section morph without a rebuild.
//
// Kinds (a_kind, one FS branch each):
//   0 neatline        heavy boundary of the drawing
//   1 sector tick     where a continent seam crosses the frame
//   2 dimension line  radial measure from the bedrock edge to a labelled ring
//   3 extension tick  the short perpendicular that terminates a dimension
//   4 arrowhead       dimension terminators
//   5 cutting plane   SECTION A–A, along the strata seam (12 o'clock)
//   6 band tick       depth-band divisions on the frame's left edge
//
// Text — zone letters, band numbers, dimension figures, the A / A marks — is
// drawn by labels.js from the descriptors this module exposes (`sectors`,
// `bands`, `dimensions`, `cutMarks`), so geometry and figures cannot drift.
import { createProgram, GLSL_HEADER } from './program.js';

// The neatline sits just outside the world extent: enough air that the
// outermost declarations are inside the drawing, not on its edge.
export const FRAME_K = 1.06;

const FRAME_VS = GLSL_HEADER + `
uniform mat3 u_mat; uniform float u_t;
in vec2 a_sun; in vec2 a_strata; in float a_kind;
out float v_kind;
void main() {
  vec2 p = mix(a_sun, a_strata, smoothstep(0.0, 1.0, u_t));
  vec3 clip = u_mat * vec3(p, 1.0);
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_kind = a_kind;
}
`;
const FRAME_FS = GLSL_HEADER + `
in float v_kind;
uniform vec3 u_col; uniform vec3 u_dimCol; uniform float u_alpha; uniform float u_dimAlpha; uniform float u_cutAlpha;
out vec4 o;
void main() {
  int k = int(v_kind + 0.5);
  vec3 c = u_col; float a = u_alpha;
  if (k == 1) { a = u_alpha * 0.85; }
  else if (k == 2) { c = u_dimCol; a = u_dimAlpha; }
  else if (k == 3) { c = u_dimCol; a = u_dimAlpha * 0.8; }
  else if (k == 4) { c = u_dimCol; a = u_dimAlpha * 1.15; }
  else if (k == 5) { a = u_cutAlpha; }
  else if (k == 6) { a = u_alpha * 0.7; }
  o = vec4(c * a, a);
}
`;

// Blueprint grid backdrop: two screen-space grids (24 px and 120 px) at the
// subliminal alphas the token family names. One fullscreen quad, no texture.
const GRID_VS = GLSL_HEADER + `
out vec2 v_px; uniform vec2 u_viewport;
void main() {
  vec2 corner = vec2(((gl_VertexID & 1) == 0) ? -1.0 : 1.0, ((gl_VertexID & 2) == 0) ? -1.0 : 1.0);
  gl_Position = vec4(corner, 0.0, 1.0);
  v_px = (corner * 0.5 + 0.5) * u_viewport;
}
`;
const GRID_FS = GLSL_HEADER + `
in vec2 v_px;
uniform vec3 u_col; uniform float u_minorA; uniform float u_majorA; uniform float u_minor; uniform float u_major; uniform float u_lw;
out vec4 o;
float lineMask(vec2 px, float pitch, float lw) {
  vec2 g = abs(fract(px / pitch + 0.5) - 0.5) * pitch;
  float d = min(g.x, g.y);
  return 1.0 - smoothstep(lw * 0.5 - 0.5, lw * 0.5 + 0.5, d);
}
void main() {
  float a = lineMask(v_px, u_minor, u_lw) * u_minorA;
  a = max(a, lineMask(v_px, u_major, u_lw) * u_majorA);
  o = vec4(u_col * a, a);
}
`;

const TWO_PI = Math.PI * 2;

export function createFrame(gl, atlas, opts) {
  opts = opts || {};
  const prog = createProgram(gl, FRAME_VS, FRAME_FS, 'frame');
  const gridProg = createProgram(gl, GRID_VS, GRID_FS, 'frame-grid');
  const S = atlas.S;
  const R_MAX = atlas.world.R_MAX, R_CORE = atlas.world.R_CORE || 90;
  const F = R_MAX * FRAME_K;
  const strataX = (th) => ((((th + Math.PI / 2) % TWO_PI) + TWO_PI) % TWO_PI / TWO_PI - 0.5) * 2 * R_MAX;
  const SY_TOP = R_MAX * 0.045, SY_BOT = -R_MAX * FRAME_K, SX = R_MAX * 1.035;

  const sun = [], strata = [], kinds = [];
  const push = (sx, sy, tx, ty, k) => { sun.push(sx, sy); strata.push(tx, ty); kinds.push(k); };
  const seg = (a, b, sa, sb, k) => { push(a[0], a[1], sa[0], sa[1], k); push(b[0], b[1], sb[0], sb[1], k); };

  // ---- 0. neatline: a square around the sun; a rectangle around the skyline
  {
    const c = [[-F, -F], [F, -F], [F, F], [-F, F]];
    const d = [[-SX, SY_BOT], [SX, SY_BOT], [SX, SY_TOP], [-SX, SY_TOP]];
    for (let i = 0; i < 4; i++) seg(c[i], c[(i + 1) % 4], d[i], d[(i + 1) % 4], 0);
  }

  // ---- 1. sector ticks + the sector descriptors labels.js letters
  const sectors = [];
  for (let r = 0; r < atlas.R; r++) {
    let a0 = S.RANG[2 * r], a1 = S.RANG[2 * r + 1];
    if (a1 <= a0) a1 += TWO_PI;
    const mid = (a0 + a1) / 2;
    // seam tick where the ray leaves the frame
    const ca = Math.cos(a0), sa = Math.sin(a0);
    const tt = F / Math.max(Math.abs(ca), Math.abs(sa), 1e-6);
    const p = [tt * ca, tt * sa];
    const q = [p[0] * 0.955, p[1] * 0.955];
    const sxx = strataX(a0);
    seg(q, p, [sxx, SY_TOP - R_MAX * 0.035], [sxx, SY_TOP], 1);
    // Where the sector letter goes. NOT on the square frame itself: its
    // corners sit at F·√2, far outside the fitted view, so the diagonal
    // sectors' letters would never be on screen. Candidate radii near the
    // inscribed circle instead — inside the frame in every direction, so every
    // letter is reachable at the fitted zoom, with two fallbacks for when a
    // continent name has already claimed the first.
    const cm = Math.cos(mid), sm = Math.sin(mid);
    sectors.push({
      r, a0, a1, mid,
      slug: String(atlas.regionSlug(r) || ('R' + r)).toUpperCase(),
      radii: [F * 0.965, F * 0.905, F * 1.015],
      sun: [F * 0.965 * cm, F * 0.965 * sm],
      strata: [strataX(mid), SY_TOP - R_MAX * 0.018],
      strataAlt: [strataX(mid), SY_TOP - R_MAX * 0.055],
    });
  }

  // ---- 6. band ticks on the left edge + the band descriptors
  const ring = atlas.ring || [];
  const bandDepths = [];
  {
    const step = Math.max(1, Math.round((ring.length - 2) / 6));
    for (let d = step; d < ring.length - 1; d += step) bandDepths.push(d);
  }
  const bands = [];
  {
    let prev = R_CORE, k = 1;
    for (const d of bandDepths) {
      const rr = ring[d];
      for (const sgn of [-1, 1]) {
        seg([-F, sgn * rr], [-F * 0.965, sgn * rr], [-SX, -rr], [-SX * 0.972, -rr], 6);
      }
      bands.push({ band: k, depth: d, rIn: prev, rOut: rr, rMid: (prev + rr) / 2 });
      prev = rr; k++;
    }
    bands.push({ band: k, depth: Math.max(0, ring.length - 2), rIn: prev, rOut: R_MAX, rMid: (prev + R_MAX) / 2 });
  }

  // ---- 2/3/4. dimension lines on the sparsest sector
  // The sparsest 20-degree window is found from POLR at boot: dimensions go
  // where they cover the fewest declarations, exactly as a draughtsman keeps
  // them off the object. Successive dimensions stack outward by a small angle
  // (the standard chain), each with arrowheads at both ends and a break in the
  // middle where labels.js writes the figure.
  const dimensions = [];
  let dimTheta = -Math.PI / 2;
  {
    const BINS = 360, hist = new Float64Array(BINS);
    for (let i = 0; i < atlas.nDecl; i++) {
      const th = S.POLR[2 * i + 1] / 65535 * TWO_PI;
      hist[((th / TWO_PI * BINS) | 0) % BINS]++;
    }
    const W = 20; // degrees
    let best = 0, bestSum = Infinity;
    for (let b = 0; b < BINS; b++) {
      let s2 = 0;
      for (let k = 0; k < W; k++) s2 += hist[(b + k) % BINS];
      if (s2 < bestSum) { bestSum = s2; best = b; }
    }
    dimTheta = ((best + W / 2) / BINS) * TWO_PI;
  }
  {
    const GAP = R_MAX * 0.075;          // the break the figure sits in
    const EXT = R_MAX * 0.022;          // extension-tick half length
    const ARROW = R_MAX * 0.016;
    const DA = 0.075;                   // angular stack step (radians)
    bandDepths.forEach((d, k) => {
      const rOut = ring[d];
      if (!(rOut > R_CORE * 1.3)) return;
      const th = dimTheta + (k - (bandDepths.length - 1) / 2) * DA;
      const ct = Math.cos(th), st = Math.sin(th);
      const nx = -st, ny = ct;          // perpendicular
      const P = (rr, off) => [rr * ct + (off || 0) * nx, rr * st + (off || 0) * ny];
      const Ps = (rr, off) => [strataX(th) + (off || 0), -rr];
      const rMid = (R_CORE + rOut) / 2;
      const g0 = Math.max(R_CORE + 12, rMid - GAP), g1 = Math.min(rOut - 12, rMid + GAP);
      // two runs of the dimension line, broken for the figure
      seg(P(R_CORE), P(g0), Ps(R_CORE), Ps(g0), 2);
      seg(P(g1), P(rOut), Ps(g1), Ps(rOut), 2);
      // extension ticks at both terminations
      seg(P(R_CORE, -EXT), P(R_CORE, EXT), Ps(R_CORE, -EXT), Ps(R_CORE, EXT), 3);
      seg(P(rOut, -EXT), P(rOut, EXT), Ps(rOut, -EXT), Ps(rOut, EXT), 3);
      // arrowheads pointing outward at each terminator
      for (const [rr, dir] of [[R_CORE, 1], [rOut, -1]]) {
        const tip = P(rr), tipS = Ps(rr);
        for (const s2 of [-1, 1]) {
          const b2 = [tip[0] + dir * ARROW * ct + s2 * ARROW * 0.4 * nx, tip[1] + dir * ARROW * st + s2 * ARROW * 0.4 * ny];
          const b2s = [tipS[0] + s2 * ARROW * 0.4, tipS[1] - dir * ARROW];
          seg(tip, b2, tipS, b2s, 4);
        }
      }
      dimensions.push({
        depth: d, rOut, theta: th,
        gap: { r0: g0, r1: g1, rMid: (g0 + g1) / 2 },
        text: d + ' STEPS',
      });
    });
  }

  // ---- 5. SECTION A–A: the cutting plane along the strata seam (12 o'clock).
  // Heavy dashes, world-space so the pattern belongs to the drawing; two
  // terminal arrows; the A / A marks are placed by labels.js from cutMarks.
  const cutMarks = [];
  {
    const th = -Math.PI / 2, ct = Math.cos(th), st = Math.sin(th);
    const pat = [12, 3, 3, 3].map((v) => v * R_MAX * 0.006);
    let r = -R_MAX * FRAME_K, idx = 0;
    while (r < R_MAX * FRAME_K) {
      const len = pat[idx % pat.length];
      const on = idx % 2 === 0;
      const r2 = Math.min(R_MAX * FRAME_K, r + len);
      if (on) seg([r * ct, r * st], [r2 * ct, r2 * st], [strataX(th), -Math.abs(r)], [strataX(th), -Math.abs(r2)], 5);
      r = r2; idx++;
    }
    // terminal arrows, turned 90° (the direction of sight)
    for (const sgn of [-1, 1]) {
      const tip = [sgn * R_MAX * FRAME_K * ct, sgn * R_MAX * FRAME_K * st];
      const A = R_MAX * 0.028;
      seg(tip, [tip[0] + A * 1.6 * -st, tip[1] + A * 1.6 * ct], tip, tip, 5);
      cutMarks.push({ sun: [tip[0] + A * 2.6 * -st, tip[1] + A * 2.6 * ct], strata: [strataX(th), -R_MAX * 0.5], text: 'A' });
    }
  }

  const total = kinds.length;
  const vao = gl.createVertexArray();
  gl.bindVertexArray(vao);
  const bufS = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, bufS);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(sun), gl.STATIC_DRAW);
  const la = prog.a('a_sun'); gl.enableVertexAttribArray(la); gl.vertexAttribPointer(la, 2, gl.FLOAT, false, 0, 0);
  const bufT = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, bufT);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(strata), gl.STATIC_DRAW);
  const lb = prog.a('a_strata'); if (lb >= 0) { gl.enableVertexAttribArray(lb); gl.vertexAttribPointer(lb, 2, gl.FLOAT, false, 0, 0); }
  const bufK = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, bufK);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(kinds), gl.STATIC_DRAW);
  const lk = prog.a('a_kind'); if (lk >= 0) { gl.enableVertexAttribArray(lk); gl.vertexAttribPointer(lk, 1, gl.FLOAT, false, 0, 0); }
  gl.bindVertexArray(null);
  const gridVao = gl.createVertexArray();

  return {
    sectors, bands, dimensions, cutMarks, dimTheta, total, F,
    // u: {mat, t, col, dimCol, alpha, dimAlpha, cutAlpha}
    draw(u) {
      if (!total) return;
      prog.use();
      gl.bindVertexArray(vao);
      prog.m3('u_mat', u.mat);
      prog.f('u_t', u.t);
      prog.v3('u_col', u.col[0], u.col[1], u.col[2]);
      prog.v3('u_dimCol', u.dimCol[0], u.dimCol[1], u.dimCol[2]);
      prog.f('u_alpha', u.alpha);
      prog.f('u_dimAlpha', u.dimAlpha);
      prog.f('u_cutAlpha', u.cutAlpha);
      gl.drawArrays(gl.LINES, 0, total);
      gl.bindVertexArray(null);
    },
    // g: {cssW, cssH, col, minorA, majorA, dpr}
    drawGrid(g) {
      if (g.minorA <= 0.001 && g.majorA <= 0.001) return;
      gridProg.use();
      gl.bindVertexArray(gridVao);
      const d = Math.max(1, g.dpr || 1);
      gridProg.v2('u_viewport', g.cssW * d, g.cssH * d);
      gridProg.v3('u_col', g.col[0], g.col[1], g.col[2]);
      gridProg.f('u_minorA', g.minorA);
      gridProg.f('u_majorA', g.majorA);
      gridProg.f('u_minor', 24 * d);
      gridProg.f('u_major', 120 * d);
      gridProg.f('u_lw', Math.max(1, d));
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      gl.bindVertexArray(null);
    },
    destroy() { prog.destroy(); gridProg.destroy(); gl.deleteBuffer(bufS); gl.deleteBuffer(bufT); gl.deleteBuffer(bufK); gl.deleteVertexArray(vao); gl.deleteVertexArray(gridVao); },
  };
}
