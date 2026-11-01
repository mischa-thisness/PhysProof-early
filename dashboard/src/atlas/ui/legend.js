// Proof Atlas — legend, generated from manifest.enums (every colour traces to
// data) with counts computed client-side from STAT/KIND/REGN. Click a row =
// isolate that status / kind / continent (click again to clear). Footer:
// "axiom census as of session N" from manifest.sources.
//
// The legend is a MARGIN CARD, not a popover: a drawing's key belongs on the
// sheet. It carries three groups now — the honesty channel (glyph fill), the
// census channel (the ring drawn around each glyph), and the continents —
// plus the frontier row, and one line disambiguating our amber from
// leanblueprint's `not_ready` orange, because the collision is real and a
// reader who knows that vocabulary will otherwise misread this drawing.
//
// Glossary slugs used here (must exist in html/glossary.js — coverage gate):
//   glossary#proof-atlas glossary#bedrock glossary#dependency-depth
//   glossary#fan-in glossary#kernel-pure glossary#axiom-closure
//   glossary#semantic-zoom glossary#atlas-continent glossary#proof-lineage
//   glossary#bedrock-star glossary#time-lapse glossary#proof-kind
//   glossary#honest-count glossary#trust-level glossary#axiom-discharge
//   glossary#module-dag
import { STATUS, KIND, TRUST, EMP_ROLE, EMP_KLASS, EMPQ, EMPX } from '../data/format.js';
import { STATUS_PLAIN, statusCss, RING_CHANNEL } from '../palette.js';
import { empVerdict } from '../data/verdict.js';

const STATUS_ORDER = ['KERNEL_PURE', 'CARRIES_AXIOM', 'COMPILER_TRUSTED', 'AXIOM', 'SORRY_OPEN', 'SORRY_PERMANENT', 'SORRY_TAINTED', 'VACUOUS', 'AXIOM_DISCHARGED', 'CONDITIONAL_FORM', 'DEF', 'STRUCTURE', 'INSTANCE', 'OPAQUE', 'OTHER', 'UNCENSUSED', 'BEDROCK_STAR', 'BEDROCK_PLATE'];
const STATUS_LEAN = {
  KERNEL_PURE: 'kernel-pure', CARRIES_AXIOM: 'carries axiom', COMPILER_TRUSTED: 'compiler-trusted', AXIOM: 'axiom',
  SORRY_OPEN: 'open sorry', SORRY_PERMANENT: 'permanent sorry', SORRY_TAINTED: 'sorry-tainted', VACUOUS: 'vacuous',
  AXIOM_DISCHARGED: 'axiom-discharged', CONDITIONAL_FORM: 'conditional form', DEF: 'def', STRUCTURE: 'structure / class / inductive',
  INSTANCE: 'instance', OPAQUE: 'opaque', OTHER: 'other', UNCENSUSED: 'uncensused', BEDROCK_STAR: 'bedrock star', BEDROCK_PLATE: 'bedrock plate',
};
const TRUST_LABEL = { 1: 'L2 Mathlib debt', 2: 'L3 physics standard', 3: 'L4 physics extended', 4: 'L5 placeholder' };
const GLYPH = { AXIOM: 'star4', SORRY_OPEN: 'ember', SORRY_PERMANENT: 'ring', SORRY_TAINTED: 'dashed', VACUOUS: 'crossed', AXIOM_DISCHARGED: 'ringed', CONDITIONAL_FORM: 'notch', DEF: 'square', STRUCTURE: 'square', OPAQUE: 'square', INSTANCE: 'diamond', BEDROCK_STAR: 'star6', BEDROCK_PLATE: 'ring' };
// The ONE JavaScript source for "which mark does this node carry on the
// drawing". Mirrors the GPU vertex-shader branch in gl/points.js (its glyph
// block points back here); the legend rows, the inspect header and the hover
// tooltip all read THIS, so the panel can never disagree with the key — only
// a shader edit without a matching edit here can drift, and both sides carry
// the pointer.
const GLYPH_BY_STATUS = {};
for (const k in GLYPH) if (STATUS[k] !== undefined) GLYPH_BY_STATUS[STATUS[k]] = GLYPH[k];
export function shapeForNode(statusIdx, kindIdx) {
  let shape = GLYPH_BY_STATUS[statusIdx] || 'disc';
  if (shape === 'disc') {
    // kind fallback, exactly as the VS: definition-like kinds are scaffolding
    if (kindIdx === KIND.def || kindIdx === KIND.abbrev || kindIdx === KIND.structure || kindIdx === KIND.class || kindIdx === KIND.inductive || kindIdx === KIND.opaque) shape = 'square';
    else if (kindIdx === KIND.instance) shape = 'diamond';
  }
  return shape;
}
export const SHAPE_WORD = { disc: 'disc', ring: 'hollow ring', dashed: 'dashed ring', square: 'square', diamond: 'diamond', spoke4: 'four-spoke disc', star4: 'four-pointed star', star6: 'six-pointed star', ember: 'ember', crossed: 'barred disc', ringed: 'ringed disc', notch: 'notched disc' };

