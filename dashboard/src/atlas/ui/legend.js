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
import { STATUS, KIND, TRUST } from '../data/format.js';
import { STATUS_PLAIN, statusCss, RING_CHANNEL } from '../palette.js';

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
// The four ring styles the shader draws around each glyph, in the order they
// appear on the drawing.
const RING_ROWS = [
  { chan: 1, shape: 'chan-faint', tokenKey: 'ringFaint' },
  { chan: 2, shape: 'chan-dashed', tokenKey: 'ringWarn' },
  { chan: 3, shape: 'chan-broken', tokenKey: 'ringBroken' },
  { chan: 4, shape: 'chan-heavy', tokenKey: 'ringBedrock' },
];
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
  for (let i = 0; i < atlas.N; i++) {
    statusCount[S.STAT[i]]++; kindCount[Math.min(15, S.KIND[i])]++;
    if (i < atlas.nDecl) { const r = S.REGN[i]; if (r < 64) regionCount[r]++; }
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
    const g1 = document.createElement('div'); g1.className = 'a-leg-group'; g1.textContent = 'What each dot means (honesty)';
    if (lens !== 'kind') body.appendChild(g1);
    const statusEnum = enums.status || STATUS;
    for (const name of lens === 'kind' ? [] : STATUS_ORDER) {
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

    // ---- frontier: the lens the drawing exists to motivate
    const gF = document.createElement('div'); gF.className = 'a-leg-group'; gF.textContent = 'Ready to be closed';
    body.appendChild(gF);
    body.appendChild(staticRow('disc', pal.css.frontier || pal.css.text2, 'every prerequisite is already proved — closable today', frontierN));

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
    foot.innerHTML = censusFooter() + ' · <a href="/glossary#proof-atlas" data-gloss="proof-atlas" class="a-glossable" target="_blank" rel="noopener">glossary</a> · <a href="/glossary#kernel-pure" data-gloss="kernel-pure" class="a-glossable" target="_blank" rel="noopener">kernel-pure</a> · <a href="/glossary#axiom-closure" data-gloss="axiom-closure" class="a-glossable" target="_blank" rel="noopener">axiom closure</a> · <a href="/glossary#honest-count" data-gloss="honest-count" class="a-glossable" target="_blank" rel="noopener">honest count</a> · <a href="/glossary#trust-level" data-gloss="trust-level" class="a-glossable" target="_blank" rel="noopener">trust levels</a> · <a href="/glossary#atlas-frontier" data-gloss="atlas-frontier" class="a-glossable" target="_blank" rel="noopener">frontier</a> · <a href="/glossary#blueprint-stage" data-gloss="blueprint-stage" class="a-glossable" target="_blank" rel="noopener">blueprint stage</a>';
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
    counts: { status: statusCount, kind: kindCount, region: regionCount, carriesByTrust },
  };
}

export { TRUST, KIND };
