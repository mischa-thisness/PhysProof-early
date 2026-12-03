// PhysProof-Argon — Unified 3D WebGL2 + WebAssembly Live Experience Client
// Integrates the Proof Atlas (PATL v2 binary, the same artefact /atlas reads), the
// sorry-db Milestone Dependency Graph (/api/state), Live Cognitive Activity Emitter
// (/api/events), Live Lean 4 Source Inspector (/api/file), 11 Interactive Header Stat
// Lenses, 631-Term Glossary Constellation, and 28 Companion/Pillar Papers. Counts come
// from the data at load time. ./decode.js reads every atlas section against the
// binary contract (../atlas/data/format.js) and builds each body record, count,
// colour and position; this file draws what decode.js returns.

import { load as loadAtlas } from '../atlas/data/loader.js';
import {
  classifyAll,
  atlasTotals,
  headerCounts,
  hudMetrics,
  headerPills,
  sessionTag,
  fmtNum,
  empiricalRows,
  trustLabel,
  TRUST_ORDER,
  BUCKETS,
  BUCKET_INFO,
  bucketLabel,
  STAT_LENS,
  LENS_FILTER,
  bucketFilter,
  trustFilter,
  regionFilter,
  phaseFilter,
  litSummary,
  litText,
  drawerLists,
  phaseCounts,
  graphNodesOf,
  lensColor,
  lensVisible,
  sessionMax,
  badgeClass,
  bucketBadgeCss,
  dockBadgeText,
  regionSectors,
  labelWorld,
  planBodies,
  moduleIndex,
  atlasBody,
  graphNodeBody,
  starBody,
  bodyStyle,
  edgeTint,
  linkedBodies,
  bodyTarget,
  inspectorMetrics
} from './decode.js';
import { createArgonPhysicsKernel, MAX_BODIES } from './wasm-kernel.js';
import { createArgonGL3D } from './gl3d.js';
import { renderArgonFallback } from './fallback.js';
import {
  ARGON_GLOSSARY,
  ARGON_PAPERS,
  ARGON_PILLARS,
  ARGON_READING_PATHS
} from './catalog-data.js';

const DEFAULT_REGION_NAMES = [
  'Yang–Mills & QFT',
  'Information & Bridges',
  'Standard Model & GUT',
  'Gravity & Cosmology',
  'Quantum Foundations',
  'Condensed Matter & Astro',
  'Thermodynamics & Emergence',
  'Mathematics & Foundations',
  'Empirical Validation'
];

// Bucket, trust and region colours, body records, layout and header counts live
// in ./decode.js, where tests/argon-decode.mjs pins what they do.

const EVENT_COLORS = {
  proved:      [0.20, 0.92, 0.62],
  milestone:   [0.98, 0.82, 0.24],
  discovery:   [0.24, 0.88, 0.98],
  insight:     [0.72, 0.52, 0.98],
  strategy:    [0.38, 0.72, 0.98],
  connection:  [0.22, 0.90, 0.78],
  pivot:       [0.98, 0.64, 0.24],
  stuck:       [0.98, 0.36, 0.46],
  deadend:     [0.92, 0.28, 0.38],
  surprise:    [0.98, 0.48, 0.82],
  calibration: [0.58, 0.78, 0.96],
  explain:     [0.42, 0.88, 0.68],
  pattern:     [0.64, 0.60, 0.98],
  thinking:    [0.38, 0.78, 0.98]
};

