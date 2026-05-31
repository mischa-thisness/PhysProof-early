export const meta = {
  name: 'physproof-mobile-audit',
  description: 'Comprehensive mobile-view audit + verified fix-plan for the PhysProof dashboard',
  phases: [
    { title: 'Audit', detail: '12 read-only auditors, one per mobile surface/dimension' },
    { title: 'Verify', detail: 'adversarial verification of critical/high findings + desktop-safety' },
  ],
}

// ---------------------------------------------------------------------------
// Shared data locations (the Layer-A dynamic baseline)
// ---------------------------------------------------------------------------
const ROOT = '/home/mischa/projects/PhysProof';
const DASH = ROOT + '/dashboard/src';
const REPORT = ROOT + '/tests/mobile-audit/report.json';
const SHOTS = ROOT + '/tests/mobile-audit';

// Screenshot file for a (routeSlug, width). Slug rules match the harness:
// '/' -> root ; '/awareness/live' -> awareness_live ; hyphens stripped.
function shot(slug, w) { return `${SHOTS}/${slug}__${w}.png`; }

const PREAMBLE = `You are a senior mobile/responsive-web engineer auditing the PhysProof
dashboard's MOBILE experience. The dashboard is a single Cloudflare Worker SPA;
all CSS lives in template-literal strings under ${DASH}/styles/*.js and inline
@media blocks in ${DASH}/html/shell.js. You are READ-ONLY: do not modify any
file. Your job is to find genuine mobile-UX defects and propose precise,
desktop-safe fixes.

GROUND-TRUTH DATA you must use:
- ${REPORT} — JSON from a Puppeteer harness that rendered every route at widths
  320/360/390/768. For each (route,width) it records: overflowPx + topOffenders
  (horizontal-scroll culprits), tapTooSmall (sub-44px tap targets), tinyFonts
  (computed font-size < 12px with samples), minFontPx, bottomTabPresent,
  bodyTextLen/blank, pageErrors. READ this file and filter to YOUR routes.
- Screenshots in ${SHOTS}/ named <slug>__<width>.png. READ the ones listed for
  your dimension as IMAGES — look at the actual rendering, don't just trust metrics.

HARD CONSTRAINTS on any fix you propose:
- Mobile-scope it. Phone rules live in @media (max-width: 599px); tablet in
  @media (max-width: 1023px). A fix must not change desktop (>1023px) layout
  unless that is explicitly the point (e.g. the 768px tablet dead-zone).
- esbuild minifies shell.js: in shell.js strings use DOUBLE quotes for
  apostrophes; never put a bare "// ===" comment on its own line before code.
  CSS in styles/*.js is a plain template literal (safe to edit normally).
- 44x44px is the tap-target floor (WCAG 2.5.5 / Apple HIG). 12px is the body-text
  readability floor on phones; decorative single-word chips may go to ~10px but
  never below.
- Honesty: only report a defect you can substantiate from the metrics, the
  screenshot, or the source. Mark severity truthfully. If a route looks fine,
  say so with few/zero findings — do NOT invent problems to fill a quota.

Give each finding a stable id "<DIM>-NN". For each: title, severity
(critical|high|medium|low), the routes+viewports it affects, the file:line
anchor, the concrete problem, the evidence (metric value or screenshot
observation), the precise fix (the actual CSS/JS to write), and the desktop
risk + how you scoped around it.`;

