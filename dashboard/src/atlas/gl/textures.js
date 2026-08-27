// Proof Atlas — per-node data as textures (W = 256 × ceil(N/256)), sampled by
// texelFetch (NEAREST; no float-linear extension needed; RGBA32F upload is
// WebGL2 core; integer textures require NEAREST).
//
//   u_pos  RGBA32F  (sunX, sunY, strataX, strataY)      world units
//   u_attr RGBA16UI (kind | status<<8, region | trust<<8, birth, proved)
//   u_aux  RGBA8UI  (sizeLog = round(16*log2(1+fanIn)) clamped, depth, flags, frontier)
//   u_aux2 RGBA8UI  (EMPR role, EMPQ klass|bits, EMPP band position, EMPX honesty bits) — the
//                   empirical layer (s888); all-zero with pos 255 when the bin carries no EMP* sections
//   u_mask R8       highlight weight 0..255 (texSubImage2D on setMask)
//
// aux.a carries the frontier flag (1 = every prerequisite is already proved),
// computed once at build time by graph/traverse.computeFrontier. It is static
// data about the graph, not view state, so it rides in the node texture rather
// than a per-frame uniform.
import { NONE_U8 } from '../data/format.js';
import { computeFrontier } from '../graph/traverse.js';

export const TEX_W = 256;

export function texRows(N) { return Math.max(1, Math.ceil(N / TEX_W)); }

function makeTex(gl, internal, w, h, format, type, data) {
  const t = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, t);
  gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  gl.texImage2D(gl.TEXTURE_2D, 0, internal, w, h, 0, format, type, data);
  return t;
}

// Build the CPU-side arrays once (retained for context-restore rebuilds).
export function buildNodeArrays(atlas) {
  const N = atlas.N, S = atlas.S, H = texRows(N), W = TEX_W;
  const pos = new Float32Array(W * H * 4);
  const attr = new Uint16Array(W * H * 4);
  const aux = new Uint8Array(W * H * 4);
  const aux2 = new Uint8Array(W * H * 4);
  const emp = !!atlas.hasEmpirical;
  const R_MAX = atlas.world.R_MAX, TWO_PI = Math.PI * 2;
  const frontier = computeFrontier(atlas);
  let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
  for (let i = 0; i < N; i++) {
    const r = S.POLR[2 * i] / 65535 * R_MAX, th = S.POLR[2 * i + 1] / 65535 * TWO_PI;
    const sx = r * Math.cos(th), sy = r * Math.sin(th);
    // strata: seam at 12 o'clock (theta = -pi/2, where the first continent starts) so no continent
    // is split and labels share their nodes' side; bedrock at the bottom (screen y grows downward)
    const tx = ((((th + Math.PI / 2) % TWO_PI) + TWO_PI) % TWO_PI / TWO_PI - 0.5) * 2 * R_MAX, ty = -r;
    pos[4 * i] = sx; pos[4 * i + 1] = sy; pos[4 * i + 2] = tx; pos[4 * i + 3] = ty;
    if (sx < minX) minX = sx; if (sx > maxX) maxX = sx; if (sy < minY) minY = sy; if (sy > maxY) maxY = sy;
    const kind = S.KIND[i], status = S.STAT[i], region = S.REGN[i], trust = S.TRST[i];
    attr[4 * i] = (kind & 255) | ((status & 255) << 8);
    attr[4 * i + 1] = (region & 255) | ((trust & 255) << 8);
    attr[4 * i + 2] = S.BRTH[i];
    attr[4 * i + 3] = S.PROV[i];
    const fan = S.FANI[i];
    const sizeLog = Math.min(255, Math.round(16 * Math.log2(1 + fan)));
    aux[4 * i] = sizeLog;
    aux[4 * i + 1] = S.DPTH[i] === NONE_U8 ? 255 : S.DPTH[i];
    aux[4 * i + 2] = S.FLAG[i];
    aux[4 * i + 3] = frontier[i] ? 1 : 0;
    if (emp) { aux2[4 * i] = S.EMPR[i]; aux2[4 * i + 1] = S.EMPQ[i]; aux2[4 * i + 2] = S.EMPP[i]; aux2[4 * i + 3] = S.EMPX[i]; }
    else aux2[4 * i + 2] = 255;   // band position n/a
  }
  return { N, W, H, pos, attr, aux, aux2, frontier, bounds: { minX, minY, maxX, maxY } };
}

export function createNodeTextures(gl, arrays) {
  const { W, H } = arrays;
  const pos = makeTex(gl, gl.RGBA32F, W, H, gl.RGBA, gl.FLOAT, arrays.pos);
  const attr = makeTex(gl, gl.RGBA16UI, W, H, gl.RGBA_INTEGER, gl.UNSIGNED_SHORT, arrays.attr);
  const aux = makeTex(gl, gl.RGBA8UI, W, H, gl.RGBA_INTEGER, gl.UNSIGNED_BYTE, arrays.aux);
  const aux2 = makeTex(gl, gl.RGBA8UI, W, H, gl.RGBA_INTEGER, gl.UNSIGNED_BYTE, arrays.aux2);
  const maskData = new Uint8Array(W * H);
  const mask = makeTex(gl, gl.R8, W, H, gl.RED, gl.UNSIGNED_BYTE, maskData);
  return {
    pos, attr, aux, aux2, mask, W, H, maskData,
    setMask(u8) {
      // u8 length N (or W*H); rows beyond N stay 0
      if (u8) maskData.set(u8.subarray ? u8.subarray(0, Math.min(u8.length, maskData.length)) : u8); else maskData.fill(0);
      gl.bindTexture(gl.TEXTURE_2D, mask);
      gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1);
      gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, W, H, gl.RED, gl.UNSIGNED_BYTE, maskData);
    },
    bind(prog, unit0) {
      unit0 = unit0 || 0;
      prog.tex('u_pos', unit0, pos);
      prog.tex('u_attr', unit0 + 1, attr);
      prog.tex('u_aux', unit0 + 2, aux);
      prog.tex('u_mask', unit0 + 3, mask);
      prog.tex('u_aux2', unit0 + 4, aux2);
    },
    destroy() { gl.deleteTexture(pos); gl.deleteTexture(attr); gl.deleteTexture(aux); gl.deleteTexture(aux2); gl.deleteTexture(mask); },
  };
}
