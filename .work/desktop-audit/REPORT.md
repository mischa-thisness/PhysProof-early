# PhysProof Dashboard — Desktop UI/UX Audit

**Date:** 2026-06-15 · **Target:** https://physproof.thisness.us (live) · **Scope:** desktop only (≥1024px)

## Method

- Captured every route (22) at **1366 / 1920 / 2560** + interaction states (Cmd-K palette, welcome card) with a Playwright harness → 48 light-theme screenshots + DOM/overflow/contrast metrics.
- Discovered the site uses CSS `light-dark()` keyed to `prefers-color-scheme`; captured **13 dark-theme** shots to cover the theme a dark-OS user sees.
- 13-agent review workflow (route clusters + cross-cutting dimensions) → independent skeptic verification per finding → synthesis. **78 raw findings → 40 confirmed, 38 rejected.** Plus a dedicated dark-theme legibility pass. Load-bearing P1/P2 claims hand-verified against source.

## Headline verdict

The desktop experience is **structurally sound** — no horizontal overflow at any width, no broken layouts, a genuinely good Cmd-K palette, a coherent instrument-panel visual identity, and a strong (mostly consistent) paper series. Every issue below is a **refinement on a working foundation**. Two themes carry most of the value:

1. **Wide-screen space discipline is uneven** — some surfaces strand >half a 2560 screen in empty gutters; one (`/live`) does the opposite and lets prose run to ~160 ch/line.
2. **Navigation leans on hidden affordances** — the desktop header exposes only 2 of ~13 routes; the command palette (the de-facto navigator) has no visible trigger.

**Single highest-value change:** give the SPA a coherent, visible navigation surface (promote hidden routes into the header + a visible "Search everything ⌘K" pill). It turns a site that *looks* like a 2-page app into the ~13-page library it actually is.

## Priorities (P1–P2)

| # | Pri | Issue | Routes | Fix | Source |
|---|-----|-------|--------|-----|--------|
| 1 | P1 | Left narrative column has no reading-measure cap; prose hits ~160 ch/line at 1920 (worse wider) | /live | `max-width:~70ch/640px` on `.journal-content`/`.hb-card-body`, or `.main → minmax(0,640px) 1fr` so freed width goes to the feed | `styles/base.js:505,537,582` |
| 2 | P2 | Nav fragmented & hidden: header = Graph/Live only of ~13 routes; palette has no visible trigger; two search boxes with different scopes | global | Promote Sorrys/Falsifiers/Glossary/Lessons (+Papers) into header or a desktop "More ▾"; add visible "Search everything… ⌘K" pill; relabel the Lean-defs box | `shell.js:5197` (navLinks), `:10790` (palette), `:5843` (search) |
| 3 | P2 | Glossary ignores the app theme — hard-renders dark while the SPA renders light; a light-theme user lands on a black page | /glossary | Make `glossary.js` honor `prefers-color-scheme`+`data-theme`; define light `--bg/--fg/--accent` | `glossary.js:13-18` |
| 4 | P2 | Card wall locks to a narrow centered band (3 cols at any width, ~35-43% util at 2560) while chrome runs full-bleed | /sorrys | Widen grid container `max-width:min(96vw,1800px)`; keep `auto-fill minmax(280px,1fr)` → 4-6 cols; keep lede at reading width | `shell.js:14192,14323` |
| 5 | P2 | Awareness masthead off-spec vs its 3 companions (title 36 vs 44px, col ~600 vs ~704px) + dateline is a 4-5 line 11px UPPERCASE changelog wall | /awareness | Match the trio spec (h1 44px, subtitle 22px, `max-width:760px`); de-uppercase dateline → 12px; move changelog to revision-history | `Papers/awareness/index.html:33,38,39,42` |

## Findings by theme