// ---------------------------------------------------------------------------
// The 12 audit dimensions
// ---------------------------------------------------------------------------
const DIMENSIONS = [
  {
    key: 'viewport-safearea', dim: 'VPSA',
    title: 'Viewport meta + safe-area/notch handling',
    shots: [shot('root', 390), shot('live', 390), shot('root', 320)],
    brief: `Audit the viewport meta tag and notch/safe-area handling.
KNOWN SUSPECTS to verify (confirm or refute against source):
- ${DASH}/index.js line ~170-171: meta viewport is "width=device-width,initial-scale=1"
  — it does NOT include "viewport-fit=cover". Without that, env(safe-area-inset-*)
  resolves to 0 on iOS, so ALL the safe-area code below is inert. Confirm.
- ${DASH}/styles/base.js ~954: body { padding-bottom: 56px } is a FLAT value, but the
  bottom tab bar (components.js ~22) adds padding-bottom: env(safe-area-inset-bottom)
  on top of its 52px height. So on notched phones content can hide behind the bar.
- ${DASH}/html/shell.js ~4929: the "More" menu uses calc(56px + env(safe-area-inset-bottom))
  — inconsistent with the flat body padding. Find every safe-area inconsistency.
- ${DASH}/styles/components.js ~183-191: detail-drawer uses hardcoded bottom:52px / 50vh
  with no safe-area term.
Report the viewport-fit fix and a consistent safe-area strategy (e.g. a
--tabbar-h: calc(52px + env(safe-area-inset-bottom)) custom property used everywhere).`,
  },
  {
    key: 'nav-bottomtab', dim: 'NAV',
    title: 'Bottom tab bar + More menu + hamburger',
    shots: [shot('root', 390), shot('root', 360), shot('live', 390)],
    brief: `Audit the phone navigation system.
- Bottom tab bar: ${DASH}/styles/components.js ~4-57 (CSS), ${DASH}/html/shell.js ~4871-4900 (render).
  Tabs: Graph/Live/Journals/Search/More/Theme — SIX items. Check each item meets 44x44,
  check they fit at 320px without crowding (font-size is 9px), check active state.
- "More" popover: shell.js ~4894 (#tab-more-toggle) + the menu built ~4920-5010. Verify EVERY
  URL-only route is reachable (paradigm/learn/awareness/awareness-live/falsifiers/lessons/
  honest-history/axiom-simulator/feed). Check the popover position + safe-area.
- Hamburger (essays/docs): ${DASH}/styles/base.js ~879-933 — the .mobile-menu-btn is 36x36
  (BELOW 44px) at top-right z-150. Does it collide with anything? Is it redundant with "More"?
- initMobileMenu: shell.js ~5126. Check outside-click close, aria-expanded, focus management.
Report tap-size fixes, crowding fixes, and any unreachable route.`,
  },
  {
    key: 'header-statbar', dim: 'HDR',
    title: 'Header + dense stat bar + honest-count banner',
    shots: [shot('root', 320), shot('root', 360), shot('root', 390)],
    brief: `Audit the header/stat-bar on phone. The desktop stat bar packs ~10 metrics
(proved/total, unblocked, stuck, validated, %empirical, energy/proof, entropy, sessions,
sparkline, intel links). On phone:
- ${DASH}/styles/base.js ~817-833: pp-header stacks column; pp-stat-label is 8px (!),
  pp-stat-value 12px, separators hidden, flex-wrap on.
- ${DASH}/styles/components.js ~193-212: pp-stats-extra is hidden behind a toggle (9px).
- honest-count banner (renderHonestBanner) sits above stats — check it wraps/reads at 320px.
- Verify against report.json: root has ~17 tinyFonts (min 8px). Identify WHICH header
  elements are the 8px offenders and whether they are essential text or decorative.
Propose: raise the 8px floor for any READ text to >=10px, keep the collapse, ensure the
stat row never overflows at 320px. Look at the screenshots — is the header too tall, eating
the viewport before content?`,
  },
  {
    key: 'graph-listview', dim: 'GRPH',
    title: 'Graph view: phone list-view + tablet controls',
    shots: [shot('root', 390), shot('root', 768), shot('root', 360)],
    brief: `On phone the SVG dependency graph is hidden and replaced by a categorized list.
- ${DASH}/styles/components.js ~71-126: .graph-list-view / .graph-list-item (min-height 44 ok),
  phase headers 9px, status 9px, name 12px.
- ${DASH}/styles/base.js ~199: .graph-controls only restyled at 720px (Lens/Color/Filter/Overlay
  strip). At 768 (tablet dead-zone) the FULL SVG graph shows — check report.json root@768
  (38 tap, min font 5.5px) and the 768 screenshot: is the graph usable, are controls cramped?
- Does the phone list-view actually render content (not blank)? Check bodyTextLen at 320/360/390.
- Tapping a list item should open the detail drawer — confirm the wiring intent in shell.js.
Report whether the 768 graph should fall back to the list-view earlier, and list-view polish.`,
  },
  {
    key: 'drawer-modals', dim: 'DRWR',
    title: 'Detail drawer + modals on mobile',
    shots: [shot('root', 390), shot('sorrys', 390), shot('paradigm', 390)],
    brief: `Audit the bottom detail-drawer and modal dialogs on phone (you cannot open them
in a static screenshot — reason from CSS + JS).
- Drawer CSS: ${DASH}/styles/components.js ~128-191. At <=1023 max-height 55vh; at <=599
  max-height 50vh, bottom:52px (hardcoded tab-bar height, NO safe-area), scrim bottom:52px.
  Issues to assess: (a) 50vh may be too short for the very rich node detail panel (dozens of
  sections) — is it scrollable? overflow-y:auto is set, good — but is the handle/close reachable?
  (b) bottom:52px ignores safe-area so on notched phones the drawer overlaps the tab bar.
  (c) scrim doesn't cover the area behind the tab bar.
- Drawer JS: ${DASH}/html/shell.js ~6205-6320 (open/close/handle). Check focus trap, body-scroll
  lock while open, swipe-to-close.
- Modals on phone: ${DASH}/styles/base.js ~861-867 (modal-content 95% width, 90vh). modal-close
  is 44x44 (components.js ~349). Check modal can't exceed viewport / get stuck under tab bar.
Propose safe-area-aware drawer offsets and a taller/scrollable drawer if needed.`,
  },
  {
    key: 'live-view', dim: 'LIVE',
    title: 'Live feed view',
    shots: [shot('live', 320), shot('live', 390), shot('live', 768)],
    brief: `The /live view is the densest mobile surface: report.json shows ~70 sub-44px tap
targets and ~54 tinyFonts (min 6px) at phone widths, ~90/72 at 768.
- ${DASH}/styles/base.js ~842-857 (mobile-view-live/journals toggle), ~945-948 (.event padding,
  .event-message 10px, .event-code 9px).
- ${DASH}/styles/components.js ~249-262 narrative-banner (11px, 10px on phone), ~345-350.
- views/live.js render + SVG event gallery.
Look HARD at the 320 and 390 screenshots: are event cards readable? do inline event SVGs
(viewBox 900x70) overflow or shrink illegibly at 320px? is the journal/feed sub-view toggle
discoverable on phone? Identify the 6px-font offenders and whether they are event metadata
(timestamps/targets) that should be >=10px. Count is high — group findings, don't list 70 items.`,
  },
  {
    key: 'sorrys', dim: 'SRY',
    title: 'Sorrys wall (masonry card grid)',
    shots: [shot('sorrys', 320), shot('sorrys', 390), shot('sorrys', 768)],
    brief: `The /sorrys "Wall of Open Sorrys" is a masonry card grid with filter chips
(pillar/difficulty/status + Good-First-Sorrys lane). report.json: sorrys ~26 sub-44px tap,
~18 tinyFont (min 8px), no overflow.
- Find the sorrys render + CSS in ${DASH}/html/shell.js (grep "sorrys"/"masonry"/"wall-of").
- On phone: does the masonry collapse to a single readable column? Are filter chips tappable
  (44px) and wrapping cleanly, or a cramped horizontal scroll? Are the priority/cascade/triage
  badges legible (8px?) at 320? Look at the screenshots.
Propose single-column + 44px chips + badge legibility fixes scoped to phone.`,
  },
  {
    key: 'paradigm-dataviz', dim: 'PRDM',
    title: 'Paradigm: trust pyramid / validation / coverage',
    shots: [shot('paradigm', 320), shot('paradigm', 390), shot('paradigm', 768)],
    brief: `The /paradigm view shows a trust pyramid, validation results, empirical coverage,
axiom health. report.json: paradigm ~17 tinyFont (min 8px), 19 tap; at 768 min font 5.5px.
- grep ${DASH}/html/shell.js for "paradigm"/"trust-pyramid"/"validation" render + CSS.
- On narrow widths: does the pyramid SVG/graphic scale down legibly? do validation tables
  wrap or overflow? is coverage data readable at 320? Look at screenshots.
The 768 dead-zone (5.5px) is shared with other views — flag it but defer the systemic fix to
the breakpoint dimension. Focus on paradigm-specific layout.`,
  },
  {
    key: 'feature-pages', dim: 'FEAT',
    title: 'Feature pages: awareness-live / honest-history / axiom-simulator / falsifiers / lessons',
    shots: [shot('awareness_live', 390), shot('honesthistory', 390), shot('axiomsimulator', 390), shot('falsifiers', 390), shot('lessons', 390)],
    brief: `Audit the five F-series feature subpages on phone (each is a SPA route reached via
the "More" menu):
- /awareness/live — 4 live A1–A4 panels. Do they stack to one column and read at 320/390?
- /honest-history — an SVG line chart + stacked bar. Does the SVG overflow horizontally or
  shrink illegibly? (check report.json overflowPx for honesthistory).
- /axiom-simulator — sortable axiom list + detail pane. Two-pane on phone = problem? does it
  stack? are list rows 44px?
- /falsifiers — cards with status pills. single column? legible pills?
- /lessons — filterable event-derived insights. filter chips tappable?
Read report.json rows for these routes + the screenshots. Report per-page stacking/legibility/
overflow defects. These pages get less attention than core routes — expect real findings.`,
  },
  {
    key: 'papers', dim: 'PPR',
    title: 'Standalone paper routes (long-form HTML)',
    shots: [shot('awareness', 320), shot('awareness', 390), shot('awareness', 768)],
    brief: `The /awareness route serves a standalone long-form paper (its own HTML doc with its
own CSS, separate from the SPA). Other papers share the template: ${DASH}/assets/awareness-paper.js,
in-verse-paper.js, yang-mills-paper.js, bootstrap-paper.js, gup-paper.js, riemann-paper.js,
signed-riesz-paper.js, validation-as-proof-paper.js.
- These have their OWN @media (typically max-width: 860px) — e.g. signed-riesz-paper.js.
- Check: a sticky TOC sidebar (.toc, position:sticky) — does it collapse/hide on phone or
  squeeze the body to an unreadable column? Read awareness-paper.js head/CSS.
- Math (KaTeX) and code blocks / wide tables / figures: do they overflow horizontally at 320px?
  (long unbroken equations are the classic culprit). Check report.json awareness overflowPx +
  the 320 screenshot.
- Body font-size on phone (papers set ~18px desktop; what at 320?). Line length / margins.
Report TOC-on-phone behavior, any horizontal overflow from math/code/tables, and a paper-CSS
mobile breakpoint recommendation. Sample 1-2 paper files; the template is shared.`,
  },
  {
    key: 'typography-tap', dim: 'TYPO',
    title: 'CROSS-CUTTING: typography floor + tap-target system',
    shots: [shot('root', 390), shot('live', 390), shot('sorrys', 390)],
    brief: `This is a SYNTHESIS dimension. Across report.json EVERY route reports tinyFonts down
to 5.5–8px and many sub-44px tap targets. Build the systemic picture:
- Aggregate report.json: which CSS classes recur as tiny-font offenders across routes? (e.g.
  .pp-stat-label 8px, .intel-link 8px, .self-ref-footer 8px, .event-code 9px, .graph-list-status
  9px, .menu-label 9px, .bottom-tab-item 9px, badges). Grep these classes in styles/*.js to get
  the source line for each.
- Classify each: is it READ text (timestamps, labels, values, body) that must be >=10–12px, or a
  decorative one-word chip that can stay ~9–10px? Be principled.
- Tap targets: which recurring controls are <44px (mobile-menu-btn 36px, stat toggles, chips,
  intel-links, close buttons, list rows)?
Deliverable: a SMALL set of high-leverage systemic fixes (a phone-tier minimum-font rule set + a
tap-target rule set) rather than 200 per-element findings. Name the exact selectors + target sizes.
This dimension's fixes will be the backbone of the optimization.`,
  },
  {
    key: 'breakpoints', dim: 'BRK',
    title: 'CROSS-CUTTING: breakpoint consistency + 768px tablet dead-zone',
    shots: [shot('root', 768), shot('paradigm', 768), shot('live', 768), shot('sorrys', 768)],
    brief: `This is a SYNTHESIS dimension about the responsive SYSTEM.
- Inventory the breakpoints in use (grep "@media" across ${DASH}/styles/*.js and shell.js):
  520, 599, 600, 640, 720, 760, 860, 1023, 1080, 1100, 1280 px appear. That is inconsistent —
  some phone rules use 599, some 600, some 640; tablet uses 1023; one-offs at 720/760. Map them.
- The 768px TABLET DEAD-ZONE: at 768 the phone chrome (bottom-tab, list-view) is OFF (>599) but
  the layout is cramped — report.json shows root@768 minFont 5.5px, paradigm@768 5.5px, live@768
  90 tap targets. Look at the 768 screenshots: is the desktop header/graph just squeezed? Should
  the phone breakpoint be raised (e.g. to 768) or a proper tablet layout added?
- Recommend a unified breakpoint scale (e.g. phone <=600, tablet 601–1024, desktop >1024) and
  list which one-off breakpoints to fold in.
Deliverable: the breakpoint-unification plan + the dead-zone fix (the single highest-leverage
structural change). Do NOT rewrite everything — recommend the consolidation + the dead-zone call.`,
  },
];