function esc(s) {
  return String(s == null ? '' : s)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function normalizeNewestFirst(list) {
  if (!Array.isArray(list) || list.length < 2) return Array.isArray(list) ? list : [];
  const firstTs = String(list[0]?.timestamp || list[0]?.received_at || '');
  const lastTs = String(list[list.length - 1]?.timestamp || list[list.length - 1]?.received_at || '');
  return firstTs && lastTs && firstTs < lastTs ? list.slice().reverse() : list;
}

// Inline SVG from the live feed (/api/events) and the catalog is untrusted
// markup. Mirror the classic client's ppSanitizeSvg: DOMPurify's SVG profile
// when the deferred library has loaded, otherwise a fail-closed strip of
// active content (integrator fix-forward on physproof-argon-3d-2026-10-22).
// Scope any <style> inside a sanitized SVG to that artwork (mirrors the
// classic client's ppScopeSvgStyles): without it, a feed SVG's stylesheet
// would apply to the whole Argon document. Engines without CSSScopeRule drop
// the style element and keep attribute/inline styling.
function scopeSvgStyles(svg) {
  if (svg.indexOf('<style') === -1) return svg;
  const parsed = new DOMParser().parseFromString(svg, 'image/svg+xml');
  if (parsed.querySelector('parsererror')) return '';
  const root = parsed.documentElement;
  Array.from(root.querySelectorAll('style')).forEach((style) => {
    if (typeof CSSScopeRule === 'undefined' || typeof CSSStyleSheet === 'undefined') {
      style.remove();
      return;
    }
    try {
      const original = new CSSStyleSheet();
      original.replaceSync(style.textContent);
      const scoped = new CSSStyleSheet();
      scoped.replaceSync('@scope {}');
      const scope = scoped.cssRules[0];
      const insert = (rule) => {
        if (rule instanceof CSSScopeRule && rule.start === null && rule.end === null) {
          Array.from(rule.cssRules).forEach(insert);
          return;
        }
        try { scope.insertRule(rule.cssText, scope.cssRules.length); } catch (_) {}
      };
      Array.from(original.cssRules).forEach(insert);
      style.textContent = scope.cssText;
      const artwork = style.closest('svg');
      if (artwork) artwork.appendChild(style);
      else style.remove();
    } catch (_) { style.remove(); }
  });
  return new XMLSerializer().serializeToString(root);
}

function sanitizeSvg(svg) {
  if (!svg) return '';
  if (typeof DOMPurify !== 'undefined') {
    return scopeSvgStyles(DOMPurify.sanitize(svg, { USE_PROFILES: { svg: true, svgFilters: true }, ADD_ATTR: ['style'] }));
  }
  return scopeSvgStyles(sanitizeSvgFallback(svg));
}

// Fail-closed fallback without DOMPurify, the same walk as the SPA's
// ppSanitizeSvgFallback (client-app.js): parse as XML, remove active and
// animation elements, drop on* attributes and any href that is not a
// fragment or http(s) URL; unparseable input renders as nothing.
// The output is parsed again as HTML, so comments and processing
// instructions are removed, CDATA becomes text, tags that leave SVG parsing
// are removed, title/desc keep only text and attribute values with '<' are
// dropped (see the SPA's comment for why each one matters).
const SVG_BLOCKED = new Set(['script', 'foreignobject', 'iframe', 'embed', 'object', 'animate', 'set',
  'animatemotion', 'animatetransform', 'animatecolor', 'handler', 'listener', 'discard']);
const SVG_BREAKOUT = new Set(['b', 'big', 'blockquote', 'body', 'br', 'center', 'code', 'dd', 'div', 'dl', 'dt', 'em',
  'font', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'head', 'hr', 'i', 'img', 'li', 'listing', 'menu', 'meta', 'nobr',
  'ol', 'p', 'pre', 'ruby', 's', 'small', 'span', 'strike', 'strong', 'sub', 'sup', 'table', 'tt', 'u', 'ul', 'var']);
function svgStripNodes(node) {
  const textOnly = ['title', 'desc'].includes(String(node.localName).toLowerCase());
  for (const n of Array.from(node.childNodes)) {
    if (n.nodeType === 4) node.replaceChild(node.ownerDocument.createTextNode(n.data), n);
    else if (n.nodeType === 1 && !textOnly) svgStripNodes(n);
    else if (n.nodeType !== 3) node.removeChild(n);
  }
}
function sanitizeSvgFallback(svg) {
  let doc;
  try { doc = new DOMParser().parseFromString(String(svg), 'image/svg+xml'); } catch (_) { return ''; }
  if (!doc || doc.getElementsByTagName('parsererror').length) return '';
  const root = doc.documentElement;
  if (!root || String(root.localName).toLowerCase() !== 'svg') return '';
  svgStripNodes(root);
  for (const el of [root, ...root.getElementsByTagName('*')]) {
    const tag = String(el.localName).toLowerCase();
    if (SVG_BLOCKED.has(tag) || SVG_BREAKOUT.has(tag)) { el.parentNode?.removeChild(el); continue; }
    for (const a of Array.from(el.attributes)) {
      const name = String(a.localName || a.name).toLowerCase();
      const compact = String(a.value).replace(/[^!-~]/g, '').toLowerCase();
      const drop = name.startsWith('on') || String(a.value).includes('<')
        || (['href', 'src', 'action', 'formaction'].includes(name)
          && !(compact.startsWith('#') || compact.startsWith('https:') || compact.startsWith('http:')))
        || (name === 'style' && (compact.includes('javascript:') || compact.includes('expression(')));
      if (drop) el.removeAttributeNode(a);
    }
  }
  return new XMLSerializer().serializeToString(root);
}

function highlightLeanCode(code, declMapForFile, activeLine) {
  const lines = String(code || '').split('\n');
  const kwRe = /\b(theorem|lemma|def|axiom|structure|class|instance|inductive|where|by|have|show|from|let|in|fun|match|with|if|then|else|open|namespace|end|section|variable|noncomputable|private|protected|scoped|macro|syntax|elab|deriving|return|do|for|try|catch|sorry)\b/g;
  const tacRe = /\b(rw|simp|exact|apply|intro|intros|refine|constructor|cases|rcases|obtain|induction|linarith|nlinarith|norm_num|omega|ring|aesop|decide|trivial|ext|funext|congr|calc|suffices|contrapose|push_neg|by_contra|exfalso)\b/g;

  const out = [];
  for (let i = 0; i < lines.length; i++) {
    const lineNo = i + 1;
    const raw = lines[i];
    const decl = declMapForFile ? declMapForFile.get(lineNo) : null;
    const isFocused = activeLine === lineNo;

    const safe = esc(raw);
    const cIdx = safe.indexOf('--');
    let codePart = cIdx >= 0 ? safe.slice(0, cIdx) : safe;
    const commPart = cIdx >= 0 ? '<span class="ln-com">' + safe.slice(cIdx) + '</span>' : '';

    codePart = codePart
      .replace(kwRe, '<span class="ln-kw">$1</span>')
      .replace(tacRe, '<span class="ln-tac">$1</span>');

    let badgeHtml = '';
    if (decl) {
      badgeHtml = `<button class="ln-decl-badge ${badgeClass(decl.honestyBucket)}" data-body-idx="${decl.bodyIdx}" title="Fly to ${esc(decl.name)} in 3D Cosmos">${esc(dockBadgeText(decl))}</button>`;
    }

    out.push(
      `<div class="ln-row${isFocused ? ' ln-row-active' : ''}${decl ? ' ln-row-decl' : ''}" id="argon-ln-${lineNo}" data-line="${lineNo}"${decl ? ` data-body-idx="${decl.bodyIdx}"` : ''}>` +
        `<span class="ln-num">${lineNo}</span>` +
        `<span class="ln-gutter">${badgeHtml}</span>` +
        `<span class="ln-code">${codePart}${commPart}</span>` +
      `</div>`
    );
  }
  return out.join('');
}

export async function bootPhysProofArgon() {
  const statusEl = document.getElementById('argon-boot-status');
  const setBootStatus = (msg) => {
    if (statusEl) statusEl.textContent = msg;
  };

  if (!document.getElementById('argon-bucket-css')) {
    const bucketCss = document.createElement('style');
    bucketCss.id = 'argon-bucket-css';
    bucketCss.textContent = bucketBadgeCss();
    document.head.appendChild(bucketCss);
  }

  setBootStatus('Compiling embedded WebAssembly 3D physics & raycast kernel…');
  const physicsKernel = await createArgonPhysicsKernel();

  const canvas = document.getElementById('argon-gl-canvas');
  const dpr = Math.min(window.devicePixelRatio || 1, 2);

  const appState = {
    atlas: null,
    atlasTotals: null,
    drawnDecl: 0,
    atlasToBody: null,
    starCount: 0,
    regionNames: DEFAULT_REGION_NAMES.slice(),
    sectors: [],
    stateData: null,
    intelData: null,
    events: [],
    bodies: [],
    moduleToAtlasIdxs: new Map(),
    nameToBodyIdx: new Map(),
    milestoneBodies: [],
    graphLoaded: false,
    backboneEdges: [],
    geometry: 'cosmos',
    lens: 'honesty',
    filterPredicate: null,
    filterLabel: '',
    searchQuery: '',
    timelapseSession: 1,
    maxSession: null,
    timelapsePlaying: false,
    hoveredIdx: -1,
    selectedIdx: -1,
    activePaper: null,
    activeGlossary: null,
    activeEventIdx: 0,
    autoEmit: true,
    followLiveSource: true,
    currentLeanFile: 'PhysProof/Algebra/LieGroup/CompactSimple.lean',
    currentLeanLine: 1,
    currentLeanContent: '',
    activeRightTab: 'inspector',
    activeStatModal: 'proved',
    shockwaves: [],
    activeFilaments: [],
    paused: typeof window !== 'undefined' && new URLSearchParams(window.location.search).get('paused') === '1',
    leftDockCollapsed: typeof window !== 'undefined' && window.innerWidth <= 1120,
    rightDockCollapsed: typeof window !== 'undefined' && window.innerWidth <= 900,
    mobileView: '3d',
    safeBounds: { left: 322, right: 1180, top: 120, bottom: 850 }
  };

  let pinSelectedEl = null;
  let pinHoveredEl = null;
  const continentTagEls = [];

  const forceNoGl = typeof window !== 'undefined' && new URLSearchParams(window.location.search).get('nogl') === '1';
  setBootStatus('Initializing WebGL2 instanced multi-pass renderer…');
  const glEngine = forceNoGl ? null : createArgonGL3D(canvas, physicsKernel);
  if (!glEngine) {
    const fallbackHost = document.getElementById('argon-fallback');
    renderArgonFallback(fallbackHost, {
      regionNames: appState.regionNames,
      papers: ARGON_PAPERS.concat(ARGON_PILLARS),
      forced: forceNoGl,
      reason: 'nogl'
    });
    Promise.allSettled([
      loadAtlas(),
      fetch('/api/state?include=sessions,events,sysmetrics').then((r) => (r.ok ? r.json() : null))
    ]).then(([aRes, stRes]) => {
      const loadedAtlas = aRes && aRes.value ? (aRes.value.atlas || aRes.value) : null;
      const loadedState = stRes && stRes.value ? stRes.value : null;
      renderArgonFallback(fallbackHost, {
        atlas: loadedAtlas,
        stateData: loadedState,
        regionNames: appState.regionNames,
        papers: ARGON_PAPERS.concat(ARGON_PILLARS),
        forced: forceNoGl,
        reason: 'nogl'
      });
    }).catch(() => {});
    return;
  }

  let lastTopH = 0;
  let lastBotH = 0;

  function getViewportBucket(w) {
    if (w <= 900) return 'mobile';
    if (w <= 1120) return 'medium';
    return 'wide';
  }
  let lastViewportBucket = getViewportBucket(window.innerWidth || 1280);

  function syncViewportLayout(snap = false) {
    const w = Math.max(window.innerWidth || 1280, 1);
    const h = Math.max(window.innerHeight || 800, 1);

    const topBar = document.getElementById('argon-top-bar');
    const bottomBar = document.getElementById('argon-bottom-bar');
    const leftDock = document.getElementById('argon-left-dock');
    const rightDock = document.getElementById('argon-right-dock');
    const restoreLeft = document.getElementById('argon-restore-left');
    const restoreRight = document.getElementById('argon-restore-right');
    const zenBtn = document.getElementById('argon-zen-btn');
    const paperModal = document.getElementById('argon-paper-reader-modal');

    const bucket = getViewportBucket(w);
    if (bucket !== lastViewportBucket) {
      lastViewportBucket = bucket;
      const paperOpen = paperModal && !paperModal.hidden;
      if (bucket === 'mobile') {
        appState.leftDockCollapsed = true;
        appState.rightDockCollapsed = true;
        appState.mobileView = '3d';
        document.querySelectorAll('[data-mob-view]').forEach((btn) => {
          btn.classList.toggle('active', btn.getAttribute('data-mob-view') === '3d');
        });
      } else if (bucket === 'medium') {
        appState.leftDockCollapsed = true;
        appState.rightDockCollapsed = false;
      } else {
        appState.leftDockCollapsed = !!paperOpen;
        appState.rightDockCollapsed = false;
      }
    }

    if (w <= 900 && !appState.leftDockCollapsed && !appState.rightDockCollapsed) {
      appState.leftDockCollapsed = true;
    }

    const topH = topBar ? Math.ceil(topBar.getBoundingClientRect().height) : 112;
    const botH = bottomBar ? Math.ceil(bottomBar.getBoundingClientRect().height) : 48;
    if (topH !== lastTopH) {
      lastTopH = topH;
      document.documentElement.style.setProperty('--argon-top-h', `${topH}px`);
    }
    if (botH !== lastBotH) {
      lastBotH = botH;
      document.documentElement.style.setProperty('--argon-bottom-h', `${botH}px`);
    }

    if (leftDock) {
      leftDock.classList.toggle('dock-collapsed', !!appState.leftDockCollapsed);
    }
    if (rightDock) {
      rightDock.classList.toggle('dock-collapsed', !!appState.rightDockCollapsed);
    }
    if (restoreLeft) {
      restoreLeft.hidden = !appState.leftDockCollapsed || w <= 900;
    }
    if (restoreRight) {
      restoreRight.hidden = !appState.rightDockCollapsed || w <= 900;
    }
    if (zenBtn) {
      zenBtn.classList.toggle('active', !!(appState.leftDockCollapsed && appState.rightDockCollapsed));
    }

    let leftOcc = 0;
    let rightOcc = 0;
    let botOcc = botH + 8;

    if (w > 900) {
      if (paperModal && !paperModal.hidden) {
        const pr = paperModal.getBoundingClientRect();
        leftOcc = Math.max(leftOcc, pr.right);
      } else if (leftDock && !appState.leftDockCollapsed) {
        const lr = leftDock.getBoundingClientRect();
        leftOcc = Math.max(0, lr.width + 20);
      }
      if (rightDock && !appState.rightDockCollapsed) {
        const rr = rightDock.getBoundingClientRect();
        rightOcc = Math.max(0, rr.width + 20);
      }
    } else {
      botOcc = botH + 54;
      if ((leftDock && !appState.leftDockCollapsed) || (rightDock && !appState.rightDockCollapsed)) {
        botOcc = Math.round(h * 0.48) + botH + 46;
      }
    }

    appState.safeBounds = {
      left: leftOcc,
      right: Math.max(leftOcc + 120, w - rightOcc),
      top: topH + 8,
      bottom: Math.max(topH + 120, h - botOcc)
    };

    const ndcShiftX = (leftOcc - rightOcc) / w;
    const ndcShiftY = (botOcc - topH) / h;
    glEngine.setViewportCenterOffset(ndcShiftX, ndcShiftY, snap);
    if (appState.bodies.length > 0) {
      updateProjected3DLabels();
    }
  }

  function toggleLeftDock(forceCollapsed) {
    lastViewportBucket = getViewportBucket(window.innerWidth || 1280);
    appState.leftDockCollapsed = typeof forceCollapsed === 'boolean' ? forceCollapsed : !appState.leftDockCollapsed;
    if ((window.innerWidth || 1280) <= 900 && !appState.leftDockCollapsed) {
      appState.rightDockCollapsed = true;
    }
    syncViewportLayout(true);
  }

  function toggleRightDock(forceCollapsed) {
    lastViewportBucket = getViewportBucket(window.innerWidth || 1280);
    appState.rightDockCollapsed = typeof forceCollapsed === 'boolean' ? forceCollapsed : !appState.rightDockCollapsed;
    if ((window.innerWidth || 1280) <= 900 && !appState.rightDockCollapsed) {
      appState.leftDockCollapsed = true;
    }
    syncViewportLayout(true);
  }

  function toggleZenMode(forceZen) {
    lastViewportBucket = getViewportBucket(window.innerWidth || 1280);
    const currentlyZen = appState.leftDockCollapsed && appState.rightDockCollapsed;
    const targetZen = typeof forceZen === 'boolean' ? forceZen : !currentlyZen;
    appState.leftDockCollapsed = targetZen;
    appState.rightDockCollapsed = targetZen;
    syncViewportLayout(true);
  }

  function setMobileView(viewId) {
    lastViewportBucket = getViewportBucket(window.innerWidth || 1280);
    appState.mobileView = viewId;
    document.querySelectorAll('[data-mob-view]').forEach((btn) => {
      btn.classList.toggle('active', btn.getAttribute('data-mob-view') === viewId);
    });
    if (viewId === '3d') {
      appState.leftDockCollapsed = true;
      appState.rightDockCollapsed = true;
    } else if (viewId === 'left') {
      appState.leftDockCollapsed = false;
      appState.rightDockCollapsed = true;
    } else {
      appState.leftDockCollapsed = true;
      appState.rightDockCollapsed = false;
      switchRightTab(viewId);
    }
    syncViewportLayout(true);
  }

  var rafId = 0;

  function setPaused(paused) {
    appState.paused = typeof paused === 'boolean' ? paused : !appState.paused;
    document.body.classList.toggle('argon-paused', appState.paused);
    const pauseBtn = document.getElementById('argon-pause-btn');
    if (pauseBtn) {
      pauseBtn.classList.toggle('active', appState.paused);
      pauseBtn.textContent = appState.paused ? '▶ Resume' : '⏸ Pause';
    }
    if (appState.paused) {
      if (rafId) {
        cancelAnimationFrame(rafId);
        rafId = 0;
      }
      renderOnce();
    } else {
      lastTime = performance.now();
      if (!rafId) {
        rafId = requestAnimationFrame(frame);
      }
    }
  }

  function renderOnce() {
    const now = performance.now();
    const motion = physicsKernel.stepPhysics(glEngine.getBodyCount(), 0.016, 7.8, 0.82, 0.42);
    if (motion > 1e-4) glEngine.markInstancesDirty();
    if (appState.activeFilaments.length > 0 || appState.shockwaves.length > 0) {
      glEngine.setDynamicFilaments(appState.activeFilaments, appState.shockwaves);
    }
    glEngine.renderFrame(now * 0.001, 0.016);
    updateProjected3DLabels();
  }

  syncViewportLayout(true);
  window.addEventListener('resize', () => {
    syncViewportLayout(true);
  });

  if (typeof ResizeObserver !== 'undefined') {
    const ro = new ResizeObserver(() => syncViewportLayout(false));
    const tb = document.getElementById('argon-top-bar');
    const bb = document.getElementById('argon-bottom-bar');
    if (tb) ro.observe(tb);
    if (bb) ro.observe(bb);
  }

  window.ARGON_APP = {
    appState,
    physicsKernel,
    glEngine,
    selectBody,
    setGeometry,
    setLens,
    openLeanFileInDock,
    selectPaperIn3D,
    selectGlossaryIn3D,
    triggerCascadeFromBody,
    openStatLens,
    toggleLeftDock,
    toggleRightDock,
    toggleZenMode,
    setMobileView,
    setPaused,
    syncViewportLayout,
    renderOnce
  };

  setBootStatus('Fetching live Proof Atlas binary & Node Dependency Graph…');

  const [atlasRes, stateRes, intelRes, eventsRes] = await Promise.allSettled([
    loadAtlas(),
    fetch('/api/state?include=sessions,events,sysmetrics').then((r) => (r.ok ? r.json() : null)),
    fetch('/api/intelligence').then((r) => (r.ok ? r.json() : null)),
    fetch('/api/events?limit=160').then((r) => (r.ok ? r.json() : null))
  ]);

  if (atlasRes.status === 'fulfilled' && atlasRes.value) {
    appState.atlas = atlasRes.value.atlas || atlasRes.value;
    if (appState.atlas && appState.atlas.R) {
      const names = [];
      for (let r = 0; r < appState.atlas.R; r++) {
        names.push(appState.atlas.regionName(r));
      }
      if (names.length > 0) appState.regionNames = names;
    }
  }
  if (stateRes.status === 'fulfilled' && stateRes.value) {
    appState.stateData = stateRes.value;
  }
  if (intelRes.status === 'fulfilled' && intelRes.value) {
    appState.intelData = intelRes.value;
  }
  if (eventsRes.status === 'fulfilled' && eventsRes.value) {
    const evList = Array.isArray(eventsRes.value)
      ? eventsRes.value
      : (eventsRes.value.events || []);
    appState.events = evList;
  }
  if ((!appState.events || appState.events.length === 0) && appState.stateData) {
    appState.events = appState.stateData.events || appState.stateData.recentEvents || [];
  }

  // Continent sectors in the atlas's own angles (RANG), or even ones without it.
  appState.sectors = regionSectors(appState.atlas, appState.regionNames.length);
  buildUnifiedCosmos();
  computeGeometryTargets(appState.geometry, true);
  applyShaderLens(appState.lens);
  renderHeaderStats();
  renderLeftActivityStream();
  renderRightStudio();
  bindUIInteractions();
  syncViewportLayout(true);

  if (appState.milestoneBodies.length > 0) {
    const ymNode = appState.milestoneBodies.find((b) => /ym_mass_gap|yang_mills|compact_simple/i.test(b.id + ' ' + b.name)) || appState.milestoneBodies[0];
    selectBody(ymNode.bodyIdx, { fly: false, loadSource: true });
  } else if (appState.bodies.length > 0) {
    selectBody(0, { fly: false, loadSource: true });
  }

  const bootOverlay = document.getElementById('argon-boot-overlay');
  if (bootOverlay) {
    bootOverlay.classList.add('argon-boot-hidden');
  }

  let lastTime = performance.now();
  let lastEmitStep = performance.now();
  let lastHudSync = 0;

  function frame(now) {
    if (appState.paused) {
      rafId = 0;
      lastTime = now;
      return;
    }
    rafId = requestAnimationFrame(frame);

    const dt = Math.min(0.05, Math.max(0.001, (now - lastTime) * 0.001));
    lastTime = now;
    const timeSec = now * 0.001;

    if (appState.lens === 'timelapse' && appState.timelapsePlaying) {
      appState.timelapseSession += dt * 45;
      if (appState.timelapseSession > (appState.maxSession || 1)) {
        appState.timelapseSession = 1;
      }
      const slider = document.getElementById('argon-timelapse-slider');
      const lbl = document.getElementById('argon-timelapse-label');
      if (slider) slider.value = String(Math.floor(appState.timelapseSession));
      if (lbl) lbl.textContent = 's' + Math.floor(appState.timelapseSession);
      applyShaderLens('timelapse');
    }

    if (appState.autoEmit && appState.events.length > 0 && now - lastEmitStep > 5500) {
      lastEmitStep = now;
      appState.activeEventIdx = (appState.activeEventIdx + 1) % Math.min(appState.events.length, 60);
      emitCognitiveEventIn3D(appState.events[appState.activeEventIdx], { autoScrollSource: false });
    }

    let dirtyFilaments = false;
    if (appState.shockwaves.length > 0) {
      for (let i = appState.shockwaves.length - 1; i >= 0; i--) {
        const sw = appState.shockwaves[i];
        sw.radius += dt * sw.speed;
        sw.a -= dt * 0.38;
        dirtyFilaments = true;
        if (sw.a <= 0.02) {
          appState.shockwaves.splice(i, 1);
        }
      }
    }

    const motion = physicsKernel.stepPhysics(glEngine.getBodyCount(), dt, 7.8, 0.82, 0.42);
    if (motion > 1e-4) glEngine.markInstancesDirty();
    if (dirtyFilaments || (motion > 0.15 && appState.activeFilaments.length > 0)) {
      glEngine.setDynamicFilaments(appState.activeFilaments, appState.shockwaves);
    }

    glEngine.renderFrame(timeSec, dt);

    if (now - lastHudSync > 45) {
      lastHudSync = now;
      updateProjected3DLabels();
    }
  }
  if (appState.paused) {
    setPaused(true);
  } else {
    renderOnce();
    rafId = requestAnimationFrame(frame);
  }

  setInterval(pollLiveUpdates, 15000);

  // -------------------------------------------------------------------------
  // Core Builders & Spatial Coordinate Generators
  // -------------------------------------------------------------------------
  function buildUnifiedCosmos() {
    const bodies = [];
    const { radius, visible, energy } = physicsKernel.views;
    const { bodyTypeArr, highlightArr, layerTagArr } = glEngine;

    const atlas = appState.atlas;
    const nestedState = (appState.stateData && appState.stateData.state) || appState.stateData || {};
    const sorryDb = nestedState.sorry_db || {};
    // No node list in the payload: the graph is unknown (its counts print a
    // dash), not empty.
    const graphNodes = graphNodesOf(appState.stateData);
    appState.graphLoaded = graphNodes !== null;
    const rawNodes = graphNodes || [];
    const hasAtlas = !!(atlas && atlas.nDecl);

    // Every declaration is classified once; the pills and the drawer count all
    // of them, whether or not the body budget lets each one be drawn.
    const classified = hasAtlas ? classifyAll(atlas) : [];
    appState.atlasTotals = hasAtlas ? atlasTotals(classified, atlas.hasEmpirical) : null;
    const plan = planBodies(classified.length, rawNodes.length, hasAtlas ? atlas.nStar : 0, MAX_BODIES);
    appState.drawnDecl = plan.decl;
    // Atlas node index (declarations, stars, plates) to body index; -1 = not drawn.
    const atlasToBody = new Int32Array(hasAtlas ? atlas.N : 0).fill(-1);
    appState.atlasToBody = atlasToBody;
    // A graph node takes the continent and angle of its file's atlas module.
    const modules = hasAtlas ? moduleIndex(atlas) : null;

    // decode.js builds every record and its look; this only fills the GPU arrays.
    const addBody = (rec) => {
      const bodyIdx = bodies.length;
      rec.bodyIdx = bodyIdx;
      bodies.push(rec);
      const look = bodyStyle(rec);
      radius[bodyIdx] = look.radius;
      visible[bodyIdx] = look.visible;
      energy[bodyIdx] = look.energy;
      bodyTypeArr[bodyIdx] = look.typeCode;
      highlightArr[bodyIdx] = 0;
      layerTagArr[bodyIdx] = look.layer;
      return bodyIdx;
    };

    // 1. Proof Atlas declarations (bodies 0 .. plan.decl - 1)
    for (let i = 0; i < plan.decl; i++) {
      const rec = atlasBody(atlas, i, classified[i]);
      const bodyIdx = addBody(rec);
      atlasToBody[i] = bodyIdx;

      if (!appState.moduleToAtlasIdxs.has(rec.modulePath)) {
        appState.moduleToAtlasIdxs.set(rec.modulePath, []);
      }
      appState.moduleToAtlasIdxs.get(rec.modulePath).push(bodyIdx);
      appState.nameToBodyIdx.set(rec.name, bodyIdx);
      const shortName = rec.name.split('.').pop();
      if (shortName && !appState.nameToBodyIdx.has(shortName)) {
        appState.nameToBodyIdx.set(shortName, bodyIdx);
      }
    }

    // 2. The sorry-db dependency graph nodes (state.sorry_db.nodes). A node
    // carries no proof kind, trust level or empirical role, so it claims none.
    const milestoneMap = new Map();
    for (let m = 0; m < plan.milestones; m++) {
      const rec = graphNodeBody(rawNodes[m], m, modules, appState.regionNames);
      rec.linkedAtlasIdxs = appState.moduleToAtlasIdxs.get(rec.modulePath) || [];
      const bodyIdx = addBody(rec);
      appState.milestoneBodies.push(rec);
      milestoneMap.set(rec.id, rec);
      milestoneMap.set(rec.name, rec);
      if (!appState.nameToBodyIdx.has(rec.id)) {
        appState.nameToBodyIdx.set(rec.id, bodyIdx);
      }
      if (!appState.nameToBodyIdx.has(rec.name)) {
        appState.nameToBodyIdx.set(rec.name, bodyIdx);
      }
    }

    // Wire Node Dependency Graph edges
    const backbone = [];
    const seenEdge = new Set();
    for (let m = 0; m < appState.milestoneBodies.length; m++) {
      const rec = appState.milestoneBodies[m];
      for (const depId of rec.deps) {
        const target = milestoneMap.get(depId);
        if (target) {
          if (!target.dependents.includes(rec.bodyIdx)) target.dependents.push(rec.bodyIdx);
          const ek = target.bodyIdx + '->' + rec.bodyIdx;
          if (!seenEdge.has(ek)) {
            seenEdge.add(ek);
            backbone.push({
              u: target.bodyIdx,
              v: rec.bodyIdx,
              lift: 0.08,
              ...edgeTint(rec),
              a: 0.28
            });
          }
        }
      }
      for (const blkId of (rec.blocks || [])) {
        const blk = milestoneMap.get(blkId);
        if (blk) {
          if (!rec.dependents.includes(blk.bodyIdx)) rec.dependents.push(blk.bodyIdx);
          const ek = rec.bodyIdx + '->' + blk.bodyIdx;
          if (!seenEdge.has(ek)) {
            seenEdge.add(ek);
            backbone.push({
              u: rec.bodyIdx,
              v: blk.bodyIdx,
              lift: 0.08,
              ...edgeTint(blk),
              a: 0.28
            });
          }
        }
      }
    }
    appState.backboneEdges = backbone;

    // 3. The atlas's bedrock stars (Mathlib & Lean core) at the inner core. They
    // belong to no continent and carry no project trust level.
    for (let s = 0; s < plan.stars; s++) {
      const rec = starBody(atlas, s);
      atlasToBody[rec.atlasIdx] = addBody(rec);
    }

    appState.starCount = plan.stars;
    appState.bodies = bodies;
    // The newest session on record (sorry closed, file origin, sorry-db), or null.
    appState.maxSession = sessionMax(bodies, sorryDb.session);
    appState.timelapseSession = appState.maxSession || 1;
    glEngine.setBodyCount(bodies.length);
    glEngine.markInstancesDirty();
  }

  function computeGeometryTargets(geomMode, snapImmediately = false) {
    appState.geometry = geomMode;
    const { posX, posY, posZ, targetX, targetY, targetZ, velX, velY, velZ } = physicsKernel.views;
    const bodies = appState.bodies;
    const atlas = appState.atlas;
    // decode.js bodyTarget: angles in the atlas's own frame (RANG sectors, module
    // angles), altitude scaled by the atlas's deepest ring (atlas.maxDepth)
    const ctx = {
      sectors: appState.sectors,
      nStars: appState.starCount,
      maxDepth: atlas ? atlas.maxDepth : 0,
      R_MAX: (atlas && atlas.world && atlas.world.R_MAX) || 1.0,
      modulePolar: atlas ? atlas.modulePolar : null,
      nMilestones: appState.milestoneBodies.length,
      targetOf: (k) => [targetX[k], targetY[k], targetZ[k]]
    };

    for (let i = 0; i < bodies.length; i++) {
      const [tx, ty, tz] = bodyTarget(geomMode, bodies[i], i, ctx);
      targetX[i] = tx;
      targetY[i] = ty;
      targetZ[i] = tz;
      if (snapImmediately) {
        posX[i] = tx;
        posY[i] = ty;
        posZ[i] = tz;
        velX[i] = 0;
        velY[i] = 0;
        velZ[i] = 0;
      }
    }

    glEngine.markInstancesDirty();
    glEngine.rebuildStaticLines([0.24, 0.54, 0.82, 1.08], appState.backboneEdges);
    if (appState.selectedIdx >= 0) {
      setTimeout(() => rebuildSelectionFilaments(), snapImmediately ? 10 : 450);
    }
  }

  function applyShaderLens(lensMode) {
    appState.lens = lensMode;
    const { colorR, colorG, colorB } = glEngine;
    const { visible } = physicsKernel.views;
    const bodies = appState.bodies;
    const q = appState.searchQuery.trim().toLowerCase();
    const pred = appState.filterPredicate;

    const ctx = { nRegions: appState.regionNames.length, session: appState.timelapseSession };

    for (let i = 0; i < bodies.length; i++) {
      const b = bodies[i];
      const rgb = lensColor(lensMode, b, ctx);
      colorR[i] = rgb[0];
      colorG[i] = rgb[1];
      colorB[i] = rgb[2];

      let pass = lensVisible(lensMode, b, ctx);
      if (pass && pred) {
        pass = pred(b);
      }
      if (pass && q) {
        const hay = (b.name + ' ' + b.modulePath + ' ' + b.regionName).toLowerCase();
        pass = hay.includes(q);
      }

      visible[i] = pass ? (b.type === 'star' ? 0.75 : 0.95) : 0.06;
    }

    const tlBar = document.getElementById('argon-timelapse-bar');
    if (tlBar) tlBar.hidden = lensMode !== 'timelapse';
    glEngine.markInstancesDirty();
  }

  // -------------------------------------------------------------------------
  // Selection, Neighborhood Slice, Cascade Ripple & Live Lean Source Sync
  // -------------------------------------------------------------------------
  async function selectBody(bodyIdx, opts = {}) {
    if (bodyIdx < 0 || bodyIdx >= appState.bodies.length) return;
    const prev = appState.selectedIdx;
    if (prev >= 0) glEngine.highlightArr[prev] = 0;

    appState.selectedIdx = bodyIdx;
    glEngine.highlightArr[bodyIdx] = 2.0;
    const b = appState.bodies[bodyIdx];
    physicsKernel.views.energy[bodyIdx] = 1.0;
    glEngine.markInstancesDirty();

    if (opts.fly !== false) {
      const { posX, posY, posZ } = physicsKernel.views;
      glEngine.flyTo(posX[bodyIdx], posY[bodyIdx], posZ[bodyIdx], b.type === 'milestone' ? 0.78 : 0.58);
    }

    rebuildSelectionFilaments();
    renderInspectorPanel(b);

    if (b.type === 'atlas' && appState.atlas && appState.atlas.detail) {
      fetchAtlasNeighborhood(b);
    }

    if (opts.loadSource !== false && b.modulePath && b.modulePath.startsWith('PhysProof/')) {
      openLeanFileInDock(b.modulePath, b.line || 1, { switchTab: false });
    }
  }

  async function fetchAtlasNeighborhood(b) {
    try {
      const shard = await appState.atlas.detail(b.rawRegion);
      const entry = shard && shard.nodes && (shard.nodes[b.atlasIdx] || shard.nodes[String(b.atlasIdx)] || shard.nodes[b.name]);
      if (entry) {
        b.neighborhood = entry;
        renderInspectorPanel(b);
      }
    } catch (_) {}
  }

  function rebuildSelectionFilaments() {
    const filaments = [];
    const { highlightArr } = glEngine;
    for (let i = 0; i < appState.bodies.length; i++) {
      if (i !== appState.selectedIdx && i !== appState.hoveredIdx) {
        highlightArr[i] = 0;
      }
    }

    const atlas = appState.atlas;
    if (appState.selectedIdx >= 0) {
      const b = appState.bodies[appState.selectedIdx];
      highlightArr[b.bodyIdx] = 2.0;

      if (b.type === 'atlas' && atlas) {
        for (const tgtBody of linkedBodies(atlas, appState.atlasToBody, b.atlasIdx, 'up', 40)) {
          highlightArr[tgtBody] = 3.0;
          filaments.push({
            u: b.bodyIdx,
            v: tgtBody,
            lift: 0.09,
            r: 0.22, g: 0.88, b: 0.98, a: 0.85
          });
        }
        // Reverse CSR dependents (gold)
        for (const depBody of linkedBodies(atlas, appState.atlasToBody, b.atlasIdx, 'down', 32)) {
          highlightArr[depBody] = 3.0;
          filaments.push({
            u: b.bodyIdx,
            v: depBody,
            lift: 0.11,
            r: 0.98, g: 0.78, b: 0.22, a: 0.85
          });
        }
        const parentMs = appState.milestoneBodies.find((m) => m.modulePath === b.modulePath);
        if (parentMs) {
          highlightArr[parentMs.bodyIdx] = 3.0;
          filaments.push({
            u: b.bodyIdx,
            v: parentMs.bodyIdx,
            lift: 0.04,
            r: 0.78, g: 0.52, b: 0.98, a: 0.85
          });
        }
      } else if (b.type === 'milestone') {
        for (const depName of (b.deps || [])) {
          const depIdx = appState.nameToBodyIdx.get(depName);
          if (depIdx !== undefined) {
            highlightArr[depIdx] = 3.0;
            filaments.push({
              u: depIdx,
              v: b.bodyIdx,
              lift: 0.14,
              r: 0.22, g: 0.88, b: 0.98, a: 0.9
            });
          }
        }
        for (const childIdx of (b.dependents || [])) {
          highlightArr[childIdx] = 3.0;
          filaments.push({
            u: b.bodyIdx,
            v: childIdx,
            lift: 0.14,
            r: 0.98, g: 0.78, b: 0.22, a: 0.9
          });
        }
        const decls = b.linkedAtlasIdxs || [];
        for (let k = 0; k < Math.min(decls.length, 32); k++) {
          const dIdx = decls[k];
          highlightArr[dIdx] = 3.0;
          filaments.push({
            u: b.bodyIdx,
            v: dIdx,
            lift: 0.02,
            r: 0.65, g: 0.48, b: 0.98, a: 0.65
          });
        }
      }
    }

    if (appState.activePaper) {
      const p = appState.activePaper;
      const anchorIdxs = [];
      for (const path of (p.leanPaths || [])) {
        const list = appState.moduleToAtlasIdxs.get(path) || [];
        for (let k = 0; k < Math.min(list.length, 18); k++) anchorIdxs.push(list[k]);
        if (list.length === 0) {
          const stem = path.replace(/\.lean$/, '');
          for (const [mPath, mList] of appState.moduleToAtlasIdxs.entries()) {
            if (mPath.includes(stem) && mList.length > 0) {
              for (let k = 0; k < Math.min(mList.length, 8); k++) anchorIdxs.push(mList[k]);
            }
          }
        }
      }
      for (const sName of (p.sorryList || [])) {
        const sIdx = appState.nameToBodyIdx.get(sName);
        if (sIdx !== undefined) anchorIdxs.push(sIdx);
      }
      if (anchorIdxs.length < 2 && appState.filterPredicate) {
        for (let i = 0; i < appState.bodies.length && anchorIdxs.length < 24; i++) {
          if (appState.filterPredicate(appState.bodies[i])) anchorIdxs.push(i);
        }
      }
      if (anchorIdxs.length > 0) {
        const hub = anchorIdxs[0];
        for (let k = 0; k < anchorIdxs.length; k++) {
          const idx = anchorIdxs[k];
          highlightArr[idx] = 3.0;
          physicsKernel.views.energy[idx] = Math.max(physicsKernel.views.energy[idx], 0.75);
          if (k > 0) {
            filaments.push({
              u: hub,
              v: idx,
              lift: 0.18,
              r: 0.98, g: 0.82, b: 0.24, a: 0.88
            });
          }
        }
      }
    }

    if (appState.activeGlossary) {
      const g = appState.activeGlossary;
      const matchedIdxs = [];
      for (const dom of (g.domains || [])) {
        for (const [modPath, list] of appState.moduleToAtlasIdxs.entries()) {
          if (modPath.startsWith(dom) && list.length > 0) {
            matchedIdxs.push(list[0]);
            if (matchedIdxs.length >= 36) break;
          }
        }
      }
      if (matchedIdxs.length < 2) {
        const needle = g.id.replace(/-/g, '_').toLowerCase();
        const word = g.id.split('-')[0].toLowerCase();
        for (let i = 0; i < appState.bodies.length && matchedIdxs.length < 28; i++) {
          const b = appState.bodies[i];
          const nm = (b.name || '').toLowerCase();
          if (nm.includes(needle) || (word.length >= 4 && nm.includes(word))) {
            matchedIdxs.push(i);
          }
        }
      }
      if (matchedIdxs.length > 1) {
        const hub = matchedIdxs[0];
        for (let k = 0; k < matchedIdxs.length; k++) {
          const idx = matchedIdxs[k];
          highlightArr[idx] = 3.0;
          physicsKernel.views.energy[idx] = Math.max(physicsKernel.views.energy[idx], 0.7);
          if (k > 0) {
            filaments.push({
              u: hub,
              v: idx,
              lift: 0.16,
              r: 0.72, g: 0.48, b: 0.98, a: 0.82
            });
          }
        }
      }
    }

    appState.activeFilaments = filaments;
    glEngine.markInstancesDirty();
    glEngine.setDynamicFilaments(filaments, appState.shockwaves);
  }

  function triggerCascadeFromBody(startIdx) {
    if (startIdx < 0 || startIdx >= appState.bodies.length) return;
    const { energy } = physicsKernel.views;
    energy[startIdx] = 1.5;
    glEngine.markInstancesDirty();

    appState.shockwaves.push({
      idx: startIdx,
      radius: 0.03,
      speed: 0.45,
      r: 0.22, g: 0.95, b: 0.82, a: 0.95
    });

    const visited = new Set([startIdx]);
    let frontier = [startIdx];
    let waveStep = 0;
    const atlas = appState.atlas;

    const timer = setInterval(() => {
      waveStep++;
      if (waveStep > 6 || frontier.length === 0) {
        clearInterval(timer);
        return;
      }
      const next = [];
      for (const u of frontier) {
        const bu = appState.bodies[u];
        if (!bu) continue;
        if (bu.type === 'atlas' && atlas) {
          for (const v of linkedBodies(atlas, appState.atlasToBody, bu.atlasIdx, 'down', 24)) {
            if (!visited.has(v)) {
              visited.add(v);
              energy[v] = 1.25;
              next.push(v);
            }
          }
        } else if (bu.type === 'milestone') {
          for (const v of (bu.dependents || [])) {
            if (!visited.has(v)) {
              visited.add(v);
              energy[v] = 1.35;
              next.push(v);
            }
          }
          for (const v of (bu.linkedAtlasIdxs || []).slice(0, 20)) {
            if (!visited.has(v)) {
              visited.add(v);
              energy[v] = 1.1;
              next.push(v);
            }
          }
        }
      }
      frontier = next;
      glEngine.markInstancesDirty();
    }, 90);

    glEngine.setDynamicFilaments(appState.activeFilaments, appState.shockwaves);
  }

  // -------------------------------------------------------------------------
  // Live Activity Emission Projector
  // -------------------------------------------------------------------------
  function resolveEventTargetBody(ev) {
    if (!ev) return 0;
    if (ev.target && appState.nameToBodyIdx.has(ev.target)) {
      return appState.nameToBodyIdx.get(ev.target);
    }
    if (ev.file) {
      const f = ev.file.startsWith('PhysProof/') ? ev.file : ('PhysProof/' + ev.file.replace(/^\.\//, ''));
      const list = appState.moduleToAtlasIdxs.get(f);
      if (list && list.length) return list[0];
    }
    const text = (ev.message || '') + ' ' + (ev.detail || '') + ' ' + (ev.target || '');
    const mMod = text.match(/PhysProof\/[A-Za-z0-9_/]+\.lean/);
    if (mMod && appState.moduleToAtlasIdxs.has(mMod[0])) {
      return appState.moduleToAtlasIdxs.get(mMod[0])[0];
    }
    let h = 0;
    for (let i = 0; i < text.length; i++) h = (h * 31 + text.charCodeAt(i)) >>> 0;
    if (appState.milestoneBodies.length > 0) {
      return appState.milestoneBodies[h % appState.milestoneBodies.length].bodyIdx;
    }
    return h % Math.max(1, appState.bodies.length);
  }

  function emitCognitiveEventIn3D(ev, opts = {}) {
    if (!ev || appState.bodies.length === 0) return;
    const targetIdx = resolveEventTargetBody(ev);
    const b = appState.bodies[targetIdx];
    if (!b) return;

    const col = EVENT_COLORS[ev.type] || [0.35, 0.85, 0.98];
    physicsKernel.views.energy[targetIdx] = 1.6;
    glEngine.highlightArr[targetIdx] = 4.0;
    glEngine.markInstancesDirty();

    appState.shockwaves.push({
      idx: targetIdx,
      radius: 0.025,
      speed: 0.36,
      r: col[0], g: col[1], b: col[2], a: 0.95
    });
    if (appState.shockwaves.length > 10) appState.shockwaves.shift();
    glEngine.setDynamicFilaments(appState.activeFilaments, appState.shockwaves);

    if (opts.fly) {
      const { posX, posY, posZ } = physicsKernel.views;
      glEngine.flyTo(posX[targetIdx], posY[targetIdx], posZ[targetIdx], 0.72);
    }

    const bannerEl = document.getElementById('argon-live-emission-banner');
    if (bannerEl) {
      const confBadge = ev.analogy_conf
        ? `<span class="argon-plg-conf">PLG ${esc(ev.analogy_conf)}%</span>`
        : '';
      const analogyHtml = ev.analogy
        ? `<div class="argon-banner-plg">${confBadge}<span>${esc(ev.analogy)}</span></div>`
        : '';
      bannerEl.innerHTML =
        `<div class="argon-banner-top">` +
          `<span class="argon-ev-pill argon-ev-${esc(ev.type || 'insight')}">${esc((ev.type || 'event').toUpperCase())}</span>` +
          `<span class="argon-banner-sess">${esc(sessionTag(ev.session_id || ev.session))}</span>` +
          `<button class="argon-banner-target" data-body-idx="${targetIdx}">${esc(b.name)}</button>` +
          `<span class="argon-banner-mod">${esc(b.modulePath)}</span>` +
        `</div>` +
        `<div class="argon-banner-msg">${esc((ev.message || '').slice(0, 220))}</div>` +
        analogyHtml;
    }

    if ((opts.autoScrollSource || (appState.followLiveSource && opts.fly)) && b.modulePath && b.modulePath.startsWith('PhysProof/')) {
      openLeanFileInDock(b.modulePath, b.line || 1, { switchTab: opts.switchTab });
    }
  }

  // -------------------------------------------------------------------------
  // Live-Updated Lean 4 Source Inspector
  // -------------------------------------------------------------------------
  async function openLeanFileInDock(filePath, line = 1, opts = {}) {
    let cleanPath = String(filePath || 'PhysProof/Algebra/LieGroup/CompactSimple.lean').replace(/^\.\//, '');
    if (!cleanPath.endsWith('.lean') || (appState.moduleToAtlasIdxs.size > 0 && !appState.moduleToAtlasIdxs.has(cleanPath))) {
      const stem = cleanPath.replace(/\.lean$/, '').replace(/\/+$/, '');
      for (const mPath of appState.moduleToAtlasIdxs.keys()) {
        if (mPath.includes(stem)) {
          cleanPath = mPath;
          break;
        }
      }
    }
    appState.currentLeanFile = cleanPath;
    appState.currentLeanLine = line || 1;

    if (opts.switchTab) {
      switchRightTab('source');
    }

    const headerEl = document.getElementById('argon-source-filepath');
    const statusEl = document.getElementById('argon-source-live-badge');
    const codeBox = document.getElementById('argon-source-code');
    if (headerEl) headerEl.textContent = `${cleanPath}:${appState.currentLeanLine}`;
    if (statusEl) {
      statusEl.textContent = 'SYNCING…';
      statusEl.classList.add('argon-pulse');
    }

    try {
      const r = await fetch(`/api/file?path=${encodeURIComponent(cleanPath)}`);
      if (!r.ok) throw new Error('HTTP ' + r.status);
      const rawText = await r.text();
      let content = rawText;
      if (rawText.trim().startsWith('{')) {
        try {
          const data = JSON.parse(rawText);
          content = data.content || data.source || rawText;
        } catch (_) {}
      }
      appState.currentLeanContent = content;

      const declMap = new Map();
      const bodyIdxs = appState.moduleToAtlasIdxs.get(cleanPath) || [];
      for (const idx of bodyIdxs) {
        const bd = appState.bodies[idx];
        if (bd && bd.line) {
          declMap.set(bd.line, bd);
        }
      }

      if (codeBox) {
        codeBox.innerHTML = highlightLeanCode(content, declMap, appState.currentLeanLine);
        const targetRow = document.getElementById(`argon-ln-${appState.currentLeanLine}`);
        if (targetRow) {
          targetRow.scrollIntoView({ block: 'center', behavior: 'smooth' });
        }
      }
      if (statusEl) {
        statusEl.textContent = `LIVE · ${bodyIdxs.length} DECLS`;
        statusEl.classList.remove('argon-pulse');
      }
    } catch (err) {
      if (codeBox) {
        codeBox.innerHTML = `<div class="argon-empty-note">Source preview for <code>${esc(cleanPath)}</code> (${esc(err.message)})</div>`;
      }
    }
  }

  // -------------------------------------------------------------------------
  // Header Stats Bar (11 Interactive Lenses + Deep Breakdown Drawer)
  // -------------------------------------------------------------------------
  function getHeaderMetrics() {
    const s = appState.stateData || {};
    const nested = s.state || s;
    const totals = appState.atlasTotals;
    return {
      counts: headerCounts(totals, nested.sorry_db || {}),
      hud: hudMetrics(appState.stateData, appState.intelData),
      atlasCount: totals ? totals.nDecl : null,
      drawnDecl: appState.drawnDecl,
      msCount: appState.graphLoaded ? appState.milestoneBodies.length : null
    };
  }

  function renderHeaderStats() {
    const bar = document.getElementById('argon-header-stats');
    if (!bar) return;

    // decode.js headerPills: every value with the unit it counts, and its source as the title
    const pills = headerPills(getHeaderMetrics());
    bar.innerHTML = pills.map((p) =>
      `<button class="argon-stat-pill ${p.cls}${appState.activeStatModal === p.id && appState.activeRightTab === 'stats' ? ' active' : ''}" data-stat-id="${p.id}" title="${esc(p.title)}">` +
        `<span class="asp-label">${esc(p.label)}</span>` +
        `<span class="asp-val">${esc(p.val)}</span>` +
        `<span class="asp-sub">${esc(p.sub)}</span>` +
      `</button>`
    ).join('');
  }

  function openStatLens(statId) {
    appState.activeStatModal = statId;
    appState.activePaper = null;
    appState.activeGlossary = null;

    const sl = STAT_LENS[statId];
    appState.filterPredicate = sl ? sl.filter : null;
    appState.filterLabel = sl ? sl.label : '';
    if (sl && sl.lens) setLens(sl.lens);
    if (sl && sl.geometry) setGeometry(sl.geometry);

    applyShaderLens(appState.lens);
    updateActiveFilterChip();
    renderHeaderStats();
    switchRightTab('stats');
    renderStatsAnalyticalDrawer();
  }

  // -------------------------------------------------------------------------
  // Left Panel: Live Activity Emission Stream & Replay/Probe Studio
  // -------------------------------------------------------------------------
  function renderLeftActivityStream() {
    const container = document.getElementById('argon-events-list');
    if (!container) return;
    const evs = appState.events.slice(0, 80);

    if (evs.length === 0) {
      container.innerHTML = `<div class="argon-empty-note">Listening for live cognitive emissions…</div>`;
      return;
    }

    container.innerHTML = evs.map((ev, idx) => {
      const type = (ev.type || 'insight').toLowerCase();
      const targetIdx = resolveEventTargetBody(ev);
      const b = appState.bodies[targetIdx];
      const svgHtml = ev.svg && ev.svg.includes('<svg')
        ? `<div class="argon-ev-svg">${sanitizeSvg(ev.svg)}</div>`
        : '';
      const plgHtml = ev.analogy
        ? `<div class="argon-ev-plg">` +
            `<span class="argon-plg-tag">PLG ${ev.analogy_conf ? esc(ev.analogy_conf) + '%' : ''}</span> ` +
            `${esc(ev.analogy)}` +
            (ev.analogy_breaks ? `<div class="argon-plg-breaks">Breaks when: ${esc(ev.analogy_breaks)}</div>` : '') +
          `</div>`
        : '';

      return (
        `<article class="argon-ev-card${idx === appState.activeEventIdx ? ' active' : ''}" data-ev-idx="${idx}" data-body-idx="${targetIdx}">` +
          `<div class="argon-ev-head">` +
            `<span class="argon-ev-pill argon-ev-${esc(type)}">${esc(type.toUpperCase())}</span>` +
            `<span class="argon-ev-sess">${esc(sessionTag(ev.session_id || ev.session))}</span>` +
            (b ? `<span class="argon-ev-node">${esc(b.name.split('.').slice(-2).join('.'))}</span>` : '') +
          `</div>` +
          svgHtml +
          `<p class="argon-ev-msg">${esc((ev.message || '').slice(0, 240))}</p>` +
          plgHtml +
          `<div class="argon-ev-actions">` +
            `<button class="argon-mini-btn" data-action="emit-ev" data-ev-idx="${idx}">⚡ Pulse in 3D</button>` +
            (b ? `<button class="argon-mini-btn" data-action="source-ev" data-body-idx="${targetIdx}">📄 Lean Source</button>` : '') +
          `</div>` +
        `</article>`
      );
    }).join('');
  }

  // -------------------------------------------------------------------------
  // Right Studio Tabs: Node Inspector | Lean Source | Papers | Glossary | Stats
  // -------------------------------------------------------------------------
  function switchRightTab(tabId) {
    appState.activeRightTab = tabId;
    document.querySelectorAll('[data-right-tab]').forEach((btn) => {
      btn.classList.toggle('active', btn.getAttribute('data-right-tab') === tabId);
    });
    document.querySelectorAll('.argon-studio-pane').forEach((pane) => {
      pane.hidden = pane.id !== `argon-pane-${tabId}`;
    });
  }

  function renderRightStudio() {
    renderPapersStudio();
    renderGlossaryStudio();
    renderStatsAnalyticalDrawer();
  }

  function renderInspectorPanel(b) {
    const pane = document.getElementById('argon-pane-inspector');
    if (!pane || !b) return;

    const statusBadge = `<span class="argon-badge ${badgeClass(b.honestyBucket)}">${esc(b.badge)}</span>`;

    const premises = [];
    const dependents = [];
    const atlas = appState.atlas;
    if (b.type === 'atlas' && atlas) {
      for (const k of linkedBodies(atlas, appState.atlasToBody, b.atlasIdx, 'up', 20)) premises.push(appState.bodies[k]);
      for (const k of linkedBodies(atlas, appState.atlasToBody, b.atlasIdx, 'down', 20)) dependents.push(appState.bodies[k]);
    } else if (b.type === 'milestone') {
      for (const dName of (b.deps || [])) {
        const idx = appState.nameToBodyIdx.get(dName);
        if (idx !== undefined && appState.bodies[idx]) premises.push(appState.bodies[idx]);
      }
      for (const cIdx of (b.dependents || [])) {
        if (appState.bodies[cIdx]) dependents.push(appState.bodies[cIdx]);
      }
    }

    // Bits from the bin (b.emp), text from the detail shard once it arrives.
    const empRows = empiricalRows(b.emp, b.neighborhood && b.neighborhood.emp);
    const empSection = empRows.length
      ? `<div class="argon-insp-card argon-insp-emp">` +
          `<div class="argon-sec-title">EMPIRICAL WORLD-COUPLING</div>` +
          empRows.map(([label, value, isCode]) =>
            `<div class="argon-kv"><span>${esc(label)}</span>${isCode ? `<code>${esc(value)}</code>` : `<strong>${esc(value)}</strong>`}</div>`
          ).join('') +
        `</div>`
      : '';

    const sigSection = (b.neighborhood && (b.neighborhood.sig || b.neighborhood.doc))
      ? `<pre class="argon-sig-box">${esc(b.neighborhood.sig || b.neighborhood.doc)}</pre>`
      : (b.notes ? `<div class="argon-notes-box">${esc(b.notes)}</div>` : '');

    const modDecls = (b.linkedAtlasIdxs || []).slice(0, 16).map((idx) => appState.bodies[idx]).filter(Boolean);

    const relPapers = ARGON_PAPERS.concat(ARGON_PILLARS).filter((p) =>
      (p.leanPaths || []).some((lp) => b.modulePath && b.modulePath.includes(lp.replace(/\.lean$/, '')))
    );
    const relTerms = ARGON_GLOSSARY.filter((g) =>
      (g.domains || []).some((dom) => b.modulePath && b.modulePath.startsWith(dom))
    ).slice(0, 8);

    pane.innerHTML =
      `<div class="argon-insp-header">` +
        `<div class="argon-insp-badges">` +
          `<span class="argon-badge badge-type">${esc(b.type.toUpperCase())}</span>` +
          statusBadge +
          `<span class="argon-badge hb-trust">${esc(b.trustName)}</span>` +
        `</div>` +
        `<h3 class="argon-insp-title">${esc(b.name)}</h3>` +
        `<div class="argon-insp-mod">` +
          `<code>${esc(b.modulePath)}:${esc(b.line || 1)}</code>` +
          `<button class="argon-mini-btn" data-action="open-source" data-file="${esc(b.modulePath)}" data-line="${esc(b.line || 1)}">Open Lean 4 Source ↗</button>` +
        `</div>` +
      `</div>` +
      sigSection +
      `<div class="argon-insp-actions">` +
        `<button class="argon-btn-primary" data-action="cascade-body" data-body-idx="${b.bodyIdx}">🌊 Trigger 3D Cascade Wavefront</button>` +
        `<button class="argon-btn-secondary" data-action="fly-body" data-body-idx="${b.bodyIdx}">🎯 Center 3D Camera</button>` +
      `</div>` +
      `<div class="argon-insp-grid">` +
        inspectorMetrics(b).map(([label, value]) =>
          `<div class="argon-metric-box"><span>${esc(label)}</span><strong>${esc(value)}</strong></div>`
        ).join('') +
      `</div>` +
      empSection +
      (premises.length
        ? `<div class="argon-insp-section"><div class="argon-sec-title">UPSTREAM PREMISES / DEPENDENCIES (${premises.length})</div>` +
          `<div class="argon-chip-list">` +
          premises.map((p) => `<button class="argon-node-chip" data-body-idx="${p.bodyIdx}">${esc(p.name.split('.').slice(-2).join('.'))}</button>`).join('') +
          `</div></div>`
        : '') +
      (dependents.length
        ? `<div class="argon-insp-section"><div class="argon-sec-title">DOWNSTREAM UNLOCKS (${dependents.length})</div>` +
          `<div class="argon-chip-list">` +
          dependents.map((d) => `<button class="argon-node-chip chip-gold" data-body-idx="${d.bodyIdx}">${esc(d.name.split('.').slice(-2).join('.'))}</button>`).join('') +
          `</div></div>`
        : '') +
      (modDecls.length
        ? `<div class="argon-insp-section"><div class="argon-sec-title">MODULE ATLAS DECLARATIONS (${(b.linkedAtlasIdxs || []).length})</div>` +
          `<div class="argon-chip-list">` +
          modDecls.map((d) => `<button class="argon-node-chip" data-body-idx="${d.bodyIdx}">${esc(d.name.split('.').pop())}</button>`).join('') +
          `</div></div>`
        : '') +
      (relPapers.length
        ? `<div class="argon-insp-section"><div class="argon-sec-title">ANCHORED COMPANION & PILLAR PAPERS (${relPapers.length})</div>` +
          `<div class="argon-chip-list">` +
          relPapers.map((p) => `<button class="argon-node-chip chip-amber" data-paper-href="${esc(p.href)}">📜 ${esc(p.label)}</button>`).join('') +
          `</div></div>`
        : '') +
      (relTerms.length
        ? `<div class="argon-insp-section"><div class="argon-sec-title">LINKED GLOSSARY CONCEPTS (${relTerms.length})</div>` +
          `<div class="argon-chip-list">` +
          relTerms.map((g) => `<button class="argon-node-chip chip-violet" data-glossary-id="${esc(g.id)}">📖 ${esc(g.title)}</button>`).join('') +
          `</div></div>`
        : '') +
      (b.extLinks && b.extLinks.length
        ? `<div class="argon-insp-section"><div class="argon-sec-title">LITERATURE & MATHLIB REFERENCES (${b.extLinks.length})</div>` +
          `<div class="argon-chip-list">` +
          b.extLinks.slice(0, 8).map((lk) => `<a class="argon-node-chip" href="${esc(lk.url)}" target="_blank" rel="noopener">🔗 ${esc(lk.title)}</a>`).join('') +
          `</div></div>`
        : '');
  }

  // -------------------------------------------------------------------------
  // Papers & Pillar 3D Studio + Split-Screen Reader
  // -------------------------------------------------------------------------
  function renderPapersStudio(filterText = '') {
    const pane = document.getElementById('argon-pane-papers');
    if (!pane) return;
    const q = filterText.trim().toLowerCase();

    const allResearch = [
      ...ARGON_PILLARS.map((p) => ({ ...p, kindTag: 'PILLAR MONOGRAPH' })),
      ...ARGON_PAPERS.slice().reverse().map((p) => ({ ...p, kindTag: 'COMPANION PAPER' }))
    ].filter((p) => !q || (p.label + ' ' + p.tip + ' ' + (p.contribution || '')).toLowerCase().includes(q));

    const pathsHtml = ARGON_READING_PATHS.map((rp) =>
      `<div class="argon-rpath-card">` +
        `<strong>${esc(rp.title)}</strong>` +
        `<p>${esc(rp.description)}</p>` +
        `<div class="argon-chip-list">` +
          (rp.steps || []).map((st) => `<button class="argon-node-chip chip-amber" data-paper-href="${esc(st.href)}">${esc(st.href.replace(/^\//, ''))}</button>`).join('') +
        `</div>` +
      `</div>`
    ).join('');

    pane.innerHTML =
      `<div class="argon-studio-toolbar">` +
        `<input id="argon-paper-search" type="search" placeholder="Search 28 papers, pillars, Lean anchors, or permanent sorrys…" value="${esc(filterText)}"/>` +
      `</div>` +
      `<details class="argon-rpaths-details"><summary>🧭 Guided Reading Paths (${ARGON_READING_PATHS.length})</summary><div class="argon-rpaths-grid">${pathsHtml}</div></details>` +
      `<div class="argon-papers-list">` +
        allResearch.map((p) => {
          const isAct = appState.activePaper && appState.activePaper.href === p.href;
          return (
            `<article class="argon-paper-card${isAct ? ' active' : ''}" data-paper-href="${esc(p.href)}">` +
              `<div class="apc-top">` +
                `<span class="apc-kind">${esc(p.kindTag)}</span>` +
                `<span class="apc-date">${esc(p.date || '')}</span>` +
              `</div>` +
              `<h4 class="apc-title">${esc(p.label)}</h4>` +
              `<p class="apc-desc">${esc(p.contribution || p.tip)}</p>` +
              (p.leanPaths && p.leanPaths.length
                ? `<div class="apc-anchors">` +
                    p.leanPaths.map((lp) => `<button class="argon-mini-chip" data-action="open-source" data-file="${esc(lp)}" data-line="1">⚙️ ${esc(lp.split('/').pop())}</button>`).join('') +
                  `</div>`
                : '') +
              (p.sorryList && p.sorryList.length
                ? `<div class="apc-sorrys">Permanent In-Verse Admissions: ${p.sorryList.map((s) => `<code>${esc(s)}</code>`).join(' · ')}</div>`
                : '') +
              `<div class="apc-actions">` +
                `<button class="argon-mini-btn" data-action="project-paper" data-paper-href="${esc(p.href)}">✨ Project Anchors in 3D</button>` +
                `<button class="argon-mini-btn" data-action="read-paper" data-paper-href="${esc(p.href)}">📖 Open Split-Screen Reader</button>` +
              `</div>` +
            `</article>`
          );
        }).join('') +
      `</div>`;

    const searchInput = document.getElementById('argon-paper-search');
    if (searchInput) {
      searchInput.addEventListener('input', (e) => renderPapersStudio(e.target.value));
    }
  }

  function selectPaperIn3D(href, openReader = false) {
    const clean = String(href || '').replace(/^\//, '');
    const p = ARGON_PAPERS.concat(ARGON_PILLARS).find(
      (it) => it.href === href || it.slug === clean || it.href === '/' + clean
    );
    if (!p) return;
    appState.activePaper = p;
    appState.activeGlossary = null;

    const pathPrefixes = (p.leanPaths || []).map((lp) => lp.replace(/\.lean$/, ''));
    const sorrySet = new Set(p.sorryList || []);
    appState.filterPredicate = (b) => {
      if (sorrySet.has(b.name)) return true;
      return pathPrefixes.some((pref) => b.modulePath && b.modulePath.includes(pref));
    };
    appState.filterLabel = `Paper Anchors: ${p.label}`;
    applyShaderLens(appState.lens);
    rebuildSelectionFilaments();
    updateActiveFilterChip();

    const firstMod = p.leanPaths && p.leanPaths[0];
    if (firstMod) {
      let list = appState.moduleToAtlasIdxs.get(firstMod);
      if (!list || list.length === 0) {
        const stem = firstMod.replace(/\.lean$/, '').replace(/\/+$/, '');
        for (const [mPath, mList] of appState.moduleToAtlasIdxs.entries()) {
          if (mPath.includes(stem) && mList.length > 0) {
            list = mList;
            break;
          }
        }
      }
      if (list && list.length > 0) {
        const idx = list[0];
        const { posX, posY, posZ } = physicsKernel.views;
        glEngine.flyTo(posX[idx], posY[idx], posZ[idx], 0.95);
      }
      openLeanFileInDock(firstMod, 1, { switchTab: false });
    }

    if (openReader) {
      openSplitScreenPaperModal(p);
    }
  }

  function openSplitScreenPaperModal(p) {
    const modal = document.getElementById('argon-paper-reader-modal');
    const titleEl = document.getElementById('argon-reader-title');
    const frameEl = document.getElementById('argon-reader-iframe');
    const anchorsEl = document.getElementById('argon-reader-anchors');
    if (!modal || !frameEl) return;

    if (titleEl) titleEl.textContent = `${p.label} (${p.date || 'PhysProof'})`;
    frameEl.src = p.href;
    if (anchorsEl) {
      anchorsEl.innerHTML =
        `<span class="argon-reader-lbl">Lean 4 Anchors:</span>` +
        (p.leanPaths || []).map((lp) =>
          `<button class="argon-mini-btn" data-action="open-source" data-file="${esc(lp)}" data-line="1">${esc(lp)}</button>`
        ).join('') +
        `<a class="argon-mini-btn" href="${esc(p.href)}" target="_blank" rel="noopener">Open Full Page ↗</a>`;
    }
    appState.paperHadLeftOpen = !appState.leftDockCollapsed;
    if (!appState.leftDockCollapsed) {
      toggleLeftDock(true);
    }
    modal.hidden = false;
    syncViewportLayout(false);
    if (appState.paused) renderOnce();
  }

  // -------------------------------------------------------------------------
  // Interactive 631-Entry Glossary Constellation Studio
  // -------------------------------------------------------------------------
  function renderGlossaryStudio(query = '', catFilter = '') {
    const pane = document.getElementById('argon-pane-glossary');
    if (!pane) return;
    const q = query.trim().toLowerCase();

    const filtered = ARGON_GLOSSARY.filter((g) => {
      if (catFilter && g.catId !== catFilter) return false;
      if (!q) return true;
      const hay = (g.title + ' ' + g.id + ' ' + g.def + ' ' + g.plain + ' ' + (g.aliases || []).join(' ')).toLowerCase();
      return hay.includes(q);
    }).slice(0, 80);

    pane.innerHTML =
      `<div class="argon-studio-toolbar">` +
        `<input id="argon-glossary-search" type="search" placeholder="Search 631 glossary concepts, analogies, or Lean idioms…" value="${esc(query)}"/>` +
        `<select id="argon-glossary-cat">` +
          `<option value="">All Categories (${ARGON_GLOSSARY.length})</option>` +
          `<option value="sec-vocab"${catFilter === 'sec-vocab' ? ' selected' : ''}>Project Vocabulary</option>` +
          `<option value="sec-math"${catFilter === 'sec-math' ? ' selected' : ''}>Mathematical Foundations</option>` +
          `<option value="sec-phys-found"${catFilter === 'sec-phys-found' ? ' selected' : ''}>Physical Foundations</option>` +
          `<option value="sec-physics"${catFilter === 'sec-physics' ? ' selected' : ''}>Physics & Gauge Theory</option>` +
          `<option value="sec-infocs"${catFilter === 'sec-infocs' ? ' selected' : ''}>Information & Computation</option>` +
          `<option value="sec-lean"${catFilter === 'sec-lean' ? ' selected' : ''}>Lean 4 & Mathlib Idioms</option>` +
        `</select>` +
      `</div>` +
      `<div class="argon-glossary-list">` +
        filtered.map((g) =>
          `<article class="argon-glossary-card" data-glossary-id="${esc(g.id)}">` +
            `<div class="agc-head">` +
              (g.svg ? `<div class="agc-svg">${sanitizeSvg(g.svg)}</div>` : '') +
              `<div class="agc-titles">` +
                `<span class="agc-cat">${esc(g.catTitle)}</span>` +
                `<h4>${esc(g.title)}</h4>` +
              `</div>` +
              `<button class="argon-mini-btn" data-action="project-glossary" data-glossary-id="${esc(g.id)}">🔮 Project in 3D</button>` +
            `</div>` +
            `<p class="agc-def">${esc(g.def)}</p>` +
            (g.plain ? `<div class="agc-plain"><strong>Intuition & Limits:</strong> ${esc(g.plain)}</div>` : '') +
            `<div class="agc-links">` +
              (g.domains || []).slice(0, 4).map((d) => `<span class="argon-mini-chip">📁 ${esc(d)}</span>`).join('') +
              (g.papers || []).slice(0, 4).map((pSlug) => `<button class="argon-mini-chip chip-amber" data-paper-href="/${esc(pSlug)}">📜 ${esc(pSlug)}</button>`).join('') +
            `</div>` +
          `</article>`
        ).join('') +
      `</div>`;

    const sIn = document.getElementById('argon-glossary-search');
    const cSel = document.getElementById('argon-glossary-cat');
    if (sIn) sIn.addEventListener('input', (e) => renderGlossaryStudio(e.target.value, cSel ? cSel.value : ''));
    if (cSel) cSel.addEventListener('change', (e) => renderGlossaryStudio(sIn ? sIn.value : '', e.target.value));
  }

  function selectGlossaryIn3D(termId) {
    const raw = String(termId || '');
    const lower = raw.toLowerCase();
    const norm = raw.replace(/([a-z])([A-Z])/g, '$1-$2').toLowerCase().replace(/[^a-z0-9]+/g, '-');
    const g = ARGON_GLOSSARY.find(
      (it) =>
        it.id === raw ||
        it.id === norm ||
        it.title.toLowerCase() === lower ||
        (it.aliases || []).some((a) => a.toLowerCase() === lower)
    );
    if (!g) return;
    appState.activeGlossary = g;
    appState.activePaper = null;

    const doms = g.domains || [];
    appState.filterPredicate = (b) => {
      if (doms.length > 0 && doms.some((d) => b.modulePath && b.modulePath.startsWith(d))) return true;
      return b.name.toLowerCase().includes(g.id.replace(/-/g, '_'));
    };
    appState.filterLabel = `Glossary Concept: ${g.title}`;
    applyShaderLens(appState.lens);
    rebuildSelectionFilaments();
    updateActiveFilterChip();
  }

  // -------------------------------------------------------------------------
  // Stats Analytical Drawer
  // -------------------------------------------------------------------------
  function renderStatsAnalyticalDrawer() {
    const pane = document.getElementById('argon-pane-stats');
    if (!pane) return;

    // Atlas-wide counts (every declaration, drawn or not); clicks light the drawn
    // ones. With no atlas, or no graph, there is nothing to count: a note or a
    // dash, never a row of zeros.
    const totals = appState.atlasTotals;
    const phases = phaseCounts(appState.graphLoaded ? appState.milestoneBodies : null);
    const drawnNote = totals && appState.drawnDecl < totals.nDecl
      ? ` · ${fmtNum(appState.drawnDecl)} DRAWN`
      : '';

    const lists = drawerLists(appState.bodies, 32);
    const openNodes = lists.open;
    const empNodes = lists.empirical;

    pane.innerHTML =
      `<div class="argon-stats-drawer">` +
        (totals
          ? `<div class="argon-sec-title">DECLARATION CLASSES · ALL ${fmtNum(totals.nDecl)} DECLARATIONS${drawnNote} (CLICK TO SOLO IN 3D)</div>` +
            `<div class="argon-bucket-grid">` +
              BUCKETS.filter((key) => key !== 'unknown' || totals.buckets[key] > 0).map((key) =>
                `<button class="argon-bucket-btn" data-bucket-filter="${key}">` +
                  `<span class="argon-badge ${badgeClass(key)}">${esc(BUCKET_INFO[key].tag)}</span>` +
                  `<strong>${fmtNum(totals.buckets[key])}</strong>` +
                  `<span>${esc(BUCKET_INFO[key].label)}</span>` +
                `</button>`
              ).join('') +
            `</div>` +

            `<div class="argon-sec-title">AXIOM TRUST STRATIFICATION (CLICK TO ISOLATE STRATUM)</div>` +
            `<div class="argon-bucket-grid">` +
              TRUST_ORDER.map((lvl) =>
                `<button class="argon-bucket-btn" data-trust-filter="${lvl}">` +
                  `<strong>${fmtNum(totals.trust[lvl] || 0)}</strong>` +
                  `<span>${esc(trustLabel(lvl))}</span>` +
                `</button>`
              ).join('') +
            `</div>`
          : `<div class="argon-sec-title">DECLARATION CLASSES · NO ATLAS LOADED</div>` +
            `<div class="argon-empty-note">The Proof Atlas did not load, so no declaration class or trust stratum is counted here.</div>`) +

        `<div class="argon-sec-title">PHASES 0–11 NODE DEPENDENCY GRAPH (CLICK PHASE TO ISOLATE)</div>` +
        `<div class="argon-phase-strip">` +
          phases.map((cnt, ph) =>
            `<button class="argon-phase-btn" data-phase-filter="${ph}">` +
              `<span>P${ph}</span><strong>${fmtNum(cnt)}</strong>` +
            `</button>`
          ).join('') +
        `</div>` +

        `<div class="argon-sec-title">OPEN GRAPH NODES & SORRY DECLARATIONS (${fmtNum(openNodes.length)} OF ${fmtNum(lists.openTotal)} SHOWN)</div>` +
        `<div class="argon-chip-list">` +
          openNodes.map((b) =>
            `<button class="argon-node-chip chip-sorry" data-body-idx="${b.bodyIdx}">🎯 ${esc(b.name.split('.').slice(-2).join('.'))}</button>`
          ).join('') +
        `</div>` +

        (empNodes.length
          ? `<div class="argon-sec-title">EMPIRICAL BENCHMARK ANCHORS (${fmtNum(empNodes.length)} OF ${fmtNum(lists.empiricalTotal)} SHOWN)</div>` +
            `<div class="argon-chip-list">` +
              empNodes.map((b) =>
                `<button class="argon-node-chip chip-gold" data-body-idx="${b.bodyIdx}">🔬 ${esc(b.name.split('.').pop())}</button>`
              ).join('') +
            `</div>`
          : '') +
      `</div>`;
  }

  // -------------------------------------------------------------------------
  // 3D Projected HTML Labels & Hover Tooltip (Persistent DOM + Safe Bounds)
  // -------------------------------------------------------------------------
  function ensureProjectedLabelDOM(layer, rNames) {
    if (!pinSelectedEl) {
      pinSelectedEl = document.createElement('div');
      pinSelectedEl.className = 'argon-3d-pin pin-selected';
      pinSelectedEl.hidden = true;
      layer.appendChild(pinSelectedEl);
    }
    if (!pinHoveredEl) {
      pinHoveredEl = document.createElement('div');
      pinHoveredEl.className = 'argon-3d-pin pin-hovered';
      pinHoveredEl.hidden = true;
      layer.appendChild(pinHoveredEl);
    }
    while (continentTagEls.length < rNames.length) {
      const r = continentTagEls.length;
      const btn = document.createElement('button');
      btn.className = 'argon-continent-tag';
      btn.setAttribute('data-region-filter', String(r));
      btn.textContent = rNames[r] || DEFAULT_REGION_NAMES[r] || `Region ${r}`;
      btn.hidden = true;
      layer.appendChild(btn);
      continentTagEls.push(btn);
    }
  }

  function updatePinElement(el, idx, posX, posY, posZ, sb) {
    if (!el) return;
    if (idx >= 0 && idx < appState.bodies.length) {
      const b = appState.bodies[idx];
      const scr = glEngine.projectToScreen(posX[idx], posY[idx] + 0.03, posZ[idx]);
      if (
        scr &&
        scr.w > 0.15 &&
        scr.x >= sb.left + 20 &&
        scr.x <= sb.right - 20 &&
        scr.y >= sb.top + 16 &&
        scr.y <= sb.bottom - 16
      ) {
        if (el.dataset.bodyIdx !== String(idx)) {
          el.dataset.bodyIdx = String(idx);
          el.innerHTML =
            `<span class="pin-kind">${esc(b.type === 'milestone' ? 'DEPENDENCY NODE' : b.kindName.toUpperCase())}</span>` +
            `<strong>${esc(b.name.split('.').slice(-2).join('.'))}</strong>` +
            `<span class="pin-mod">${esc(b.modulePath.replace(/^PhysProof\//, ''))}</span>`;
        }
        el.style.transform = `translate3d(${scr.x.toFixed(1)}px,${scr.y.toFixed(1)}px,0)`;
        el.hidden = false;
        return;
      }
    }
    el.hidden = true;
  }

  function updateProjected3DLabels() {
    const layer = document.getElementById('argon-3d-labels');
    if (!layer) return;

    const rNames = appState.regionNames;
    ensureProjectedLabelDOM(layer, rNames);

    const { posX, posY, posZ } = physicsKernel.views;
    const sb = appState.safeBounds || {
      left: 0,
      right: window.innerWidth,
      top: 112,
      bottom: window.innerHeight - 48
    };

    updatePinElement(pinSelectedEl, appState.selectedIdx, posX, posY, posZ, sb);
    const hovIdx = appState.hoveredIdx !== appState.selectedIdx ? appState.hoveredIdx : -1;
    updatePinElement(pinHoveredEl, hovIdx, posX, posY, posZ, sb);

    for (let r = 0; r < continentTagEls.length; r++) {
      const btn = continentTagEls[r];
      if (r >= rNames.length) {
        btn.hidden = true;
        continue;
      }
      if (btn.textContent !== rNames[r]) {
        btn.textContent = rNames[r];
      }
      // decode.js labelWorld: the sector middle, in the frame the bodies use
      const w = labelWorld(appState.sectors, r, appState.geometry);
      if (w === null) {
        btn.hidden = true;
        continue;
      }
      const scr = glEngine.projectToScreen(w[0], w[1], w[2]);
      if (
        scr &&
        scr.w > 0.4 &&
        scr.x >= sb.left + 54 &&
        scr.x <= sb.right - 54 &&
        scr.y >= sb.top + 22 &&
        scr.y <= sb.bottom - 24
      ) {
        btn.style.transform = `translate3d(${scr.x.toFixed(1)}px,${scr.y.toFixed(1)}px,0)`;
        btn.hidden = false;
      } else {
        btn.hidden = true;
      }
    }
  }

  function updateActiveFilterChip() {
    const chip = document.getElementById('argon-active-filter-chip');
    if (!chip) return;
    if (appState.filterLabel) {
      chip.hidden = false;
      const lit = litText(litSummary(appState.bodies, appState.filterPredicate));
      chip.innerHTML = `<span>Filter: <strong>${esc(appState.filterLabel)}</strong> · ${esc(lit)}</span><button id="argon-clear-filter-btn">✕ Reset</button>`;
      const btn = document.getElementById('argon-clear-filter-btn');
      if (btn) {
        btn.onclick = () => {
          appState.filterPredicate = null;
          appState.filterLabel = '';
          appState.activePaper = null;
          appState.activeGlossary = null;
          applyShaderLens(appState.lens);
          rebuildSelectionFilaments();
          updateActiveFilterChip();
        };
      }
    } else {
      chip.hidden = true;
    }
  }

  function setGeometry(geom) {
    const aliasMap = {
      cascade: 'strata',
      sphere: 'cosmos',
      helix: 'bridge'
    };
    const canonical = aliasMap[geom] || geom;
    document.querySelectorAll('[data-geom]').forEach((b) => {
      b.classList.toggle('active', b.getAttribute('data-geom') === canonical);
    });
    computeGeometryTargets(canonical, false);
  }

  function setLens(lens) {
    document.querySelectorAll('[data-lens]').forEach((b) => {
      b.classList.toggle('active', b.getAttribute('data-lens') === lens);
    });
    applyShaderLens(lens);
  }

  // -------------------------------------------------------------------------
  // Mouse / Pointer 3D Camera Orbit, Pan, Zoom & WebAssembly Ray-Picking
  // -------------------------------------------------------------------------
  function bindUIInteractions() {
    let dragging = false;
    let dragButton = 0;
    let startX = 0, startY = 0;
    let lastX = 0, lastY = 0;

    canvas.addEventListener('pointerdown', (e) => {
      dragging = true;
      dragButton = e.button;
      startX = lastX = e.clientX;
      startY = lastY = e.clientY;
      glEngine.camera.autoOrbit = false;
      canvas.setPointerCapture(e.pointerId);
    });

    canvas.addEventListener('pointermove', (e) => {
      if (dragging) {
        const dx = e.clientX - lastX;
        const dy = e.clientY - lastY;
        lastX = e.clientX;
        lastY = e.clientY;
        if (dragButton === 2 || e.shiftKey) {
          const panScale = glEngine.camera.distance * 0.0015;
          glEngine.camera.goalTargetX -= dx * panScale * Math.cos(glEngine.camera.yaw);
          glEngine.camera.goalTargetZ += dx * panScale * Math.sin(glEngine.camera.yaw);
          glEngine.camera.goalTargetY += dy * panScale;
        } else {
          glEngine.camera.goalYaw -= dx * 0.0065;
          glEngine.camera.goalPitch = Math.max(-1.35, Math.min(1.42, glEngine.camera.goalPitch + dy * 0.0065));
        }
        if (appState.paused) renderOnce();
        return;
      }

      const ray = glEngine.screenToRay(e.clientX, e.clientY);
      const hitIdx = physicsKernel.rayPick(
        glEngine.getBodyCount(),
        ray.ox, ray.oy, ray.oz,
        ray.dx, ray.dy, ray.dz,
        1.55
      );
      if (hitIdx !== appState.hoveredIdx) {
        if (appState.hoveredIdx >= 0 && appState.hoveredIdx !== appState.selectedIdx) {
          glEngine.highlightArr[appState.hoveredIdx] = 0;
        }
        appState.hoveredIdx = hitIdx;
        if (hitIdx >= 0 && hitIdx !== appState.selectedIdx) {
          glEngine.highlightArr[hitIdx] = 1.0;
        }
        glEngine.markInstancesDirty();
        canvas.style.cursor = hitIdx >= 0 ? 'pointer' : 'grab';
        if (appState.paused) renderOnce();
      }
    });

    canvas.addEventListener('pointerup', (e) => {
      if (!dragging) return;
      dragging = false;
      const moved = Math.hypot(e.clientX - startX, e.clientY - startY);
      if (moved < 5) {
        const ray = glEngine.screenToRay(e.clientX, e.clientY);
        const hitIdx = physicsKernel.rayPick(
          glEngine.getBodyCount(),
          ray.ox, ray.oy, ray.oz,
          ray.dx, ray.dy, ray.dz,
          1.65
        );
        if (hitIdx >= 0) {
          selectBody(hitIdx, { fly: true, loadSource: true });
        }
      }
    });

    canvas.addEventListener('contextmenu', (e) => e.preventDefault());

    canvas.addEventListener('wheel', (e) => {
      e.preventDefault();
      glEngine.camera.autoOrbit = false;
      const factor = Math.exp(e.deltaY * 0.0012);
      glEngine.camera.goalDistance = Math.max(0.18, Math.min(8.5, glEngine.camera.goalDistance * factor));
      if (appState.paused) renderOnce();
    }, { passive: false });

    document.addEventListener('click', (e) => {
      const mobBtn = e.target.closest('[data-mob-view]');
      if (mobBtn) {
        setMobileView(mobBtn.getAttribute('data-mob-view'));
        return;
      }

      const geomBtn = e.target.closest('[data-geom]');
      if (geomBtn) {
        setGeometry(geomBtn.getAttribute('data-geom'));
        return;
      }

      const lensBtn = e.target.closest('[data-lens]');
      if (lensBtn) {
        setLens(lensBtn.getAttribute('data-lens'));
        return;
      }

      const tabBtn = e.target.closest('[data-right-tab]');
      if (tabBtn) {
        switchRightTab(tabBtn.getAttribute('data-right-tab'));
        return;
      }

      const statBtn = e.target.closest('[data-stat-id]');
      if (statBtn) {
        openStatLens(statBtn.getAttribute('data-stat-id'));
        return;
      }

      const bodyBtn = e.target.closest('[data-body-idx]');
      if (bodyBtn && !bodyBtn.hasAttribute('data-action')) {
        const idx = Number(bodyBtn.getAttribute('data-body-idx'));
        selectBody(idx, { fly: true, loadSource: true });
        return;
      }

      const actEl = e.target.closest('[data-action]');
      if (actEl) {
        const act = actEl.getAttribute('data-action');
        if (act === 'toggle-left-dock') {
          toggleLeftDock();
        } else if (act === 'toggle-right-dock') {
          toggleRightDock();
        } else if (act === 'toggle-zen') {
          toggleZenMode();
        } else if (act === 'toggle-pause') {
          setPaused(!appState.paused);
        } else if (act === 'cascade-body') {
          triggerCascadeFromBody(Number(actEl.getAttribute('data-body-idx')));
        } else if (act === 'fly-body') {
          selectBody(Number(actEl.getAttribute('data-body-idx')), { fly: true, loadSource: false });
        } else if (act === 'open-source') {
          openLeanFileInDock(actEl.getAttribute('data-file'), Number(actEl.getAttribute('data-line') || 1), { switchTab: true });
        } else if (act === 'emit-ev') {
          const idx = Number(actEl.getAttribute('data-ev-idx'));
          appState.activeEventIdx = idx;
          emitCognitiveEventIn3D(appState.events[idx], { fly: true, autoScrollSource: true });
          renderLeftActivityStream();
        } else if (act === 'source-ev') {
          const bIdx = Number(actEl.getAttribute('data-body-idx'));
          selectBody(bIdx, { fly: true, loadSource: true });
          switchRightTab('source');
        } else if (act === 'project-paper') {
          selectPaperIn3D(actEl.getAttribute('data-paper-href'), false);
        } else if (act === 'read-paper') {
          selectPaperIn3D(actEl.getAttribute('data-paper-href'), true);
        } else if (act === 'project-glossary') {
          selectGlossaryIn3D(actEl.getAttribute('data-glossary-id'));
        } else if (act === 'reset-camera') {
          glEngine.resetView();
          if (appState.paused) renderOnce();
        } else if (act === 'toggle-orbit') {
          glEngine.camera.autoOrbit = !glEngine.camera.autoOrbit;
          actEl.classList.toggle('active', glEngine.camera.autoOrbit);
        } else if (act === 'toggle-auto-emit') {
          appState.autoEmit = !appState.autoEmit;
          actEl.classList.toggle('active', appState.autoEmit);
        } else if (act === 'simulate-global-cascade') {
          const openList = appState.milestoneBodies.filter(LENS_FILTER.frontier);
          const pick = openList.length ? openList[Math.floor(Math.random() * openList.length)] : appState.bodies[0];
          if (pick) {
            selectBody(pick.bodyIdx, { fly: true, loadSource: true });
            triggerCascadeFromBody(pick.bodyIdx);
          }
        }
        return;
      }

      const paperChip = e.target.closest('[data-paper-href]');
      if (paperChip && !paperChip.classList.contains('argon-paper-card')) {
        selectPaperIn3D(paperChip.getAttribute('data-paper-href'), false);
        switchRightTab('papers');
        return;
      }

      const glossChip = e.target.closest('[data-glossary-id]');
      if (glossChip && !glossChip.classList.contains('argon-glossary-card')) {
        selectGlossaryIn3D(glossChip.getAttribute('data-glossary-id'));
        switchRightTab('glossary');
        return;
      }

      const bucketBtn = e.target.closest('[data-bucket-filter]');
      if (bucketBtn) {
        const bk = bucketBtn.getAttribute('data-bucket-filter');
        appState.filterPredicate = bucketFilter(bk);
        appState.filterLabel = `Honest-Count Bucket: ${bucketLabel(bk)}`;
        setLens('honesty');
        updateActiveFilterChip();
        return;
      }

      const trustBtn = e.target.closest('[data-trust-filter]');
      if (trustBtn) {
        const lvl = Number(trustBtn.getAttribute('data-trust-filter'));
        appState.filterPredicate = trustFilter(lvl);
        appState.filterLabel = `Axiom Trust: ${trustLabel(lvl)}`;
        setLens('trust');
        updateActiveFilterChip();
        return;
      }

      const phaseBtn = e.target.closest('[data-phase-filter]');
      if (phaseBtn) {
        const ph = Number(phaseBtn.getAttribute('data-phase-filter'));
        appState.filterPredicate = phaseFilter(ph);
        appState.filterLabel = `Phase ${ph} Milestones`;
        updateActiveFilterChip();
        applyShaderLens(appState.lens);
        return;
      }

      const regBtn = e.target.closest('[data-region-filter]');
      if (regBtn) {
        const rg = Number(regBtn.getAttribute('data-region-filter'));
        appState.filterPredicate = regionFilter(rg);
        appState.filterLabel = `Continent: ${appState.regionNames[rg] || DEFAULT_REGION_NAMES[rg]}`;
        updateActiveFilterChip();
        applyShaderLens(appState.lens);
        return;
      }
    });

    document.addEventListener('keydown', (e) => {
      const tag = (e.target && e.target.tagName) ? e.target.tagName.toLowerCase() : '';
      if (tag === 'input' || tag === 'textarea' || tag === 'select' || (e.target && e.target.isContentEditable)) {
        return;
      }
      if (e.key === 'f' || e.key === 'F') {
        e.preventDefault();
        toggleZenMode();
      } else if (e.key === '[') {
        e.preventDefault();
        toggleLeftDock();
      } else if (e.key === ']') {
        e.preventDefault();
        toggleRightDock();
      } else if (e.key === ' ') {
        e.preventDefault();
        setPaused(!appState.paused);
      } else if (e.key === 'Escape') {
        const modal = document.getElementById('argon-paper-reader-modal');
        if (modal && !modal.hidden) {
          modal.hidden = true;
          if (appState.paperHadLeftOpen && window.innerWidth > 1120) {
            appState.leftDockCollapsed = false;
          }
          syncViewportLayout(false);
          if (appState.paused) renderOnce();
        } else if (appState.filterLabel) {
          appState.filterPredicate = null;
          appState.filterLabel = '';
          appState.activePaper = null;
          appState.activeGlossary = null;
          applyShaderLens(appState.lens);
          rebuildSelectionFilaments();
          updateActiveFilterChip();
        }
      }
    });

    const globalSearch = document.getElementById('argon-global-search');
    if (globalSearch) {
      globalSearch.addEventListener('input', (e) => {
        appState.searchQuery = e.target.value;
        applyShaderLens(appState.lens);
      });
      globalSearch.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') {
          const q = appState.searchQuery.trim().toLowerCase();
          if (!q) return;
          const hit = appState.bodies.find((b) => b.name.toLowerCase().includes(q) || b.modulePath.toLowerCase().includes(q));
          if (hit) selectBody(hit.bodyIdx, { fly: true, loadSource: true });
        }
      });
    }

    const tlSlider = document.getElementById('argon-timelapse-slider');
    const tlPlay = document.getElementById('argon-timelapse-play');
    if (tlSlider) {
      tlSlider.max = String(appState.maxSession || 1);
      tlSlider.value = String(appState.maxSession || 1);
      const lbl0 = document.getElementById('argon-timelapse-label');
      if (lbl0) lbl0.textContent = sessionTag(appState.maxSession);
      tlSlider.addEventListener('input', (e) => {
        appState.timelapsePlaying = false;
        appState.timelapseSession = Number(e.target.value);
        const lbl = document.getElementById('argon-timelapse-label');
        if (lbl) lbl.textContent = 's' + appState.timelapseSession;
        applyShaderLens('timelapse');
      });
    }
    if (tlPlay) {
      tlPlay.addEventListener('click', () => {
        appState.timelapsePlaying = !appState.timelapsePlaying;
        tlPlay.textContent = appState.timelapsePlaying ? '⏸ Pause' : '▶ Play Growth';
      });
    }

    const closeReader = document.getElementById('argon-reader-close');
    if (closeReader) {
      closeReader.addEventListener('click', () => {
        const modal = document.getElementById('argon-paper-reader-modal');
        if (modal) modal.hidden = true;
        if (appState.paperHadLeftOpen && window.innerWidth > 1120) {
          appState.leftDockCollapsed = false;
        }
        syncViewportLayout(false);
        if (appState.paused) renderOnce();
      });
    }
  }

  async function pollLiveUpdates() {
    try {
      const r = await fetch('/api/state?lite=1&include=events,sysmetrics');
      if (!r.ok) return;
      const sVal = await r.json();
      if (!sVal) return;
      appState.stateData = { ...(appState.stateData || {}), ...sVal };
      renderHeaderStats();
      const rawEvs = Array.isArray(sVal.events) ? sVal.events : (Array.isArray(sVal.recentEvents) ? sVal.recentEvents : []);
      const newEvs = normalizeNewestFirst(rawEvs).slice(0, 80);
      if (newEvs.length > 0) {
        const hadTop = appState.events[0] && appState.events[0].timestamp;
        appState.events = newEvs;
        renderLeftActivityStream();
        if (newEvs[0] && newEvs[0].timestamp !== hadTop) {
          emitCognitiveEventIn3D(newEvs[0], { fly: false, autoScrollSource: appState.followLiveSource });
        }
      }
    } catch (_) {}
  }
}

if (typeof document !== 'undefined') {
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', bootPhysProofArgon);
  } else {
    bootPhysProofArgon();
  }
}
