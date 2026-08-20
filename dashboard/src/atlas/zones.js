// Proof Atlas — the zone grid (a drawing's reference frame).
//
// Every engineering drawing can be cited by zone: a letter from the frame's
// horizontal run and a number from its vertical run, so "see zone C4" is a
// complete address. The atlas is polar, so the two runs are angle and radius:
//
//   SECTOR — the continent the angle falls in, named by its region SLUG
//            uppercased (OPERATORS, QFT, GEOMETRY …). Angles outside every
//            sector — there are none in a full-circle partition, but the
//            arithmetic must survive a gap — fall back to the nearest.
//   BAND   — which depth ring the radius sits in. Band 0 is the bedrock core
//            (inside RING[0]); band k is the k-th ring outward, 1-based, so a
//            band number reads as "how many labelled rings out".
//
// A zone string is "<SECTOR>/<band>", e.g. "QFT/4". zoneOf(r, theta) names the
// zone a world point sits in; zoneCentre(zone) returns the camera target that
// frames it, which is what ?zone= deep-links to.
//
// Pure geometry over the parsed atlas — no DOM, no GL.
import { NONE_U8 } from './data/format.js';

const TWO_PI = Math.PI * 2;
function norm(a) { a = a % TWO_PI; return a < 0 ? a + TWO_PI : a; }

export function createZones(atlas) {
  const S = atlas.S;
  const R = atlas.R;
  const R_MAX = atlas.world.R_MAX;
  const ring = atlas.ring || [];

  // ---- sectors: [start, end) per region, plus the display slug
  const sectors = [];
  for (let r = 0; r < R; r++) {
    const a0 = norm(S.RANG[2 * r]);
    let a1 = norm(S.RANG[2 * r + 1]);
    if (a1 <= a0) a1 += TWO_PI;
    const slug = String(atlas.regionSlug(r) || ('R' + r)).toUpperCase().replace(/[^A-Z0-9-]/g, '');
    sectors.push({ r, a0, a1, mid: (a0 + a1) / 2, slug: slug || ('R' + r), name: atlas.regionName(r) });
  }
  const bySlug = new Map();
  for (const s of sectors) bySlug.set(s.slug, s);

  // ---- bands: the labelled ring radii, ascending. RING[d] is the inner radius
  // of depth d; the grid the drawing actually rules is the same set labels.js
  // captions, so bands and dimension figures agree by construction.
  let bandR = [];
  if (ring.length > 1) {
    const depths = [];
    const step = Math.max(1, Math.round((ring.length - 2) / 6));
    for (let d = step; d < ring.length - 1; d += step) depths.push(d);
    bandR = depths.map((d) => ({ depth: d, r: ring[d] }));
  }
  if (!bandR.length) bandR = [{ depth: 1, r: R_MAX * 0.5 }];
  const coreR = atlas.world.R_CORE || 90;

  // sectorAt(theta) — the sector whose [a0,a1) contains theta.
  function sectorAt(theta) {
    const th = norm(theta);
    for (const s of sectors) {
      if ((th >= s.a0 && th < s.a1) || (th + TWO_PI >= s.a0 && th + TWO_PI < s.a1)) return s;
    }
    // no sector claims it: nearest by angular distance to the mid
    let best = sectors[0], bd = 1e9;
    for (const s of sectors) {
      let d = Math.abs(norm(th - s.mid)); if (d > Math.PI) d = TWO_PI - d;
      if (d < bd) { bd = d; best = s; }
    }
    return best || null;
  }

  // bandAt(r) — 0 inside the bedrock core, else the 1-based ring index.
  function bandAt(r) {
    if (r <= coreR) return 0;
    let k = 1;
    for (let i = 0; i < bandR.length; i++) { if (r >= bandR[i].r) k = i + 2; }
    return Math.min(k, bandR.length + 1);
  }

  // The public naming function: a world point → "<SECTOR>/<band>".
  // Inside the bedrock core the angle carries no meaning — every continent
  // meets there — so the core is its own zone rather than an arbitrary sector.
  function zoneOf(r, theta) {
    if (r <= coreR) return 'BEDROCK/0';
    const s = sectorAt(theta);
    if (!s) return null;
    return s.slug + '/' + bandAt(r);
  }
  // Cartesian convenience (the camera centre is x/y, not polar).
  function zoneOfXY(x, y) { return zoneOf(Math.hypot(x, y), Math.atan2(y, x)); }

  const BEDROCK_SECTOR = { r: -1, a0: 0, a1: TWO_PI, mid: 0, slug: 'BEDROCK', name: 'Mathematical Bedrock' };
  function parse(zone) {
    if (!zone) return null;
    const m = String(zone).toUpperCase().match(/^([A-Z0-9-]{1,24})\/(\d{1,2})$/);
    if (!m) return null;
    if (m[1] === 'BEDROCK') return { sector: BEDROCK_SECTOR, band: 0 };
    const s = bySlug.get(m[1]);
    if (!s) return null;
    return { sector: s, band: Math.min(parseInt(m[2], 10), bandR.length + 1) };
  }

  // zoneCentre(zone) → {cx, cy, scale} framing that zone in the sun layout.
  // Undefined zones return null so the caller can ignore a stale deep link.
  function zoneCentre(zone, viewport) {
    const z = parse(zone);
    if (!z) return null;
    const b = z.band;
    const rIn = b === 0 ? 0 : (b === 1 ? coreR : bandR[Math.min(bandR.length - 1, b - 2)].r);
    const rOut = b === 0 ? coreR : (b - 1 < bandR.length ? bandR[b - 1].r : R_MAX);
    const rm = b === 0 ? 0 : (rIn + rOut) / 2;
    const cx = rm * Math.cos(z.sector.mid), cy = rm * Math.sin(z.sector.mid);
    // frame the whole cell: its radial thickness and its arc width
    const spanR = Math.max(60, rOut - rIn);
    const spanA = Math.max(60, (z.sector.a1 - z.sector.a0) * Math.max(rm, 60));
    const w = (viewport && viewport.width) || 1200, h = (viewport && viewport.height) || 800;
    const scale = Math.min(w / (spanA * 1.35), h / (spanR * 1.35));
    return { cx, cy, scale: Math.max(0.08, Math.min(20, scale)), sector: z.sector, band: b, rIn, rOut };
  }

  // The seam angles the neatline ticks and the zone letters are drawn at.
  function seams() { return sectors.map((s) => s.a0); }

  // Where a decl sits, for the inspect/title-block readouts.
  function zoneOfNode(i) {
    if (i < 0 || i >= atlas.N) return null;
    const p = atlas.polar(i);
    if (i >= atlas.nDecl || S.REGN[i] === NONE_U8) return 'BEDROCK/0';
    return zoneOf(p[0], p[1]);
  }

  return { sectors, bands: bandR, coreR, zoneOf, zoneOfXY, zoneOfNode, zoneCentre, parse, seams, sectorAt, bandAt };
}
