// Proof Atlas — the persistent margin: the chrome that stops being a popover.
//
// A map's marginalia and an engineering drawing's title block do the same job:
// they let a reader who arrives cold know what they are looking at, at what
// scale, revised when, and by what conventions — without asking. Everything
// here is on the drawing by default rather than behind a button.
//
// Four pieces, all inside #atlas-margin:
//   TITLE BLOCK (bottom right) — the drawing's identity and live state:
//     drawing number (the atlas content hash), scale expressed in the only
//     unit this drawing has (one step of reasoning), which sheet/lens, which
//     band, which stage, when it was built, which session it is revised to,
//     which zone the camera is centred on, and how many statements are on the
//     frontier. Every value is read live — none of it is authored copy.
//   GENERAL NOTES (left rail) — six numbered notes that state the drawing's
//     conventions (a seventh when the atlas carries experimental data), plus
//     the DO NOT SCALE stamp. Authored, count-free: notes say how to read the
//     drawing, never what it currently contains.
//   REVISION TABLE (upper right) — the last sessions, newest first, from
//     manifest.revisions when the pipeline supplies it. Absent → hidden.
//   LOCATOR (inside the title block) — the whole sun with the continent seams
//     and a rectangle showing where the viewport is. Click to jump.
//
// Count-free discipline: the only numbers in this file's authored strings are
// the note numbers 1-7. Everything else arrives from the manifest or is
// measured from the live camera.
//
// The empirical layer (s888) adds one live row — MARGIN, the median approach
// margin of the scored predictions in decades (the honest headline is the
// distribution of margins, never a pass count), or REACH while a cited datum
// is selected — and note 7 (how the interior marks read). Both exist only
// when atlas.hasEmpirical.
import { createZones } from '../zones.js';
import { gloss } from './gloss.js';

// The six notes. Each says how to read the drawing — a convention, not a
// measurement — so none of them goes stale when the library grows.
export const GENERAL_NOTES = [
  'Radius is steps of reasoning above the Mathlib bedrock at the centre.',
  'Angle groups statements into continents of related physics.',
  'Colour is how honestly a statement was earned — see the legend.',
  'Size is how many other statements lean on it, never importance.',
  'Rings are measured depth: the figures are dimensions, not decoration.',
  'Uncensused declarations are not matched to the axiom census; their proof dependencies lack census evidence.',
];
export const NOTE_EMPIRICAL = 'Interior marks are how a statement touches the world — a reticle is a cited datum, a band-dot a prediction proved inside its band, a bead beyond the band a proved miss, two slits a derived cross-reference.';
export const DO_NOT_SCALE = 'DO NOT SCALE AREA — DENSITY IS LAYOUT, NOT EVIDENCE';

const BAND_NAME = ['CONTINENTS', 'FILES', 'STATEMENTS'];
const LENS_NAME = { purity: 'HONESTY', kind: 'KIND', region: 'CONTINENT', age: 'AGE', frontier: 'FRONTIER', empirical: 'EMPIRICAL' };