// ---------------------------------------------------------------------------
// Schemas
// ---------------------------------------------------------------------------
const FINDING = {
  type: 'object',
  properties: {
    id: { type: 'string' },
    title: { type: 'string' },
    severity: { type: 'string', enum: ['critical', 'high', 'medium', 'low'] },
    routes: { type: 'array', items: { type: 'string' } },
    viewports: { type: 'array', items: { type: 'number' } },
    file: { type: 'string', description: 'file:line anchor' },
    problem: { type: 'string' },
    evidence: { type: 'string', description: 'metric value or screenshot observation' },
    fix: { type: 'string', description: 'the concrete CSS/JS to write, mobile-scoped' },
    desktopRisk: { type: 'string' },
  },
  required: ['id', 'title', 'severity', 'routes', 'file', 'problem', 'evidence', 'fix', 'desktopRisk'],
  additionalProperties: false,
};
const FINDINGS_SCHEMA = {
  type: 'object',
  properties: {
    dimension: { type: 'string' },
    summary: { type: 'string', description: '2-3 sentence overall assessment of this surface on mobile' },
    findings: { type: 'array', items: FINDING },
  },
  required: ['dimension', 'summary', 'findings'],
  additionalProperties: false,
};
const VERDICT_SCHEMA = {
  type: 'object',
  properties: {
    id: { type: 'string' },
    real: { type: 'boolean', description: 'is this a genuine mobile defect, substantiated?' },
    fixCorrect: { type: 'boolean', description: 'is the proposed CSS/JS valid and mobile-scoped?' },
    desktopSafe: { type: 'boolean', description: 'will it leave desktop (>1023px) unchanged?' },
    severityAgree: { type: 'boolean' },
    correctedSeverity: { type: 'string', enum: ['critical', 'high', 'medium', 'low'] },
    refinedFix: { type: 'string', description: 'the fix you would actually ship (corrected if needed)' },
    notes: { type: 'string' },
  },
  required: ['id', 'real', 'fixCorrect', 'desktopSafe', 'refinedFix', 'notes'],
  additionalProperties: false,
};

