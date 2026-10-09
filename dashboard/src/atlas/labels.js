// Proof Atlas — Canvas2D label overlay: every word the drawing says on the
// stage itself.
//
// Band 0: continent names — curved along their own sector arc when the arc is
// long enough (the cartographic promotion device for an area feature), the
// straight block otherwise — plus the gloss, "n · x% of theorems kernel-pure"
// (computed client-side from STAT), the bedrock label, and the depth rings'
// DIMENSION FIGURES. Band 1: module labels through a 96 px screen grid (≤ 40)
// + ≤ 12 landmark declarations. Band 2: declaration labels through a 72 px
// grid (≤ 120; 90 on tablets, 60 on phones). Hover / selection / selection
// neighbours always. Rank
//   R = 2·log2(1+fanIn) + 6·milestone + 8·capstone + 5·openSorry + 3·axiom + 1·(depth ≥ 27)
// with a hysteresis bonus for labels placed last frame; min 12 px; halo;
// JetBrains Mono. Text mode: 'plain' (short humanised) | 'lean' (full names).
//
// The drawing's furniture is drawn here too, from descriptors the GL layer
// hands over so geometry and figures cannot drift apart:
//   · DIMENSION FIGURES ("12 STEPS") in the break of each dimension line —
//     the depth rings, measured rather than merely captioned.
//   · A SELECTION DIMENSION: on select, a radial measure from the bedrock edge
//     to the statement, figured as "<n> STEPS ABOVE BEDROCK".
//   · ZONE LETTERS at each continent's frame position and BAND NUMBERS down
//     the frame's left edge, so any location is citable as "QFT/4".
//   · SECTION A–A: the A / A marks on the cutting plane, and the caption once
//     the cross-section is the live layout.
//   · DETAIL CALLOUTS A–H: circled letters pinned to landmark declarations
//     with the canonical bent leader line, when the manifest carries them.
//
// Every drawn item is recorded in list() with a `kind`, which is what the
// render harness asserts against.
import { STATUS, KIND, FLAG, NONE_U8, NONE_U16 } from './data/format.js';
import { createSpatialIndex } from './graph/spatial.js';

const FONT = "'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace";

export function humanise(s) {
  return String(s || '').replace(/_/g, ' ').replace(/([a-z0-9])([A-Z])/g, '$1 $2').replace(/\s+/g, ' ').trim();
}
export function shortDeclName(full) {
  const parts = String(full || '').split('.');
  return parts[parts.length - 1] || full;
}
export function shortModuleName(dotted) {
  const parts = String(dotted || '').replace(/^PhysProof\./, '').split('.');
  return parts.length > 2 ? parts.slice(-2).join('.') : parts.join('.');
}
function truncate(s, n) { s = String(s || ''); return s.length > n ? s.slice(0, n - 1) + '…' : s; }

