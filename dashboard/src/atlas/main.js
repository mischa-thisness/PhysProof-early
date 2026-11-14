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
//   zones.js          the zone grid: (r, theta) -> "<SECTOR>/<band>" + centres
//   gl/frame.js       neatline, zone ticks, dimension lines, SECTION A-A, grid
//   ui/*.js           legend, guide, timeline, inspect, search, margin, callouts
//   fallback.js       DOM outline when there is no WebGL2 or no data
//   shell.js          buildAtlasHtml (Worker + harness) — not bundled here
//
// Boot: state.fromURL → getContext('webgl2') → loader.load() → renderer,
// camera, labels, ui → fitWorldSafe() → first frame. Every failure routes
// to fallback.js. Exposes window.__atlas = { ready, camera, state, atlas,
// renderer, debug: { sample, labels, inspect, stats, gl } } for the harness.
import { fromURL, createStore } from './state.js';
import { load, mark, AtlasDataUnavailable, AtlasFormatError } from './data/loader.js';
import { buildPalette, observeTheme, STATUS_PLAIN } from './palette.js';
import { createContext } from './gl/context.js';
import { createRenderer } from './gl/renderer.js';
import { createCamera } from './camera.js';
import { createLabels, humanise, shortDeclName } from './labels.js';
import { ancestry, descendants, moduleMask, regionMask, modulesTouched, sortedNeighbours, frontierCount } from './graph/traverse.js';
import { createInteract } from './interact.js';
import { createLegend, shapeForNode, SHAPE_WORD, markForNode, MARK_SHORT, ROLE_WORD } from './ui/legend.js';
import { createGuide } from './ui/guide.js';
import { createMargin } from './ui/margin.js';
import { createCallouts } from './ui/callouts.js';
import { createBook } from './ui/book.js';
import { createValidationPanel } from './ui/validation.js';
import { createTour } from './ui/tour.js';
import { createTimeline } from './ui/timeline.js';
import { createInspect } from './ui/inspect.js';
import { createSearch } from './ui/search.js';
import { createExplorer } from './ui/explorer.js';
import { renderFallback } from './fallback.js';
import { STATUS, STATUS_NAMES, KIND, KIND_NAMES, TRUST, FLAG, NONE_U8, NONE_U16, EMP_ROLE, EMP_ROLE_NAMES, EMP_KLASS_NAMES, EMPQ } from './data/format.js';
import { empVerdict, HOVER_WORD } from './data/verdict.js';
const EMP_ROLE_MEASUREMENT = EMP_ROLE.measurement;