// ---- the third channel (s888): how a statement touches the world. The ONE
// JavaScript source for role → interior mark; mirrors the mark branch in the
// gl/points.js vertex shader (which points back here). A mark is cut out of a
// plain disc or square only — every honesty special glyph outranks it — so a
// node whose shape is not 'disc' / 'square' carries none on the drawing.
export function markForNode(role, shape) {
  if (!role) return null;
  if (shape !== undefined && shape !== 'disc' && shape !== 'square') return null;
  if (role === EMP_ROLE.measurement) return 'reticle';
  if (role === EMP_ROLE.derived) return 'lock';
  if (role === EMP_ROLE.prediction) return 'banddot';
  if (role === EMP_ROLE.falsifier || role === EMP_ROLE.negation || role === EMP_ROLE.mutant_rejected) return 'banddot-out';
  return null;
}
// isolate mode 4 groups (mirrors the VS): 1 cited datum · 2 prediction in band · 3 proved outside · 4 derived lock
export function markGroupOf(role) {
  if (role === EMP_ROLE.measurement) return 1;
  if (role === EMP_ROLE.prediction) return 2;
  if (role === EMP_ROLE.falsifier || role === EMP_ROLE.negation || role === EMP_ROLE.mutant_rejected) return 3;
  if (role === EMP_ROLE.derived) return 4;
  return 0;
}
export const MARK_SHORT = { reticle: 'reticle', banddot: 'band-dot', 'banddot-out': 'bead outside the band', lock: 'lock', tri: 'triangle' };
export const MARK_WORD = {
  reticle: 'a cited datum record — value ± σ, source beside it',
  banddot: 'a prediction proved inside its declared band — the bead sits where the datum falls',
  'banddot-out': 'a claim proved outside a band — a falsifier that fired, an honest miss, or a planted error',
  lock: 'named as a derived cross-reference — the bound is a kernel computation in this library',
  tri: 'a record built from several cited measurements',
};
// plain words for the roles that carry no mark (tooltip / inspect)
export const ROLE_WORD = {
  measurement: 'a cited datum record', datum_record: 'a Measurement record with no benchmark row', prediction: 'a prediction',
  falsifier: 'a claim proved outside a band', negation: 'a proved miss', falsifier_chain: 'a falsifier chain — if the datum sits inside, the theory is out',
  derived: 'named as a derived cross-reference', triangle: 'built from several cited measurements', anchored: 'mentions a cited datum',
  covered_axiom: 'an assumption a datum-bearing statement leans on', mutant_rejected: 'a planted error, rejected', framework: 'the instrument itself',
};
const MARK_ROWS = [
  { grp: 1, shape: 'reticle', label: 'reticle — a cited datum record' },
  { grp: 2, shape: 'banddot', label: 'band-dot — a prediction proved inside its band' },
  { grp: 3, shape: 'banddot-out', label: 'bead outside the band — proved outside it' },
  { grp: 4, shape: 'lock', label: 'lock — named as a derived cross-reference' },
];
const MARK_NOTE = 'Marks sit inside plain discs and squares; an honesty shape always wins. Zoom in for them to resolve.';
// The four ring styles the shader draws around each glyph, in the order they
// appear on the drawing.
const RING_ROWS = [
  { chan: 1, shape: 'chan-faint', tokenKey: 'ringFaint' },
  { chan: 2, shape: 'chan-dashed', tokenKey: 'ringWarn' },
  { chan: 3, shape: 'chan-broken', tokenKey: 'ringBroken' },
  { chan: 4, shape: 'chan-heavy', tokenKey: 'ringBedrock' },
];
// The accuracy group under the empirical lens, tallied from the bin: ramp 0..3
// the discrimination ramp (tight / room / wide / by-construction-or-unscored),
// then datum, lock, outside, own miss, mutant, mentions. The roles the lens
// leaves dark (none, datum_record, framework) count nowhere. The outside row
// holds exactly the rows data/verdict.js reads outside (a falsifier or
// negation role whatever CONTAINED says, else NEGATED without CONTAINED), the
// rows the empirical lens paints the outside colour (gl/points.js). Pure, so
// tests/atlas-verdict.mjs runs it on every byte, the fixture and a real atlas.
export function accuracyTally(S, nDecl) {
  const acc = { ramp: new Uint32Array(4), datum: 0, lock: 0, outside: 0, ownMiss: 0, mutant: 0, mentions: 0 };
  for (let i = 0; i < nDecl; i++) {
    const role = S.EMPR[i];
    if (role === EMP_ROLE.none || role === EMP_ROLE.datum_record || role === EMP_ROLE.framework) continue;
    const q = S.EMPQ[i], klass = q & EMPQ.KLASS_MASK;
    const byC = klass === EMP_KLASS.UNFALSIFIABLE_BY_WIDTH || klass === EMP_KLASS.SELF_BANDED_TAUTOLOGY || klass === EMP_KLASS.UNDEFINED_ZERO_WIDTH || (S.EMPX[i] & EMPX.DEFINITIONAL);
    if (role === EMP_ROLE.measurement) acc.datum++;
    else if (role === EMP_ROLE.derived) acc.lock++;
    else if (role === EMP_ROLE.mutant_rejected) acc.mutant++;
    else if (q & EMPQ.OWN_MISS) acc.ownMiss++;
    else if (empVerdict(role, q) === 'outside') acc.outside++;
    else if (role === EMP_ROLE.prediction || role === EMP_ROLE.falsifier_chain) acc.ramp[byC ? 3 : klass === EMP_KLASS.DISCRIMINATING ? 0 : klass === EMP_KLASS.WEAK ? 1 : klass === EMP_KLASS.NON_DISCRIMINATING ? 2 : 3]++;
    else if (role === EMP_ROLE.triangle || role === EMP_ROLE.anchored || role === EMP_ROLE.covered_axiom) acc.mentions++;
  }
  return acc;
}
const AMBER_NOTE = 'Our amber means a statement carries an assumption the project chose. It is NOT leanblueprint\u2019s orange, which marks work that is not ready to start.';