function auditPrompt(d) {
  return `${PREAMBLE}

## YOUR DIMENSION: ${d.dim} — ${d.title}

${d.brief}

Screenshots assigned to you (READ each as an image before finalizing):
${d.shots.map(s => '- ' + s).join('\n')}

Return up to 10 findings, ordered most-severe first. Quality over quantity:
2 well-substantiated critical findings beat 10 speculative ones. For cross-cutting
dimensions, return a SMALL number of systemic findings, not per-element noise.`;
}

function verifyPrompt(d, f) {
  return `${PREAMBLE}

## VERIFY ONE FINDING (adversarial)

A prior auditor on dimension ${d.dim} (${d.title}) produced this finding. Your job is to
REFUTE it if you can, and to make the fix shippable. Default to skepticism.

Finding:
- id: ${f.id}
- title: ${f.title}
- severity: ${f.severity}
- routes: ${(f.routes || []).join(', ')}  viewports: ${(f.viewports || []).join(', ')}
- file: ${f.file}
- problem: ${f.problem}
- evidence: ${f.evidence}
- proposed fix: ${f.fix}
- claimed desktop risk: ${f.desktopRisk}

Do this:
1. Open the cited file at the cited lines and confirm the problem is real (or refute it).
2. Cross-check the ground truth: ${REPORT} and the relevant screenshot in ${SHOTS}/.
3. Verify the proposed fix is valid CSS/JS, correctly scoped to mobile (inside the right
   @media), esbuild-safe if in shell.js, and will NOT alter desktop (>1023px).
4. If the fix is wrong, weak, or risky, write the corrected fix you would actually ship.
Set real/fixCorrect/desktopSafe truthfully. If real=false, say why in notes.`;
}

