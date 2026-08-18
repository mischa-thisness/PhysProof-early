// Proof Atlas — palette: CSS tokens → GPU colour LUT.
//
// Every colour the shaders use comes from a token in ../styles/theme.js,
// resolved through getComputedStyle on a probe element pinned to
// color-scheme:dark (the stage is always dark; light-dark() pairs must
// resolve to their dark half regardless of the page theme). Never hex in
// shaders. Red / amber are STATUS colours only; continents use
// --atlas-region-0..12.
//
// LUT layout (64 × RGB, uniform vec3 u_lut[64]):
//   [0..17]  STATUS enum (format.js) — purity lens
//   [18]     bedrock star hover tint (--trust-mathlib)
//   [19]     pulse / highlight (--atlas-pure)
//   [20..24] CARRIES_AXIOM by trust: 20 generic, 21 L2, 22 L3, 23 L4, 24 L5
//   [25]     hull tint fallback, [26] edge base, [27] ring grid, [28..31] spare
//   [32..44] KIND enum (13) — kind lens
//   [48..60] region 0..12 — region lens + hulls
//   [61]     age: oldest, [62] age: newest, [63] dim (unmasked)
import { STATUS, KIND, TRUST } from './data/format.js';

export const LUT_SIZE = 64;
export const LUT = { STATUS0: 0, STAR_HOVER: 18, PULSE: 19, CARRIES0: 20, HULL: 25, EDGE: 26, RING: 27, KIND0: 32, REGION0: 48, AGE_OLD: 61, AGE_NEW: 62, DIM: 63 };

// status → token (dark stage). Glyphs are decided in the shader from status.
const STATUS_TOKEN = {
  AXIOM: '--red',
  SORRY_OPEN: '--red',
  SORRY_PERMANENT: '--text3',
  SORRY_TAINTED: '--trust-sorry',
  VACUOUS: '--trust-poisoned',
  AXIOM_DISCHARGED: '--trust-sorry',
  CONDITIONAL_FORM: '--trust-sorry',
  CARRIES_AXIOM: '--trust-sorry',
  COMPILER_TRUSTED: '--trust-mathlib',
  KERNEL_PURE: '--atlas-pure',
  DEF: '--cyan',
  STRUCTURE: '--cyan',
  INSTANCE: '--purple',
  OPAQUE: '--cyan',
  OTHER: '--text3',
  BEDROCK_STAR: '--text-bright',
  BEDROCK_PLATE: '--trust-mathlib',
  UNCENSUSED: '--status-open',
};
const CARRIES_TOKEN = ['--trust-sorry', '--trust-sorry', '--coral', '--trust-unplanned', '--trust-poisoned'];
const KIND_TOKEN = {
  theorem: '--atlas-pure', lemma: '--atlas-pure', def: '--cyan', abbrev: '--cyan', structure: '--cyan',
  class: '--cyan', instance: '--purple', axiom: '--red', inductive: '--cyan', opaque: '--cyan', other: '--text3',
  star: '--text-bright', plate: '--trust-mathlib',
};
export const STATUS_PLAIN = {
  AXIOM: 'an assumption the project chose',
  SORRY_OPEN: 'a gap still being worked',
  SORRY_PERMANENT: 'a gap left open on purpose',
  SORRY_TAINTED: 'rests on a gap',
  VACUOUS: 'proves nothing (vacuous)',
  AXIOM_DISCHARGED: 'discharged against an axiom',
  CONDITIONAL_FORM: 'a specification, not a proof',
  CARRIES_AXIOM: 'proved, resting on project assumptions',
  COMPILER_TRUSTED: 'checked by the compiler, not the kernel',
  KERNEL_PURE: 'proved from the bedrock alone',
  DEF: 'a definition',
  STRUCTURE: 'a structure or type',
  INSTANCE: 'an instance',
  OPAQUE: 'an opaque constant',
  OTHER: 'other declaration',
  BEDROCK_STAR: 'bedrock: a Mathlib or Lean constant',
  BEDROCK_PLATE: 'bedrock: a whole library namespace',
  UNCENSUSED: 'newer than the axiom census',
};

let probe = null;
function ensureProbe() {
  if (probe || typeof document === 'undefined') return probe;
  probe = document.createElement('span');
  probe.setAttribute('aria-hidden', 'true');
  probe.style.cssText = 'position:absolute;left:-9999px;top:-9999px;width:1px;height:1px;color-scheme:dark;';
  (document.body || document.documentElement).appendChild(probe);
  return probe;
}