export function createLabels(canvas, atlas, opts) {
  opts = opts || {};
  const S = atlas.S;
  const ctx2d = canvas.getContext('2d');
  let pal = opts.palette;
  let names = opts.names || 'plain';
  let pos = opts.pos; // Float32Array 4/node (sunX, sunY, strataX, strataY)
  let dpr = 1, cssW = 1, cssH = 1;
  let lastCount = 0, lastPlaced = new Set(), lastList = [];
  let moduleLabels = new Map(); // m -> plain label from shards
  let ringGrid = opts.rings || [];
  let frame = null;            // {sectors, bands, dimensions, cutMarks} from gl/frame.js
  let callouts = [];           // [{letter, idx, name, statement, status}] resolved by main.js
  let route = null;            // {label, color, steps:[{sun:[x,y], strata:[x,y]}]} — an active Book route
  let technical = false, spatial = null, candidatesLast = 0;
  const measureCache = new Map();
  let stage = opts.stage === 'blueprint' ? 'blueprint' : 'galaxy';
  // The margin cards sit ON the stage, so the stage's usable area is smaller
  // than the canvas. Continent blocks are clamped into THIS box, not the
  // canvas — otherwise the clamp pushes a name to the viewport edge, which is
  // exactly where the notes rail and the title block are.
  let safe = { l: 6, t: 6, r: 6, b: 6 };
  const R_MAX = atlas.world.R_MAX, R_CORE = atlas.world.R_CORE || 90, TWO_PI = Math.PI * 2;

  // ---- per-region stats (once)
  const regionStats = [];
  for (let r = 0; r < atlas.R; r++) regionStats.push({ n: 0, pure: 0, rsum: 0, a0: S.RANG[2 * r], a1: S.RANG[2 * r + 1], meas: 0, inBand: 0, outside: 0, anch: 0 });
  // the empirical layer's per-continent tallies (s888): cited data, claims proved inside /
  // outside a band, statements elsewhere that mention a datum — live from EMPR/EMPQ
  const EMPR = atlas.hasEmpirical ? S.EMPR : null;
  for (let i = 0; i < atlas.nDecl; i++) {
    const r = S.REGN[i]; if (r === NONE_U8 || r >= atlas.R) continue;
    const st = regionStats[r]; st.n++;
    if (EMPR) { const role = EMPR[i]; if (role === 1) st.meas++; else if ((role === 3 || role === 7) && (S.EMPQ[i] & 16)) st.inBand++; else if (role === 4 || role === 5 || role === 11) st.outside++; else if (role === 8 || role === 9) st.anch++; }
    // share is 'of theorems' — kernel-pure over theorem-like declarations (defs are not proved)
    if (S.KIND[i] === KIND.theorem || S.KIND[i] === KIND.lemma) { st.th = (st.th || 0) + 1; if (S.STAT[i] === STATUS.KERNEL_PURE) st.pure++; }
    const rr = S.POLR[2 * i] / 65535 * R_MAX;
    st.rsum += rr; if (!(rr <= (st.rmax || 0))) st.rmax = rr;
  }
  // continent labels sit just outside the populated edge of their sector (a
  // ring of names around the sun) so they never fight the dense interior;
  // neighbours alternate radius to avoid touching each other
  regionStats.forEach((st, k) => {
    st.rmean = st.n ? st.rsum / st.n : R_MAX * 0.5;
    let a0 = st.a0, a1 = st.a1; if (a1 < a0) a1 += TWO_PI;
    st.mid = (a0 + a1) / 2;
    st.span = a1 - a0;
    // The ring starts OUTSIDE the zone-letter ring (gl/frame.js puts that on
    // the inscribed circle at 0.965·F): the frame's addressing furniture is
    // small, fixed and must be reliable, so the names — which have three radii
    // to choose from and get clamped back into the viewport anyway — give way.
    const edge = Math.max(R_MAX * 1.12, Math.min(R_MAX * 1.14, (st.rmax || R_MAX * 0.6) + 190));
    st.rl = edge + (k % 2 ? 150 : 0);
    st.rl2 = edge + (k % 2 ? 0 : 150);
    st.rl3 = edge + 300;
  });
  // ---- module centroids + rank (once)
  const modRank = new Float32Array(atlas.M);
  const modMilestone = new Uint8Array(atlas.M);
  for (let m = 0; m < atlas.M; m++) {
    const n = S.MCNT[m];
    let ms = 0; for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) if (S.FLAG[i] & FLAG.MILESTONE_FILE) { ms = 1; break; }
    modMilestone[m] = ms;
    modRank[m] = Math.log2(1 + n) + 3 * ms;
  }
  // ---- decl rank (once)
  const rank = new Float32Array(atlas.N);
  for (let i = 0; i < atlas.nDecl; i++) {
    const fan = S.FANI[i], st = S.STAT[i], d = S.DPTH[i];
    const milestone = (S.FLAG[i] & FLAG.MILESTONE_FILE) ? 1 : 0;
    const capstone = (fan === 0 && d !== NONE_U8 && d >= 20) ? 1 : 0;
    rank[i] = 2 * Math.log2(1 + fan) + 6 * milestone + 8 * capstone + 5 * (st === STATUS.SORRY_OPEN ? 1 : 0) + 3 * (st === STATUS.AXIOM ? 1 : 0) + ((d !== NONE_U8 && d >= 27) ? 1 : 0);
  }
  for (let i = atlas.nDecl; i < atlas.N; i++) rank[i] = 1.5 * Math.log2(1 + S.FANI[i]);
  const towers = Array.from({ length: atlas.nDecl }, (_, i) => i)
    .filter((i) => S.DPTH[i] !== NONE_U8 && S.DPTH[i] >= 27)
    .sort((a, b) => S.DPTH[b] - S.DPTH[a] || S.FANI[b] - S.FANI[a]);

  function resize() {
    dpr = Math.min(2, Math.max(1, (typeof devicePixelRatio === 'number' ? devicePixelRatio : 1)));
    const rect = canvas.getBoundingClientRect();
    cssW = Math.max(1, Math.round(rect.width || canvas.clientWidth || 1)); cssH = Math.max(1, Math.round(rect.height || canvas.clientHeight || 1));
    const w = Math.round(cssW * dpr), h = Math.round(cssH * dpr);
    if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
  }
  resize();

  function nodeXY(i, t) {
    if (pos) {
      const k = t <= 0 ? 0 : t >= 1 ? 1 : t * t * (3 - 2 * t);
      return [pos[4 * i] + (pos[4 * i + 2] - pos[4 * i]) * k, pos[4 * i + 1] + (pos[4 * i + 3] - pos[4 * i + 1]) * k];
    }
    const s = atlas.sunXY(i), q = atlas.strataXY(i);
    return [s[0] + (q[0] - s[0]) * t, s[1] + (q[1] - s[1]) * t];
  }
  function polarXY(r, th, t) {
    const k = t <= 0 ? 0 : t >= 1 ? 1 : t * t * (3 - 2 * t);
    const sx = r * Math.cos(th), sy = r * Math.sin(th);
    const tx = ((((th + Math.PI / 2) % TWO_PI) + TWO_PI) % TWO_PI / TWO_PI - 0.5) * 2 * R_MAX, ty = -r; // seam at 12 o'clock, as loader.strataXY
    return [sx + (tx - sx) * k, sy + (ty - sy) * k];
  }

  function declText(i, mode) {
    const full = atlas.name(i);
    if (i >= atlas.nDecl) return full; // bedrock: constant names are the plain names
    if (mode === 'lean') return truncate(full.replace(/^PhysProof\./, ''), 48);
    return truncate(humanise(shortDeclName(full)), 36);
  }
  function moduleText(m, mode) {
    const dotted = atlas.moduleName(m);
    if (mode === 'lean') return truncate(dotted.replace(/^PhysProof\./, ''), 44);
    const lab = moduleLabels.get(m);
    return truncate(lab || humanise(shortModuleName(dotted).split('.').pop()), 32);
  }

  // Overlap-tested placement. boxes: [x0,y0,x1,y1]
  function makePlacer() {
    const boxes = [];
    return {
      boxes,
      tryPlace(x0, y0, x1, y1) {
        for (let k = 0; k < boxes.length; k++) { const b = boxes[k]; if (x0 < b[2] && x1 > b[0] && y0 < b[3] && y1 > b[1]) return false; }
        boxes.push([x0, y0, x1, y1]); return true;
      },
    };
  }

  function halo() { return (pal && pal.css && pal.css.halo) || 'rgba(13,13,13,0.85)'; }

  function drawText(text, x, y, opt) {
    ctx2d.font = (opt.weight || 400) + ' ' + opt.size + 'px ' + FONT;
    ctx2d.textAlign = opt.align || 'left';
    ctx2d.textBaseline = opt.baseline || 'middle';
    if (opt.tracking) { try { ctx2d.letterSpacing = opt.tracking + 'px'; } catch (e) { /* older engines */ } } else { try { ctx2d.letterSpacing = '0px'; } catch (e) { /* ignore */ } }
    ctx2d.lineWidth = opt.halo === undefined ? 3 : opt.halo;
    ctx2d.lineJoin = 'round';
    ctx2d.strokeStyle = halo();
    ctx2d.globalAlpha = opt.alpha === undefined ? 1 : opt.alpha;
    if (ctx2d.lineWidth > 0) ctx2d.strokeText(text, x, y);
    ctx2d.fillStyle = opt.color || (pal ? pal.css.text : '#ddd');
    ctx2d.fillText(text, x, y);
    ctx2d.globalAlpha = 1;
    return ctx2d.measureText(text).width;
  }
  // Greedy word-wrap into at most maxLines lines of ~maxChars; the last line
  // gets an ellipsis only if words genuinely remain (they should not — glosses
  // are authored to fit two lines).
  function wrapWords(s2, maxChars, maxLines) {
    if (!s2) return [];
    const words = String(s2).split(/\s+/); const lines = []; let cur = '';
    for (let i2 = 0; i2 < words.length; i2++) {
      const w2 = words[i2];
      if (cur && (cur.length + 1 + w2.length) > maxChars) {
        lines.push(cur); cur = w2;
        if (lines.length === maxLines) { lines[maxLines - 1] = truncate(lines[maxLines - 1] + '…', maxChars + 1); return lines; }
      } else cur = cur ? cur + ' ' + w2 : w2;
    }
    if (cur) lines.push(cur);
    return lines.slice(0, maxLines);
  }

  function measure(text, size, weight, tracking) {
    const key = [text, size, weight || 400, tracking || 0].join('|');
    if (measureCache.has(key)) return measureCache.get(key);
    ctx2d.font = (weight || 400) + ' ' + size + 'px ' + FONT;
    try { ctx2d.letterSpacing = (tracking || 0) + 'px'; } catch (e) { /* ignore */ }
    const width = ctx2d.measureText(text).width;
    if (measureCache.size > 4096) measureCache.clear();
    measureCache.set(key, width);
    return width;
  }

  // ---- curved text ---------------------------------------------------------
  // Per-character advances measured ONCE per (string, size, weight, tracking)
  // and cached: dividing the arc equally by character count is the classic bug
  // — it destroys kerning and makes the word look machine-set. The cache is
  // what keeps curved names off the per-frame measureText bill.
  const advCache = new Map();
  function advances(text, size, weight, tracking) {
    const key = text + '|' + size + '|' + weight + '|' + (tracking || 0);
    let a = advCache.get(key);
    if (a) return a;
    ctx2d.font = (weight || 400) + ' ' + size + 'px ' + FONT;
    try { ctx2d.letterSpacing = (tracking || 0) + 'px'; } catch (e) { /* ignore */ }
    const arr = new Array(text.length);
    let total = 0;
    for (let i = 0; i < text.length; i++) { const w = ctx2d.measureText(text[i]).width + (tracking || 0); arr[i] = w; total += w; }
    a = { arr, total };
    if (advCache.size < 400) advCache.set(key, a);
    return a;
  }
  // Draw text along a circle of `radius` screen px centred at (cx,cy), centred
  // on `midAngle`. Returns the arc's screen AABB, or null when it will not fit.
  function drawArcText(text, cx, cy, radius, midAngle, opt) {
    if (!(radius > 24)) return null;
    const a = advances(text, opt.size, opt.weight, opt.tracking);
    const span = a.total / radius;
    if (!(span > 0) || span > (opt.maxSpan || Math.PI * 0.75)) return null;
    // On screen, y grows downward: a name on the lower half must be set the
    // other way round or it reads upside down.
    const flip = Math.sin(midAngle) > 0;
    const order = flip ? -1 : 1;
    let ang = midAngle - order * span / 2;
    ctx2d.save();
    ctx2d.font = (opt.weight || 400) + ' ' + opt.size + 'px ' + FONT;
    try { ctx2d.letterSpacing = (opt.tracking || 0) + 'px'; } catch (e) { /* ignore */ }
    ctx2d.textAlign = 'center'; ctx2d.textBaseline = 'middle';
    ctx2d.lineWidth = opt.halo === undefined ? 3 : opt.halo;
    ctx2d.lineJoin = 'round';
    ctx2d.strokeStyle = halo();
    ctx2d.fillStyle = opt.color || (pal ? pal.css.text : '#ddd');
    ctx2d.globalAlpha = opt.alpha === undefined ? 1 : opt.alpha;
    let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
    for (let i = 0; i < text.length; i++) {
      // Natural index order in BOTH halves. The flipped walk already starts at
      // the far angular end and steps backwards (order = -1), which is what
      // makes the spatial traversal read left-to-right on the lower half —
      // reversing the character index on top of that re-reversed the string
      // ("SUMMITS" rendered as "STIMMUS", caught by screenshot review).
      const w = a.arr[i];
      const ch = text[i];
      const ca = ang + order * (w / 2) / radius;
      const px = cx + radius * Math.cos(ca), py = cy + radius * Math.sin(ca);
      if (px < minX) minX = px; if (px > maxX) maxX = px;
      if (py < minY) minY = py; if (py > maxY) maxY = py;
      ctx2d.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx2d.translate(px, py);
      ctx2d.rotate(ca + (flip ? -Math.PI / 2 : Math.PI / 2));
      if (ctx2d.lineWidth > 0) ctx2d.strokeText(ch, 0, 0);
      ctx2d.fillText(ch, 0, 0);
      ang += order * w / radius;
    }
    ctx2d.restore();
    ctx2d.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx2d.globalAlpha = 1;
    const pad = opt.size * 0.8;
    return [minX - pad, minY - pad, maxX + pad, maxY + pad];
  }

  // ---- drafting primitives -------------------------------------------------
  function line(x0, y0, x1, y1, col, w, alpha, dash) {
    ctx2d.save();
    ctx2d.beginPath();
    ctx2d.strokeStyle = col; ctx2d.lineWidth = w || 1; ctx2d.globalAlpha = alpha === undefined ? 1 : alpha;
    if (dash) ctx2d.setLineDash(dash);
    ctx2d.moveTo(x0, y0); ctx2d.lineTo(x1, y1); ctx2d.stroke();
    ctx2d.restore();
  }
  function arrowHead(x, y, ang, col, size, alpha) {
    ctx2d.save();
    ctx2d.beginPath();
    ctx2d.fillStyle = col; ctx2d.globalAlpha = alpha === undefined ? 1 : alpha;
    const s = size || 6;
    ctx2d.moveTo(x, y);
    ctx2d.lineTo(x - s * Math.cos(ang - 0.32), y - s * Math.sin(ang - 0.32));
    ctx2d.lineTo(x - s * Math.cos(ang + 0.32), y - s * Math.sin(ang + 0.32));
    ctx2d.closePath(); ctx2d.fill();
    ctx2d.restore();
  }
  function circleLetter(x, y, letter, col, r) {
    ctx2d.save();
    ctx2d.beginPath();
    ctx2d.arc(x, y, r, 0, Math.PI * 2);
    ctx2d.fillStyle = halo(); ctx2d.fill();
    ctx2d.lineWidth = 1.75; ctx2d.strokeStyle = col; ctx2d.stroke();
    ctx2d.restore();
    drawText(letter, x, y + 0.5, { size: Math.round(r * 1.15), weight: 700, align: 'center', color: col, halo: 0 });
  }

  // st: {cam, band, t, session, sel, hover, mask, hasSel, isolate, isolateKind, selNeighbours:[idx], fade}
  function render(st) {
    ctx2d.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx2d.clearRect(0, 0, cssW, cssH);
    const cam = st.cam; if (!cam) { lastCount = 0; return; }
    const band = st.band, t = st.t === undefined ? 0 : st.t, session = st.session === undefined ? 65535 : st.session;
    const placer = makePlacer();
    placer.boxes.push([0, 0, safe.l, cssH], [cssW - safe.r, 0, cssW, cssH], [0, 0, cssW, safe.t], [0, cssH - safe.b, cssW, cssH]);
    const placed = new Set();
    const list = [];
    const w2s = (x, y) => cam.worldToScreen(x, y);
    const onScreen = (sx, sy, m) => sx >= -m && sy >= -m && sx <= cssW + m && sy <= cssH + m;
    const phone = cssW <= 599, tablet = cssW <= 1023;
    const capDecl = phone ? 60 : tablet ? 90 : 120;
    const alive = (i) => (i >= atlas.nDecl || S.BRTH[i] <= session);
    const passesIsolate = (i) => {
      if (!st.isolate) return true;
      if (st.isolate === 1) return S.STAT[i] === st.isolateKind;
      if (st.isolate === 2) return S.KIND[i] === st.isolateKind;
      if (st.isolate === 3) return S.REGN[i] === st.isolateKind;
      if (st.isolate === 4) {
        if (!EMPR) return true;
        const role = EMPR[i];
        const mg = role === 1 ? 1 : role === 3 ? 2 : (role === 4 || role === 5 || role === 11) ? 3 : role === 7 ? 4 : 0;
        return mg === st.isolateKind;
      }
      return true;
    };
    const textCol = pal ? pal.css.text : '#ddd', text2 = pal ? pal.css.text2 : '#9a9a9a', text3 = pal ? pal.css.text3 : '#909090';
    const lineCol = pal && pal.css.line ? pal.css.line : text3;

    // ---- always: selection, hover, neighbours
    const pinned = [];
    if (st.sel >= 0) pinned.push({ i: st.sel, kind: 'sel' });
    if (st.hover >= 0 && st.hover !== st.sel) pinned.push({ i: st.hover, kind: 'hover' });
    for (const n of (st.selNeighbours || [])) if (n !== st.sel && n !== st.hover) pinned.push({ i: n, kind: 'nb' });
    for (const p of pinned) {
      const i = p.i; if (i < 0 || i >= atlas.N) continue;
      const [x, y] = nodeXY(i, t); const [sx, sy] = w2s(x, y);
      if (!onScreen(sx, sy, 40)) continue;
      const size = p.kind === 'nb' ? 12 : 13, weight = p.kind === 'nb' ? 400 : 600;
      const text = declText(i, names);
      const w = measure(text, size, weight); const h = size + 4;
      const x0 = sx + 8, y0 = sy - h / 2 - 8;
      if (p.kind !== 'nb' || placer.tryPlace(x0 - 2, y0, x0 + w + 2, y0 + h)) {
        if (p.kind !== 'nb') placer.boxes.push([x0 - 2, y0, x0 + w + 2, y0 + h]);
        drawText(text, x0, y0 + h / 2, { size, weight, color: p.kind === 'nb' ? text2 : (pal ? pal.css.pure : '#ffe9b0') });
        placed.add('d' + i); list.push({ i, text, x: x0, y: y0, kind: p.kind });
      }
    }

    // ---- selection dimension: how far above the bedrock this statement sits
    if (st.sel >= 0 && st.sel < atlas.nDecl && S.DPTH[st.sel] !== NONE_U8) {
      const th = S.POLR[2 * st.sel + 1] / 65535 * TWO_PI;
      const rr = S.POLR[2 * st.sel] / 65535 * R_MAX;
      if (rr > R_CORE * 1.15) {
        const a2 = w2s(...polarXY(R_CORE, th, t));
        const b2 = w2s(...polarXY(rr, th, t));
        if (onScreen(b2[0], b2[1], 80) || onScreen(a2[0], a2[1], 80)) {
          const ang = Math.atan2(b2[1] - a2[1], b2[0] - a2[0]);
          line(a2[0], a2[1], b2[0], b2[1], lineCol, 1, 0.55, [7, 4]);
          if (onScreen(a2[0], a2[1], 20)) arrowHead(a2[0], a2[1], ang + Math.PI, lineCol, 6, 0.7);
          if (onScreen(b2[0], b2[1], 20)) arrowHead(b2[0], b2[1], ang, lineCol, 6, 0.7);
          // The figure goes in the middle of the VISIBLE run of the dimension,
          // not the middle of the line: zoomed in on a deep statement the
          // bedrock end is far off-screen, and a measurement whose figure is
          // off-screen has not been taken as far as the reader is concerned.
          let u0 = -1, u1 = -1;
          for (let k = 0; k <= 24; k++) {
            const u = k / 24;
            const px = a2[0] + (b2[0] - a2[0]) * u, py = a2[1] + (b2[1] - a2[1]) * u;
            if (onScreen(px, py, -28)) { if (u0 < 0) u0 = u; u1 = u; }
          }
          if (u0 >= 0) {
            const um = (u0 + u1) / 2;
            const text = S.DPTH[st.sel] + ' STEPS ABOVE BEDROCK';
            const mx = a2[0] + (b2[0] - a2[0]) * um, my = a2[1] + (b2[1] - a2[1]) * um;
            const nx = -Math.sin(ang), ny = Math.cos(ang);
            const tx = mx + nx * 13, ty = my + ny * 13;
            const w = measure(text, 12, 600, 0.6);
            placer.boxes.push([tx - w / 2 - 4, ty - 9, tx + w / 2 + 4, ty + 9]);
            drawText(text, tx, ty, { size: 12, weight: 600, align: 'center', color: lineCol, tracking: 0.6, alpha: 0.95 });
            list.push({ text, x: tx, y: ty, kind: 'seldim' });
          }
        }
      }
    }

    // ---- an active route (a Book pathway): a glowing polyline file-to-file,
    // numbered at each step. Drawn under the callouts; the route is an explicit
    // reader action, so its badges claim placer space and labels flow around it.
    if (route && route.steps && route.steps.length > 1) {
      const rc = route.color || (pal ? pal.css.pure : '#ffe9b0');
      const pts = route.steps.map((sp) => {
        const x = sp.sun[0] * (1 - t) + sp.strata[0] * t, y = sp.sun[1] * (1 - t) + sp.strata[1] * t;
        return w2s(x, y);
      });
      ctx2d.save();
      for (const pass of [[5, 0.16], [1.8, 0.85]]) {
        if (route.dashed) ctx2d.setLineDash([5, 7]);
        ctx2d.beginPath();
        ctx2d.moveTo(pts[0][0], pts[0][1]);
        for (let k = 1; k < pts.length; k++) {
          const [ax, ay] = pts[k - 1], [bx, by] = pts[k];
          ctx2d.quadraticCurveTo((ax + bx) / 2 + (by - ay) * 0.08, (ay + by) / 2 - (bx - ax) * 0.08, bx, by);
        }
        ctx2d.strokeStyle = rc; ctx2d.globalAlpha = pass[1]; ctx2d.lineWidth = pass[0];
        ctx2d.lineJoin = 'round'; ctx2d.lineCap = 'round';
        ctx2d.stroke();
      }
      ctx2d.restore();
      pts.forEach(([sx, sy], k) => {
        if (!onScreen(sx, sy, 20)) return;
        // the active tour stop reads as "you are here": a larger badge with a
        // halo ring; other badges stay quiet way-markers
        const here = route.active === k;
        const Rb = here ? 13 : 9;
        placer.tryPlace(sx - Rb - 2, sy - Rb - 2, sx + Rb + 2, sy + Rb + 2);
        if (here) { ctx2d.save(); ctx2d.beginPath(); ctx2d.arc(sx, sy, Rb + 4, 0, Math.PI * 2); ctx2d.strokeStyle = rc; ctx2d.globalAlpha = 0.45; ctx2d.lineWidth = 2; ctx2d.stroke(); ctx2d.restore(); }
        const number = route.dashed && route.steps[k].original !== undefined ? route.steps[k].original + 1 : k + 1;
        circleLetter(sx, sy, String(number), rc, Rb);
        list.push({ text: String(number), x: sx, y: sy, kind: here ? 'route-here' : 'route' });
      });
      if (route.label && onScreen(pts[0][0], pts[0][1], 60)) {
        ctx2d.save();
        ctx2d.font = '600 12px ' + FONT;
        ctx2d.fillStyle = rc; ctx2d.globalAlpha = 0.95;
        ctx2d.textAlign = 'left'; ctx2d.textBaseline = 'bottom';
        ctx2d.fillText(route.label, pts[0][0] + 14, pts[0][1] - 12);
        ctx2d.restore();
        list.push({ text: route.label, x: pts[0][0] + 14, y: pts[0][1] - 12, kind: 'route' });
      }
    }

    // ---- detail callouts: circled letters on the landmarks, bent leaders
    if (technical && callouts.length) {
      for (const c of callouts) {
        if (c.idx < 0 || c.idx >= atlas.N) continue;
        if (!alive(c.idx) || !passesIsolate(c.idx)) continue;
        const [x, y] = nodeXY(c.idx, t); const [sx, sy] = w2s(x, y);
        if (!onScreen(sx, sy, 20)) continue;
        // canonical leader: out at 45°, then a short horizontal run into the note
        const dir = sx > cssW / 2 ? -1 : 1;
        const bx = sx + dir * 26, by = sy - 26;
        const cxc = bx + dir * 24, cyc = by;
        const R = 11;
        if (!placer.tryPlace(cxc - R - 4, cyc - R - 4, cxc + R + 4, cyc + R + 4)) continue;
        line(sx + dir * 5, sy - 5, bx, by, lineCol, 1, 0.75);
        line(bx, by, cxc - dir * R, cyc, lineCol, 1, 0.75);
        circleLetter(cxc, cyc, c.letter, pal ? pal.css.pure : '#ffe9b0', R);
        placed.add('d' + c.idx);
        list.push({ i: c.idx, text: c.letter, x: cxc, y: cyc, kind: 'callout' });
      }
    }

    // The frame's lettering and the depth figures go down BEFORE the map's own
    // labels. A reference frame that yields to whatever is near it is not a
    // reference frame, and a dimension figure that comes and goes is not a
    // measurement; both are small and fixed. Continent names have three radii
    // to choose from and are clamped back into the viewport, so they can give
    // way without being lost.
    if (technical) drawFrameText(st, placer, list, t, w2s, onScreen, text3, lineCol);
    if (technical && band !== 2) drawDepthFigures(st, placer, list, t, w2s, onScreen, lineCol, text3);

    if (band === 0) {
      // ---- continents
      const items = [];
      for (let r = 0; r < atlas.R; r++) {
        const rs = regionStats[r];
        if (st.isolate === 3 && st.isolateKind !== r) continue;
        // sun: staggered ring of names outside the populated edge; strata: names sit
        // just above each continent's tallest tower (the skyline reads left→right)
        const edgeS = (rs.rmax || R_MAX * 0.6) + 45;
        const radii = t > 0.5 ? [edgeS + (r % 2 ? 70 : 0), edgeS + (r % 2 ? 0 : 70), edgeS + 140] : [rs.rl, rs.rl2, rs.rl3];
        const cands = radii.map((rr) => { const [x, y] = polarXY(rr, rs.mid, t); return w2s(x, y); });
        items.push({ r, cands, worldRadii: radii, n: rs.n, pct: rs.th ? Math.round(100 * rs.pure / rs.th) : 0 });
      }
      items.sort((a, b) => b.n - a.n);
      const nameSize = phone ? 13 : technical ? 16 : 15, small = 12;
      const nameWeight = technical ? 700 : 600, nameTracking = technical ? 1.5 : 0.25;
      const origin = w2s(0, 0);
      for (const it of items) {
        if (!it.cands.some((c) => onScreen(c[0], c[1], 160))) continue;
        const rs = regionStats[it.r];
        const name = technical ? atlas.regionName(it.r).toUpperCase() : atlas.regionName(it.r);
        // Every authored gloss is 57-88 chars; the old truncate(gloss, 46)
        // ellipsised all 13 of them on screen. Wrap to <=2 lines instead —
        // the drawing should carry its own words in full.
        const glossLines = phone || !technical ? [] : wrapWords(atlas.regionGloss(it.r), 46, 2);
        let stat = it.n + ' · ' + it.pct + '% of theorems kernel-pure';
        // the empirical layer's line: a continent that carries cited data says so; one that only
        // mentions data says that (figures live, words authored, no count baked in)
        if (EMPR) {
          if (rs.meas || rs.inBand || rs.outside) stat = it.n + ' · ' + it.pct + '% kernel-pure · ' + rs.meas + ' cited data · ' + rs.inBand + ' in band · ' + rs.outside + ' outside';
          else if (rs.anch) stat += ' · ' + rs.anch + ' mention a datum';
        }
        if (!technical) stat = it.n.toLocaleString() + ' declarations';
        const col = pal ? pal.css.regionCss[Math.min(12, it.r)] : textCol;

        // Preferred form in the sun: the name curved along its own sector arc,
        // ALL CAPS and tracked — how a map promotes an area feature. The block
        // below is the fallback whenever the arc will not carry the word.
        let curvedBox = null;
        if (t <= 0.5 && !phone) {
          const screenR = it.worldRadii[0] * cam.scale;
          const a2 = advances(name, nameSize, nameWeight, nameTracking);
          const spanNeeded = a2.total / Math.max(screenR, 1);
          // a name may overrun its own sector a little — maps do this, and the
          // alternative is that only the widest continents ever get a curve
          const maxSpan = Math.min(rs.span * 1.3, Math.PI * 0.62);
          if (screenR > 70 && spanNeeded < maxSpan) {
            // probe the arc's box against the placer before committing ink
            const probe = arcBox(origin[0], origin[1], screenR, rs.mid, a2.total, nameSize);
            // Arcs cannot be nudged the way straight blocks are clamped, so an
            // arc that would run under a margin card (legend / notes / title
            // block) is rejected outright and the region falls back to its
            // straight block — which the safe-area clamp CAN move.
            const inSafe = probe[0] >= safe.l && probe[1] >= safe.t && probe[2] <= cssW - safe.r && probe[3] <= cssH - safe.b;
            if (inSafe && onScreen((probe[0] + probe[2]) / 2, (probe[1] + probe[3]) / 2, 200) && placer.tryPlace(probe[0], probe[1], probe[2], probe[3])) {
              curvedBox = drawArcText(name, origin[0], origin[1], screenR, rs.mid, { size: nameSize, weight: nameWeight, tracking: nameTracking, color: col, maxSpan });
              if (curvedBox) {
                placed.add('r' + it.r);
                list.push({ r: it.r, text: name, x: (probe[0] + probe[2]) / 2, y: (probe[1] + probe[3]) / 2, kind: 'region-curved' });
              }
            }
          }
        }

        const w1 = measure(name, nameSize, nameWeight, nameTracking), w3 = measure(stat, small, 400);
        const w2 = glossLines.length ? Math.max.apply(null, glossLines.map((g) => measure(g, small, 400))) : 0;
        if (curvedBox) {
          // the name is on the arc; hang the gloss + count just outside it
          const rOut = it.worldRadii[0] + (nameSize + 12) / Math.max(cam.scale, 1e-4);
          const c2 = w2s(...polarXY(rOut, rs.mid, t));
          const wBlk = Math.max(w2, w3), lines = 1 + glossLines.length;
          const h = lines * (small + 3);
          let x0 = c2[0] - wBlk / 2, y0 = c2[1] - h / 2;
          x0 = Math.max(safe.l + 6, Math.min(cssW - wBlk - safe.r - 6, x0)); y0 = Math.max(safe.t + 4, Math.min(cssH - h - safe.b - 4, y0));
          if (placer.tryPlace(x0 - 6, y0 - 4, x0 + wBlk + 6, y0 + h + 4)) {
            const cx2 = x0 + wBlk / 2;
            let yy = y0 + small / 2;
            for (const gl2 of glossLines) { drawText(gl2, cx2, yy, { size: small, align: 'center', color: text2 }); yy += small + 3; }
            drawText(stat, cx2, yy, { size: small, align: 'center', color: text3 });
            list.push({ r: it.r, text: stat, x: cx2, y: y0, kind: 'region-stat' });
          }
          continue;
        }

        // try: full block at each candidate radius, then 2 lines (no gloss)
        let placedAt = null, withGloss = !phone;
        for (let pass = 0; pass < 2 && !placedAt; pass++) {
          const useGloss = withGloss && pass === 0 && glossLines.length > 0;
          const w = Math.max(w1, useGloss ? w2 : 0, w3), lines = 2 + (useGloss ? glossLines.length : 0), h = nameSize + 4 + (lines - 1) * (small + 3);
          for (const c of it.cands) {
            let x0 = c[0] - w / 2, y0 = c[1] - h / 2;
            x0 = Math.max(safe.l + 6, Math.min(cssW - w - safe.r - 6, x0)); y0 = Math.max(safe.t + 4, Math.min(cssH - h - safe.b - 4, y0));
            if (placer.tryPlace(x0 - 6, y0 - 4, x0 + w + 6, y0 + h + 4)) { placedAt = { x0, y0, w, h, useGloss }; break; }
          }
        }
        if (!placedAt) continue;
        const { x0, y0, w, useGloss } = placedAt;
        const cx = x0 + w / 2;
        drawText(name, cx, y0 + nameSize / 2, { size: nameSize, weight: nameWeight, align: 'center', color: col, tracking: nameTracking });
        let yy = y0 + nameSize + 4 + small / 2;
        if (useGloss) for (const gl2 of glossLines) { drawText(gl2, cx, yy, { size: small, align: 'center', color: text2 }); yy += small + 3; }
        drawText(stat, cx, yy, { size: small, align: 'center', color: text3 });
        placed.add('r' + it.r); list.push({ r: it.r, text: name, x: cx, y: y0, kind: 'region' });
        list.push({ r: it.r, text: stat, x: cx, y: yy, kind: 'region-stat' });   // the block form lists its stat line too
      }

      // bedrock
      const [bx, by] = w2s(...polarXY(0, 0, t));
      if (onScreen(bx, by, 60) && !st.isolate) {
        const text = technical ? 'MATHEMATICAL BEDROCK' : 'Mathematical bedrock';
        const w = measure(text, 12, 700, 1.2);
        const yb = by + (t > 0.5 ? 0 : atlas.world.R_CORE * cam.scale + 14);
        if (placer.tryPlace(bx - w / 2 - 4, yb - 8, bx + w / 2 + 4, yb + 8)) { drawText(text, bx, yb, { size: 12, weight: 700, align: 'center', color: pal ? pal.css.mathlib : '#2aa198', tracking: 1.2 }); list.push({ text, x: bx, y: yb, kind: 'bedrock' }); }
      }
      // top-3 towers (depth >= 27) as landmarks
      let placedTowers = 0;
      for (const i of towers) {
        if (!technical) break;
        if (placedTowers >= 3) break;
        if (!alive(i) || !passesIsolate(i)) continue;
        const [x, y] = nodeXY(i, t); const [sx, sy] = w2s(x, y);
        if (!onScreen(sx, sy, 20)) continue;
        const text = declText(i, names) + ' · ' + S.DPTH[i] + ' steps';
        const w = measure(text, 12, 400);
        const x0 = sx + 6, y0 = sy - 7;
        if (placer.tryPlace(x0 - 2, y0, x0 + w + 2, y0 + 14)) { drawText(text, x0, y0 + 7, { size: 12, color: pal ? pal.css.pure : '#ffe9b0', alpha: 0.9 }); placed.add('d' + i); list.push({ i, text, x: x0, y: y0, kind: 'tower' }); placedTowers++; }
      }
    } else {
      // ---- band 1: modules; band 2: decls (modules faint in band 2 for orientation, capped)
      const grid = band === 1 ? 96 : 72;
      const cellBest = new Map();
      const modLimit = band === 1 ? 40 : 14;
      // modules
      for (let m = 0; m < atlas.M; m++) {
        if (S.MBRT[m] > session) continue;
        if (st.isolate === 3 && S.MREG[m] !== st.isolateKind) continue;
        const [x, y] = polarXY(S.MPOS[2 * m] / 65535 * R_MAX, S.MPOS[2 * m + 1] / 65535 * TWO_PI, t);
        const [sx, sy] = w2s(x, y);
        if (!onScreen(sx, sy, 60)) continue;
        const key = ((sx / grid) | 0) * 100000 + ((sy / grid) | 0);
        const r = modRank[m] + (lastPlaced.has('m' + m) ? 1.5 : 0) + (st.hoverModule === m ? 10 : 0);
        const cur = cellBest.get(key);
        if (!cur || cur.r < r) cellBest.set(key, { m, r, sx, sy });
      }
      const mods = Array.from(cellBest.values()).sort((a, b) => b.r - a.r);
      let nMod = 0;
      const modSize = band === 1 ? 13 : 12;
      for (const c of mods) {
        if (nMod >= modLimit) break;
        const text = moduleText(c.m, names);
        const w = measure(text, modSize, 600);
        const x0 = c.sx - w / 2, y0 = c.sy - modSize / 2 - 2;
        if (!placer.tryPlace(x0 - 3, y0 - 2, x0 + w + 3, y0 + modSize + 4)) continue;
        const col = pal ? pal.css.regionCss[Math.min(12, S.MREG[c.m])] : textCol;
        drawText(text, c.sx, c.sy, { size: modSize, weight: 600, align: 'center', color: col, alpha: band === 1 ? 0.95 : 0.55 });
        placed.add('m' + c.m); list.push({ m: c.m, text, x: x0, y: y0, kind: 'module' }); nMod++;
      }
      // decls: band 1 → landmarks ≤ 12 ; band 2 → grid ≤ cap
      const dGrid = band === 1 ? 140 : 72;
      const dBest = new Map();
      const minRank = band === 1 ? 6 : -1;
      const nodesEnd = band === 2 ? atlas.N : atlas.nDecl;
      const pad = 40 / cam.scale;
      const candidates = spatial ? spatial.query(t, cam.cx - cssW / (2 * cam.scale) - pad, cam.cy - cssH / (2 * cam.scale) - pad,
        cam.cx + cssW / (2 * cam.scale) + pad, cam.cy + cssH / (2 * cam.scale) + pad) : Array.from({ length: nodesEnd }, (_, i) => i);
      candidatesLast = candidates.length;
      for (const i of candidates) {
        if (i >= nodesEnd) continue;
        if (!alive(i) || !passesIsolate(i)) continue;
        if (st.hasSel && st.mask && st.mask[i] === 0) continue;
        let r = rank[i]; if (r < minRank) continue;
        const [x, y] = nodeXY(i, t); const [sx, sy] = w2s(x, y);
        if (!onScreen(sx, sy, 20)) continue;
        if (lastPlaced.has('d' + i)) r += 1.5;
        if (st.hasSel && st.mask && st.mask[i] > 0) r += 4;
        const key = ((sx / dGrid) | 0) * 100000 + ((sy / dGrid) | 0);
        const cur = dBest.get(key);
        if (!cur || cur.r < r || (cur.r === r && i < cur.i)) dBest.set(key, { i, r, sx, sy });
      }
      const decls = Array.from(dBest.values()).sort((a, b) => b.r - a.r);
      const cap = band === 1 ? 12 : capDecl;
      let nD = 0;
      for (const c of decls) {
        if (nD >= cap) break;
        if (placed.has('d' + c.i)) continue;
        const text = declText(c.i, names);
        const w = measure(text, 12, 400);
        const x0 = c.sx + 7, y0 = c.sy - 8;
        if (!placer.tryPlace(x0 - 2, y0, x0 + w + 2, y0 + 16)) continue;
        const bedrock = c.i >= atlas.nDecl;
        drawText(text, x0, c.sy, { size: 12, color: bedrock ? (pal ? pal.css.mathlib : '#2aa198') : textCol, alpha: 0.92 });
        placed.add('d' + c.i); list.push({ i: c.i, text, x: x0, y: y0, kind: 'decl' }); nD++;
      }
    }

    lastPlaced = placed; lastCount = list.length; lastList = list;
  }

  // Depth figures: the dimension line's break carries the measure. When the GL
  // frame has no dimension geometry (no rings at all) fall back to the plain
  // 12-o'clock ring tick so the depth scale is never unlabelled.
  function drawDepthFigures(st, placer, list, t, w2s, onScreen, lineCol, text3) {
    const dims = frame && frame.dimensions ? frame.dimensions : [];
    if (dims.length) {
      for (const d of dims) {
        const p = w2s(...polarXY(d.gap.rMid, d.theta, t));
        if (!onScreen(p[0], p[1], 30)) continue;
        const w = measure(d.text, 12, 600, 0.8);
        if (!placer.tryPlace(p[0] - w / 2 - 5, p[1] - 9, p[0] + w / 2 + 5, p[1] + 9)) continue;
        drawText(d.text, p[0], p[1], { size: 12, weight: 600, align: 'center', color: lineCol, tracking: 0.8, alpha: 0.95 });
        list.push({ text: d.text, x: p[0], y: p[1], kind: 'dim' });
      }
      return;
    }
    for (const g of ringGrid) {
      const [x, y] = polarXY(g.r, -Math.PI / 2, t);
      let [sx, sy] = w2s(x, y);
      if (t > 0.5) { sx = 12; sy = w2s(0, -g.r)[1]; }
      if (!onScreen(sx, sy, 0)) continue;
      const text = g.depth + ' steps';
      const w = measure(text, 12, 400);
      const x0 = t > 0.5 ? sx : sx + 6, y0 = sy - 8;
      if (placer.tryPlace(x0 - 2, y0 - 2, x0 + w + 2, y0 + 14)) { drawText(text, x0, y0 + 6, { size: 12, color: text3, alpha: 0.85 }); list.push({ text, x: x0, y: y0, kind: 'tick' }); }
    }
  }

  // Zone letters, band numbers, and the SECTION A–A marks live on the frame,
  // outside the drawing proper, and are drawn last so nothing on the map has to
  // give way to them.
  function drawFrameText(st, placer, list, t, w2s, onScreen, text3, lineCol) {
    if (!frame) return;
    const k = t <= 0 ? 0 : t >= 1 ? 1 : t * t * (3 - 2 * t);
    const mix = (a, b) => [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k];
    for (const s of frame.sectors || []) {
      const w = measure(s.slug, 11, 700, 1.6);
      const cands = (s.radii || [0]).map((rr, i) => w2s(...mix([rr * Math.cos(s.mid), rr * Math.sin(s.mid)], i ? (s.strataAlt || s.strata) : s.strata)));
      for (const p of cands) {
        if (!onScreen(p[0], p[1], 10)) continue;
        if (!placer.tryPlace(p[0] - w / 2 - 4, p[1] - 8, p[0] + w / 2 + 4, p[1] + 8)) continue;
        drawText(s.slug, p[0], p[1], { size: 11, weight: 700, align: 'center', color: text3, tracking: 1.6, alpha: 0.9 });
        list.push({ text: s.slug, x: p[0], y: p[1], kind: 'zone' });
        break;
      }
    }
    const F = frame.F || atlas.world.R_MAX * 1.06;
    for (const b of frame.bands || []) {
      const sunP = [-F * 0.982, -b.rMid], strP = [-atlas.world.R_MAX * 1.017, -b.rMid];
      const p = w2s(...mix(sunP, strP));
      if (!onScreen(p[0], p[1], 8)) continue;
      const text = String(b.band);
      const w = measure(text, 11, 700);
      if (!placer.tryPlace(p[0] - w / 2 - 4, p[1] - 8, p[0] + w / 2 + 4, p[1] + 8)) continue;
      drawText(text, p[0], p[1], { size: 11, weight: 700, align: 'center', color: text3, alpha: 0.85 });
      list.push({ text, x: p[0], y: p[1], kind: 'band' });
    }
    if (t < 0.5) {
      for (const m of frame.cutMarks || []) {
        const p = w2s(m.sun[0], m.sun[1]);
        if (!onScreen(p[0], p[1], 10)) continue;
        if (!placer.tryPlace(p[0] - 9, p[1] - 9, p[0] + 9, p[1] + 9)) continue;
        drawText(m.text, p[0], p[1], { size: 13, weight: 700, align: 'center', color: lineCol, tracking: 1 });
        list.push({ text: m.text, x: p[0], y: p[1], kind: 'cut' });
      }
    } else {
      // the cross-section IS the section: name it the way a drawing would
      const text = 'SECTION A–A — DEPTH ELEVATION';
      const w = measure(text, 12, 700, 1.4);
      const x = cssW / 2, y = 22;
      if (placer.tryPlace(x - w / 2 - 6, y - 10, x + w / 2 + 6, y + 10)) {
        drawText(text, x, y, { size: 12, weight: 700, align: 'center', color: lineCol, tracking: 1.4, alpha: 0.95 });
        list.push({ text, x, y, kind: 'section' });
      }
    }
  }

  // AABB of a would-be arc label, without drawing it.
  function arcBox(cx, cy, radius, midAngle, total, size) {
    const span = total / radius;
    let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
    for (let i = 0; i <= 8; i++) {
      const a = midAngle - span / 2 + (span * i) / 8;
      const x = cx + radius * Math.cos(a), y = cy + radius * Math.sin(a);
      if (x < minX) minX = x; if (x > maxX) maxX = x;
      if (y < minY) minY = y; if (y > maxY) maxY = y;
    }
    const pad = size * 0.9;
    return [minX - pad, minY - pad, maxX + pad, maxY + pad];
  }

  return {
    render, resize,
    count: () => lastCount,
    list: () => lastList,
    kinds() { const out = {}; for (const l of lastList) out[l.kind || 'other'] = (out[l.kind || 'other'] || 0) + 1; return out; },
    setNames(mode) { names = mode === 'lean' ? 'lean' : 'plain'; },
    setPalette(p) { pal = p; advCache.clear(); },
    setRings(g) { ringGrid = g || []; },
    setFrame(f) { frame = f || null; },
    setCallouts(list) { callouts = Array.isArray(list) ? list : []; },
    setRoute(r2) { route = r2 || null; },
    setTechnical(on) { technical = !!on; },
    clearMetrics() { measureCache.clear(); advCache.clear(); },
    candidates: () => candidatesLast,
    setStage(name) { stage = name === 'blueprint' ? 'blueprint' : 'galaxy'; },
    setSafeArea(s2) { safe = { l: s2.l || 6, t: s2.t || 6, r: s2.r || 6, b: s2.b || 6 }; },
    safeArea: () => safe,
    getStage: () => stage,
    setModuleLabels(map) { for (const [k, v] of map) moduleLabels.set(k, v); },
    setPositions(p) { pos = p; spatial = p ? createSpatialIndex(p, atlas.N) : null; },
    rank, regionStats,
    declText, moduleText,
  };
}