// ---------------------------------------------------------------------------
// Run: audit (fan-out) -> verify critical/high per finding (pipeline, no barrier)
// ---------------------------------------------------------------------------
log(`Auditing ${DIMENSIONS.length} mobile dimensions against the production baseline...`);

const audited = await pipeline(
  DIMENSIONS,
  d => agent(auditPrompt(d), { label: 'audit:' + d.key, phase: 'Audit', schema: FINDINGS_SCHEMA }),
  (res, d) => {
    if (!res || !Array.isArray(res.findings)) return { dimension: d.key, title: d.title, summary: (res && res.summary) || '', findings: [] };
    const hi = res.findings.filter(f => f.severity === 'critical' || f.severity === 'high');
    const lo = res.findings.filter(f => f.severity !== 'critical' && f.severity !== 'high');
    return parallel(hi.map(f => () =>
      agent(verifyPrompt(d, f), { label: 'verify:' + f.id, phase: 'Verify', schema: VERDICT_SCHEMA })
        .then(v => ({ ...f, verdict: v }))
        .catch(() => ({ ...f, verdict: null }))
    )).then(verified => ({
      dimension: d.key, title: d.title, summary: res.summary,
      findings: [...verified, ...lo],
    }));
  }
);

const all = audited.filter(Boolean);
const flat = all.flatMap(d => d.findings.map(f => ({ ...f, dimension: d.dimension })));
const verifiedReal = flat.filter(f => f.verdict && f.verdict.real);
const refuted = flat.filter(f => f.verdict && !f.verdict.real);

log(`Audit complete: ${flat.length} findings across ${all.length} dimensions; `
  + `${verifiedReal.length} verified-real (of ${flat.filter(f => f.verdict).length} verified), ${refuted.length} refuted.`);

return {
  dimensions: all.map(d => ({ dimension: d.dimension, title: d.title, summary: d.summary, count: d.findings.length })),
  findings: flat,
  refuted: refuted.map(f => ({ id: f.id, title: f.title, why: f.verdict && f.verdict.notes })),
};