### Wide-screen layout & gutters *(most-repeated root issue)*
- **[P2]** `/sorrys` card wall doesn't use reclaimed width (3 cols inside 1100px shell; ~752px empty each side at 2560). → `shell.js:14192,14323`
- **[P3]** `/axiom-simulator` left-anchored two-pane wastes right ~40% (panes end ~x=1200 at 1920). → `styles/components.js`
- **[P3]** `/honest-history` chart over-stretches the full ~1430px band for a 5-unit y-range, flattening the series. → honest-history chart container
- **[P3]** `/glossary` term cloud & changelog cards inherit the 820px prose cap (forces ~15-row cloud, single-col changelog at 1920). → `glossary.js:19,68`
- **[P3]** `/` graph view: fixed 386px detail panel + mascot leave an empty quadrant at 2560; page doesn't scroll to fill. → `styles/base.js` `.detail-panel`

### Typography & line-length
- **[P1]** `/live` unbounded reading measure (~160-163 ch) — *priority #1*. → `styles/base.js:505,537,582`
- **[P2]** SPA long-form prose set in **monospace** (ledes, lesson cards, sorry descriptions) — slower to read in paragraph form; clashes with serif papers. *Note: the mono "ledger" register is a deliberate identity — treat as scoped readability improvement.* Introduce a proportional `--font-reading` for prose, keep mono for code/identifiers/stat values. → `styles/base.js` body font + `shell.js _surfaceShell/renderLessonsView`
- **[P3]** `/lessons` cards exceed comfortable line length (12px mono >100 ch, no max-width). → `shell.js renderLessonsView`

### Contrast & legibility *(both themes; recomputed on real backgrounds — not the near-white metric false positives)*
- **[P2]** `/the-field-that-wants-me` TOC dim (~4:1 brownish-grey 119,110,94 on 20,20,14 @10px). Lighten to ≥4.5:1 + 12-13px; reserve gold for hover. → field essay `index.html` TOC
- **[P2]** **Dark theme:** `.millennium-box` pink body text = **2.77:1 (sub-AA)** — `color:var(--pink)` `#993556` @10px (light theme `#802d48` is fine). Raise dark `--pink` text color to ~`#cf6a86` (≈4.5:1) or give `.millennium-box` an explicit lighter text color in dark. → `styles/base.js:300`, `theme.js:47`
- **[P3]** `/glossary` filter placeholder ~2.1:1 (`#777 × 0.7 opacity`). Raise to `--fg-dim`, drop the extra opacity. → `glossary.js:65`
- **[P3]** `/glossary` changelog `.cl-when` (4.03:1) & `.footer-note` (4.33:1) below the 4.5:1 small-text floor. → `glossary.js:75,38`
- **[P3]** Light-theme teal stat accent (λ₂ etc.) ~3.5-3.8:1 on the near-white header — thinnest value color. Darken to ~`#0e7490`. → `theme.js:49,173`
- **[P3]** Dark-theme `--coral` (5.02:1) / `--red` (4.94:1) sit just at the AA floor — read slightly muddy next to brighter teal/amber. Optional nudge to `#E36A40`/`#EA5C5B`. → `theme.js`

### Information density & status bar
- **[P2]** Global two-row stats bar (~17 project-wide tiles) repeats on every focused subpage (~24% of the `/sorrys` fold is global chrome before page content). Collapse to one compact line / hide extra physics-integrity rows behind the existing "more" toggle on non-Graph routes. → `shell.js:6266-6477`
- **[P2]** `/axiom-simulator` landing detail pane is a tall near-empty card (default leaf axiom `IsDefEq`, 0 dependents → 3 short lines in a ~500px card). Default-select an axiom *with* dependents, or shrink the empty state to content height. → axiom-sim detail render + `styles/components.js`
- **[P2]** `/` graph node titles **truncate to ambiguity** — multiple siblings collapse to the same prefix (e.g. five "BF Gap Correctne…"). Wrap to two lines before ellipsis / widen cards / surface distinguishing suffix; full name on hover. → `views/graph.js`
- **[P3]** Stat-bar micro-labels are 9px faint uppercase (wash out under AA); bump to 11px + `--text3→--text2`. → `shell.js` stat render, `theme.js:32`
- **[P3]** `/sorrys` card metadata all at 9px with no density pressure (grid is capped). Bump to 10-11px. → `shell.js:14317-14342`

