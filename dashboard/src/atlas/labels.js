// Proof Atlas — Canvas2D label overlay.
//
// Band 0: continent names (uppercase, tracked) + gloss + "n · x% of theorems kernel-pure"
// (computed client-side from STAT), plus the bedrock label and depth-ring
// ticks. Band 1: module labels through a 96 px screen grid (≤ 40) + ≤ 12
// landmark declarations. Band 2: declaration labels through a 72 px grid
// (≤ 120; 90 on tablets, 60 on phones). Hover / selection / selection
// neighbours always. Rank
//   R = 2·log2(1+fanIn) + 6·milestone + 8·capstone + 5·openSorry + 3·axiom + 1·(depth ≥ 27)
// with a hysteresis bonus for labels placed last frame; min 12 px; halo;
// JetBrains Mono. Text mode: 'plain' (short humanised) | 'lean' (full names).
import { STATUS, KIND, FLAG, NONE_U8, NONE_U16 } from './data/format.js';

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
  const R_MAX = atlas.world.R_MAX, TWO_PI = Math.PI * 2;

  // ---- per-region stats (once)
  const regionStats = [];
  for (let r = 0; r < atlas.R; r++) regionStats.push({ n: 0, pure: 0, rsum: 0, a0: S.RANG[2 * r], a1: S.RANG[2 * r + 1] });
  for (let i = 0; i < atlas.nDecl; i++) {
    const r = S.REGN[i]; if (r === NONE_U8 || r >= atlas.R) continue;
    const st = regionStats[r]; st.n++;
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
    const edge = Math.min(R_MAX * 1.02, (st.rmax || R_MAX * 0.6) + 70);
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

  function drawText(text, x, y, opt) {
    ctx2d.font = (opt.weight || 400) + ' ' + opt.size + 'px ' + FONT;
    ctx2d.textAlign = opt.align || 'left';
    ctx2d.textBaseline = opt.baseline || 'middle';
    if (opt.tracking) { try { ctx2d.letterSpacing = opt.tracking + 'px'; } catch (e) { /* older engines */ } } else { try { ctx2d.letterSpacing = '0px'; } catch (e) { /* ignore */ } }
    ctx2d.lineWidth = opt.halo === undefined ? 3 : opt.halo;
    ctx2d.lineJoin = 'round';
    ctx2d.strokeStyle = 'rgba(13,13,13,0.85)';
    ctx2d.globalAlpha = opt.alpha === undefined ? 1 : opt.alpha;
    if (ctx2d.lineWidth > 0) ctx2d.strokeText(text, x, y);
    ctx2d.fillStyle = opt.color || (pal ? pal.css.text : '#ddd');
    ctx2d.fillText(text, x, y);
    ctx2d.globalAlpha = 1;
    return ctx2d.measureText(text).width;
  }
  function measure(text, size, weight, tracking) {
    ctx2d.font = (weight || 400) + ' ' + size + 'px ' + FONT;
    try { ctx2d.letterSpacing = (tracking || 0) + 'px'; } catch (e) { /* ignore */ }
    return ctx2d.measureText(text).width;
  }

  // st: {cam, band, t, session, sel, hover, mask, hasSel, isolate, isolateKind, selNeighbours:[idx], fade}
  function render(st) {
    resize();
    ctx2d.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx2d.clearRect(0, 0, cssW, cssH);
    const cam = st.cam; if (!cam) { lastCount = 0; return; }
    const band = st.band, t = st.t === undefined ? 0 : st.t, session = st.session === undefined ? 65535 : st.session;
    const placer = makePlacer();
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
      return true;
    };
    const textCol = pal ? pal.css.text : '#ddd', text2 = pal ? pal.css.text2 : '#9a9a9a', text3 = pal ? pal.css.text3 : '#909090';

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
        placed.add('d' + i); list.push({ i, text, x: x0, y: y0 });
      }
    }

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
        items.push({ r, cands, n: rs.n, pct: rs.th ? Math.round(100 * rs.pure / rs.th) : 0 });
      }
      items.sort((a, b) => b.n - a.n);
      const nameSize = phone ? 13 : 16, small = 12;
      for (const it of items) {
        if (!it.cands.some((c) => onScreen(c[0], c[1], 160))) continue;
        const name = atlas.regionName(it.r).toUpperCase();
        const gloss = truncate(atlas.regionGloss(it.r), 46);
        const stat = it.n + ' · ' + it.pct + '% of theorems kernel-pure';
        const w1 = measure(name, nameSize, 700, 1.5), w2 = phone ? 0 : measure(gloss, small, 400), w3 = measure(stat, small, 400);
        // try: 3 lines at each candidate radius, then 2 lines (no gloss)
        let placedAt = null, withGloss = !phone;
        for (let pass = 0; pass < 2 && !placedAt; pass++) {
          const useGloss = withGloss && pass === 0;
          const w = Math.max(w1, useGloss ? w2 : 0, w3), lines = useGloss ? 3 : 2, h = nameSize + 4 + (lines - 1) * (small + 3);
          for (const c of it.cands) {
            let x0 = c[0] - w / 2, y0 = c[1] - h / 2;
            x0 = Math.max(6, Math.min(cssW - w - 6, x0)); y0 = Math.max(6, Math.min(cssH - h - 6, y0));
            if (placer.tryPlace(x0 - 6, y0 - 4, x0 + w + 6, y0 + h + 4)) { placedAt = { x0, y0, w, h, useGloss }; break; }
          }
        }
        if (!placedAt) continue;
        const { x0, y0, w, useGloss } = placedAt;
        const cx = x0 + w / 2;
        const col = pal ? pal.css.regionCss[Math.min(12, it.r)] : textCol;
        drawText(name, cx, y0 + nameSize / 2, { size: nameSize, weight: 700, align: 'center', color: col, tracking: 1.5 });
        let yy = y0 + nameSize + 4 + small / 2;
        if (useGloss) { drawText(gloss, cx, yy, { size: small, align: 'center', color: text2 }); yy += small + 3; }
        drawText(stat, cx, yy, { size: small, align: 'center', color: text3 });
        placed.add('r' + it.r); list.push({ r: it.r, text: name, x: cx, y: y0 });
      }
      // ---- ring ticks (after the continents so names win)
    if (ringGrid.length) {
      for (const g of ringGrid) {
        const [x, y] = polarXY(g.r, -Math.PI / 2, t);
        let [sx, sy] = w2s(x, y);
        if (t > 0.5) { sx = 12; sy = w2s(0, -g.r)[1]; }
        if (!onScreen(sx, sy, 0)) continue;
        const text = g.depth + ' steps';
        const w = measure(text, 12, 400);
        const x0 = t > 0.5 ? sx : sx + 6, y0 = sy - 8;
        if (placer.tryPlace(x0 - 2, y0 - 2, x0 + w + 2, y0 + 14)) { drawText(text, x0, y0 + 6, { size: 12, color: text3, alpha: 0.85 }); list.push({ text, x: x0, y: y0 }); }
      }
    }

      // bedrock
      const [bx, by] = w2s(...polarXY(0, 0, t));
      if (onScreen(bx, by, 60) && !st.isolate) {
        const text = 'MATHEMATICAL BEDROCK';
        const w = measure(text, 12, 700, 1.2);
        const yb = by + (t > 0.5 ? 0 : atlas.world.R_CORE * cam.scale + 14);
        if (placer.tryPlace(bx - w / 2 - 4, yb - 8, bx + w / 2 + 4, yb + 8)) { drawText(text, bx, yb, { size: 12, weight: 700, align: 'center', color: pal ? pal.css.mathlib : '#2aa198', tracking: 1.2 }); list.push({ text, x: bx, y: yb }); }
      }
      // top-3 towers (depth >= 27) as landmarks
      const towers = [];
      for (let i = 0; i < atlas.nDecl; i++) { const d = S.DPTH[i]; if (d !== NONE_U8 && d >= 27 && alive(i) && passesIsolate(i)) towers.push(i); }
      towers.sort((a, b) => S.DPTH[b] - S.DPTH[a] || S.FANI[b] - S.FANI[a]);
      let placedTowers = 0;
      for (const i of towers) {
        if (placedTowers >= 3) break;
        const [x, y] = nodeXY(i, t); const [sx, sy] = w2s(x, y);
        if (!onScreen(sx, sy, 20)) continue;
        const text = declText(i, names) + ' · ' + S.DPTH[i] + ' steps';
        const w = measure(text, 12, 400);
        const x0 = sx + 6, y0 = sy - 7;
        if (placer.tryPlace(x0 - 2, y0, x0 + w + 2, y0 + 14)) { drawText(text, x0, y0 + 7, { size: 12, color: pal ? pal.css.pure : '#ffe9b0', alpha: 0.9 }); placed.add('d' + i); list.push({ i, text, x: x0, y: y0 }); placedTowers++; }
      }
    } else {
      if (band === 1) {
        for (const g of ringGrid) {
          const [x, y] = polarXY(g.r, -Math.PI / 2, t);
          let [sx, sy] = w2s(x, y);
          if (t > 0.5) { sx = 12; sy = w2s(0, -g.r)[1]; }
          if (!onScreen(sx, sy, 0)) continue;
          const text = g.depth + ' steps';
          const w = measure(text, 12, 400);
          const x0 = t > 0.5 ? sx : sx + 6, y0 = sy - 8;
          if (placer.tryPlace(x0 - 2, y0 - 2, x0 + w + 2, y0 + 14)) { drawText(text, x0, y0 + 6, { size: 12, color: text3, alpha: 0.85 }); list.push({ text, x: x0, y: y0 }); }
        }
      }
      // ---- band 1: modules; band 2: decls (modules faint in band 2 for orientation, capped)
      const grid = band === 1 ? 96 : 72;
      const cellBest = new Map();
      const modLimit = band === 1 ? 40 : 14;
      // modules
      const modCandidates = [];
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
        void modCandidates;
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
        placed.add('m' + c.m); list.push({ m: c.m, text, x: x0, y: y0 }); nMod++;
      }
      // decls: band 1 → landmarks ≤ 12 ; band 2 → grid ≤ cap
      const dGrid = band === 1 ? 140 : 72;
      const dBest = new Map();
      const minRank = band === 1 ? 6 : -1;
      const nodesEnd = band === 2 ? atlas.N : atlas.nDecl;
      for (let i = 0; i < nodesEnd; i++) {
        if (!alive(i) || !passesIsolate(i)) continue;
        if (st.hasSel && st.mask && st.mask[i] === 0) continue;
        let r = rank[i]; if (r < minRank) continue;
        const [x, y] = nodeXY(i, t); const [sx, sy] = w2s(x, y);
        if (!onScreen(sx, sy, 20)) continue;
        if (lastPlaced.has('d' + i)) r += 1.5;
        if (st.hasSel && st.mask && st.mask[i] > 0) r += 4;
        const key = ((sx / dGrid) | 0) * 100000 + ((sy / dGrid) | 0);
        const cur = dBest.get(key);
        if (!cur || cur.r < r) dBest.set(key, { i, r, sx, sy });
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
        placed.add('d' + c.i); list.push({ i: c.i, text, x: x0, y: y0 }); nD++;
      }
    }
    lastPlaced = placed; lastCount = list.length; lastList = list;
  }

  return {
    render, resize,
    count: () => lastCount,
    list: () => lastList,
    setNames(mode) { names = mode === 'lean' ? 'lean' : 'plain'; },
    setPalette(p) { pal = p; },
    setRings(g) { ringGrid = g || []; },
    setModuleLabels(map) { for (const [k, v] of map) moduleLabels.set(k, v); },
    setPositions(p) { pos = p; },
    rank, regionStats,
    declText, moduleText,
  };
}
