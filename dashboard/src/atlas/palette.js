// Proof Atlas — palette: CSS tokens → GPU colour LUT.
//
// Every colour the shaders use comes from a token in ../styles/theme.js,
// resolved through getComputedStyle on a probe element pinned to
// color-scheme:dark (the galaxy stage is always dark; light-dark() pairs must
// resolve to their dark half regardless of the page theme). Never hex in
// shaders. Red / amber are STATUS colours only; continents use
// --atlas-region-0..12.
//
// TWO STAGES. buildPalette(stage) reads either the galaxy family (default) or
// the --atlas-bp-* blueprint family: cyanotype ground, pale linework, warm
// gold for kernel-pure. The blueprint tokens are flat values, not light-dark()
// pairs — a cyanotype has no light mode — so the same probe resolves both.
// The stage is a look, never a claim: identical data, identical geometry.
//
// LUT layout (96 × RGB, uniform vec3 u_lut[96] — three declarations: gl/points.js VS + FS, gl/hulls.js):
//   [0..17]  STATUS enum (format.js) — purity lens
//   [18]     bedrock star hover tint (--trust-mathlib)
//   [19]     pulse / highlight (--atlas-pure)
//   [20..24] CARRIES_AXIOM by trust: 20 generic, 21 L2, 22 L3, 23 L4, 24 L5
//   [25]     hull tint fallback, [26] edge base, [27] ring grid
//   [28]     frontier ("every prerequisite is already proved")
//   [29]     node ring: faint (censused, well-formed)
//   [30]     node ring: warn (uncensused)
//   [31]     node ring: bedrock (heavy pale)
//   [32..44] KIND enum (13) — kind lens
//   [45]     node ring: broken (conditional-form / vacuous)
//   [46]     drafting linework (neatline, dimension lines, frame)
//   [47]     hatching
//   [48..60] region 0..12 — region lens + hulls
//   [61]     age: oldest, [62] age: newest, [63] dim (unmasked)
//   ---- the empirical layer (s888) — read only when atlas.hasEmpirical
//   [64]     evidence flood (the outward wavefront from a selected measurement)
//   [65]     measurement / datum record (light cyan)
//   [66]     derived lock (bright sea-green)
//   [67]     the project's own prediction proved OUTSIDE its band (--red; only with a proved negation)
//   [68]     a claim proved outside a band: falsifier / negation (--purple)
//   [69]     a planted mutant, rejected (--text3)
//   [70]     an assumption some datum-bearing statement leans on (base hue)
//   [71]     ink for the mark cut-outs' Canvas twins (= the stage ground)
//   [72..75] discrimination ramp: DISCRIMINATING (bright) · WEAK · NON_DISCRIMINATING (dim) · by-construction (grey-green, opaque)
//   [76..95] reserved (a STATUS re-layout for the s888 warrant-empty / inhabitation-only buckets)
import { STATUS, KIND, TRUST } from './data/format.js';