export function createMargin(els, atlas, opts) {
  opts = opts || {};
  const app = opts.app || {};
  const manifest = atlas.manifest || {};
  const zones = createZones(atlas);
  const validation = atlas.hasEmpirical ? atlas.validation : null;
  let camera = null, frontierN = 0, lastZone = '', throttle = 0, pending = false, reachN = null;
  const state = { band: 0, lens: 'purity', stage: 'galaxy', layout: 'sun', session: null };

  // ---------------------------------------------------------------- title block
  const tb = els.titleBlock;
  const rows = {};
  function buildTitleBlock() {
    if (!tb) return;
    tb.innerHTML = '';
    const head = document.createElement('div'); head.className = 'a-tb-head';
    const nm = document.createElement('span'); nm.className = 'a-tb-name'; nm.textContent = 'Proof Atlas';
    const dwg = document.createElement('span'); dwg.className = 'a-tb-dwg';
    dwg.textContent = 'DWG PP-' + String(manifest.hash || atlas.hash || '').slice(0, 8);
    dwg.title = 'Drawing number: the content hash of the published atlas data';
    head.append(nm, dwg);
    const dl = document.createElement('dl'); dl.className = 'a-tb-rows';
    const mk = (key, label, title) => {
      const dt = document.createElement('dt'); dt.textContent = label; if (title) dt.title = title;
      const dd = document.createElement('dd'); dd.textContent = '—';
      dl.append(dt, dd); rows[key] = dd;
    };
    mk('scale', 'SCALE', 'How many screen pixels one step of reasoning currently spans');
    mk('sheet', 'SHEET', 'Which question the colours are answering');
    mk('band', 'BAND', 'Which level of the semantic zoom is drawn');
    mk('stage', 'STAGE', 'Galaxy or blueprint');
    mk('zone', 'ZONE', 'Where the camera centre sits: continent / depth band');
    mk('frontier', 'CANDIDATES', 'Selected statements whose recorded direct internal dependencies have kernel-pure closures; feasibility is unverified');
    mk('built', 'BUILT', 'When this atlas data was generated');
    mk('rev', 'REV', 'The session the source was read at');
    // appended LAST: the harness reads REV at row index 7 and phones hide rows by position
    if (validation) mk('margin', 'MARGIN', 'Median approach margin of the scored predictions: decades of room the data had before the theorem would have broken. REACH while a cited datum is selected.');
    const loc = document.createElement('canvas');
    loc.id = 'atlas-locator'; loc.width = 2; loc.height = 2;
    loc.setAttribute('role', 'img');
    loc.setAttribute('aria-label', 'Locator: the whole atlas with the current view marked. Click to jump.');
    loc.addEventListener('click', onLocatorClick);
    tb.append(head, dl, loc);
    locator = loc;
    // static rows
    const gen = String(manifest.generated || '').slice(0, 10);
    rows.built.textContent = gen || 'unpublished';
    const src = manifest.sources || {};
    rows.rev.textContent = src.sessionNumber ? String(src.sessionNumber) : (manifest.sessionMax ? String(manifest.sessionMax) : '—');
  }
  let locator = null;

  // ---------------------------------------------------------------- notes
  function buildNotes() {
    const el = els.notes; if (!el) return;
    el.innerHTML = '';
    const sum = document.createElement('summary'); sum.textContent = 'General notes';
    const ol = document.createElement('ol');
    // one curated glossable phrase per note where a term has a glossary
    // entry (explicit pairs, never auto-linking); the split is on the FIRST
    // occurrence so authoring stays plain strings
    const NOTE_TERMS = [['bedrock', 'bedrock'], ['continents', 'atlas-continent'], ['honestly', 'honest-count'], ['lean on it', 'fan-in'], ['measured depth', 'dependency-depth'], ['axiom census', 'honest-count'], ['band-dot', 'band-dot']];
    const notes = validation ? GENERAL_NOTES.concat([NOTE_EMPIRICAL]) : GENERAL_NOTES;
    notes.forEach((n, k) => {
      const li = document.createElement('li');
      const pair = NOTE_TERMS[k];
      const at = pair ? n.indexOf(pair[0]) : -1;
      if (at < 0) li.textContent = n;
      else {
        li.appendChild(document.createTextNode(n.slice(0, at)));
        const sp = document.createElement('span'); sp.textContent = pair[0];
        gloss(sp, pair[1]);
        li.appendChild(sp);
        li.appendChild(document.createTextNode(n.slice(at + pair[0].length)));
      }
      ol.appendChild(li);
    });
    const stamp = document.createElement('strong'); stamp.className = 'a-stamp'; stamp.textContent = DO_NOT_SCALE;
    el.append(sum, ol, stamp);
    // wide screens read the notes; narrow ones get the summary and open on demand
    el.open = window.innerWidth >= 1024 && window.innerHeight > 560;
  }

  // ---------------------------------------------------------------- revisions
  // manifest.revisions is OPTIONAL: [{n, date, title}] newest first. Without it
  // the card stays hidden rather than inventing a history.
  function buildRevisions() {
    const el = els.revisions; if (!el) return;
    const revs = Array.isArray(manifest.revisions) ? manifest.revisions.filter((r) => r && typeof r.n === 'number') : [];
    if (!revs.length) { el.hidden = true; return; }
    el.hidden = false;
    el.innerHTML = '';
    const sum = document.createElement('summary');
    sum.appendChild(document.createTextNode('Revisions'));
    const latest = document.createElement('span'); latest.className = 'a-rev-latest';
    latest.textContent = revs[0].n + ' · ' + (revs[0].title || '');
    sum.appendChild(latest);
    const table = document.createElement('table');
    const cap = document.createElement('caption'); cap.className = 'sr-only';
    cap.textContent = 'Recent revisions: session, date, and what it was about. Choosing a row sets the time-lapse to that session.';
    table.appendChild(cap);
    for (const r of revs.slice(0, 10)) {
      const tr = document.createElement('tr'); tr.className = 'a-rev-row'; tr.tabIndex = 0;
      tr.setAttribute('role', 'button');
      const td1 = document.createElement('td'); td1.textContent = r.n + (r.date ? ' · ' + String(r.date).slice(5) : '');
      const td2 = document.createElement('td'); td2.textContent = r.title || '';
      tr.append(td1, td2);
      const go = () => { if (app.setSession) app.setSession(r.n); };
      tr.addEventListener('click', go);
      tr.addEventListener('keydown', (ev) => { if (ev.key === 'Enter' || ev.key === ' ') { ev.preventDefault(); go(); } });
      table.appendChild(tr);
    }
    el.append(sum, table);
    el.open = false;
  }

  // ---------------------------------------------------------------- locator
  function onLocatorClick(ev) {
    if (!locator || !camera) return;
    const rect = locator.getBoundingClientRect();
    const R = atlas.world.R_MAX;
    const k = Math.min(rect.width, rect.height) / (2 * R * 1.1);
    const cx = rect.width / 2, cy = rect.height / 2;
    const wx = (ev.clientX - rect.left - cx) / k, wy = (ev.clientY - rect.top - cy) / k;
    if (app.flyTo) app.flyTo({ cx: wx, cy: wy, scale: Math.max(camera.scale, 1.0) });
  }
  function drawLocator() {
    if (!locator || !camera) return;
    const rect = locator.getBoundingClientRect();
    const dpr = Math.min(2, Math.max(1, window.devicePixelRatio || 1));
    const w = Math.max(2, Math.round(rect.width)), h = Math.max(2, Math.round(rect.height));
    if (!w || !h) return;
    if (locator.width !== w * dpr || locator.height !== h * dpr) { locator.width = w * dpr; locator.height = h * dpr; }
    const c = locator.getContext('2d');
    c.setTransform(dpr, 0, 0, dpr, 0, 0);
    c.clearRect(0, 0, w, h);
    const pal = opts.palette && opts.palette();
    const line = (pal && pal.css.line) || '#8a8a8a';
    const dim = (pal && pal.css.text3) || '#777';
    const R = atlas.world.R_MAX;
    const k = Math.min(w, h) / (2 * R * 1.1);
    const cx = w / 2, cy = h / 2;
    c.save();
    c.globalAlpha = 0.55; c.strokeStyle = dim; c.lineWidth = 1;
    c.beginPath(); c.arc(cx, cy, R * k, 0, Math.PI * 2); c.stroke();
    c.beginPath(); c.arc(cx, cy, (atlas.world.R_CORE || 90) * k, 0, Math.PI * 2); c.stroke();
    c.globalAlpha = 0.35;
    for (const s of zones.sectors) {
      c.beginPath(); c.moveTo(cx, cy);
      c.lineTo(cx + R * k * Math.cos(s.a0), cy + R * k * Math.sin(s.a0));
      c.stroke();
    }
    // the viewport rectangle
    const halfW = camera.width / 2 / camera.scale, halfH = camera.height / 2 / camera.scale;
    c.globalAlpha = 0.95; c.strokeStyle = line; c.lineWidth = 1.5;
    c.strokeRect(cx + (camera.cx - halfW) * k, cy + (camera.cy - halfH) * k, 2 * halfW * k, 2 * halfH * k);
    c.restore();
  }

  // ---------------------------------------------------------------- live rows
  function scaleText() {
    if (!camera) return '—';
    // one step of reasoning = the mean radial spacing between depth rings
    const ring = atlas.ring || [];
    let stepWu = 0;
    if (ring.length > 2) stepWu = (ring[ring.length - 1] - ring[0]) / Math.max(1, ring.length - 2);
    if (!(stepWu > 0)) stepWu = atlas.world.R_MAX / 50;
    const px = stepWu * camera.scale;
    return '1 STEP = ' + (px >= 10 ? Math.round(px) : px.toFixed(1)) + ' PX';
  }
  function refresh() {
    if (!tb || !rows.scale) return;
    rows.scale.textContent = scaleText();
    rows.sheet.textContent = LENS_NAME[state.lens] || String(state.lens).toUpperCase();
    rows.band.textContent = state.band + ' ' + (BAND_NAME[state.band] || '');
    rows.stage.textContent = state.stage === 'blueprint' ? 'BLUEPRINT' : 'GALAXY';
    rows.frontier.textContent = String(frontierN);
    if (rows.margin) {
      const med = validation && validation.margin ? validation.margin.median : null;
      rows.margin.textContent = (reachN !== null) ? 'REACH ' + reachN : (typeof med === 'number' ? 'MEDIAN ' + med.toFixed(1) + ' DEC' : '—');
    }
    const z = camera ? (state.layout === 'strata' ? 'SECTION A–A' : (zones.zoneOfXY(camera.cx, camera.cy) || '—')) : '—';
    rows.zone.textContent = z;
    if (z !== lastZone && state.layout !== 'strata') { lastZone = z; if (app.onZone) app.onZone(z); }
    drawLocator();
  }
  // The camera fires on every frame of a fly; the title block only needs to
  // keep up with the eye.
  function refreshThrottled() {
    if (pending) return;
    pending = true;
    throttle = setTimeout(() => { pending = false; refresh(); }, 90);
  }

  buildTitleBlock();
  buildNotes();
  buildRevisions();

  return {
    refresh, refreshThrottled,
    setCamera(cam) { camera = cam; refresh(); },
    setBand(b) { state.band = b; refreshThrottled(); },
    setLens(l) { state.lens = l; refresh(); },
    setStage(s) { state.stage = s; refresh(); },
    setLayout(l) { state.layout = l; refresh(); },
    setFrontier(n) { frontierN = n | 0; refresh(); },
    // REACH: how many statements a selected cited datum reaches (null clears back to the median margin)
    setReach(n) { reachN = (n === null || n === undefined) ? null : (n | 0); refresh(); },
    setPalette() { drawLocator(); },
    zones,
    zone: () => (camera ? zones.zoneOfXY(camera.cx, camera.cy) : null),
    frontierCount: () => frontierN,
    destroy() { clearTimeout(throttle); },
  };
}
