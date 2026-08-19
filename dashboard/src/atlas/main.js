// Proof Atlas — client entry (bundled by esbuild stage 1 → /atlas/atlas.<hash>.js).
//
// Navigation map
//   state.js          URL ⇄ store (layout / lens / focus / v / t / names)
//   data/format.js    the PATL binary contract (frozen; mirrored in Python)
//   data/loader.js    manifest → bin → atlas object (+ reverse CSRs, byName)
//   palette.js        CSS tokens → 64-entry colour LUT (never hex in shaders)
//   gl/context.js     WebGL2 ctx, DPR cap 2, ResizeObserver, context loss
//   gl/textures.js    per-node data textures (pos f32, attr u16, aux u8, mask u8)
//   gl/points.js      instanced glyph sprites (SDF glyphs, glow, pulse, pick)
//   gl/edges.js       instanced curved edge strips (+ star edges on select/hover)
//   gl/rings.js       depth gridlines, bedrock core glow, tower strokes
//   gl/hulls.js       ¼-res density hulls per continent
//   gl/pick.js        ID-buffer picking (≤ 1 readPixels / frame)
//   gl/renderer.js    the frame loop, dirty flags, stats, sampleLit()
//   camera.js         pan / zoom / inertia / flyTo / bands with hysteresis
//   labels.js         Canvas2D label overlay (bands, caps, grid, hysteresis)
//   graph/traverse.js BFS ancestry / descendants → masks
//   interact.js       pointer + keyboard
//   ui/*.js           legend, guide, timeline, inspect, search
//   fallback.js       DOM outline when there is no WebGL2 or no data
//   shell.js          buildAtlasHtml (Worker + harness) — not bundled here
//
// Boot: state.fromURL → getContext('webgl2') → loader.load() → renderer,
// camera, labels, ui → camera.fitTo(world) → first frame. Every failure routes
// to fallback.js. Exposes window.__atlas = { ready, camera, state, atlas,
// renderer, debug: { sample, labels, inspect, stats, gl } } for the harness.
import { fromURL, createStore } from './state.js';
import { load, AtlasDataUnavailable, AtlasFormatError } from './data/loader.js';
import { buildPalette, observeTheme, STATUS_PLAIN } from './palette.js';
import { createContext } from './gl/context.js';
import { createRenderer } from './gl/renderer.js';
import { createCamera } from './camera.js';
import { createLabels, humanise, shortDeclName } from './labels.js';
import { ancestry, descendants, moduleMask, regionMask, modulesTouched, sortedNeighbours } from './graph/traverse.js';
import { createInteract } from './interact.js';
import { createLegend } from './ui/legend.js';
import { createGuide } from './ui/guide.js';
import { createTimeline } from './ui/timeline.js';
import { createInspect } from './ui/inspect.js';
import { createSearch } from './ui/search.js';
import { renderFallback } from './fallback.js';
import { STATUS, STATUS_NAMES, NONE_U8, NONE_U16 } from './data/format.js';

const $ = (id) => document.getElementById(id);