export function drawGlyph(cv, shape, color) {
  const c = cv.getContext('2d'); const w = cv.width, h = cv.height, cx = w / 2, cy = h / 2, r = Math.min(w, h) * 0.3;
  c.clearRect(0, 0, w, h);
  c.fillStyle = color; c.strokeStyle = color; c.lineWidth = Math.max(1.5, r * 0.35);
  c.beginPath();
  switch (shape) {
    case 'ring': c.arc(cx, cy, r * 0.85, 0, Math.PI * 2); c.stroke(); break;
    case 'dashed': c.setLineDash([2.5, 2.5]); c.arc(cx, cy, r * 0.85, 0, Math.PI * 2); c.stroke(); c.setLineDash([]); break;
    case 'square': c.rect(cx - r * 0.85, cy - r * 0.85, r * 1.7, r * 1.7); c.fill(); break;
    case 'diamond': c.moveTo(cx, cy - r * 1.05); c.lineTo(cx + r * 1.05, cy); c.lineTo(cx, cy + r * 1.05); c.lineTo(cx - r * 1.05, cy); c.closePath(); c.fill(); break;
    case 'spoke4': c.arc(cx, cy, r * 0.5, 0, Math.PI * 2); c.fill(); c.lineWidth = Math.max(1.5, r * 0.3); c.beginPath(); c.moveTo(cx - r * 1.15, cy); c.lineTo(cx + r * 1.15, cy); c.moveTo(cx, cy - r * 1.15); c.lineTo(cx, cy + r * 1.15); c.stroke(); break;
    case 'star4': case 'star6': {
      const n = shape === 'star4' ? 4 : 6;
      for (let k = 0; k < n * 2; k++) { const a = k * Math.PI / n - Math.PI / 2; const rr = (k % 2 === 0) ? r * 1.35 : r * 0.4; const x = cx + rr * Math.cos(a), y = cy + rr * Math.sin(a); if (k === 0) c.moveTo(x, y); else c.lineTo(x, y); }
      c.closePath(); c.fill(); break;
    }
    case 'crossed': c.arc(cx, cy, r, 0, Math.PI * 2); c.stroke(); c.beginPath(); c.moveTo(cx - r * 0.7, cy - r * 0.7); c.lineTo(cx + r * 0.7, cy + r * 0.7); c.moveTo(cx + r * 0.7, cy - r * 0.7); c.lineTo(cx - r * 0.7, cy + r * 0.7); c.stroke(); break;
    case 'ringed': c.arc(cx, cy, r * 0.7, 0, Math.PI * 2); c.fill(); c.beginPath(); c.lineWidth = 1.2; c.arc(cx, cy, r * 1.25, 0, Math.PI * 2); c.stroke(); break;
    case 'notch': c.arc(cx, cy, r, 0.5, Math.PI * 2 - 0.5); c.lineTo(cx, cy); c.closePath(); c.fill(); break;
    // the second channel, drawn the way the shader draws it: a small disc with
    // a ring around it
    case 'chan-faint': case 'chan-dashed': case 'chan-broken': case 'chan-heavy': {
      c.globalAlpha = 0.45; c.arc(cx, cy, r * 0.55, 0, Math.PI * 2); c.fill(); c.globalAlpha = 1;
      c.beginPath();
      c.lineWidth = shape === 'chan-heavy' ? Math.max(2, r * 0.42) : Math.max(1.2, r * 0.24);
      if (shape === 'chan-dashed') c.setLineDash([2.2, 2.2]);
      if (shape === 'chan-broken') c.setLineDash([r * 1.5, r * 0.85]);
      if (shape === 'chan-faint') c.globalAlpha = 0.5;
      c.arc(cx, cy, r * 1.25, 0, Math.PI * 2); c.stroke();
      c.setLineDash([]); c.globalAlpha = 1;
      break;
    }
    case 'ember': { const g = c.createRadialGradient(cx, cy, 0, cx, cy, r * 1.6); g.addColorStop(0, color); g.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = g; c.arc(cx, cy, r * 1.6, 0, Math.PI * 2); c.fill(); break; }
    // the third channel's marks: a filled base with the mark CUT OUT (destination-out), as the shader does
    case 'reticle': case 'banddot': case 'banddot-out': case 'lock': {
      const R = r * 1.25, w = Math.max(1.2, R * 0.16);
      if (shape === 'reticle') c.rect(cx - R * 0.85, cy - R * 0.85, R * 1.7, R * 1.7); else c.arc(cx, cy, R, 0, Math.PI * 2);
      c.fill();
      c.globalCompositeOperation = 'destination-out';
      c.lineCap = 'round'; c.lineWidth = w;
      c.beginPath();
      if (shape === 'reticle') { c.moveTo(cx - R * 0.6, cy); c.lineTo(cx + R * 0.6, cy); c.moveTo(cx, cy - R * 0.6); c.lineTo(cx, cy + R * 0.6); c.stroke(); }
      else if (shape === 'lock') { c.moveTo(cx - R * 0.45, cy - R * 0.3); c.lineTo(cx + R * 0.45, cy - R * 0.3); c.moveTo(cx - R * 0.45, cy + R * 0.3); c.lineTo(cx + R * 0.45, cy + R * 0.3); c.stroke(); }
      else {
        const out = shape === 'banddot-out';
        const halfLen = out ? R * 0.38 : R * 0.60, slitX = out ? -R * 0.22 : 0, beadX = out ? R * 0.85 : R * 0.18;
        c.lineWidth = w * 0.9; c.moveTo(cx + slitX - halfLen, cy); c.lineTo(cx + slitX + halfLen, cy); c.stroke();
        c.beginPath(); c.arc(cx + beadX, cy, Math.max(1.2, R * 0.22), 0, Math.PI * 2); c.fill();
      }
      c.globalCompositeOperation = 'source-over';
      break;
    }
    case 'tri': c.moveTo(cx, cy - r * 1.15); c.lineTo(cx + r * 1.0, cy + r * 0.75); c.lineTo(cx - r * 1.0, cy + r * 0.75); c.closePath(); c.lineWidth = Math.max(1.5, r * 0.3); c.stroke(); break;
    default: c.arc(cx, cy, r, 0, Math.PI * 2); c.fill();
  }
}