export const LUT_SIZE = 96;
export const LUT = {
  STATUS0: 0, STAR_HOVER: 18, PULSE: 19, CARRIES0: 20, HULL: 25, EDGE: 26, RING: 27,
  FRONTIER: 28, RING_FAINT: 29, RING_WARN: 30, RING_BEDROCK: 31,
  KIND0: 32, RING_BROKEN: 45, LINE: 46, HATCH: 47,
  REGION0: 48, AGE_OLD: 61, AGE_NEW: 62, DIM: 63,
  EMP_FLOOD: 64, EMP_DATUM: 65, EMP_LOCK: 66, EMP_OWN_MISS: 67, EMP_OUTSIDE: 68, EMP_MUTANT: 69,
  EMP_COVERED: 70, EMP_INK: 71, EMP_KLASS0: 72,
};
// token per empirical slot, galaxy / blueprint (flat). Never red/amber for the ramp: those are
// STATUS colours; the ramp is one hue stepping toward the stage, bright = tight.
const EMP_TOKEN = {
  EMP_FLOOD: ['--atlas-emp-flood', '--atlas-bp-emp-flood'],
  EMP_DATUM: ['--atlas-emp-datum', '--atlas-bp-emp-datum'],
  EMP_LOCK: ['--atlas-emp-1', '--atlas-bp-emp-1'],
  EMP_OWN_MISS: ['--red', '--atlas-bp-red'],
  EMP_OUTSIDE: ['--purple', '--atlas-bp-emp-purple'],
  EMP_MUTANT: ['--text3', '--atlas-bp-line-3'],
  EMP_COVERED: ['--atlas-emp-2', '--atlas-bp-emp-2'],
  EMP_INK: ['--atlas-stage', '--atlas-bp-ground'],
};
const EMP_KLASS_TOKEN = [['--atlas-emp-1', '--atlas-bp-emp-1'], ['--atlas-emp-2', '--atlas-bp-emp-2'], ['--atlas-emp-3', '--atlas-bp-emp-3'], ['--atlas-emp-null', '--atlas-bp-emp-null']];
const EMP_FALLBACK = { EMP_FLOOD: '#b8fff0', EMP_DATUM: '#5ed3ea', EMP_LOCK: '#7fe0c8', EMP_OWN_MISS: '#EA5C5B', EMP_OUTSIDE: '#a28de8', EMP_MUTANT: '#909090', EMP_COVERED: '#62b8a5', EMP_INK: '#0d0d0d' };
const EMP_KLASS_FALLBACK = ['#7fe0c8', '#62b8a5', '#3a7a6c', '#4a5c58'];

// status → token, per stage. Glyphs are decided in the shader from status.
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
// Blueprint overrides. Anything absent falls back to the galaxy token, so the
// two stages never disagree about which statuses are distinct.
const STATUS_TOKEN_BP = {
  AXIOM: '--atlas-bp-red',
  SORRY_OPEN: '--atlas-bp-ember',
  SORRY_PERMANENT: '--atlas-bp-line-3',
  SORRY_TAINTED: '--atlas-bp-amber',
  VACUOUS: '--atlas-bp-red',
  AXIOM_DISCHARGED: '--atlas-bp-amber',
  CONDITIONAL_FORM: '--atlas-bp-amber',
  CARRIES_AXIOM: '--atlas-bp-amber',
  COMPILER_TRUSTED: '--atlas-bp-line-2',
  KERNEL_PURE: '--atlas-bp-pure',
  BEDROCK_STAR: '--atlas-bp-bedrock',
  BEDROCK_PLATE: '--atlas-bp-bedrock',
  UNCENSUSED: '--atlas-bp-line-3',
};
const CARRIES_TOKEN = ['--trust-sorry', '--trust-sorry', '--coral', '--trust-unplanned', '--trust-poisoned'];
const CARRIES_TOKEN_BP = ['--atlas-bp-amber', '--atlas-bp-amber', '--atlas-bp-ember', '--atlas-bp-ember', '--atlas-bp-red'];
const KIND_TOKEN = {
  theorem: '--atlas-pure', lemma: '--atlas-pure', def: '--cyan', abbrev: '--cyan', structure: '--cyan',
  class: '--cyan', instance: '--purple', axiom: '--red', inductive: '--cyan', opaque: '--cyan', other: '--text3',
  star: '--text-bright', plate: '--trust-mathlib',
};
const KIND_TOKEN_BP = {
  theorem: '--atlas-bp-pure', lemma: '--atlas-bp-pure', def: '--atlas-bp-line-2', abbrev: '--atlas-bp-line-2',
  structure: '--atlas-bp-line-2', class: '--atlas-bp-line-2', instance: '--atlas-bp-frontier', axiom: '--atlas-bp-red',
  inductive: '--atlas-bp-line-2', opaque: '--atlas-bp-line-2', other: '--atlas-bp-line-3',
  star: '--atlas-bp-bedrock', plate: '--atlas-bp-bedrock',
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
  UNCENSUSED: 'not matched to the axiom census — no census evidence available',
};