function boot() {
  const initial = fromURL();
  const store = createStore(initial);
  const motionOK = !(typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches);
  const els = {
    stage: $('atlas-stage'), gl: $('atlas-gl'), labels: $('atlas-labels'), status: $('atlas-status'), fallback: $('atlas-fallback'),
    inspect: $('atlas-inspect'), guide: $('atlas-guide'), legend: $('atlas-legend'), timeline: $('atlas-timeline'), keys: $('atlas-keys'),
    sr: $('atlas-sr'), crumb: $('atlas-crumb'), search: $('atlas-search'), searchResults: $('atlas-search-results'), tooltip: $('atlas-tooltip'),
    btnLens: $('atlas-btn-lens'), btnLayout: $('atlas-btn-layout'), btnTime: $('atlas-btn-time'), btnGuide: $('atlas-btn-guide'),
    btnLegend: $('atlas-btn-legend'), btnNames: $('atlas-btn-names'), btnKeys: $('atlas-btn-keys'),
    fabGuide: $('atlas-fab-guide'), fabLegend: $('atlas-fab-legend'), fabTime: $('atlas-fab-time'),
  };
  let resolveReady; const ready = new Promise((r) => { resolveReady = r; });
  const debug = { gl: 'none', sample: () => ({ lit: 0 }), labels: () => 0, inspect: () => '', stats: () => ({}), errors: [] };
  const api = { ready, state: store, debug, atlas: null, camera: null, renderer: null, motionOK };
  window.__atlas = api;

  const setStatus = (msg, isError) => { if (!els.status) return; els.status.textContent = msg || ''; els.status.classList.toggle('is-error', !!isError); };
  const say = (msg) => { if (els.sr) { els.sr.textContent = ''; setTimeout(() => { els.sr.textContent = msg; }, 30); } };

  // ---- 1. context
  let ctx = null;
  if (!initial.nogl) ctx = createContext(els.gl);
  if (ctx) debug.gl = 'webgl2';
  const fail = (reason, atlas, detail) => {
    if (els.labels) els.labels.hidden = true;
    for (const k of ['guide', 'legend', 'timeline', 'keys', 'inspect', 'tooltip']) if (els[k]) els[k].hidden = true;
    const fabs = $('atlas-fabs'); if (fabs) fabs.hidden = true;
    for (const k of ['btnGuide', 'btnLegend', 'btnTime', 'btnLayout', 'btnLens', 'btnNames', 'btnKeys']) if (els[k]) els[k].disabled = true;
    renderFallback(els.fallback, reason, atlas || null, { detail, forced: initial.nogl });
    setStatus('');
    resolveReady();
  };

  // ---- 2. data
  setStatus('Loading the atlas…');
  load().then((atlas) => {
    api.atlas = atlas;
    if (!ctx) { fail('nogl', atlas); return; }
    try { start(atlas); } catch (e) { console.error(e); debug.errors.push(String(e && e.stack || e)); fail('error', atlas, String(e && e.message)); }
  }).catch((e) => {
    console.warn('[atlas] ' + (e && e.message));
    if (e instanceof AtlasDataUnavailable) { setStatus(e.code === 'unpublished' ? 'The atlas has not been published for this deployment yet.' : 'The atlas data could not be loaded.', true); fail(e.code === 'unpublished' ? 'unpublished' : 'network', null, e.message); }
    else if (e instanceof AtlasFormatError) { setStatus('Atlas updated — reload to fetch the matching client.', true); fail('format', null, e.message); }
    else { debug.errors.push(String(e && e.stack || e)); setStatus('The atlas hit an error while starting.', true); fail('error', null, String(e && e.message)); }
  });

  function start(atlas) {
    const S = atlas.S;
    let palette = buildPalette();
    let started = false, labelsDirty = true, lastBand = -1, camTimer = 0;
    const renderer = createRenderer(ctx, atlas, { palette, motionOK });
    api.renderer = renderer;
    const camera = createCamera({ motionOK, onChange: () => { renderer.cameraChanged(); if (started) { scheduleCameraURL(); labelsDirty = true; onBand(); } } });
    api.camera = camera;
    camera.setViewport(ctx.cssW, ctx.cssH);
    ctx.onResize(() => { camera.setViewport(ctx.cssW, ctx.cssH); labels.resize(); labelsDirty = true; });
    renderer.setCamera(camera);
    const world = { minX: -atlas.world.R_MAX, minY: -atlas.world.R_MAX, maxX: atlas.world.R_MAX, maxY: atlas.world.R_MAX };
    const labels = createLabels(els.labels, atlas, { palette, names: store.get().names, pos: null, rings: [] });
    // Plain module labels ride in the manifest (moduleLabels[m] = the file's
    // @dashboard label) so band 1 reads plainly without waiting for a shard.
    if (Array.isArray(atlas.manifest.moduleLabels)) {
      const lm = new Map();
      atlas.manifest.moduleLabels.forEach((l, m) => { if (l && m < atlas.M) lm.set(m, l); });
      labels.setModuleLabels(lm);
    }
    // positions for the label overlay come straight from the renderer's CPU arrays
    labels.setPositions(rendererPositions(renderer));
    labels.setRings(ringsOf(renderer));

    // ---- selection state
    let sel = { kind: null, idx: -1 };
    let hover = -1, hoverModule = -1;
    let selNeighbours = [];
    let mask = null;
    let layoutT = store.get().layout === 'strata' ? 1 : 0;
    renderer.setLayoutT(layoutT);
    renderer.setLens(store.get().lens);
    const sessionMax = atlas.manifest.sessionMax || renderer.sessionMax || 1;
    const sessionMin = Math.max(1, renderer.sessionMin || 1);
    if (store.get().t !== null) renderer.setSession(store.get().t);

    // ---- UI
    const legend = createLegend(els.legend, atlas, { palette, names: store.get().names, onIsolate: (mode, kind) => { renderer.setIsolate(mode, kind); isolate = { mode, kind }; labelsDirty = true; say(mode ? 'Isolating one legend row; click it again to clear.' : 'Isolation cleared.'); }, onClose: () => togglePanel('legend', false) });
    let isolate = { mode: 0, kind: 0 };
    const guide = createGuide(els.guide, { names: store.get().names, onClose: () => togglePanel('guide', false), onFit: () => fit(), onTower: () => flyToTower(), onBedrock: () => flyToBedrock(), onNames: () => toggleNames() });
    const timeline = createTimeline(els.timeline, { min: sessionMin, max: sessionMax, value: store.get().t, motionOK, onChange: (v) => { renderer.setSession(v >= sessionMax ? 65535 : v); store.set({ t: v >= sessionMax ? null : v }); labelsDirty = true; } , onClose: () => togglePanel('time', false) });
    const inspect = createInspect(els.inspect, atlas, { palette, names: store.get().names, app: {
      close: () => clearSelection(), focusRoot: () => { clearSelection(); fit(); }, focusRegion: (r) => focusRegion(r), focusModule: (m) => focusModule(m), focusNode: (i) => focusNode(i),
      hoverNode: (i) => setHover(i), pulse: (i) => pulse(i), flood: (i) => flood(i), lightModule: (m) => lightModule(m), lightRegion: (r) => lightRegion(r),
    } });
    const search = createSearch(els.search, els.searchResults, atlas, { onPick: (h) => { if (h.kind === 'm') focusModule(h.idx); else focusNode(h.idx); } });
    createInteract({ canvas: els.gl, camera, renderer, motionOK, app: {
      hover: (idx, x, y, sticky) => { setHover(idx, x, y, sticky); },
      select: (idx) => { if (idx >= 0) focusNode(idx, { fly: false }); else clearSelection(); },
      hasSelection: () => sel.kind === 'd' && sel.idx >= 0,
      escape: () => { if (!els.keys.hidden) togglePanel('keys', false); else if (isolate.mode) legend.clear(); else clearSelection(); },
      fit, focusSearch: () => search.focus(), bandSnap, cycleLabel, enter: () => { if (hover >= 0) focusNode(hover); },
      jump: (dir) => jump(dir), stepSession: (dir, n) => { togglePanel('time', true); timeline.step(dir, n); },
      toggleKeys: () => togglePanel('keys'), toggleLayout, toggleTime: () => togglePanel('time'), toggleGuide: () => togglePanel('guide'), toggleNames, pulse: () => { if (sel.kind === 'd') pulse(sel.idx); },
    } });
    renderKeys();

    // ---- panels
    const panels = { guide: els.guide, legend: els.legend, time: els.timeline, keys: els.keys };
    const panelBtn = { guide: els.btnGuide, legend: els.btnLegend, time: els.btnTime, keys: els.btnKeys };
    // Panels compete with the stage for room, and the constraint is HEIGHT, not
    // width: a landscape phone (844x390) is wide enough to look like a desktop
    // and short enough that an open guide card covers a third of the sun and
    // clips its own body (measured on production: 105px of a 334px card, with
    // the tools row below the fold and no scroll affordance). 500px is the same
    // short-viewport threshold tests/dashboard-mobile-audit.js flags as `short`
    // and styles/responsive.js keys its compact rules on.
    function isCompactViewport() { return window.innerWidth <= 599 || window.innerHeight <= 500; }

    function togglePanel(name, force) {
      const p = panels[name]; if (!p) return;
      const show = force === undefined ? p.hidden : !!force;
      p.hidden = !show;
      if (panelBtn[name] && name !== 'keys') panelBtn[name].setAttribute('aria-pressed', show ? 'true' : 'false');
      if (name === 'guide') { if (show) guide.show(); else guide.hide(); }
      // one sheet at a time where there is no room for two
      if (show && isCompactViewport()) for (const k of Object.keys(panels)) if (k !== name && k !== 'keys') { panels[k].hidden = true; if (panelBtn[k]) panelBtn[k].setAttribute('aria-pressed', 'false'); }
    }
    els.btnGuide.addEventListener('click', () => togglePanel('guide'));
    els.btnLegend.addEventListener('click', () => togglePanel('legend'));
    els.btnTime.addEventListener('click', () => togglePanel('time'));
    els.btnKeys.addEventListener('click', () => togglePanel('keys'));
    els.fabGuide.addEventListener('click', () => togglePanel('guide'));
    els.fabLegend.addEventListener('click', () => togglePanel('legend'));
    els.fabTime.addEventListener('click', () => togglePanel('time'));
    if (isCompactViewport()) togglePanel('guide', false);
    if (store.get().t !== null) togglePanel('time', true);
    els.btnLayout.addEventListener('click', toggleLayout);
    els.btnNames.addEventListener('click', toggleNames);
    els.btnNames.setAttribute('aria-pressed', store.get().names === 'lean' ? 'true' : 'false');
    els.btnLayout.setAttribute('aria-pressed', layoutT > 0.5 ? 'true' : 'false');
    // lens menu
    let lensMenu = null;
    els.btnLens.addEventListener('click', () => {
      if (lensMenu) { lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); return; }
      lensMenu = document.createElement('div'); lensMenu.className = 'a-menu'; lensMenu.setAttribute('role', 'menu');
      const opts = [['purity', 'Honesty — proved from bedrock vs assumptions'], ['kind', 'Kind — theorems, definitions, instances, axioms'], ['region', 'Continent — which physics'], ['age', 'Age — session the file was born']];
      for (const [id, label] of opts) { const b = document.createElement('button'); b.type = 'button'; b.setAttribute('role', 'menuitemradio'); b.setAttribute('aria-checked', store.get().lens === id ? 'true' : 'false'); b.textContent = label; b.addEventListener('click', () => { store.set({ lens: id }); renderer.setLens(id); lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); say('Lens: ' + label); }); lensMenu.appendChild(b); }
      els.btnLens.parentElement.appendChild(lensMenu); els.btnLens.setAttribute('aria-expanded', 'true');
    });
    document.addEventListener('pointerdown', (ev) => { if (lensMenu && !lensMenu.contains(ev.target) && ev.target !== els.btnLens) { lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); } });

    // ---- theme
    observeTheme(() => { palette = buildPalette(); renderer.setPalette(palette); labels.setPalette(palette); legend.setPalette(palette); inspect.setPalette(palette); labelsDirty = true; });

    // ---- camera URL sync
    function scheduleCameraURL() { clearTimeout(camTimer); camTimer = setTimeout(() => store.set({ v: camera.toV() }), 250); }
    function onBand() { const b = camera.band(); if (b !== lastBand) { lastBand = b; renderer.setBand(b); guide.setBand(b); labelsDirty = true; } }

    // ---- label overlay hook (after each rendered frame)
    renderer.onFrame((st) => {
      labels.render({ cam: camera, band: camera.band(), t: st.t, session: st.session, sel: sel.kind === 'd' ? sel.idx : -1, hover, mask, hasSel: !!mask, isolate: isolate.mode, isolateKind: isolate.kind, selNeighbours, hoverModule });
      labelsDirty = false;
      if (debugHud) updateHud();
      if (!firstFrame) { firstFrame = true; resolveReady(); }
    });
    let firstFrame = false;

    // ---- focus / selection
    function crumbs(parts) {
      els.crumb.innerHTML = '';
      parts.forEach((p, k) => { if (k) { const s = document.createElement('span'); s.className = 'a-sep'; s.textContent = '›'; els.crumb.appendChild(s); } const b = document.createElement('button'); b.type = 'button'; b.textContent = p.text; if (p.title) b.title = p.title; b.addEventListener('click', p.fn); els.crumb.appendChild(b); });
    }
    function setMask(m) { mask = m; renderer.setMask(m); labelsDirty = true; }
    function clearSelection(opts) {
      sel = { kind: null, idx: -1 }; selNeighbours = [];
      setMask(null); renderer.setSelection(-1); renderer.setPulse(0);
      inspect.close();
      crumbs([{ text: 'Atlas', fn: () => fit() }]);
      if (!(opts && opts.keepURL)) store.set({ focus: null });
      say('Selection cleared.');
    }
    function nodeCentre(i) { const p = layoutT > 0.5 ? atlas.strataXY(i) : atlas.sunXY(i); return { cx: p[0], cy: p[1] }; }
    function focusNode(i, opts) {
      opts = opts || {};
      if (i < 0 || i >= atlas.N) return;
      sel = { kind: 'd', idx: i };
      const bedrock = i >= atlas.nDecl;
      const bfs = bedrock ? descendants(atlas, i) : ancestry(atlas, i);
      setMask(bfs.mask);
      renderer.setSelection(i);
      selNeighbours = sortedNeighbours(atlas, i, bedrock ? 'down' : 'up', 12);
      if (bedrock) selNeighbours = []; else selNeighbours = selNeighbours.concat(sortedNeighbours(atlas, i, 'down', 6));
      inspect.render({ kind: 'd', idx: i });
      const m = S.MODL[i], r = S.REGN[i];
      crumbs([
        { text: 'Atlas', fn: () => { clearSelection(); fit(); } },
        { text: atlas.regionName(r), fn: () => focusRegion(r), title: atlas.regionGloss(r) },
        ...(m !== NONE_U16 ? [{ text: atlas.moduleFile(m).split('/').pop(), fn: () => focusModule(m), title: atlas.moduleName(m) }] : []),
        { text: shortDeclName(atlas.name(i)), fn: () => {}, title: atlas.name(i) },
      ]);
      store.set({ focus: (bedrock ? 'b:' : 'd:') + atlas.name(i) });
      if (opts.fly !== false) {
        if (bedrock) { if (camera.band() >= 2) fit(); }   // a star lights the whole sun: stay in the overview
        else { const c = nodeCentre(i); camera.flyTo({ cx: c.cx, cy: c.cy, scale: Math.max(camera.scale, 4) }, 700); }
      }
      if (!bedrock) pulse(i); else renderer.setPulse(0);
      const stName = STATUS_NAMES[S.STAT[i]];
      say((bedrock ? 'Bedrock constant ' : 'Statement ') + atlas.name(i) + ': ' + (STATUS_PLAIN[stName] || stName) + '. ' + (bedrock ? bfs.count - 1 + ' statements rest on it.' : 'Rests on ' + (bfs.count - 1) + ' statements and constants, ' + bfs.maxDepth + ' levels deep.'));
      if (opts.fromClick && window.innerWidth <= 599) { togglePanel('guide', false); togglePanel('legend', false); }
    }
    function focusModule(m, opts) {
      opts = opts || {};
      if (m < 0 || m >= atlas.M) return;
      sel = { kind: 'm', idx: m }; selNeighbours = [];
      setMask(moduleMask(atlas, m).mask); renderer.setSelection(-1); renderer.setPulse(0);
      inspect.render({ kind: 'm', idx: m });
      const r = S.MREG[m];
      crumbs([{ text: 'Atlas', fn: () => { clearSelection(); fit(); } }, { text: atlas.regionName(r), fn: () => focusRegion(r) }, { text: atlas.moduleFile(m).split('/').pop(), fn: () => {}, title: atlas.moduleName(m) }]);
      store.set({ focus: 'm:' + atlas.moduleName(m) });
      if (opts.fly !== false) fitNodes(S.MOFF[m], S.MOFF[m + 1], 1.2, 2.0);
      say('File ' + atlas.moduleName(m) + ' with ' + S.MCNT[m] + ' declarations.');
    }
    function focusRegion(r, opts) {
      opts = opts || {};
      if (r < 0 || r >= atlas.R) return;
      sel = { kind: 'r', idx: r }; selNeighbours = [];
      setMask(regionMask(atlas, r).mask); renderer.setSelection(-1); renderer.setPulse(0);
      inspect.render({ kind: 'r', idx: r });
      crumbs([{ text: 'Atlas', fn: () => { clearSelection(); fit(); } }, { text: atlas.regionName(r), fn: () => {} }]);
      store.set({ focus: 'r:' + atlas.regionSlug(r) });
      if (opts.fly !== false) fitRegion(r);
      say('Continent ' + atlas.regionName(r) + ': ' + atlas.regionGloss(r));
    }
    function fitNodes(a, b, pad, minScale) {
      let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
      for (let i = a; i < b; i++) { const p = layoutT > 0.5 ? atlas.strataXY(i) : atlas.sunXY(i); if (p[0] < minX) minX = p[0]; if (p[0] > maxX) maxX = p[0]; if (p[1] < minY) minY = p[1]; if (p[1] > maxY) maxY = p[1]; }
      if (minX > maxX) return;
      const w = Math.max(20, (maxX - minX) * (pad || 1.2)), h = Math.max(20, (maxY - minY) * (pad || 1.2));
      const scale = Math.max(minScale || 0.05, Math.min(camera.width / w, camera.height / h));
      camera.flyTo({ cx: (minX + maxX) / 2, cy: (minY + maxY) / 2, scale: Math.min(scale, 12) }, 700);
    }
    function fitRegion(r) {
      let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
      for (let i = 0; i < atlas.nDecl; i++) { if (S.REGN[i] !== r) continue; const p = layoutT > 0.5 ? atlas.strataXY(i) : atlas.sunXY(i); if (p[0] < minX) minX = p[0]; if (p[0] > maxX) maxX = p[0]; if (p[1] < minY) minY = p[1]; if (p[1] > maxY) maxY = p[1]; }
      if (minX > maxX) return;
      camera.flyTo({ cx: (minX + maxX) / 2, cy: (minY + maxY) / 2, scale: Math.min(camera.width / Math.max(40, (maxX - minX) * 1.15), camera.height / Math.max(40, (maxY - minY) * 1.15)) }, 700);
    }
    function fit() { return camera.flyTo({ cx: 0, cy: layoutT > 0.5 ? -atlas.world.R_MAX / 2 : 0, scale: Math.min(camera.width / (2 * atlas.world.R_MAX * 1.04), camera.height / (2 * atlas.world.R_MAX * 1.04)) }, 700); }
    function pulse(i) { renderer.setSelection(i); renderer.setPulse(performance.now()); }
    function flood(ax) {
      const bfs = descendants(atlas, ax);
      setMask(bfs.mask); renderer.setSelection(ax); renderer.setPulse(0);
      const mods = modulesTouched(atlas, bfs.mask).size;
      setStatus(atlas.name(ax) + ' reaches ' + (bfs.count - 1) + ' statements in ' + mods + ' files');
      say(atlas.name(ax) + ' reaches ' + (bfs.count - 1) + ' statements in ' + mods + ' files.');
      setTimeout(() => { if (els.status.textContent.startsWith(atlas.name(ax))) setStatus(''); }, 6000);
    }
    function lightModule(m) { setMask(moduleMask(atlas, m).mask); }
    function lightRegion(r) { setMask(regionMask(atlas, r).mask); }
    function setHover(idx, x, y, sticky) {
      if (idx === hover && !sticky) return;
      hover = idx; renderer.setHover(idx); labelsDirty = true;
      hoverModule = (idx >= 0 && idx < atlas.nDecl) ? S.MODL[idx] : -1;
      if (idx >= 0 && x !== undefined) {
        const bedrock = idx >= atlas.nDecl;
        const stName = STATUS_NAMES[S.STAT[idx]];
        els.tooltip.textContent = bedrock ? (S.FANI[idx] + ' statements rest on ' + atlas.name(idx)) : (humanise(shortDeclName(atlas.name(idx))) + ' · ' + (STATUS_PLAIN[stName] || '') + ' · ' + S.DPTH[idx] + ' steps');
        els.tooltip.hidden = false;
        const rect = els.stage.getBoundingClientRect();
        els.tooltip.style.left = Math.min(rect.width - 240, x + 14) + 'px'; els.tooltip.style.top = Math.max(4, y - 30) + 'px';
      } else if (idx < 0) els.tooltip.hidden = true;
      renderer.requestFrame();
    }
    function jump(dir) {
      if (sel.kind !== 'd' || sel.idx < 0) return;
      const nb = sortedNeighbours(atlas, sel.idx, dir === 'dep' ? 'up' : 'down', 1);
      if (nb.length) focusNode(nb[0]);
    }
    let labelCursor = -1;
    function cycleLabel(dir) {
      const list = labels.list().filter((l) => l.i !== undefined);
      if (!list.length) return;
      labelCursor = (labelCursor + dir + list.length) % list.length;
      setHover(list[labelCursor].i, list[labelCursor].x, list[labelCursor].y, true);
    }
    function bandSnap(b) {
      const targets = [0.35, 1.2, 4.5];
      const c = sel.kind === 'd' && sel.idx >= 0 ? nodeCentre(sel.idx) : { cx: camera.cx, cy: camera.cy };
      camera.flyTo({ cx: c.cx, cy: c.cy, scale: targets[b] }, 600);
    }
    function flyToTower() {
      let best = -1, bd = -1;
      for (let i = 0; i < atlas.nDecl; i++) { const d = S.DPTH[i]; if (d !== NONE_U8 && (d > bd || (d === bd && S.FANI[i] > S.FANI[best]))) { bd = d; best = i; } }
      if (best >= 0) focusNode(best);
    }
    function flyToBedrock() {
      let best = -1, bf = -1;
      for (let i = atlas.nDecl; i < atlas.N; i++) if (S.FANI[i] > bf) { bf = S.FANI[i]; best = i; }
      if (best >= 0) focusNode(best);
    }
    // ---- layout morph
    let layoutAnim = 0;
    function toggleLayout() {
      const target = layoutT > 0.5 ? 0 : 1;
      store.set({ layout: target ? 'strata' : 'sun' });
      els.btnLayout.setAttribute('aria-pressed', target ? 'true' : 'false');
      animateLayout(target);
      say(target ? 'Layout: cross-section — left to right is the angle around the sun, up is depth.' : 'Layout: sun.');
    }
    function animateLayout(target) {
      cancelAnimationFrame(layoutAnim);
      const from = layoutT, t0 = performance.now(), ms = motionOK ? 700 : 0;
      // strata is a 2R × R skyline: fit it to the viewport width (with headroom for
      // the tower labels) instead of inheriting the sun's square framing
      const R = atlas.world.R_MAX;
      const camFrom = { cx: camera.cx, cy: camera.cy, scale: camera.scale };
      const strataScale = Math.min(camera.width / (2 * R * 1.08), camera.height / (R * 1.45));
      const camTo = target ? { cx: 0, cy: -R * 0.5, scale: strataScale } : { cx: 0, cy: 0, scale: Math.min(camera.width, camera.height) / (2 * R) * 0.92 };
      const step = (now) => {
        const u = ms ? Math.min(1, (now - t0) / ms) : 1;
        const e = u < 0.5 ? 2 * u * u : 1 - Math.pow(-2 * u + 2, 2) / 2;
        layoutT = from + (target - from) * e;
        renderer.setLayoutT(layoutT);
        camera.setView(camFrom.cx + (camTo.cx - camFrom.cx) * e, camFrom.cy + (camTo.cy - camFrom.cy) * e, camFrom.scale + (camTo.scale - camFrom.scale) * e);
        if (u < 1) layoutAnim = requestAnimationFrame(step); else { layoutT = target; renderer.setLayoutT(target); }
      };
      step(performance.now());
    }
    function toggleNames() {
      const m = store.get().names === 'lean' ? 'plain' : 'lean';
      store.set({ names: m });
      labels.setNames(m); legend.setNames(m); guide.setNames(m); inspect.setNames(m);
      els.btnNames.setAttribute('aria-pressed', m === 'lean' ? 'true' : 'false');
      labelsDirty = true; renderer.requestFrame();
      say('Names: ' + (m === 'lean' ? 'Lean identifiers' : 'plain words'));
    }
    function renderKeys() {
      els.keys.innerHTML = '';
      const head = document.createElement('div'); head.className = 'a-panel-head';
      const h = document.createElement('h3'); h.textContent = 'Keyboard';
      const x = document.createElement('button'); x.className = 'a-x'; x.type = 'button'; x.innerHTML = '&times;'; x.setAttribute('aria-label', 'Close shortcuts'); x.addEventListener('click', () => togglePanel('keys', false));
      head.append(h, x);
      const body = document.createElement('div'); body.className = 'a-panel-body';
      const rows = [['←→↑↓', 'pan (↑↓ jump to the strongest dependency / dependent when a statement is selected)'], ['+ / −', 'zoom'], ['0', 'fit the whole atlas'], ['1 2 3', 'snap to continents / files / statements'], ['Esc', 'clear selection'], ['/', 'search'], ['Tab', 'cycle labelled statements'], ['Enter', 'open the highlighted statement'], ['[ ]', 'step the time-lapse (Shift: ×10)'], ['L', 'sun ⇄ cross-section'], ['T', 'time-lapse'], ['G', 'guide'], ['N', 'plain ⇄ Lean names'], ['P', 'pulse the selected statement’s ancestry'], ['?', 'this card']];
      const table = document.createElement('table');
      for (const [k, v] of rows) { const tr = document.createElement('tr'); const td1 = document.createElement('td'); const kb = document.createElement('kbd'); kb.textContent = k; td1.appendChild(kb); const td2 = document.createElement('td'); td2.textContent = v; tr.append(td1, td2); table.appendChild(tr); }
      body.appendChild(table);
      els.keys.append(head, body);
    }

    // ---- debug HUD
    let debugHud = null;
    if (store.get().debug) { debugHud = document.createElement('div'); debugHud.id = 'atlas-hud'; els.stage.appendChild(debugHud); }
    function updateHud() { const s = renderer.stats; debugHud.textContent = 'fps ' + s.fps + '  p50 ' + s.p50.toFixed(1) + 'ms  p95 ' + s.p95.toFixed(1) + 'ms  draws ' + s.draws + (s.gpuMs !== null ? '  gpu ' + s.gpuMs.toFixed(1) + 'ms' : '') + '\nband ' + camera.band() + '  scale ' + camera.scale.toFixed(3) + '  labels ' + labels.count() + '  N ' + atlas.N + '  E ' + atlas.S.ETGT.length + '  stars ' + atlas.S.STGT.length + '\n' + (ctx.info().renderer || ''); }

    // ---- initial view
    const st0 = store.get();
    if (!(st0.v && camera.fromV(st0.v))) camera.fitTo(world);
    crumbs([{ text: 'Atlas', fn: () => fit() }]);
    applyFocus(st0.focus, !st0.v);
    store.subscribe((s, keys) => {
      if (keys.includes('focus') && ((s.focus || null) !== currentFocusString())) applyFocus(s.focus, true);
      if (keys.includes('layout')) { const t = s.layout === 'strata' ? 1 : 0; if (t !== (layoutT > 0.5 ? 1 : 0)) { els.btnLayout.setAttribute('aria-pressed', t ? 'true' : 'false'); animateLayout(t); } }
      if (keys.includes('lens')) renderer.setLens(s.lens);
      if (keys.includes('t')) { renderer.setSession(s.t === null ? 65535 : s.t); }
      if (keys.includes('v') && s.v && s.v !== camera.toV()) camera.fromV(s.v);
    });
    function currentFocusString() { if (sel.kind === 'd') return (sel.idx >= atlas.nDecl ? 'b:' : 'd:') + atlas.name(sel.idx); if (sel.kind === 'm') return 'm:' + atlas.moduleName(sel.idx); if (sel.kind === 'r') return 'r:' + atlas.regionSlug(sel.idx); return null; }
    function applyFocus(f, fly) {
      if (!f) { if (sel.kind) clearSelection({ keepURL: true }); return; }
      const kind = f[0], key = f.slice(2);
      if (kind === 'd' || kind === 'b') { const i = atlas.byName.get(key); if (i !== undefined) focusNode(i, { fly }); else setStatus('No declaration named ' + key + ' in this atlas.', true); }
      else if (kind === 'm') { const m = atlas.moduleByName.get(key); if (m !== undefined) focusModule(m, { fly }); else setStatus('No file named ' + key + ' in this atlas.', true); }
      else if (kind === 'r') { const r = atlas.regionBySlug.get(key); if (r !== undefined) focusRegion(r, { fly }); }
    }
    setStatus('');
    started = true;
    onBand();
    renderer.requestFrame();

    // ---- debug API
    debug.sample = () => ({ lit: renderer.sampleLit() });
    debug.labels = () => labels.count();
    debug.inspect = (i) => { inspect.render({ kind: 'd', idx: i }); return inspect.text(); };
    debug.stats = () => Object.assign({}, renderer.stats, { band: camera.band(), scale: camera.scale, labels: labels.count(), N: atlas.N, E: S.ETGT.length, SE: S.STGT.length, gl: ctx.info() });
    debug.focusNode = focusNode; debug.focusModule = focusModule; debug.focusRegion = focusRegion; debug.clear = clearSelection; debug.fit = fit;
    debug.setSession = (v) => { renderer.setSession(v); labelsDirty = true; };
    debug.setLayout = (t) => { layoutT = t; renderer.setLayoutT(t); };
    debug.frame = () => new Promise((r) => { renderer.invalidate(); const off = renderer.onFrame(() => { off(); r(); }); });
    api.labels = labels; api.inspect = inspect; api.legend = legend; api.timeline = timeline;
    // last-resort safety: if the first frame never fires (context lost at once), resolve anyway
    setTimeout(() => { if (!firstFrame) resolveReady(); }, 4000);
  }

  function rendererPositions(renderer) { return renderer.positions || null; }
  function ringsOf(renderer) { return renderer.ringGrid || []; }
}

if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