### Navigation & affordance *(P2 IA cluster in Priorities; refinements here)*
- **[P3]** Route destinations split across three idioms — nav pills, dropdown pills ("Proof Stories ▾"/"Interesting Papers ▾"), and click-to-modal stat tiles — with no unifying pattern. → `shell.js:5793,6266-6477`
- **[P3]** Nav links 10px `--text4`; the top-left CLAUDE.md/sr.ht/README/Claude.Nature utility cluster reads as 9-12px fine print. Group utilities into one labeled menu; bump nav links to ~12-13px. → `styles/base.js:20-28`, `shell.js:~5789`
- **[P3]** Graph control strip: 4 toggle groups in one pill row; COLOR/FILTER/OVERLAY have tiny inline labels but the leading Lens group is unlabeled, and "Frontier" appears in two groups. Add a "LENS/LAYOUT" caption, enlarge group labels, add separators/per-group tint, disambiguate "Frontier". → `shell.js:11867`, `styles/base.js:208-209`
- **[P3]** First-visit welcome card is a corner toast that overlaps the mascot rather than a centered onboarding. Center it with a light backdrop on first visit (or move off the mascot). → `shell.js` welcome markup, `components.js:429`

### Papers consistency & hierarchy
- **[P3]** Pillar-paper datelines are dense 11px UPPERCASE bands (version/date/Lean-paths/axiom-counts on one wrapping line, 9.7px inline code; wraps to 3 lines on GUP). Drop the uppercase transform (so paths read naturally) or split into two lines. → `Papers/*/index.html .dateline`
- **[P3]** Disclaimer + Abstract are two near-identical cream callouts adjacent above the fold (flattens hierarchy). Give the Disclaimer a subtler treatment (rule only); reserve the cream fill for the Abstract. → `Papers/*/index.html .disclaimer/.abstract`

### Polish nits
- **[P3]** `/the-field-that-wants-me` TOC stranded in the far-left gutter (x≈40 vs article x≈612). Anchor as a sticky left rail inside a max-width wrapper.
- **[P3]** Status indicator inconsistent: `/falsifiers` (bordered pill) vs `/awareness/live` (bare colored text). Extract one `statusPill()` helper. → `shell.js:~14431` vs `~14497`
- **[P3]** `space-between` strands the short verdict far from its heading on `/awareness/live` & `/falsifiers` (worst at 1920). Move pill inline / cap header-row width. → `shell.js:~14429,~14495`
- **[P3]** `/honest-history` chart has no gridlines/ticks (only endpoint labels) and bucket-bar slivers are unlabeled (rely on legend). Add 3-4 gridlines + dated x-ticks + per-segment tooltips.
- **[P3]** `/glossary` term cloud reads as flat dimmed prose (underline stripped; clickability only on hover). Give terms a chip/pill affordance. → `glossary.js:43-45`
- **[P3]** `/axiom-simulator` list lacks a sort control (by Dependents/Trust) and a "showing N of 166" cue — weak for a triage tool. → axiom-sim list header

## What's working well
1. **Structurally sound across 1366–2560** — no overflow, no broken layouts; paper reading columns are correctly sized and symmetrically centered.
2. **A genuinely well-built Cmd-K palette** (ROUTE badges, label+sub, broad scope) — only discoverability is the issue, not the surface.
3. **Coherent, deliberate visual identity** — the dense instrument-panel stats bar has real hierarchy (bold colored values vs grey small-caps), and the monospace "ledger" register is recognizable.
4. **Strong, consistent paper series** — 3 of 4 reply papers share a clean 44px-title/serif-body spec; the one off-spec paper stands out as the exception.
5. **Honest, self-aware empty states** — "No tracked dependents — axiom is leaf-level", "not yet wired live … (TODO)" label their state truthfully rather than looking broken. **Dark theme is well-tuned overall** — primary/secondary/tertiary text tiers + main accents clear AA with headroom (a prior a11y pass did real work).

## Rejected (rigor note)
38 of 78 candidates were rejected/down-rated by independent verification — chiefly: metric-only "low contrast" false positives (the estimator read a near-white background on dark pages), sub-44px "tap target" nits that click fine with a mouse on desktop, and "left-pinned paper column" claims that were actually correctly centered. Findings above are only those an independent skeptic confirmed visible **and** desktop-relevant.