// The second (census / statement-health) channel drawn as a ring around each
// glyph. Kept beside the status table so the two channels stay legible as one
// vocabulary: fill answers "how honestly was this earned", ring answers "is the
// record of it complete".
export const RING_CHANNEL = {
  0: { id: 'none', label: 'no ring — measured and well-formed' },
  1: { id: 'faint', label: 'faint ring — counted in the axiom census' },
  2: { id: 'dashed', label: 'dashed ring — not matched to the axiom census; no census evidence available' },
  3: { id: 'broken', label: 'broken ring — the statement itself is malformed (a specification, or vacuous)' },
  4: { id: 'heavy', label: 'heavy pale ring — bedrock: Mathlib and Lean core' },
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

export const STAGES = ['galaxy', 'blueprint'];

export function buildPalette(stage) {
  const bp = stage === 'blueprint';
  const tok = (galaxy, blue) => (bp && blue ? blue : galaxy);
  const lut = new Float32Array(LUT_SIZE * 3);
  const put = (i, c) => { lut[i * 3] = c[0]; lut[i * 3 + 1] = c[1]; lut[i * 3 + 2] = c[2]; };
  const status = {};
  for (const [name, idx] of Object.entries(STATUS)) {
    const c = readToken(tok(STATUS_TOKEN[name] || '--text3', STATUS_TOKEN_BP[name]), '#909090');
    status[name] = c; put(idx, c);
  }
  put(LUT.STAR_HOVER, readToken(tok('--trust-mathlib', '--atlas-bp-frontier'), '#2aa198'));
  put(LUT.PULSE, readToken(tok('--atlas-pure', '--atlas-bp-pure'), '#ffe9b0'));
  const carries = [];
  for (let t = 0; t < 5; t++) { const c = readToken(bp ? CARRIES_TOKEN_BP[t] : CARRIES_TOKEN[t], '#daa520'); carries.push(c); put(LUT.CARRIES0 + t, c); }
  put(LUT.HULL, readToken(tok('--atlas-region-12', '--atlas-bp-line-3'), '#8c8c8c'));
  put(LUT.EDGE, readToken(tok('--text3', '--atlas-bp-line-2'), '#909090'));
  put(LUT.RING, readToken(tok('--text3', '--atlas-bp-line-2'), '#909090'));
  const frontier = readToken(tok('--cyan', '--atlas-bp-frontier'), '#7FD8FF');
  put(LUT.FRONTIER, frontier);
  put(LUT.RING_FAINT, readToken(tok('--text3', '--atlas-bp-line-3'), '#909090'));
  // The census ring is amber in BOTH stages: the legend row draws it amber, so
  // the shader must too. (UNCENSUSED's FILL stays the muted --status-open grey —
  // fill and ring are different channels answering different questions.)
  put(LUT.RING_WARN, readToken(tok('--amber', '--atlas-bp-amber'), '#F5A93C'));
  put(LUT.RING_BEDROCK, readToken(tok('--text-bright', '--atlas-bp-bedrock'), '#dddddd'));
  put(LUT.RING_BROKEN, readToken(tok('--trust-poisoned', '--atlas-bp-red'), '#FF5C5C'));
  put(LUT.LINE, readToken(tok('--text2', '--atlas-bp-line'), '#9a9a9a'));
  put(LUT.HATCH, readToken(tok('--text3', '--atlas-bp-line-3'), '#909090'));
  const kind = {};
  for (const [name, idx] of Object.entries(KIND)) { const c = readToken(bp ? (KIND_TOKEN_BP[name] || KIND_TOKEN[name] || '--text3') : (KIND_TOKEN[name] || '--text3'), '#909090'); kind[name] = c; put(LUT.KIND0 + idx, c); }
  const region = [];
  for (let r = 0; r < 13; r++) { const c = readToken('--atlas-region-' + r, '#8c8c8c'); region.push(c); put(LUT.REGION0 + r, c); }
  put(LUT.AGE_OLD, readToken(tok('--trust-kernel', '--atlas-bp-line-3'), '#5c5cb8'));
  put(LUT.AGE_NEW, readToken(tok('--atlas-pure', '--atlas-bp-pure'), '#ffe9b0'));
  put(LUT.DIM, bp ? [0.16, 0.28, 0.40] : [0.22, 0.22, 0.24]);
  // the empirical layer's slots (always filled: the shader only reads them when a role is set)
  const emp = {};
  for (const [key, toks] of Object.entries(EMP_TOKEN)) { const c = readToken(tok(toks[0], toks[1]), EMP_FALLBACK[key]); emp[key] = c; put(LUT[key], c); }
  const empKlass = [];
  for (let k = 0; k < 4; k++) { const c = readToken(tok(EMP_KLASS_TOKEN[k][0], EMP_KLASS_TOKEN[k][1]), EMP_KLASS_FALLBACK[k]); empKlass.push(c); put(LUT.EMP_KLASS0 + k, c); }
  const rgbCss = (c) => 'rgb(' + Math.round(c[0] * 255) + ',' + Math.round(c[1] * 255) + ',' + Math.round(c[2] * 255) + ')';
  const css = {
    stage: readTokenCss(tok('--atlas-stage', '--atlas-bp-ground'), bp ? '#0B2B4A' : '#0d0d0d'),
    stageRgb: readToken(tok('--atlas-stage', '--atlas-bp-ground'), bp ? '#0B2B4A' : '#0d0d0d'),
    // The label halo used to be a hardcoded rgba(13,13,13,0.85): on a cyanotype
    // ground that reads as a dark smudge. It is the stage colour, tokenised.
    halo: bp ? 'rgba(11,43,74,0.88)' : 'rgba(13,13,13,0.85)',
    text: readTokenCss(tok('--text-bright', '--atlas-bp-ink'), '#ddd'),
    text2: readTokenCss(tok('--text2', '--atlas-bp-ink-2'), '#9a9a9a'),
    text3: readTokenCss(tok('--text3', '--atlas-bp-ink-3'), '#909090'),
    heading: readTokenCss(tok('--heading-color', '--atlas-bp-ink'), '#eee'),
    amber: readTokenCss(tok('--amber', '--atlas-bp-amber'), '#BA7517'),
    pure: readTokenCss(tok('--atlas-pure', '--atlas-bp-pure'), '#ffe9b0'),
    red: readTokenCss(tok('--red', '--atlas-bp-red'), '#EA5C5B'),
    mathlib: readTokenCss(tok('--trust-mathlib', '--atlas-bp-bedrock'), '#2aa198'),
    line: readTokenCss(tok('--text2', '--atlas-bp-line'), '#9a9a9a'),
    frontier: 'rgb(' + Math.round(frontier[0] * 255) + ',' + Math.round(frontier[1] * 255) + ',' + Math.round(frontier[2] * 255) + ')',
    regionCss: region.map((c) => 'rgb(' + Math.round(c[0] * 255) + ',' + Math.round(c[1] * 255) + ',' + Math.round(c[2] * 255) + ')'),
    // the empirical layer, as CSS for the legend / inspect / Book twins (same tokens as the LUT)
    emp: {
      flood: rgbCss(emp.EMP_FLOOD), datum: rgbCss(emp.EMP_DATUM), lock: rgbCss(emp.EMP_LOCK), ownMiss: rgbCss(emp.EMP_OWN_MISS),
      outside: rgbCss(emp.EMP_OUTSIDE), mutant: rgbCss(emp.EMP_MUTANT), covered: rgbCss(emp.EMP_COVERED), ink: rgbCss(emp.EMP_INK),
      klass: empKlass.map(rgbCss),
    },
  };
  return { lut, status, carries, kind, region, emp, empKlass, css, stage: bp ? 'blueprint' : 'galaxy' };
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