function parseColor(s) {
  if (!s) return null;
  s = String(s).trim();
  let m = s.match(/^rgba?\(\s*([\d.]+)[,\s]+([\d.]+)[,\s]+([\d.]+)/);
  if (m) return [+m[1] / 255, +m[2] / 255, +m[3] / 255];
  m = s.match(/^#([0-9a-f]{3,8})$/i);
  if (m) {
    let h = m[1];
    if (h.length === 3 || h.length === 4) h = h.split('').map((c) => c + c).join('');
    return [parseInt(h.slice(0, 2), 16) / 255, parseInt(h.slice(2, 4), 16) / 255, parseInt(h.slice(4, 6), 16) / 255];
  }
  return null;
}

// Resolve a token to [r,g,b] in 0..1 (dark half of a light-dark pair).
export function readToken(name, fallback) {
  const el = ensureProbe();
  if (el) {
    el.style.color = 'var(' + name + ')';
    const c = parseColor(getComputedStyle(el).color);
    if (c) return c;
  }
  return parseColor(fallback) || [0.6, 0.6, 0.6];
}

export function readTokenCss(name, fallback) {
  const c = readToken(name, fallback);
  return 'rgb(' + Math.round(c[0] * 255) + ',' + Math.round(c[1] * 255) + ',' + Math.round(c[2] * 255) + ')';
}

export function buildPalette() {
  const lut = new Float32Array(LUT_SIZE * 3);
  const put = (i, c) => { lut[i * 3] = c[0]; lut[i * 3 + 1] = c[1]; lut[i * 3 + 2] = c[2]; };
  const status = {};
  for (const [name, idx] of Object.entries(STATUS)) {
    const c = readToken(STATUS_TOKEN[name] || '--text3', '#909090');
    status[name] = c; put(idx, c);
  }
  put(LUT.STAR_HOVER, readToken('--trust-mathlib', '#2aa198'));
  put(LUT.PULSE, readToken('--atlas-pure', '#ffe9b0'));
  const carries = [];
  for (let t = 0; t < 5; t++) { const c = readToken(CARRIES_TOKEN[t], '#daa520'); carries.push(c); put(LUT.CARRIES0 + t, c); }
  put(LUT.HULL, readToken('--atlas-region-12', '#8c8c8c'));
  put(LUT.EDGE, readToken('--text3', '#909090'));
  put(LUT.RING, readToken('--text3', '#909090'));
  const kind = {};
  for (const [name, idx] of Object.entries(KIND)) { const c = readToken(KIND_TOKEN[name] || '--text3', '#909090'); kind[name] = c; put(LUT.KIND0 + idx, c); }
  const region = [];
  for (let r = 0; r < 13; r++) { const c = readToken('--atlas-region-' + r, '#8c8c8c'); region.push(c); put(LUT.REGION0 + r, c); }
  put(LUT.AGE_OLD, readToken('--trust-kernel', '#5c5cb8'));
  put(LUT.AGE_NEW, readToken('--atlas-pure', '#ffe9b0'));
  put(LUT.DIM, [0.22, 0.22, 0.24]);
  const css = {
    stage: readTokenCss('--atlas-stage', '#0d0d0d'),
    stageRgb: readToken('--atlas-stage', '#0d0d0d'),
    text: readTokenCss('--text-bright', '#ddd'),
    text2: readTokenCss('--text2', '#9a9a9a'),
    text3: readTokenCss('--text3', '#909090'),
    heading: readTokenCss('--heading-color', '#eee'),
    amber: readTokenCss('--amber', '#BA7517'),
    pure: readTokenCss('--atlas-pure', '#ffe9b0'),
    red: readTokenCss('--red', '#EA5C5B'),
    mathlib: readTokenCss('--trust-mathlib', '#2aa198'),
    regionCss: region.map((c) => 'rgb(' + Math.round(c[0] * 255) + ',' + Math.round(c[1] * 255) + ',' + Math.round(c[2] * 255) + ')'),
  };
  return { lut, status, carries, kind, region, css };
}

// Colour for a node under the purity lens, as CSS (legend / inspect chips).
export function statusCss(pal, statusIdx, trust) {
  let c;
  if (statusIdx === STATUS.CARRIES_AXIOM) {
    const t = (trust >= 1 && trust <= 4) ? trust : 0;
    c = pal.carries[t];
  } else {
    const name = Object.keys(STATUS).find((k) => STATUS[k] === statusIdx);
    c = pal.status[name] || pal.status.OTHER;
  }
  return 'rgb(' + Math.round(c[0] * 255) + ',' + Math.round(c[1] * 255) + ',' + Math.round(c[2] * 255) + ')';
}

// Fire fn() whenever the page theme flips (the chrome follows it; the stage
// LUT is rebuilt too so any non-light-dark token change is picked up).
export function observeTheme(fn) {
  if (typeof MutationObserver === 'undefined') return () => {};
  const mo = new MutationObserver((muts) => {
    for (const m of muts) if (m.attributeName === 'data-theme') { fn(); return; }
  });
  mo.observe(document.documentElement, { attributes: true });
  let mq = null;
  try { mq = matchMedia('(prefers-color-scheme: dark)'); mq.addEventListener('change', fn); } catch (e) { /* ignore */ }
  return () => { mo.disconnect(); if (mq) mq.removeEventListener('change', fn); };
}

export { TRUST };
