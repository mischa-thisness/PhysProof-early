// Proof Atlas — the band-dot picture: the proved band as a wash, the datum as a
// bead with ±σ whiskers. A port of the SPA's vzBandDotSvg (client-app.js) in the
// atlas's own tokens, built as DOM (no innerHTML). One glance answers "does the
// measurement sit inside what we proved?" — the defining picture of a
// validation statement. Pure: no counts, and the bead takes only the colour the
// caller hands it (the verdict is the caller's to know, never inferred here).
//
// Numbers arrive as the pipeline's exact Fraction strings ("121/50") or plain
// decimals; fracToNum turns either into a float for drawing only — the exact
// text is what the inspect panel prints.
const NS = 'http://www.w3.org/2000/svg';

export function fracToNum(s) {
  if (s === null || s === undefined) return null;
  if (typeof s === 'number') return Number.isFinite(s) ? s : null;
  const t = String(s).trim();
  if (!t) return null;
  const m = t.match(/^(-?\d+(?:\.\d+)?(?:e[+-]?\d+)?)\s*\/\s*(\d+(?:\.\d+)?(?:e[+-]?\d+)?)$/i);
  if (m) { const d = +m[2]; return d ? +m[1] / d : null; }
  const v = +t;
  return Number.isFinite(v) ? v : null;
}

// vzFmtNum's rule: 3 significant figures, exponent form outside [1e-3, 1e5)
export function fmtNum(x) {
  if (x === 0) return '0';
  if (x === null || x === undefined || !Number.isFinite(x)) return '?';
  const a = Math.abs(x);
  if (a < 1e-3 || a >= 1e5) return x.toExponential(1).replace('e+', 'e');
  return String(+x.toPrecision(3));
}

// value ± σ with the value's digits set by σ (two significant figures of σ), the physicist's habit
export function fmtMeasure(v, u) {
  if (v === null || v === undefined) return '?';
  if (!(u > 0)) return fmtNum(v);
  const digits = Math.max(0, Math.min(12, 1 - Math.floor(Math.log10(u))));
  const av = Math.abs(v);
  if (av > 0 && (av < 1e-3 || av >= 1e6)) return fmtNum(v) + ' ± ' + fmtNum(u);
  return v.toFixed(digits) + ' ± ' + u.toFixed(digits);
}

function mk(tag, attrs) { const e = document.createElementNS(NS, tag); for (const k in attrs) e.setAttribute(k, String(attrs[k])); return e; }

// o = { lo, hi, openLo, openHi, val, sigma, color, wash, ink, title, w, h }  (numbers, colours as CSS strings)
export function bandDotSvg(o) {
  const W = o.w || 320, H = o.h || 34;
  const padL = 8, padR = 8, plotW = W - padL - padR;
  const val = o.val, sg = o.sigma > 0 ? o.sigma : 0;
  let lo = o.lo, hi = o.hi;
  const openHi = !!o.openHi || hi === null || hi === undefined || !Number.isFinite(hi);
  const openLo = !!o.openLo || lo === null || lo === undefined || !Number.isFinite(lo);
  if (val === null || val === undefined || !Number.isFinite(val)) return null;
  if (openLo && openHi) { lo = val - Math.max(sg * 4, Math.abs(val) * 0.5, 1e-12); hi = val + Math.max(sg * 4, Math.abs(val) * 0.5, 1e-12); }
  else if (openHi) { const span = Math.max(Math.abs(val - lo), Math.abs(val) * 0.5, sg * 4, 1e-12); hi = Math.max(val + sg, lo) + span * 0.6; }
  else if (openLo) { const span = Math.max(Math.abs(hi - val), Math.abs(val) * 0.5, sg * 4, 1e-12); lo = Math.min(val - sg, hi) - span * 0.6; }
  let dlo = Math.min(lo, val - sg), dhi = Math.max(hi, val + sg);
  let span = dhi - dlo;
  if (!(span > 0)) { span = Math.abs(val) > 0 ? Math.abs(val) * 0.2 : 1; dlo -= span / 2; dhi += span / 2; }
  const pad = span * 0.07; dlo -= pad; dhi += pad; span = dhi - dlo;
  const X = (v) => padL + ((v - dlo) / span) * plotW;
  const cy = 17;
  const col = o.color || 'currentColor', wash = o.wash || 'rgba(94,211,234,0.18)', washLine = o.washLine || 'rgba(94,211,234,0.45)', dim = o.ink || 'rgba(160,160,160,0.8)';
  const svg = mk('svg', { class: 'a-bd', viewBox: '0 0 ' + W + ' ' + H, role: 'img' });
  if (o.title) { const t = mk('title', {}); t.textContent = o.title; svg.appendChild(t); }
  svg.appendChild(mk('line', { x1: padL, y1: cy, x2: W - padR, y2: cy, stroke: dim, 'stroke-width': 1, opacity: 0.6 }));
  const bx1 = openLo ? padL : X(lo), bx2 = openHi ? (W - padR) : X(hi);
  svg.appendChild(mk('rect', { x: bx1.toFixed(1), y: 8, width: Math.max(2, bx2 - bx1).toFixed(1), height: 18, rx: 3, fill: wash, stroke: washLine, 'stroke-width': 1 }));
  if (openHi) { const t = mk('text', { x: W - padR - 2, y: cy + 3, 'text-anchor': 'end', 'font-size': 9, fill: washLine }); t.textContent = '∞'; svg.appendChild(t); }
  if (openLo) { const t = mk('text', { x: padL + 2, y: cy + 3, 'text-anchor': 'start', 'font-size': 9, fill: washLine }); t.textContent = '-∞'; svg.appendChild(t); }
  const wx1 = X(val - sg), wx2 = X(val + sg);
  if (sg > 0 && (wx2 - wx1) > 1.5) {
    svg.appendChild(mk('line', { x1: wx1.toFixed(1), y1: cy, x2: wx2.toFixed(1), y2: cy, stroke: col, 'stroke-width': 2 }));
    svg.appendChild(mk('line', { x1: wx1.toFixed(1), y1: cy - 3, x2: wx1.toFixed(1), y2: cy + 3, stroke: col, 'stroke-width': 1 }));
    svg.appendChild(mk('line', { x1: wx2.toFixed(1), y1: cy - 3, x2: wx2.toFixed(1), y2: cy + 3, stroke: col, 'stroke-width': 1 }));
  }
  svg.appendChild(mk('circle', { cx: X(val).toFixed(1), cy, r: 4.5, fill: col, stroke: o.ground || 'rgba(0,0,0,0.6)', 'stroke-width': 2 }));
  if (!openLo) { const loLabX = Math.max(padL + 2, Math.min(bx1, W - 30)); const t = mk('text', { x: loLabX.toFixed(1), y: H - 1, 'text-anchor': 'middle', 'font-size': 8, fill: dim }); t.textContent = fmtNum(lo); svg.appendChild(t); }
  if (!openHi) { const hiLabX = Math.min(W - padR - 2, Math.max(bx2, 30)); const t = mk('text', { x: hiLabX.toFixed(1), y: H - 1, 'text-anchor': 'middle', 'font-size': 8, fill: dim }); t.textContent = fmtNum(hi); svg.appendChild(t); }
  return svg;
}