export function createLegend(el, atlas, opts) {
  opts = opts || {};
  let pal = opts.palette;
  const S = atlas.S;
  const onIsolate = opts.onIsolate || (() => {});
  const manifest = atlas.manifest;
  const enums = manifest.enums || {};
  let isolate = { mode: 0, kind: 0 };
  let names = opts.names || 'plain';
  let frontierN = opts.frontier || 0;
  const marginMode = opts.margin !== false;

  // counts
  const statusCount = new Uint32Array(32), kindCount = new Uint32Array(16), regionCount = new Uint32Array(64), carriesByTrust = new Uint32Array(8);
  const markCount = new Uint32Array(8);   // isolate-4 groups, from EMPR (the empirical layer)
  const hasEmp = !!atlas.hasEmpirical;
  // the accuracy group under the empirical lens (accuracyTally)
  const accCount = accuracyTally(S, hasEmp ? atlas.nDecl : 0);
  for (let i = 0; i < atlas.N; i++) {
    statusCount[S.STAT[i]]++; kindCount[Math.min(15, S.KIND[i])]++;
    if (i < atlas.nDecl) { const r = S.REGN[i]; if (r < 64) regionCount[r]++; if (hasEmp) markCount[markGroupOf(S.EMPR[i])]++; }
    if (S.STAT[i] === STATUS.CARRIES_AXIOM) { const t = S.TRST[i]; carriesByTrust[t >= 1 && t <= 4 ? t : 0]++; }
  }
  function censusFooter() {
    const src = manifest.sources || {};
    const sess = src.censusSession || src.census_session;
    if (sess) return 'axiom census as of session ' + sess;
    if (src.censusGenerated) return 'axiom census as of ' + String(src.censusGenerated).slice(0, 10);
    return 'axiom census as of session ' + (manifest.sessionMax || '?');
  }
  // A non-isolating row: the second channel and the frontier are read-outs,
  // not filters — clicking them would promise a view that does not exist.
  function staticRow(glyph, color, label, n) {
    const d = document.createElement('div');
    d.className = 'a-leg-row' + (n === 0 ? ' is-zero' : '');
    const cv = document.createElement('canvas'); cv.className = 'a-leg-glyph'; cv.width = 36; cv.height = 36; cv.style.width = '18px'; cv.style.height = '18px';
    drawGlyph(cv, glyph, color);
    const nm = document.createElement('span'); nm.className = 'a-leg-name'; nm.textContent = label;
    d.append(cv, nm);
    if (n !== undefined && n !== null) { const cnt = document.createElement('span'); cnt.className = 'a-leg-n'; cnt.textContent = String(n); d.appendChild(cnt); }
    return d;
  }
  function row(mode, kind, glyph, color, label, sub, n) {
    const b = document.createElement('button');
    b.className = 'a-leg-row' + (n === 0 ? ' is-zero' : '');
    b.type = 'button';
    b.setAttribute('aria-pressed', (isolate.mode === mode && isolate.kind === kind) ? 'true' : 'false');
    const cv = document.createElement('canvas'); cv.className = 'a-leg-glyph'; cv.width = 36; cv.height = 36; cv.style.width = '18px'; cv.style.height = '18px';
    drawGlyph(cv, glyph, color);
    const nm = document.createElement('span'); nm.className = 'a-leg-name'; nm.textContent = label; if (sub) nm.title = sub;
    const cnt = document.createElement('span'); cnt.className = 'a-leg-n'; cnt.textContent = String(n);
    b.append(cv, nm, cnt);
    b.addEventListener('click', () => {
      if (isolate.mode === mode && isolate.kind === kind) isolate = { mode: 0, kind: 0 }; else isolate = { mode, kind };
      onIsolate(isolate.mode, isolate.kind);
      render();
    });
    return b;
  }
  let lens = opts.lens || 'purity';
  // shape per KIND under the Kind lens — mirrors the u_lens==1 branch in
  // gl/points.js exactly (same both-say-kind double encoding)
  const KIND_SHAPE = { theorem: 'disc', lemma: 'disc', def: 'square', abbrev: 'square', structure: 'diamond', class: 'diamond', instance: 'spoke4', axiom: 'star4', inductive: 'star6', opaque: 'notch', other: 'disc' };
  function render() {
    el.innerHTML = '';
    const head = document.createElement('div'); head.className = 'a-panel-head';
    const h = document.createElement('h3'); h.textContent = 'Legend';
    const hint = document.createElement('span'); hint.style.cssText = 'color:var(--text3);font-size:12px'; hint.textContent = 'click a row to isolate';
    const x = document.createElement('button'); x.className = 'a-x'; x.type = 'button'; x.setAttribute('aria-label', 'Close legend'); x.innerHTML = '&times;';
    x.addEventListener('click', () => { if (opts.onClose) opts.onClose(); });
    head.append(h, hint, x);
    const body = document.createElement('div'); body.className = 'a-panel-body';
    if (lens === 'kind') {
      // Kind lens: colour AND shape both say kind; the honesty rows would
      // describe colours that are not on screen, so the key swaps groups.
      const gK = document.createElement('div'); gK.className = 'a-leg-group'; gK.textContent = 'What each shape means (kind)';
      body.appendChild(gK);
      for (const [name, k] of Object.entries(KIND)) {
        if (name === 'star' || name === 'plate') continue;
        const n = kindCount[k] || 0;
        if (!n) continue;
        body.appendChild(row(2, k, KIND_SHAPE[name] || 'disc', (pal.kind && pal.kind[name]) || pal.css.text2, name, null, n));
      }
      const kn = document.createElement('div'); kn.className = 'a-leg-note'; kn.textContent = 'Shapes repeat the colours, so the kinds stay readable without them. Zoom in for the shapes to resolve.';
      body.appendChild(kn);
    }
    const empLens = lens === 'empirical' && hasEmp;
    if (empLens) {
      // Empirical lens: colour is accuracy and verdict, so the honesty rows would describe colours
      // that are not on screen — the key swaps groups (as the Kind lens does)
      const gE = document.createElement('div'); gE.className = 'a-leg-group';
      gE.innerHTML = 'What each colour means (<a href="/glossary#empirical-lens" data-gloss="empirical-lens" class="a-glossable" target="_blank" rel="noopener">accuracy</a>)';
      body.appendChild(gE);
      const emp = pal.css.emp || {};
      const ramp = emp.klass || [];
      body.appendChild(staticRow('disc', ramp[0] || pal.css.text2, 'tight — the test could have failed (no more than a decade of room)', accCount.ramp[0]));
      body.appendChild(staticRow('disc', ramp[1] || pal.css.text2, 'room to spare — one to six decades', accCount.ramp[1]));
      body.appendChild(staticRow('disc', ramp[2] || pal.css.text3, 'wide band — more than six decades of room', accCount.ramp[2]));
      body.appendChild(staticRow('disc', ramp[3] || pal.css.text3, 'could not have failed by construction, or unscored', accCount.ramp[3]));
      body.appendChild(staticRow('reticle', emp.datum || pal.css.text2, 'a cited datum record', accCount.datum));
      body.appendChild(staticRow('lock', emp.lock || pal.css.text2, 'a derived cross-reference', accCount.lock));
      body.appendChild(staticRow('banddot-out', emp.outside || pal.css.text2, 'proved outside a band — a falsifier that fired, or an honest miss', accCount.outside));
      body.appendChild(staticRow('banddot-out', emp.ownMiss || pal.css.red, 'the project’s own prediction proved outside its band', accCount.ownMiss));
      body.appendChild(staticRow('banddot-out', emp.mutant || pal.css.text3, 'a planted error, rejected', accCount.mutant));
      body.appendChild(staticRow('disc', emp.covered || pal.css.text2, 'mentions a cited datum, or is built from several', accCount.mentions));
      const en = document.createElement('div'); en.className = 'a-leg-note';
      en.textContent = 'A dim dot passed with room to spare — read the decades, not the tick. Colour never says a datum is right, only how tightly a statement was tested against it.';
      body.appendChild(en);
    }
    const g1 = document.createElement('div'); g1.className = 'a-leg-group'; g1.textContent = 'What each dot means (honesty)';
    if (lens !== 'kind' && !empLens) body.appendChild(g1);
    const statusEnum = enums.status || STATUS;
    for (const name of (lens === 'kind' || empLens) ? [] : STATUS_ORDER) {
      if (statusEnum[name] === undefined) continue;
      const idx = statusEnum[name];
      const n = statusCount[idx] || 0;
      const label = names === 'lean' ? STATUS_LEAN[name] || name.toLowerCase() : (STATUS_PLAIN[name] || name.toLowerCase());
      if (name === 'CARRIES_AXIOM') {
        for (let t = 1; t <= 4; t++) {
          const c = carriesByTrust[t]; if (!c && t > 1) continue;
          body.appendChild(row(1, idx, 'disc', statusCss(pal, idx, t), (names === 'lean' ? 'carries axiom · ' : 'rests on assumptions · ') + TRUST_LABEL[t], STATUS_LEAN[name], c));
        }
        if (carriesByTrust[0]) body.appendChild(row(1, idx, 'disc', statusCss(pal, idx, 0), label + ' (level unknown)', STATUS_LEAN[name], carriesByTrust[0]));
        continue;
      }
      body.appendChild(row(1, idx, GLYPH[name] || 'disc', statusCss(pal, idx, 0), label, STATUS_LEAN[name], n));
    }
    // ---- the second channel: what the ring around each dot records
    const gR = document.createElement('div'); gR.className = 'a-leg-group'; gR.textContent = 'What the ring means (the record)';
    body.appendChild(gR);
    const ringCols = {
      ringFaint: pal.css.text3, ringWarn: pal.css.amber,
      ringBroken: pal.css.red, ringBedrock: pal.css.mathlib,
    };
    for (const rr of RING_ROWS) {
      const info = RING_CHANNEL[rr.chan];
      if (!info) continue;
      body.appendChild(staticRow(rr.shape, ringCols[rr.tokenKey] || pal.css.text3, info.label, null));
    }
    const amber = document.createElement('div'); amber.className = 'a-leg-note'; amber.textContent = AMBER_NOTE;
    body.appendChild(amber);

    // ---- the third channel: how a statement touches the world (only when the bin carries it)
    if (hasEmp) {
      const gM = document.createElement('div'); gM.className = 'a-leg-group';
      gM.innerHTML = 'How it touches the world (<a href="/glossary#band-dot" data-gloss="band-dot" class="a-glossable" target="_blank" rel="noopener">the marks</a>)';
      body.appendChild(gM);
      for (const mr of MARK_ROWS) {
        const b = row(4, mr.grp, mr.shape, pal.css.text2, mr.label, MARK_WORD[mr.shape], markCount[mr.grp] || 0);
        b.classList.add('a-leg-mark');
        body.appendChild(b);
      }
      const mn = document.createElement('div'); mn.className = 'a-leg-note'; mn.textContent = MARK_NOTE;
      body.appendChild(mn);
    }

    // ---- frontier: the lens the drawing exists to motivate
    const gF = document.createElement('div'); gF.className = 'a-leg-group'; gF.textContent = 'Frontier candidates';
    body.appendChild(gF);
    body.appendChild(staticRow('disc', pal.css.frontier || pal.css.text2, 'recorded direct internal dependencies have kernel-pure closures', frontierN));
    const frontierNote = document.createElement('div'); frontierNote.className = 'a-leg-note';
    frontierNote.textContent = 'Candidates need statement and dependency review. Recorded edges do not establish complete prerequisites or proof feasibility.';
    body.appendChild(frontierNote);

    const g2 = document.createElement('div'); g2.className = 'a-leg-group'; g2.textContent = 'Continents';
    body.appendChild(g2);
    for (let r = 0; r < atlas.R; r++) {
      body.appendChild(row(3, r, 'disc', pal.css.regionCss[Math.min(12, r)], atlas.regionName(r), atlas.regionGloss(r), regionCount[r] || 0));
    }
    const g3 = document.createElement('div'); g3.className = 'a-leg-group'; g3.textContent = 'Size';
    body.appendChild(g3);
    const sz = document.createElement('div'); sz.style.cssText = 'color:var(--text2);padding:2px 4px;';
    sz.innerHTML = 'Bigger = more statements lean on it (<a href="/glossary#fan-in" data-gloss="fan-in" class="a-glossable" target="_blank" rel="noopener">fan-in</a>), never importance. Distance from the centre = <a href="/glossary#dependency-depth" data-gloss="dependency-depth" class="a-glossable" target="_blank" rel="noopener">steps of reasoning</a> above the <a href="/glossary#bedrock" data-gloss="bedrock" class="a-glossable" target="_blank" rel="noopener">bedrock</a>.';
    body.appendChild(sz);
    const foot = document.createElement('div'); foot.className = 'a-leg-foot';
    foot.innerHTML = censusFooter() + ' · <a href="/glossary#proof-atlas" data-gloss="proof-atlas" class="a-glossable" target="_blank" rel="noopener">glossary</a> · <a href="/glossary#kernel-pure" data-gloss="kernel-pure" class="a-glossable" target="_blank" rel="noopener">kernel-pure</a> · <a href="/glossary#axiom-closure" data-gloss="axiom-closure" class="a-glossable" target="_blank" rel="noopener">axiom closure</a> · <a href="/glossary#honest-count" data-gloss="honest-count" class="a-glossable" target="_blank" rel="noopener">honest count</a> · <a href="/glossary#trust-level" data-gloss="trust-level" class="a-glossable" target="_blank" rel="noopener">trust levels</a> · <a href="/glossary#atlas-frontier" data-gloss="atlas-frontier" class="a-glossable" target="_blank" rel="noopener">frontier</a> · <a href="/glossary#blueprint-stage" data-gloss="blueprint-stage" class="a-glossable" target="_blank" rel="noopener">blueprint stage</a>' + (hasEmp ? ' · <a href="/glossary#testable-prediction" data-gloss="testable-prediction" class="a-glossable" target="_blank" rel="noopener">testable prediction</a> · <a href="/glossary#falsifier" data-gloss="falsifier" class="a-glossable" target="_blank" rel="noopener">falsifier</a> · <a href="/glossary#evidence-flood" data-gloss="evidence-flood" class="a-glossable" target="_blank" rel="noopener">evidence flood</a>' : '');
    body.appendChild(foot);
    el.append(head, body);
  }
  if (marginMode) el.classList.add('a-mg-legend');
  render();
  return {
    render,
    setPalette(p) { pal = p; render(); },
    setNames(m) { names = m; render(); },
    setFrontier(n) { frontierN = n | 0; render(); },
    setLens(l) { if (l !== lens) { lens = l; render(); } },
    isolate: () => isolate,
    clear() { if (isolate.mode) { isolate = { mode: 0, kind: 0 }; onIsolate(0, 0); render(); } },
    counts: { status: statusCount, kind: kindCount, region: regionCount, carriesByTrust, mark: markCount },
  };
}

export { TRUST, KIND };