// the third channel's tooltip line: mark or role word · verdict · discrimination class, all from the bin
const KLASS_SHORT = { DISCRIMINATING: 'tight test', WEAK: 'room to spare', NON_DISCRIMINATING: 'wide band', UNFALSIFIABLE_BY_WIDTH: 'unfalsifiable by width', SELF_BANDED_TAUTOLOGY: 'by construction', UNDEFINED_ZERO_WIDTH: 'by construction', HYPOTHESIS_POSITION: 'a falsifier chain', NEGATED_CLAIM: '', unscored: '', unparsed: '' };
export function empiricalLine(S, i) {
  const role = S.EMPR[i]; if (!role) return '';
  const q = S.EMPQ[i];
  const mark = markForNode(role, shapeForNode(S.STAT[i], S.KIND[i]));
  const head = mark ? MARK_SHORT[mark] : (ROLE_WORD[EMP_ROLE_NAMES[role]] || '');
  // data/verdict.js decides and words the verdict (CONTAINED outranks NEGATED, as the producer counts it)
  const verdict = HOVER_WORD[empVerdict(role, q)] || '';
  const klass = KLASS_SHORT[EMP_KLASS_NAMES[q & EMPQ.KLASS_MASK]] || '';
  return [head, verdict, klass].filter(Boolean).join(' · ');
}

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
    btnLegend: $('atlas-btn-legend'), btnNames: $('atlas-btn-names'), btnKeys: $('atlas-btn-keys'), btnStage: $('atlas-btn-stage'),
    fabGuide: $('atlas-fab-guide'), fabLegend: $('atlas-fab-legend'), fabTime: $('atlas-fab-time'), fabMargin: $('atlas-fab-margin'),
    app: $('atlas-app'), margin: $('atlas-margin'), notes: $('atlas-notes'), revisions: $('atlas-revisions'),
    book: $('atlas-book'), btnBook: $('atlas-btn-book'), tour: $('atlas-tour'),
    validation: $('atlas-validation'), btnValidation: $('atlas-btn-validation'),
    titleBlock: $('atlas-title-block'), plates: $('atlas-plates'), mgRight: $('atlas-mg-right'),
    explorer: $('atlas-explorer'), btnExplore: $('atlas-btn-explore'), context: $('atlas-context'),
    btnDrawing: $('atlas-btn-drawing'), btnMotion: $('atlas-btn-motion'), settings: $('atlas-settings'),
    btnXray: $('atlas-btn-xray'), xrayHud: $('atlas-xray-hud'),
    btnNerve: $('atlas-btn-nerve'), nervePanel: $('atlas-nerve-panel'),
  };
  let resolveReady; const ready = new Promise((r) => { resolveReady = r; });
  const debug = { gl: 'none', sample: () => ({ lit: 0 }), labels: () => 0, inspect: () => '', stats: () => ({}), errors: [] };
  const api = { ready, state: store, debug, atlas: null, camera: null, renderer: null, motionOK };
  window.__atlas = api;
  const validation = createValidationPanel(els.validation, {
    host: els.app, button: els.btnValidation,
    change: id => store.set({ validation: id }, { push: true }),
    app: {
      draw: (...args) => api.drawValidation ? api.drawValidation(...args) : null,
      focus: step => {
        if (step.reference_only || !api.atlas || !api.debug.focusNode) return false;
        const index = api.atlas.byName.get(step.name);
        if (index === undefined) return false;
        api.debug.focusNode(index); return true;
      },
    },
  });
  debug.validation = validation.current;
  store.subscribe((s, keys) => { if (keys.includes('validation')) validation.open(s.validation); });
  if (initial.validation) validation.open(initial.validation);

  const setStatus = (msg, isError) => { if (!els.status) return; els.status.textContent = msg || ''; els.status.classList.toggle('is-error', !!isError); };
  const say = (msg) => { if (els.sr) { els.sr.textContent = ''; setTimeout(() => { els.sr.textContent = msg; }, 30); } };

  // ---- Epistemic X-Ray & Module Graph / Light-Cone hooks (available before & during WebGL2)
  let stageMaskHook = null;
  let focusModuleHook = null;
  let lightConeActive = false;
  let updateLightConeReadout = () => {};

  function readSavedXray() {
    try { return sessionStorage.getItem('pp.epistemicXray') === '1'; } catch (_) { return false; }
  }
  function toggleXray(force) {
    const next = force === undefined ? !document.body.classList.contains('epistemic-xray') : !!force;
    document.body.classList.toggle('epistemic-xray', next);
    try { sessionStorage.setItem('pp.epistemicXray', next ? '1' : '0'); } catch (_) {}
    if (els.btnXray) els.btnXray.setAttribute('aria-pressed', next ? 'true' : 'false');
    if (els.xrayHud) els.xrayHud.hidden = !next;
    say('Epistemic X-Ray ' + (next ? 'enabled' : 'disabled'));
    return next;
  }
  api.toggleXray = toggleXray;
  if (els.btnXray) els.btnXray.addEventListener('click', () => toggleXray());
  if (els.btnNerve && els.nervePanel) {
    els.btnNerve.addEventListener('click', () => {
      const show = els.nervePanel.hidden;
      els.nervePanel.hidden = !show;
      els.btnNerve.setAttribute('aria-pressed', show ? 'true' : 'false');
    });
  }
  // Fallback keyboard handler for 'x' when WebGL2 interact loop is not active
  let interactBound = false;
  document.addEventListener('keydown', (ev) => {
    if (interactBound || ev.defaultPrevented || ev.metaKey || ev.ctrlKey || ev.altKey) return;
    const ae = document.activeElement;
    if (ae && (ae.tagName === 'INPUT' || ae.tagName === 'TEXTAREA' || ae.tagName === 'SELECT' || ae.isContentEditable)) return;
    if (ev.key === 'x' || ev.key === 'X') toggleXray();
  });

  function buildXrayAndNervePanels(atlas) {
    const S = atlas ? atlas.S : null;
    let cPure = 0, cCompiler = 0, cAxiom = 0, cSorry = 0, cUnrecorded = 0, cTension = 0;
    if (atlas && S) {
      for (let i = 0; i < atlas.nDecl; i++) {
        const st = S.STAT[i], tr = S.TRST[i], fl = S.FLAG[i];
        if (st === STATUS.SORRY_OPEN || st === STATUS.SORRY_PERMANENT || st === STATUS.SORRY_TAINTED || tr === TRUST.SORRY) cSorry++;
        else if (st === STATUS.AXIOM || st === STATUS.CARRIES_AXIOM || st === STATUS.AXIOM_DISCHARGED || (tr >= 1 && tr <= 4)) cAxiom++;
        else if (st === STATUS.COMPILER_TRUSTED || tr === TRUST.COMPILER_TRUSTED) cCompiler++;
        else if (st === STATUS.KERNEL_PURE && tr === TRUST.KERNEL_PURE) cPure++;
        else cUnrecorded++;
        if (fl & (FLAG.CONDITIONAL_FORM | FLAG.AXIOM_DISCHARGED | FLAG.EXFALSO_VACUOUS | FLAG.UNUSED_HYP)) cTension++;
      }
    }
    if (els.xrayHud) {
      els.xrayHud.innerHTML = ''
        + '<div class="a-panel-head"><h3>4-Axis Epistemic X-Ray</h3><button class="a-x" type="button" aria-label="Close X-Ray HUD">&times;</button></div>'
        + '<div class="a-panel-body">'
        + '<div style="color:var(--text2);font-size:11px">Measured census breakdown across ' + (atlas ? atlas.nDecl.toLocaleString() : '0') + ' declarations (shortcut <kbd>X</kbd>):</div>'
        + '<div class="a-xray-grid">'
        + '<button type="button" class="a-xray-stat" data-xray-filter="pure"><span>Kernel-Pure</span><strong>' + cPure.toLocaleString() + '</strong></button>'
        + '<button type="button" class="a-xray-stat" data-xray-filter="compiler"><span>native_decide</span><strong>' + cCompiler.toLocaleString() + '</strong></button>'
        + '<button type="button" class="a-xray-stat" data-xray-filter="axiom"><span>User Axiom</span><strong>' + cAxiom.toLocaleString() + '</strong></button>'
        + '<button type="button" class="a-xray-stat" data-xray-filter="sorry"><span>sorryAx</span><strong>' + cSorry.toLocaleString() + '</strong></button>'
        + '</div>'
        + '<div class="a-xray-axes">'
        + '<div><strong>Unrecorded / non-theorem declarations:</strong> ' + cUnrecorded.toLocaleString() + ' (shown as <code>Axioms: unrecorded</code> when uncensused)</div>'
        + '<div><strong>Axis 1 · TCB:</strong> Kernel-Pure (measured 0 project axioms) vs <code>native_decide</code> vs User Axiom vs <code>sorryAx</code> vs Unrecorded</div>'
        + '<div><strong>Axis 2 · Proof kind:</strong> Explicit recorded kind only (otherwise <code>Proof kind: unrecorded</code>)</div>'
        + '<div><strong>Axis 3–4 · Witness &amp; Flags:</strong> Empirical role &amp; ' + cTension.toLocaleString() + ' detector-flagged declarations (<code>cf · ad · ev · uh</code>)</div>'
        + '</div></div>';
      const closeBtn = els.xrayHud.querySelector('.a-x');
      if (closeBtn) closeBtn.addEventListener('click', () => toggleXray(false));
      els.xrayHud.querySelectorAll('[data-xray-filter]').forEach((btn) => {
        btn.addEventListener('click', () => {
          if (!atlas || !S || !stageMaskHook) return;
          const mode = btn.getAttribute('data-xray-filter');
          const wasActive = btn.classList.contains('is-active');
          els.xrayHud.querySelectorAll('[data-xray-filter]').forEach((b) => b.classList.remove('is-active'));
          if (wasActive) { stageMaskHook(null); return; }
          btn.classList.add('is-active');
          const m = new Uint8Array(atlas.N);
          for (let i = 0; i < atlas.nDecl; i++) {
            const st = S.STAT[i], tr = S.TRST[i];
            const hit = mode === 'pure' ? (st === STATUS.KERNEL_PURE && tr === TRUST.KERNEL_PURE)
              : mode === 'compiler' ? (st === STATUS.COMPILER_TRUSTED || tr === TRUST.COMPILER_TRUSTED)
              : mode === 'axiom' ? (st === STATUS.AXIOM || st === STATUS.CARRIES_AXIOM || st === STATUS.AXIOM_DISCHARGED || (tr >= 1 && tr <= 4))
              : (st === STATUS.SORRY_OPEN || st === STATUS.SORRY_PERMANENT || st === STATUS.SORRY_TAINTED || tr === TRUST.SORRY);
            if (hit) m[i] = 255;
          }
          stageMaskHook(m);
        });
      });
    }
    if (els.nervePanel) {
      // Exact canonical modules from PhysProof/Foundations/Metatheory/LiveImportHollow.lean (s879):
      // 3 roots + 3 pairwise overlaps of the 11-module fragment (global beta_1 = 0 over F_2).
      const motifSeeds = [
        { seed: 'Cylindrical', mod: 'PhysProof.Analysis.Measure.Cylindrical', file: 'PhysProof/Analysis/Measure/Cylindrical.lean', role: 'root' },
        { seed: 'InformationMedium', mod: 'PhysProof.Foundations.ConstructorTheory.InformationMedium', file: 'PhysProof/Foundations/ConstructorTheory/InformationMedium.lean', role: 'root' },
        { seed: 'Discreteness', mod: 'PhysProof.Wheeler.Discreteness', file: 'PhysProof/Wheeler/Discreteness.lean', role: 'root' },
        { seed: 'Linter', mod: 'PhysProof.Linter', file: 'PhysProof/Linter.lean', role: 'overlap' },
        { seed: 'AssertPureKernel', mod: 'PhysProof.Util.AssertPureKernel', file: 'PhysProof/Util/AssertPureKernel.lean', role: 'overlap' },
        { seed: 'Brainfuck', mod: 'PhysProof.Foundations.ItFromBit.Brainfuck', file: 'PhysProof/Foundations/ItFromBit/Brainfuck.lean', role: 'overlap' },
      ];
      const matchedModules = [];
      let loadedModCount = 0;
      let loadedModEdges = 0;
      let snapshotStamp = 'Atlas snapshot not loaded';
      if (atlas && S) {
        loadedModCount = atlas.M || 0;
        loadedModEdges = S.MEOF ? (S.MEOF[loadedModCount] || 0) : 0;
        const mf = atlas.manifest || {};
        const rev = mf.commit ? String(mf.commit).slice(0, 10) : (mf.hash ? String(mf.hash).slice(0, 10) : 'snapshot');
        const sess = mf.session ? ('s' + mf.session + ' · ') : '';
        snapshotStamp = 'Loaded Atlas snapshot (' + sess + rev + '): ' + loadedModCount.toLocaleString() + ' modules · ' + loadedModEdges.toLocaleString() + ' recorded module-use edges';
        for (const item of motifSeeds) {
          let found = -1;
          for (let m = 0; m < atlas.M; m++) {
            const mn = atlas.moduleName(m), mfile = atlas.moduleFile(m);
            if (mn === item.mod || mfile === item.file) { found = m; break; }
          }
          matchedModules.push({ seed: item.seed, mod: item.mod, role: item.role, modIdx: found });
        }
      } else {
        for (const item of motifSeeds) matchedModules.push({ seed: item.seed, mod: item.mod, role: item.role, modIdx: -1 });
      }
      els.nervePanel.innerHTML = ''
        + '<div class="a-panel-head"><h3>Module Graph &amp; Light-Cone</h3><button class="a-x" type="button" aria-label="Close Module Graph &amp; Light-Cone panel">&times;</button></div>'
        + '<div class="a-panel-body">'
        + '<div style="font-size:11px;color:var(--heading-color);font-weight:600">' + snapshotStamp + '</div>'
        + '<div style="margin-top:8px;padding:8px;border:1px solid var(--border);border-radius:var(--radius-sm);background:var(--bg2)">'
        + '<strong style="display:block;color:var(--amber);font-size:11px;text-transform:uppercase;letter-spacing:0.04em">Historical s879 import-nerve study (not live graph)</strong>'
        + '<div id="atlas-nerve-status" style="color:var(--text2);font-size:11px;margin-top:3px">Static s879 record (<code>LiveImportHollow.lean</code>): 3 roots and 3 pairwise overlaps from the 11-module s879 fragment (hollow 3-cover nerve while full 11-module nerve had &beta;<sub>1</sub> = 0 over F<sub>2</sub>). Nerve cohomology is not recomputed on the live graph; chips below match only exact canonical module paths in the loaded snapshot.</div>'
        + '<div class="a-nerve-chips">'
        + matchedModules.map((it) => '<button type="button" class="a-nerve-chip" title="' + it.mod + ' (' + it.role + ')" data-nerve-mod="' + it.modIdx + '"' + (it.modIdx < 0 ? ' disabled' : '') + '>' + it.seed + '</button>').join('')
        + '</div>'
        + '<div class="a-actions">'
        + '<button type="button" class="a-btn a-small" id="atlas-btn-nerve-light">Locate Historical Seeds</button>'
        + '<a class="a-btn a-small" href="/labs#pauli-jordan-lightcone">Causal Lightcone Lab ↗</a>'
        + '</div></div>'
        + '<div class="a-lc-box">'
        + '<div style="display:flex;align-items:center;justify-content:space-between;gap:8px">'
        + '<strong style="color:var(--heading-color)">Dependency Light-Cone (Loaded Snapshot)</strong>'
        + '<button type="button" class="a-btn a-small" id="atlas-btn-lightcone" aria-pressed="false">Bilateral Cone</button>'
        + '</div>'
        + '<div id="atlas-lightcone-readout" style="margin-top:6px;color:var(--text2);font-size:11px">Select any declaration on the map to inspect its upstream premise cone, downstream unlock cone, and Kernel-Pure vs Conditioned count in the loaded snapshot.</div>'
        + '</div></div>';
      const closeNerve = els.nervePanel.querySelector('.a-x');
      if (closeNerve) closeNerve.addEventListener('click', () => { els.nervePanel.hidden = true; if (els.btnNerve) els.btnNerve.setAttribute('aria-pressed', 'false'); });
      const lightMotif = () => {
        if (!atlas || !S || !stageMaskHook) return;
        const maskArr = new Uint8Array(atlas.N);
        let litDecls = 0;
        for (const it of matchedModules) {
          if (it.modIdx >= 0) {
            for (let i = S.MOFF[it.modIdx]; i < S.MOFF[it.modIdx + 1]; i++) { maskArr[i] = 255; litDecls++; }
          }
        }
        if (litDecls > 0) stageMaskHook(maskArr);
      };
      els.nervePanel.querySelectorAll('[data-nerve-mod]').forEach((chip) => {
        chip.addEventListener('click', () => {
          const mIdx = Number(chip.getAttribute('data-nerve-mod'));
          if (mIdx >= 0 && focusModuleHook) focusModuleHook(mIdx);
        });
      });
      const btnLight = $('atlas-btn-nerve-light');
      if (btnLight) btnLight.addEventListener('click', lightMotif);
      const btnLc = $('atlas-btn-lightcone');
      if (btnLc) {
        btnLc.addEventListener('click', () => {
          lightConeActive = !lightConeActive;
          btnLc.setAttribute('aria-pressed', lightConeActive ? 'true' : 'false');
          updateLightConeReadout();
        });
      }
    }
  }

  if (readSavedXray()) toggleXray(true);

  // ---- 1. context
  let ctx = null;
  if (!initial.nogl) ctx = createContext(els.gl);
  if (ctx) debug.gl = 'webgl2';
  const fail = (reason, atlas, detail) => {
    for (const id of ['atlas-context', 'atlas-map-key', 'atlas-map-tools', 'atlas-explorer']) $(id).hidden = true;
    for (const el of [els.btnExplore, els.btnDrawing, els.btnMotion]) el.disabled = true;
    if (els.labels) els.labels.hidden = true;
    for (const k of ['guide', 'legend', 'timeline', 'keys', 'inspect', 'tooltip', 'margin', 'book', 'tour']) if (els[k]) els[k].hidden = true;
    const fabs = $('atlas-fabs'); if (fabs) fabs.hidden = true;
    for (const k of ['btnGuide', 'btnLegend', 'btnTime', 'btnLayout', 'btnLens', 'btnNames', 'btnKeys', 'btnStage', 'btnBook']) if (els[k]) els[k].disabled = true;
    buildXrayAndNervePanels(atlas || null);
    renderFallback(els.fallback, reason, atlas || null, { detail, forced: initial.nogl });
    if (atlas && initial.focus && els.inspect) {
      const fbPalette = buildPalette(store.get().stage === 'blueprint' ? 'blueprint' : 'galaxy');
      let fbInspect = null;
      fbInspect = createInspect(els.inspect, atlas, { palette: fbPalette, names: store.get().names, app: {
        close: () => { els.inspect.hidden = true; store.set({ focus: null }); },
        focusRoot: () => { els.inspect.hidden = true; store.set({ focus: null }); },
        focusRegion: (r) => { fbInspect.render({ kind: 'r', idx: r }); els.inspect.hidden = false; store.set({ focus: 'r:' + atlas.regionSlug(r) }); },
        focusModule: (m) => { fbInspect.render({ kind: 'm', idx: m }); els.inspect.hidden = false; store.set({ focus: 'm:' + atlas.moduleFile(m) }); },
        focusNode: (i) => { fbInspect.render({ kind: 'd', idx: i }); els.inspect.hidden = false; store.set({ focus: (i >= atlas.nDecl ? 'b:' : 'd:') + atlas.name(i) }); },
        hoverNode: () => {}, pulse: () => {}, flood: () => {}, lightModule: () => {}, lightRegion: () => {},
      } });
      const fk = initial.focus[0], fv = initial.focus.slice(2);
      if (fk === 'd' || fk === 'b') { const idx = atlas.byName.get(fv); if (idx !== undefined) { fbInspect.render({ kind: 'd', idx }); els.inspect.hidden = false; } }
      else if (fk === 'm') { const m = atlas.moduleByName.get(fv); if (m !== undefined) { fbInspect.render({ kind: 'm', idx: m }); els.inspect.hidden = false; } }
      else if (fk === 'r') { const r = atlas.regionBySlug.get(fv); if (r !== undefined) { fbInspect.render({ kind: 'r', idx: r }); els.inspect.hidden = false; } }
      api.inspect = fbInspect;
    }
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
    let stageName = store.get().stage === 'blueprint' ? 'blueprint' : 'galaxy';
    let palette = buildPalette(stageName);
    if (els.app) els.app.setAttribute('data-stage', stageName);
    let started = false, labelsDirty = true, lastBand = -1, camTimer = 0;
    mark('atlas:gpu:start');
    const renderer = createRenderer(ctx, atlas, { palette, motionOK });
    mark('atlas:gpu:end');
    api.renderer = renderer;
    const camera = createCamera({ motionOK, onChange: () => { renderer.cameraChanged(); if (started) { scheduleCameraURL(); labelsDirty = true; onBand(); } } });
    api.camera = camera;
    camera.setViewport(ctx.cssW, ctx.cssH);
    ctx.onResize(() => { camera.setViewport(ctx.cssW, ctx.cssH); labels.resize(); updateSafeArea(); labelsDirty = true; });
    // The margin cards occupy real stage area; measure it so the label overlay
    // clamps continent blocks into what is actually visible rather than into
    // the canvas rectangle (which is where the cards are).
    function updateSafeArea() {
      if (!els.stage || !labels.setSafeArea) return;
      const sr = els.stage.getBoundingClientRect();
      const box = { l: 8, t: 8, r: 8, b: 8 };
      const claim = (el, side) => {
        if (!el || el.hidden || !el.getBoundingClientRect) return;
        const r2 = el.getBoundingClientRect();
        if (!(r2.width > 0 && r2.height > 0)) return;
        if (side === 'l') box.l = Math.max(box.l, r2.right - sr.left + 10);
        else if (side === 'r') box.r = Math.max(box.r, sr.right - r2.left + 10);
        else if (side === 'b') box.b = Math.max(box.b, sr.bottom - r2.top + 10);
      };
      if (window.innerWidth > 599) {
        if (els.app.classList.contains('drawing-details')) {
          claim(els.notes, 'l'); claim(els.mgRight, 'r'); claim(els.plates, 'b');
        } else {
          claim(els.explorer, 'l'); claim(els.inspect, 'r'); claim(els.legend, 'r');
          box.t = 86; box.b = 64;
        }
      } else { box.t = 78; box.b = 64; claim(els.inspect, 'b'); }
      if (window.innerHeight <= 500) { box.t = 42; box.b = 60; }
      claim(els.validation, window.innerWidth > 599 ? 'r' : 'b');
      // Reserve the actual cards, including the phone's bottom inspector.
      // Leave a usable camera area when panels occupy most of a small screen.
      box.l = Math.min(box.l, Math.max(0, sr.width - 160));
      box.r = Math.min(box.r, Math.max(0, sr.width - box.l - 160));
      box.t = Math.min(box.t, sr.height / 3);
      box.b = Math.min(box.b, Math.max(0, sr.height - box.t - 96));
      labels.setSafeArea(box);
      safeBox = box;
      // The guide panel used to sit at a fixed left:12 and lived UNDER the
      // notes rail at desktop widths; pin it just right of whatever the left
      // margin actually claims so the two can never overlap.
      if (els.guide && window.innerWidth > 599) els.guide.style.left = Math.round(box.l + 4) + 'px';
    }
    let safeBox = { l: 8, t: 8, r: 8, b: 8 };
    // Fit the WORLD into the safe rectangle (the stage minus the margin cards),
    // not into the raw canvas — otherwise the sun centres under the title block
    // and the legend covers its right limb.
    function safeTarget(bounds, pad = 1.1, maxScale = 40) {
      const w = Math.max(40, bounds.maxX - bounds.minX) * pad, h = Math.max(40, bounds.maxY - bounds.minY) * pad;
      const availW = Math.max(64, ctx.cssW - safeBox.l - safeBox.r);
      const availH = Math.max(64, ctx.cssH - safeBox.t - safeBox.b);
      const s2 = Math.max(0.05, Math.min(maxScale, availW / w, availH / h));
      const sx = safeBox.l + availW / 2, sy = safeBox.t + availH / 2;
      return { cx: (bounds.minX + bounds.maxX) / 2 + (ctx.cssW / 2 - sx) / s2,
        cy: (bounds.minY + bounds.maxY) / 2 + (ctx.cssH / 2 - sy) / s2, scale: s2 };
    }
    function fitWorldSafe() { const v = safeTarget(worldBounds()); camera.setView(v.cx, v.cy, v.scale); }
    function worldBounds() { const R = atlas.world.R_MAX; return layoutT > 0.5 ? { minX: -R, maxX: R, minY: -R * 1.15, maxY: R * 0.12 } : world; }
    renderer.setCamera(camera);
    const world = { minX: -atlas.world.R_MAX, minY: -atlas.world.R_MAX, maxX: atlas.world.R_MAX, maxY: atlas.world.R_MAX };
    const labels = createLabels(els.labels, atlas, { palette, names: store.get().names, pos: null, rings: [], stage: stageName });
    // Plain module labels ride in the manifest (moduleLabels[m] = the file's
    // @dashboard label) so band 1 reads plainly without waiting for a shard.
    if (Array.isArray(atlas.manifest.moduleLabels)) {
      const lm = new Map();
      atlas.manifest.moduleLabels.forEach((l, m) => { if (l && m < atlas.M) lm.set(m, l); });
      labels.setModuleLabels(lm);
    }
    // positions for the label overlay come straight from the renderer's CPU arrays
    labels.setPositions(rendererPositions(renderer));
    if (document.fonts) document.fonts.ready.then(() => { labels.clearMetrics(); labelsDirty = true; renderer.overlayChanged(); });
    labels.setRings(ringsOf(renderer));
    // the drawing's frame: geometry lives in gl/frame.js, its figures in
    // labels.js — handed over once so the two can never disagree
    labels.setFrame(renderer.frame);
    // the frontier pass ran once at texture-build time; the count is the number
    // the title block, legend and guide all quote
    const nFrontier = renderer.frontier ? frontierCount(renderer.frontier) : 0;

    // ---- selection state
    let sel = { kind: null, idx: -1 };
    let hover = -1, hoverModule = -1;
    let selNeighbours = [];
    let mask = null;
    let layoutT = store.get().layout === 'strata' ? 1 : 0;
    renderer.setLayoutT(layoutT);
    // ?lens=empirical on an atlas without the layer: coerce to honesty and say so (never a dim, empty sun).
    // `initial` feeds the margin / legend / guide below, so it is corrected too.
    if (store.get().lens === 'empirical' && !atlas.hasEmpirical) {
      store.set({ lens: 'purity' }, { push: false }); initial.lens = 'purity';
      setTimeout(() => setStatus('This atlas carries no experimental data — showing honesty instead.'), 80);
    }
    renderer.setLens(store.get().lens);
    renderer.setStage(stageName);
    const sessionMax = atlas.manifest.sessionMax || renderer.sessionMax || 1;
    const sessionMin = Math.max(1, renderer.sessionMin || 1);
    if (store.get().t !== null) renderer.setSession(store.get().t);

    // ---- UI
    const legend = createLegend(els.legend, atlas, { palette, names: store.get().names, frontier: nFrontier, margin: true, onIsolate: (mode, kind) => { renderer.setIsolate(mode, kind); isolate = { mode, kind }; labelsDirty = true; say(mode ? 'Isolating one legend row; click it again to clear.' : 'Isolation cleared.'); }, onClose: () => togglePanel('legend', false) });
    let isolate = { mode: 0, kind: 0 };
    const guide = createGuide(els.guide, { names: store.get().names, onClose: () => togglePanel('guide', false), onFit: () => fit(), onTower: () => flyToTower(), onBedrock: () => flyToBedrock(), onNames: () => toggleNames() });
    let zoneEcho = null;
    // ---- the persistent margin (title block, notes, revisions, locator) and
    // the detail callouts. Both degrade to nothing when their manifest fields
    // are absent, so an atlas built before this pass still renders.
    const margin = createMargin(els, atlas, {
      palette: () => palette,
      app: {
        flyTo: (t2) => camera.flyTo(t2, 500),
        setSession: (v) => { togglePanel('time', true); timeline.set(v); },
        // The camera PUBLISHES its zone into the URL; the store subscription
        // below CONSUMES an externally-set zone by flying there. Without a
        // guard those two are a feedback loop that walks the camera into a
        // cell and zooms it in (measured: the atlas booted at band 2).
        // zoneEcho remembers what we just published so we never chase it.
        onZone: (z) => { if (z && store.get().zone !== z) { zoneEcho = z; store.set({ zone: z, v: camera.toV() }, { push: false }); } },
      },
    });
    const callouts = createCallouts(els.plates, atlas, { names: store.get().names, app: { focusNode: (i) => focusNode(i) } });
    labels.setCallouts(callouts.items());
    if (callouts.count() && els.app) els.app.classList.add('has-plates');
    // ---- the Book (milestone B): the drawing's companion document.
    // Scroll→camera goes through peekRegion (mask + flight, no selection, no
    // history); map→book goes through the reveal calls in the focus functions.
    const fileToModule = new Map();
    for (let m = 0; m < atlas.M; m++) fileToModule.set(atlas.moduleFile(m), m);
    const book = createBook(els.book, atlas, { motionOK, app: {
      onClose: () => toggleBook(false),
      focusModule: (m) => focusModule(m),
      focusNode: (i) => focusNode(i),
      peekRegion: (r) => peekRegion(r),
      showRoute: (k) => showRoute(k),
      startTour: (k) => tour.start(k),
    } });
    function peekRegion(r) {
      if (r < 0 || r >= atlas.R) return;
      lightRegion(r);
      fitRegion(r);
      say('Reading ' + atlas.regionName(r) + '.');
    }
    let activeRoute = null;
    let routeObj = null;
    api.drawValidation = (trail, active = -1, fly = true) => {
      updateSafeArea();
      const steps = trail.map((step, original) => {
        const i = step.reference_only ? undefined : atlas.byName.get(step.name);
        return i === undefined ? null : { original, i, sun: atlas.sunXY(i), strata: atlas.strataXY(i) };
      }).filter(Boolean);
      if (steps.length < 2) { labels.setRoute(null); labelsDirty = true; renderer.overlayChanged(); return { found: steps.length }; }
      activeRoute = null; book.setActiveRoute(-1);
      routeObj = { label: 'VALIDATION · READING TRAIL', color: '#74dcc6', dashed: true, steps,
        active: steps.findIndex(s => s.original === active) };
      labels.setRoute(routeObj);
      if (fly) {
        const xy = steps.map(s => layoutT > .5 ? s.strata : s.sun);
        camera.flyTo(safeTarget({ minX: Math.min(...xy.map(p => p[0])), minY: Math.min(...xy.map(p => p[1])), maxX: Math.max(...xy.map(p => p[0])), maxY: Math.max(...xy.map(p => p[1])) }, 1.3), motionOK ? 700 : 0);
      }
      labelsDirty = true; renderer.overlayChanged(); return { found: steps.length };
    };
    function showRoute(k, o) {
      if (store.get().validation) store.set({ validation: null }, { push: false });
      if (k === null || k === undefined || k < 0) {
        activeRoute = null; routeObj = null; labels.setRoute(null); book.setActiveRoute(-1);
        labelsDirty = true; renderer.overlayChanged(); return;
      }
      const pw = (atlas.manifest.pathways || [])[k];
      if (!pw) return;
      const TWO_PI = Math.PI * 2, R_MAX = atlas.world.R_MAX;
      const steps = [];
      for (const f of (pw.steps || [])) {
        const m = fileToModule.get(f);
        if (m === undefined) continue;
        const [rr, th] = atlas.modulePolar(m);
        // same seam convention as loader.strataXY: theta = -pi/2 maps to x = -R_MAX
        const sx = ((((th + Math.PI / 2) % TWO_PI) + TWO_PI) % TWO_PI / TWO_PI - 0.5) * 2 * R_MAX;
        steps.push({ m, sun: [rr * Math.cos(th), rr * Math.sin(th)], strata: [sx, -rr] });
      }
      if (steps.length < 2) { say('That route resolves to too few files in this atlas.'); return; }
      activeRoute = k;
      routeObj = { label: pw.label, color: pw.color, steps, active: -1 };
      labels.setRoute(routeObj);
      book.setActiveRoute(k);
      if (!(o && o.fly === false)) {
        let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
        for (const sp of steps) {
          const pxy = layoutT > 0.5 ? sp.strata : sp.sun;
          if (pxy[0] < minX) minX = pxy[0]; if (pxy[0] > maxX) maxX = pxy[0];
          if (pxy[1] < minY) minY = pxy[1]; if (pxy[1] > maxY) maxY = pxy[1];
        }
        camera.flyTo(safeTarget({ minX, minY, maxX, maxY }, 1.3), 700);
        say('Route: ' + (pw.label || 'pathway') + ', drawn on the atlas.');
      }
      labelsDirty = true; renderer.overlayChanged();
    }
    function toggleBook(force) {
      if (!els.book) return;
      const show = force === undefined ? els.book.hidden : !!force;
      els.book.hidden = !show;
      if (show) book.open(); else book.close();
      if (els.app) els.app.classList.toggle('has-book', show);
      if (els.btnBook) els.btnBook.setAttribute('aria-pressed', show ? 'true' : 'false');
      if (show) toggleExplorer(false);
      store.set({ book: show });
      if (!show) { showRoute(null); if (!sel.kind) setMask(null); }
      if (show && isCompactViewport()) for (const k2 of Object.keys(panels)) { if (k2 === 'keys') continue; panels[k2].hidden = true; if (panelBtn[k2]) panelBtn[k2].setAttribute('aria-pressed', 'false'); }
      updateSafeArea(); labelsDirty = true; renderer.overlayChanged();
      if (show && sel.kind) book.reveal(sel.kind, sel.idx);
      say(show ? 'The book is open. Scroll it and the camera follows; select on the map and the book turns to the page.' : 'Book closed.');
    }
    if (els.btnBook) els.btnBook.addEventListener('click', () => toggleBook());
    // ---- guided tours: a pathway played one stop at a time. The route stays
    // drawn (fly suppressed — each stop frames its own module), the active
    // badge grows a halo, and the card narrates. URL: ?tour=<id>&stop=<n>.
    const tour = createTour(els.tour, atlas, { app: {
      say,
      onStart: (k) => {
        showRoute(k, { fly: false });
        if (els.app) els.app.classList.add('has-tour');
      },
      onStop: (st2) => {
        const pw = (atlas.manifest.pathways || [])[st2.pathway] || {};
        if (routeObj) { routeObj.active = (pw.steps || []).indexOf(st2.file); }
        const m = fileToModule.get(st2.file);
        if (m !== undefined) {
          lightModule(m);
          fitNodes(S.MOFF[m], S.MOFF[m + 1], 1.35, 1.5);
          if (book.isOpen()) book.reveal('m', m);
        }
        store.set({ tour: pw.id || null, stop: st2.stop }, { push: false });
        labelsDirty = true; renderer.requestFrame();
      },
      onExit: () => {
        showRoute(null);
        if (els.app) els.app.classList.remove('has-tour');
        if (!sel.kind) setMask(null);
        store.set({ tour: null, stop: null }, { push: false });
        labelsDirty = true; renderer.requestFrame();
      },
    } });
    // the legend belongs in the right margin column, above the title block —
    // a drawing's key lives on the sheet, not behind a button
    els.legend.hidden = true;
    els.btnLegend.setAttribute('aria-pressed', els.legend.hidden ? 'false' : 'true');
    const timeline = createTimeline(els.timeline, { min: sessionMin, max: sessionMax, value: store.get().t, motionOK, onChange: (v) => { renderer.setSession(v >= sessionMax ? 65535 : v); store.set({ t: v >= sessionMax ? null : v }); labelsDirty = true; } , onClose: () => togglePanel('time', false) });
    const inspect = createInspect(els.inspect, atlas, { palette, names: store.get().names, app: {
      close: () => clearSelection(), focusRoot: () => { clearSelection(); fit(); }, focusRegion: (r) => focusRegion(r), focusModule: (m) => focusModule(m), focusNode: (i) => focusNode(i),
      hoverNode: (i) => setHover(i), pulse: (i) => pulse(i), flood: (i) => flood(i), lightModule: (m) => lightModule(m), lightRegion: (r) => lightRegion(r),
    } });
    const search = createSearch(els.search, els.searchResults, atlas, { onPick: (h) => { if (h.kind === 'r') focusRegion(h.idx); else if (h.kind === 'm') focusModule(h.idx); else focusNode(h.idx); } });
    createInteract({ canvas: els.gl, camera, renderer, motionOK, app: {
      hover: (idx, x, y, sticky) => { setHover(idx, x, y, sticky); },
      select: (idx, opt) => { if (idx >= 0) focusNode(idx, { ...opt, fly: false }); else clearSelection(); },
      hasSelection: () => sel.kind === 'd' && sel.idx >= 0,
      escape: () => { if (els.settings.open) els.settings.open = false; else if (tour.isActive()) tour.exit(); else if (!els.keys.hidden) togglePanel('keys', false); else if (isolate.mode) legend.clear(); else clearSelection(); },
      fit, focusSearch: () => search.focus(), bandSnap, cycleLabel, enter: () => { if (hover >= 0) focusNode(hover); },
      jump: (dir) => jump(dir), stepSession: (dir, n) => { togglePanel('time', true); timeline.step(dir, n); },
      toggleKeys: () => togglePanel('keys'), toggleLayout, toggleTime: () => togglePanel('time'), toggleGuide: () => togglePanel('guide'), toggleNames, pulse: () => { if (sel.kind === 'd') pulse(sel.idx); },
      toggleStage: () => setStage(stageName === 'blueprint' ? 'galaxy' : 'blueprint'),
      toggleBook: () => toggleBook(),
      toggleXray: () => toggleXray(),
      tourActive: () => tour.isActive(), tourStep: (d) => { if (d > 0) tour.next(); else tour.prev(); },
    } });
    interactBound = true;
    buildXrayAndNervePanels(atlas);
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
      if (name === 'time') {
        const bQuick = $('atlas-btn-time-quick');
        if (bQuick) bQuick.setAttribute('aria-pressed', show ? 'true' : 'false');
      }
      if (name === 'guide') { if (show) guide.show(); else guide.hide(); }
      updateSafeArea(); labelsDirty = true; renderer.overlayChanged();
      els.settings.open = false;
      // one sheet at a time where there is no room for two
      if (show && isCompactViewport()) for (const k of Object.keys(panels)) if (k !== name && k !== 'keys') { panels[k].hidden = true; if (panelBtn[k]) panelBtn[k].setAttribute('aria-pressed', 'false'); }
      if (show && isCompactViewport()) { els.explorer.hidden = true; els.app.classList.remove('has-explorer'); els.btnExplore.setAttribute('aria-pressed', 'false'); }
    }
    els.btnGuide.addEventListener('click', () => togglePanel('guide'));
    els.btnLegend.addEventListener('click', () => togglePanel('legend'));
    els.btnTime.addEventListener('click', () => togglePanel('time'));
    els.btnKeys.addEventListener('click', () => togglePanel('keys'));
    els.fabGuide.addEventListener('click', () => togglePanel('guide'));
    els.fabLegend.addEventListener('click', () => togglePanel('legend'));
    els.fabTime.addEventListener('click', () => togglePanel('time'));
    const btnTimeQuick = $('atlas-btn-time-quick');
    if (btnTimeQuick) btnTimeQuick.addEventListener('click', () => togglePanel('time'));
    const btnTourQuick = $('atlas-btn-tour-quick');
    if (btnTourQuick) {
      btnTourQuick.addEventListener('click', () => {
        if (tour.isActive()) {
          tour.exit();
          btnTourQuick.setAttribute('aria-pressed', 'false');
        } else {
          tour.start(0, 0);
          btnTourQuick.setAttribute('aria-pressed', 'true');
        }
      });
    }
    // Guide card: the GENERAL NOTES rail and the always-on legend now carry the
    // conventions permanently, so the card auto-opens only on a first visit
    // (it still teaches the analogy once); afterwards it lives behind its
    // button. Compact viewports keep it closed as before.
    togglePanel('guide', false);
    if (store.get().t !== null) togglePanel('time', true);
    els.btnLayout.addEventListener('click', toggleLayout);
    els.btnNames.addEventListener('click', toggleNames);
    els.btnNames.setAttribute('aria-pressed', store.get().names === 'lean' ? 'true' : 'false');
    els.btnLayout.setAttribute('aria-pressed', layoutT > 0.5 ? 'true' : 'false');
    const lensNames = { purity: 'Honesty', kind: 'Kind', region: 'Region', age: 'Age', frontier: 'Frontier', empirical: 'Evidence' };
    const lensHints = { purity: 'Colour shows proof dependencies and assumptions', kind: 'Shapes and colours identify declaration kinds', region: 'Colour groups related physics and mathematics', age: 'Colour shows the estimated session of file origin', frontier: 'Highlights statements whose prerequisites are kernel pure', empirical: 'Colour shows recorded experimental evidence' };
    const explorer = createExplorer(els.explorer, atlas, {
      close: () => toggleExplorer(false), overview: () => { clearSelection(); fit(); },
      region: (r) => { if (window.innerWidth <= 1100) toggleExplorer(false); focusRegion(r); },
      tour: (i) => { toggleExplorer(false); tour.start(i); },
    });
    function toggleExplorer(force) {
      const show = force === undefined ? els.explorer.hidden : !!force;
      els.explorer.hidden = !show; els.app.classList.toggle('has-explorer', show);
      els.btnExplore.setAttribute('aria-pressed', String(show));
      if (show && els.app.classList.contains('drawing-details')) toggleDrawing(false);
      if (show && !els.book.hidden) toggleBook(false);
      updateSafeArea(); labelsDirty = true; renderer.overlayChanged();
      if (started && !sel.kind) fit();
    }
    function toggleDrawing(force) {
      const show = force === undefined ? !els.app.classList.contains('drawing-details') : !!force;
      els.app.classList.toggle('drawing-details', show);
      els.btnDrawing.setAttribute('aria-pressed', String(show));
      if (show) { els.mgRight.insertBefore(els.legend, els.titleBlock); toggleExplorer(false); }
      else els.stage.appendChild(els.legend);
      els.legend.hidden = !show;
      els.btnLegend.setAttribute('aria-pressed', String(show));
      els.margin.classList.toggle('is-sheet', show && window.innerWidth <= 599);
      labels.setTechnical(show);
      renderer.setTechnical(show);
      els.settings.open = false; updateSafeArea(); labelsDirty = true; renderer.overlayChanged();
      if (started && !sel.kind) fit();
    }
    function refreshWorkspace() {
      const st = store.get();
      if (sel.kind && window.innerWidth <= 1100 && !els.explorer.hidden) toggleExplorer(false);
      els.btnLens.textContent = (lensNames[st.lens] || 'Honesty') + ' ⌄';
      els.btnLayout.textContent = 'Layout: ' + (st.layout === 'strata' ? 'Depth section' : 'Radial map');
      els.btnStage.textContent = 'Palette: ' + (stageName === 'blueprint' ? 'Blueprint' : 'Night');
      const region = sel.kind === 'r' ? sel.idx : sel.kind === 'm' ? S.MREG[sel.idx] : sel.kind === 'd' ? S.REGN[sel.idx] : -1;
      explorer.select(region);
      const title = sel.kind === 'r' ? atlas.regionName(sel.idx) : sel.kind === 'm' ? labels.moduleText(sel.idx, st.names) : sel.kind === 'd' ? labels.declText(sel.idx, st.names) : 'The landscape of a proof';
      const detail = sel.kind === 'r' ? atlas.regionGloss(sel.idx) : sel.kind === 'm' ? S.MCNT[sel.idx].toLocaleString() + ' declarations · ' + atlas.regionName(region) : sel.kind === 'd' ? (STATUS_PLAIN[STATUS_NAMES[S.STAT[sel.idx]]] || '') : atlas.nDecl.toLocaleString() + ' declarations · ' + atlas.M.toLocaleString() + ' files · ' + atlas.R + ' regions';
      els.context.firstElementChild.textContent = title;
      els.context.lastElementChild.textContent = detail;
      document.title = sel.kind ? title + ' — Proof Atlas · PhysProof' : 'Proof Atlas — PhysProof';
      els.app.classList.toggle('has-selection', !!sel.kind);
      const key = $('atlas-map-key');
      key.firstElementChild.textContent = lensNames[st.lens] || 'Honesty';
      key.title = lensHints[st.lens] || '';
      for (const span of Array.from(key.children).slice(1)) {
        if (span.classList.contains('a-key-dynamic')) continue;
        span.hidden = st.lens !== 'purity';
      }
      let dynKey = key.querySelector('.a-key-dynamic');
      if (!dynKey) {
        dynKey = document.createElement('span');
        dynKey.className = 'a-key-dynamic';
        dynKey.style.cssText = 'pointer-events:auto;cursor:pointer;text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px';
        dynKey.onclick = () => togglePanel('legend');
        key.appendChild(dynKey);
      }
      dynKey.hidden = st.lens === 'purity';
      dynKey.textContent = (lensHints[st.lens] || 'Coloured by ' + (lensNames[st.lens] || st.lens)) + ' · Key ↗';
      updateSafeArea(); labelsDirty = true; renderer.overlayChanged();
    }
    els.btnExplore.addEventListener('click', () => toggleExplorer());
    els.btnDrawing.addEventListener('click', () => toggleDrawing());
    els.btnMotion.disabled = !motionOK;
    els.btnMotion.title = motionOK ? 'Animate open statements while the map is still' : 'Disabled by your reduced motion preference';
    els.btnMotion.addEventListener('click', () => { renderer.setAmbientMotion(!renderer.getAmbientMotion()); els.btnMotion.setAttribute('aria-pressed', String(renderer.getAmbientMotion())); });
    $('atlas-zoom-in').onclick = () => camera.zoomAt(camera.width / 2, camera.height / 2, 1.5);
    $('atlas-zoom-out').onclick = () => camera.zoomAt(camera.width / 2, camera.height / 2, 1 / 1.5);
    $('atlas-fit').onclick = () => { clearSelection(); fit(); };
    document.addEventListener('pointerdown', (ev) => { if (!els.settings.contains(ev.target)) els.settings.open = false; });
    toggleExplorer(window.innerWidth > 1100 && window.innerHeight > 500 && !initial.book && !initial.focus);
    labels.setTechnical(false);
    // stage: the galaxy is the awe stage, the blueprint is the reading stage.
    // Same data, same geometry — only the look changes, and the title block
    // says which one you are on.
    if (els.btnStage) {
      els.btnStage.setAttribute('aria-pressed', stageName === 'blueprint' ? 'true' : 'false');
      els.btnStage.addEventListener('click', () => setStage(stageName === 'blueprint' ? 'galaxy' : 'blueprint'));
    }
    if (els.fabMargin) els.fabMargin.addEventListener('click', () => toggleMarginSheet());
    function setStage(name) {
      stageName = name === 'blueprint' ? 'blueprint' : 'galaxy';
      store.set({ stage: stageName });
      if (els.app) els.app.setAttribute('data-stage', stageName);
      if (els.btnStage) els.btnStage.setAttribute('aria-pressed', stageName === 'blueprint' ? 'true' : 'false');
      palette = buildPalette(stageName);
      renderer.setPalette(palette); renderer.setStage(stageName);
      labels.setPalette(palette); labels.setStage(stageName);
      legend.setPalette(palette); inspect.setPalette(palette); margin.setStage(stageName); margin.setPalette();
      labelsDirty = true; renderer.requestFrame();
      refreshWorkspace();
      say('Stage: ' + (stageName === 'blueprint' ? 'blueprint sheet' : 'dark galaxy'));
    }
    // phones have no margin column; the cards become one sheet off the FAB
    function toggleMarginSheet(force) {
      if (!els.margin) return;
      const on = force === undefined ? !els.margin.classList.contains('is-sheet') : !!force;
      els.margin.classList.toggle('is-sheet', on);
      if (els.fabMargin) els.fabMargin.setAttribute('aria-pressed', on ? 'true' : 'false');
      if (on && els.notes) els.notes.open = true;
      updateSafeArea(); labelsDirty = true; renderer.requestFrame();
    }
    // lens menu
    let lensMenu = null;
    els.btnLens.addEventListener('click', () => {
      if (lensMenu) { lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); return; }
      lensMenu = document.createElement('div'); lensMenu.className = 'a-menu'; lensMenu.setAttribute('role', 'menu');
      lensMenu.setAttribute('aria-label', 'Colour by');
      const opts = [['purity', 'Honesty — proved from bedrock vs assumptions'], ['kind', 'Kind — theorems, definitions, instances, axioms'], ['region', 'Continent — which physics'], ['age', 'Age — session the file was born'], ['frontier', 'Frontier — review candidates (feasibility unchecked)']];
      if (atlas.hasEmpirical) opts.push(['empirical', 'Empirical — how tightly each statement was tested against data']);
      for (const [id, label] of opts) { const b = document.createElement('button'); b.type = 'button'; b.setAttribute('role', 'menuitemradio'); b.setAttribute('aria-checked', store.get().lens === id ? 'true' : 'false'); b.textContent = label; b.addEventListener('click', () => { store.set({ lens: id }); renderer.setLens(id); margin.setLens(id); guide.setLens(id); legend.setLens(id); lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); say('Lens: ' + label); }); lensMenu.appendChild(b); }
      els.btnLens.parentElement.appendChild(lensMenu); els.btnLens.setAttribute('aria-expanded', 'true');
      lensMenu.querySelector('[aria-checked="true"]')?.focus();
      lensMenu.addEventListener('keydown', (ev) => {
        const buttons = Array.from(lensMenu.querySelectorAll('button'));
        const current = buttons.indexOf(document.activeElement);
        if (ev.key === 'Escape') { ev.preventDefault(); ev.stopPropagation(); lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); els.btnLens.focus(); }
        else if (ev.key === 'ArrowDown' || ev.key === 'ArrowUp') { ev.preventDefault(); buttons[(current + (ev.key === 'ArrowDown' ? 1 : -1) + buttons.length) % buttons.length].focus(); }
      });
    });
    document.addEventListener('pointerdown', (ev) => { if (lensMenu && !lensMenu.contains(ev.target) && ev.target !== els.btnLens) { lensMenu.remove(); lensMenu = null; els.btnLens.setAttribute('aria-expanded', 'false'); } });

    // ---- theme
    observeTheme(() => { palette = buildPalette(stageName); renderer.setPalette(palette); labels.setPalette(palette); legend.setPalette(palette); inspect.setPalette(palette); margin.setPalette(); labelsDirty = true; });

    // ---- camera URL sync
    function scheduleCameraURL() { clearTimeout(camTimer); camTimer = setTimeout(() => store.set({ v: camera.toV() }), 250); margin.refreshThrottled(); }
    function onBand() { const b = camera.band(); if (b !== lastBand) { lastBand = b; renderer.setBand(b); guide.setBand(b); margin.setBand(b); labelsDirty = true; } }

    // ---- label overlay hook (after each rendered frame)
    // labelsDirty was written in ten places and read in none (found in the
    // blueprint recon): the overlay re-laid-out 9.7k projections on every GL
    // frame, including pulse frames where no label input changed. Re-render
    // only when an input the labels actually depend on moved.
    let lastLabelKey = '';
    // label-pass timing: the overlay is the one CPU cost that grows with every
    // new drawn annotation (curved names, dimensions, callout leaders), so it
    // carries its own budget line in the ?debug=1 HUD.
    const labelMs = { last: 0, p50: 0, p95: 0, n: 0, _t: [] };
    renderer.onFrame((st) => {
      const labelKey = camera.cx.toFixed(2) + ',' + camera.cy.toFixed(2) + ',' + camera.scale.toFixed(4)
        + '|' + st.t + '|' + st.session + '|' + hover + '|' + (sel.kind === 'd' ? sel.idx : -1) + '|' + hoverModule;
      if (labelsDirty || labelKey !== lastLabelKey) {
        const lt0 = performance.now();
        labels.render({ cam: camera, band: camera.band(), t: st.t, session: st.session, sel: sel.kind === 'd' ? sel.idx : -1, hover, mask, hasSel: !!mask, isolate: isolate.mode, isolateKind: isolate.kind, selNeighbours, hoverModule });
        labelMs.last = performance.now() - lt0; labelMs.n++;
        labelMs._t.push(labelMs.last); if (labelMs._t.length > 120) labelMs._t.shift();
        const sorted = labelMs._t.slice().sort((a, b) => a - b);
        labelMs.p50 = sorted[Math.floor(sorted.length * 0.5)] || 0;
        labelMs.p95 = sorted[Math.floor(sorted.length * 0.95)] || 0;
        lastLabelKey = labelKey;
      }
      labelsDirty = false;
      if (debugHud) updateHud();
      if (!firstFrame) { firstFrame = true; mark('atlas:first-frame'); resolveReady(); }
    });
    let firstFrame = false;

    // ---- focus / selection
    function crumbs(parts) {
      els.crumb.innerHTML = '';
      parts.forEach((p, k) => { if (k) { const s = document.createElement('span'); s.className = 'a-sep'; s.textContent = '›'; els.crumb.appendChild(s); } const b = document.createElement('button'); b.type = 'button'; b.textContent = p.text; if (p.title) b.title = p.title; if (k === parts.length - 1) b.setAttribute('aria-current', 'location'); b.addEventListener('click', p.fn); els.crumb.appendChild(b); });
      refreshWorkspace();
    }
    function setMask(m) { mask = m; renderer.setMask(m); labelsDirty = true; }
    stageMaskHook = (m) => { setMask(m); renderer.requestFrame(); };
    focusModuleHook = (m) => focusModule(m);
    updateLightConeReadout = () => {
      const ro = $('atlas-lightcone-readout');
      if (!ro) return;
      if (sel.kind !== 'd' || sel.idx < 0) {
        ro.textContent = 'Select any declaration on the map to inspect its upstream premise cone, downstream unlock cone, and Kernel-Pure vs Conditioned count in the loaded snapshot.';
        return;
      }
      const idx = sel.idx;
      const upCone = ancestry(atlas, idx);
      const downCone = descendants(atlas, idx);
      const combined = new Uint8Array(atlas.N);
      let conePure = 0, coneConditioned = 0, coneUnrecorded = 0;
      for (let k = 0; k < atlas.nDecl; k++) {
        if (upCone.mask[k] || downCone.mask[k]) {
          combined[k] = Math.max(upCone.mask[k], downCone.mask[k]);
          const stK = S.STAT[k], trK = S.TRST[k];
          if (stK === STATUS.KERNEL_PURE && trK === TRUST.KERNEL_PURE) conePure++;
          else if (stK === STATUS.AXIOM || stK === STATUS.CARRIES_AXIOM || stK === STATUS.AXIOM_DISCHARGED || (trK >= 1 && trK <= 4) || stK === STATUS.SORRY_OPEN || stK === STATUS.SORRY_PERMANENT || stK === STATUS.SORRY_TAINTED || trK === TRUST.SORRY) coneConditioned++;
          else coneUnrecorded++;
        }
      }
      for (let k = atlas.nDecl; k < atlas.N; k++) {
        if (upCone.mask[k] || downCone.mask[k]) combined[k] = Math.max(upCone.mask[k], downCone.mask[k]);
      }
      if (lightConeActive) { setMask(combined); renderer.requestFrame(); }
      const upN = Math.max(0, upCone.count - 1);
      const downN = Math.max(0, downCone.count - 1);
      ro.innerHTML = ''
        + '<div style="color:var(--heading-color);font-weight:700">' + shortDeclName(atlas.name(idx)) + '</div>'
        + '<div class="a-lc-grid">'
        + '<div class="a-lc-metric"><span>Upstream</span><strong>' + upN.toLocaleString() + '</strong><span>premises</span></div>'
        + '<div class="a-lc-metric"><span>Downstream</span><strong>' + downN.toLocaleString() + '</strong><span>unlocks</span></div>'
        + '<div class="a-lc-metric"><span>Kernel-Pure / Cond</span><strong>' + conePure.toLocaleString() + ' / ' + coneConditioned.toLocaleString() + '</strong><span>' + (coneUnrecorded ? coneUnrecorded.toLocaleString() + ' unrecorded' : '0 unrecorded') + '</span></div>'
        + '</div>';
    };
    function clearSelection(opts) {
      sel = { kind: null, idx: -1 }; selNeighbours = [];
      setMask(null); renderer.setSelection(-1); renderer.setPulse(0); margin.setReach(null);
      if (els.status && / reaches \d+ statements in /.test(els.status.textContent || '')) setStatus('');
      inspect.close();
      updateLightConeReadout();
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
      // a cited datum reads the other way round: what leans on it (the evidence flood), like a bedrock star
      const isDatum = !bedrock && !!atlas.hasEmpirical && S.EMPR[i] === EMP_ROLE_MEASUREMENT;
      const bfs = (bedrock || isDatum) ? descendants(atlas, i) : ancestry(atlas, i);
      setMask(bfs.mask);
      renderer.setSelection(i);
      selNeighbours = sortedNeighbours(atlas, i, (bedrock || isDatum) ? 'down' : 'up', 12);
      if (bedrock) selNeighbours = []; else selNeighbours = selNeighbours.concat(sortedNeighbours(atlas, i, isDatum ? 'up' : 'down', 6));
      inspect.render({ kind: 'd', idx: i });
      updateLightConeReadout();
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
        else { const c = nodeCentre(i), scale = Math.max(camera.scale, 4); camera.flyTo({ cx: c.cx + (safeBox.r - safeBox.l) / (2 * scale), cy: c.cy + (safeBox.b - safeBox.t) / (2 * scale), scale }, 700); }
      }
      if (isDatum) {
        // the evidence flood: one wavefront per depth level, OUTWARD, in the flood colour; the title
        // block's MARGIN row becomes REACH while the datum is selected. "reaches", never "rests on".
        renderer.setPulse(performance.now(), -1);
        const mods = modulesTouched(atlas, bfs.mask).size;
        margin.setReach(bfs.count - 1);
        setStatus(atlas.name(i) + ' reaches ' + (bfs.count - 1) + ' statements in ' + mods + ' files');
      } else {
        if (!bedrock) pulse(i); else renderer.setPulse(0);
        margin.setReach(null);
        // a flood's "reaches N statements" line belongs to the datum that was selected, not to this node
        if (els.status && / reaches \d+ statements in /.test(els.status.textContent || '')) setStatus('');
      }
      const stName = STATUS_NAMES[S.STAT[i]];
      say((bedrock ? 'Bedrock constant ' : 'Statement ') + atlas.name(i) + ': ' + (STATUS_PLAIN[stName] || stName) + '. ' + (bedrock ? bfs.count - 1 + ' statements rest on it.' : 'Rests on ' + (bfs.count - 1) + ' statements and constants, ' + bfs.maxDepth + ' levels deep.'));
      if (opts.fromClick && window.innerWidth <= 599) { togglePanel('guide', false); togglePanel('legend', false); }
      if (book.isOpen()) book.reveal(bedrock ? 'b' : 'd', i);
    }
    function focusModule(m, opts) {
      opts = opts || {};
      if (m < 0 || m >= atlas.M) return;
      sel = { kind: 'm', idx: m }; selNeighbours = [];
      setMask(moduleMask(atlas, m).mask); renderer.setSelection(-1); renderer.setPulse(0); margin.setReach(null);
      inspect.render({ kind: 'm', idx: m });
      const r = S.MREG[m];
      crumbs([{ text: 'Atlas', fn: () => { clearSelection(); fit(); } }, { text: atlas.regionName(r), fn: () => focusRegion(r) }, { text: atlas.moduleFile(m).split('/').pop(), fn: () => {}, title: atlas.moduleName(m) }]);
      store.set({ focus: 'm:' + atlas.moduleName(m) });
      if (opts.fly !== false) fitNodes(S.MOFF[m], S.MOFF[m + 1], 1.2, 2.0);
      say('File ' + atlas.moduleName(m) + ' with ' + S.MCNT[m] + ' declarations.');
      if (book.isOpen()) book.reveal('m', m);
    }
    function focusRegion(r, opts) {
      opts = opts || {};
      if (r < 0 || r >= atlas.R) return;
      sel = { kind: 'r', idx: r }; selNeighbours = [];
      setMask(regionMask(atlas, r).mask); renderer.setSelection(-1); renderer.setPulse(0); margin.setReach(null);
      inspect.render({ kind: 'r', idx: r });
      crumbs([{ text: 'Atlas', fn: () => { clearSelection(); fit(); } }, { text: atlas.regionName(r), fn: () => {} }]);
      store.set({ focus: 'r:' + atlas.regionSlug(r) });
      if (opts.fly !== false) fitRegion(r);
      say('Continent ' + atlas.regionName(r) + ': ' + atlas.regionGloss(r));
      if (book.isOpen()) book.reveal('r', r);
    }
    function fitNodes(a, b, pad) {
      let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
      for (let i = a; i < b; i++) { const p = layoutT > 0.5 ? atlas.strataXY(i) : atlas.sunXY(i); if (p[0] < minX) minX = p[0]; if (p[0] > maxX) maxX = p[0]; if (p[1] < minY) minY = p[1]; if (p[1] > maxY) maxY = p[1]; }
      if (minX > maxX) return;
      const target = safeTarget({ minX, maxX, minY, maxY }, pad || 1.2, 12);
      camera.flyTo(target, 700);
    }
    function fitRegion(r) {
      let minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
      for (let i = 0; i < atlas.nDecl; i++) { if (S.REGN[i] !== r) continue; const p = layoutT > 0.5 ? atlas.strataXY(i) : atlas.sunXY(i); if (p[0] < minX) minX = p[0]; if (p[0] > maxX) maxX = p[0]; if (p[1] < minY) minY = p[1]; if (p[1] > maxY) maxY = p[1]; }
      if (minX > maxX) return;
      camera.flyTo(safeTarget({ minX, minY, maxX, maxY }, 1.15), 700);
    }
    function fit() {
      updateSafeArea();
      return camera.flyTo(safeTarget(worldBounds()), 700).then(() => {
        clearTimeout(camTimer); store.set({ v: camera.toV() }); store.flush();
      });
    }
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
        // two lines (pre-line CSS): what it is, then the mark it carries —
        // the shape language becomes learnable by pointing at things
        const shapeWord = SHAPE_WORD[shapeForNode(S.STAT[idx], S.KIND[idx])] || '';
        // a third line when the statement touches the world (the empirical layer)
        const empLine = (atlas.hasEmpirical && !bedrock) ? empiricalLine(S, idx) : '';
        els.tooltip.textContent = bedrock
          ? (S.FANI[idx] + ' statements rest on ' + atlas.name(idx))
          : (humanise(shortDeclName(atlas.name(idx))) + ' · ' + (STATUS_PLAIN[stName] || '') + '\n'
             + shapeWord + ' · ' + (KIND_NAMES[S.KIND[idx]] || '') + ' · ' + S.DPTH[idx] + ' steps up'
             + (empLine ? '\n' + empLine : ''));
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
      const target = store.get().layout === 'strata' ? 0 : 1;
      store.set({ layout: target ? 'strata' : 'sun' });
      els.btnLayout.setAttribute('aria-pressed', target ? 'true' : 'false');
      margin.setLayout(target ? 'strata' : 'sun');
      say(target ? 'Layout: cross-section — left to right is the angle around the sun, up is depth.' : 'Layout: sun.');
    }
    function animateLayout(target) {
      cancelAnimationFrame(layoutAnim);
      const from = layoutT, t0 = performance.now(), ms = motionOK ? 700 : 0;
      // strata is a 2R × R skyline: fit it to the viewport width (with headroom for
      // the tower labels) instead of inheriting the sun's square framing
      const R = atlas.world.R_MAX;
      const camFrom = { cx: camera.cx, cy: camera.cy, scale: camera.scale };
      updateSafeArea();
      const camTo = safeTarget(target ? { minX: -R, maxX: R, minY: -R * 1.15, maxY: R * 0.12 } : world);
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
      labels.setNames(m); legend.setNames(m); guide.setNames(m); inspect.setNames(m); callouts.setNames(m);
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
      const rows = [['←→↑↓', 'pan (↑↓ jump to the strongest dependency / dependent when a statement is selected)'], ['+ / −', 'zoom'], ['0', 'fit the whole atlas'], ['1 2 3', 'snap to continents / files / statements'], ['Esc', 'clear selection'], ['/', 'search'], [', / .', 'cycle labelled statements'], ['Tab', 'move between controls'], ['Enter', 'open the highlighted statement from the map'], ['[ ]', 'step the time-lapse (Shift: ×10)'], ['L', 'radial map ⇄ depth section'], ['S', 'night ⇄ blueprint palette'], ['X', '4-axis Epistemic X-Ray HUD'], ['B', 'the companion book'], ['← → (in a tour)', 'previous / next stop'], ['T', 'session history'], ['G', 'guide'], ['N', 'plain ⇄ Lean names'], ['P', 'pulse the selected statement’s ancestry'], ['?', 'this card']];
      const table = document.createElement('table');
      for (const [k, v] of rows) { const tr = document.createElement('tr'); const td1 = document.createElement('td'); const kb = document.createElement('kbd'); kb.textContent = k; td1.appendChild(kb); const td2 = document.createElement('td'); td2.textContent = v; tr.append(td1, td2); table.appendChild(tr); }
      body.appendChild(table);
      els.keys.append(head, body);
    }

    // ---- debug HUD
    let debugHud = null;
    if (store.get().debug) { debugHud = document.createElement('div'); debugHud.id = 'atlas-hud'; els.stage.appendChild(debugHud); }
    function updateHud() { const s = renderer.stats; debugHud.textContent = 'fps ' + s.fps + '  p50 ' + s.p50.toFixed(1) + 'ms  p95 ' + s.p95.toFixed(1) + 'ms  draws ' + s.draws + (s.gpuMs !== null ? '  gpu ' + s.gpuMs.toFixed(1) + 'ms' : '') + '\nband ' + camera.band() + '  scale ' + camera.scale.toFixed(3) + '  labels ' + labels.count() + '  N ' + atlas.N + '  E ' + atlas.S.ETGT.length + '  stars ' + atlas.S.STGT.length + '\nlabel-pass  last ' + labelMs.last.toFixed(2) + 'ms  p50 ' + labelMs.p50.toFixed(2) + 'ms  p95 ' + labelMs.p95.toFixed(2) + 'ms\n' + (ctx.info().renderer || ''); }

    // ---- initial view
    // `initial` is the parsed URL, captured before anything ran; store.get()
    // hands back the LIVE state object, which the margin has already written a
    // zone into by now. Reading the deep link from the live object made the
    // atlas boot inside whatever cell the fitted camera happened to sit in.
    const st0 = store.get();
    margin.setFrontier(nFrontier);
    margin.setLens(initial.lens);
    legend.setLens(initial.lens);
    margin.setStage(stageName);
    margin.setLayout(initial.layout);
    guide.setLens(initial.lens);
    if (!(initial.v && camera.fromV(initial.v))) { updateSafeArea(); fitWorldSafe(); }
    // ?zone=QFT/4 is a citable address: it frames that cell of the drawing.
    // An unknown zone is ignored rather than throwing the reader somewhere.
    if (initial.zone && !initial.v) {
      zoneEcho = initial.zone;
      const z = margin.zones.zoneCentre(initial.zone, { width: camera.width, height: camera.height });
      if (z) camera.setView(z.cx, z.cy, z.scale);
    }
    // the locator and the live rows only make sense once the view is settled
    margin.setCamera(camera);
    updateSafeArea();
    crumbs([{ text: 'Atlas', fn: () => fit() }]);
    if (initial.book) toggleBook(true);
    applyFocus(initial.focus, !initial.v);
    if (initial.tour) { const ti = tour.byId(initial.tour); if (ti >= 0) tour.start(ti, initial.stop || 0); }
    void st0;
    store.subscribe((s, keys) => {
      if (keys.includes('focus') && ((s.focus || null) !== currentFocusString())) applyFocus(s.focus, true);
      if (keys.includes('layout')) { const t = s.layout === 'strata' ? 1 : 0; els.btnLayout.setAttribute('aria-pressed', String(!!t)); margin.setLayout(s.layout); animateLayout(t); }
      if (keys.includes('lens')) {
        if (s.lens === 'empirical' && !atlas.hasEmpirical) { store.set({ lens: 'purity' }, { push: false }); setStatus('This atlas carries no experimental data — showing honesty instead.'); }
        else { renderer.setLens(s.lens); margin.setLens(s.lens); guide.setLens(s.lens); legend.setLens(s.lens); }
      }
      if (keys.includes('stage') && s.stage !== stageName) setStage(s.stage);
      if (keys.includes('names')) { labels.setNames(s.names); legend.setNames(s.names); guide.setNames(s.names); inspect.setNames(s.names); callouts.setNames(s.names); els.btnNames.setAttribute('aria-pressed', String(s.names === 'lean')); }
      if (keys.some((k) => ['lens', 'layout', 'names', 'focus'].includes(k))) refreshWorkspace();
      if (keys.includes('zone') && s.zone && s.zone !== zoneEcho && !keys.includes('v')) {
        zoneEcho = s.zone;
        const z = margin.zones.zoneCentre(s.zone, { width: camera.width, height: camera.height });
        if (z && margin.zone() !== s.zone) camera.flyTo({ cx: z.cx, cy: z.cy, scale: z.scale }, 500);
      }
      if (keys.includes('t')) { renderer.setSession(s.t === null ? 65535 : s.t); }
      if (keys.includes('v') && s.v && s.v !== camera.toV()) camera.fromV(s.v);
      if (keys.includes('book') && s.book !== !els.book.hidden) toggleBook(s.book);
      if (keys.includes('tour') || keys.includes('stop')) {
        const cur = tour.current();
        if (!s.tour) { if (cur) tour.exit(); }
        else if (!cur || cur.id !== s.tour) { const ti = tour.byId(s.tour); if (ti >= 0) tour.start(ti, s.stop || 0); }
        else if (s.stop !== null && s.stop !== undefined && s.stop !== cur.stop) tour.goto(s.stop);
      }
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
    // The boot waterfall, read back from the loader's performance.mark()s —
    // measured attribution for the load path, not guesswork. Null-safe where
    // a stage never ran (fixture loads, absent Performance API).
    function loadTimings() {
      try {
        const at = (n) => { const e = performance.getEntriesByName(n, 'mark'); return e.length ? e[e.length - 1].startTime : null; };
        const dur = (a, b) => { const x = at(a), y = at(b); return (x !== null && y !== null) ? Math.round(y - x) : null; };
        return {
          manifestMs: dur('atlas:manifest:start', 'atlas:manifest:end'),
          binMs: dur('atlas:bin:start', 'atlas:bin:end'),
          parseMs: dur('atlas:parse:start', 'atlas:parse:end'),
          gpuBuildMs: dur('atlas:gpu:start', 'atlas:gpu:end'),
          firstFrameAt: at('atlas:first-frame') === null ? null : Math.round(at('atlas:first-frame')),
        };
      } catch (e) { return null; }
    }
    debug.loadTimings = loadTimings;
    debug.sample = () => ({ lit: renderer.sampleLit() });
    // the pixel the GPU actually paints in an empty corner of the stage
    debug.ground = () => renderer.sampleLit({ detail: true }).corner;
    debug.labels = (withKinds) => (withKinds ? labels.kinds() : labels.count());
    debug.frontierCount = () => nFrontier;
    debug.zoneOf = (x, y) => margin.zones.zoneOfXY(x, y);
    debug.calloutCount = () => callouts.count();
    debug.stage = () => stageName;
    debug.setStage = setStage;
    debug.titleBlock = () => (els.titleBlock ? els.titleBlock.textContent || '' : '');
    debug.dimensions = () => (renderer.dimensions || []).length;
    debug.inspect = (i) => { inspect.render({ kind: 'd', idx: i }); return inspect.text(); };
    debug.stats = () => Object.assign({}, renderer.stats, { band: camera.band(), scale: camera.scale, labels: labels.count(), N: atlas.N, E: S.ETGT.length, SE: S.STGT.length, gl: ctx.info(), labelMs: { last: labelMs.last, p50: labelMs.p50, p95: labelMs.p95, n: labelMs.n }, load: loadTimings() });
    debug.labelMs = () => ({ last: labelMs.last, p50: labelMs.p50, p95: labelMs.p95, n: labelMs.n, candidates: labels.candidates() });
    // Drop the warm-up samples. The first pass pays for font load and a cold
    // advance cache and is 5-10x the steady state, and it never leaves a
    // 120-sample rolling window on its own — so a harness that wants a budget
    // number resets after warming rather than averaging the cold pass in.
    debug.resetLabelMs = () => { labelMs._t.length = 0; labelMs.p50 = labelMs.p95 = labelMs.last = 0; labelMs.n = 0; };
    debug.focusNode = focusNode; debug.focusModule = focusModule; debug.focusRegion = focusRegion; debug.clear = clearSelection; debug.fit = fit;
    debug.setSession = (v) => { renderer.setSession(v); labelsDirty = true; };
    debug.setLayout = (t) => { layoutT = t; renderer.setLayoutT(t); margin.setLayout(t > 0.5 ? 'strata' : 'sun'); labelsDirty = true; };
    debug.frame = () => new Promise((r) => { renderer.invalidate(); const off = renderer.onFrame(() => { off(); r(); }); });
    debug.book = () => ({ open: book.isOpen(), chapters: book.chapterCount(), authored: book.authoredCount(), route: activeRoute });
    debug.tour = () => tour.current();
    debug.startTour = (k, st2) => tour.start(k, st2 || 0); debug.tourNext = () => tour.next(); debug.tourExit = () => tour.exit();
    debug.toggleBook = toggleBook; debug.showRoute = showRoute; debug.peekRegion = peekRegion;
    validation.redraw(!initial.v);
    debug.toggleDrawing = toggleDrawing;
    // the empirical layer, for the harness: is it on, what the bin says, what the sheet shows
    debug.empirical = () => ({
      on: !!atlas.hasEmpirical, roles: atlas.validation ? atlas.validation.roles : null,
      markRows: document.querySelectorAll('#atlas-legend .a-leg-mark').length,
      markCounts: legend.counts.mark ? Array.from(legend.counts.mark) : null,
      notes: els.notes ? els.notes.querySelectorAll('li').length : 0,
      titleRows: els.titleBlock ? Array.from(els.titleBlock.querySelectorAll('.a-tb-rows dt')).map((d) => d.textContent) : [],
    });
    debug.hover = (i) => { setHover(i, 40, 40, true); return (i >= 0 && els.tooltip && !els.tooltip.hidden) ? els.tooltip.textContent : ''; };
    debug.lens = () => store.get().lens;
    // the evidence flood, for the harness: focus a node without flying and report the pulse state
    debug.flood = (i) => { focusNode(i, { fly: false }); const st2 = renderer.state; return { pulseDir: st2.pulseDir, pulseOn: st2.pulseOn, maskCount: st2.maskCount, sel: st2.sel }; };
    api.labels = labels; api.inspect = inspect; api.legend = legend; api.timeline = timeline; api.margin = margin; api.callouts = callouts; api.book = book; api.tour = tour;
    // last-resort safety: if the first frame never fires (context lost at once), resolve anyway
    setTimeout(() => { if (!firstFrame) resolveReady(); }, 4000);
  }

  function rendererPositions(renderer) { return renderer.positions || null; }
  function ringsOf(renderer) { return renderer.ringGrid || []; }
}

if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
