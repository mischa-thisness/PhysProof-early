---
phase: 12-paper-rendering-infrastructure
plan: 01
subsystem: ui
tags: [katex, css-counters, cloudflare-kv, modal, latin-modern, theorem-environments]

# Dependency graph
requires: []
provides:
  - PAPER_CSS export with theorem/definition/proof/lemma/open-problem CSS environments
  - /api/paper KV endpoint serving HTML papers
  - #paper-modal with 900px max-width and academic styling
  - openPaper() fetch-sanitize-render pipeline with KaTeX auto-render
  - ensureKatexAutoRender() lazy-loading chain for KaTeX + auto-render extension
  - Detail panel title opens papers (paper-link), blueprint demoted to secondary link
affects: [13-paper-generation, paper-storage, dashboard-deploy]

# Tech tracking
tech-stack:
  added: [katex-auto-render-extension, latin-modern-roman-font]
  patterns: [css-counter-based-theorem-numbering, lazy-script-chaining, sanitize-before-render]

key-files:
  created:
    - dashboard/src/styles/paper.js
  modified:
    - dashboard/src/api/routes.js
    - dashboard/src/html/shell.js

key-decisions:
  - "Latin Modern Roman loaded via deferred CDN link (media=print onload pattern) to prevent FOUT"
  - "Single shared CSS counter (thm-counter) for all theorem environments within a paper"
  - "KaTeX auto-render extension for $/$$ delimiter scanning (different from blueprint data-tex spans)"
  - "DOMPurify sanitize BEFORE KaTeX auto-render (D-07 critical ordering)"
  - "Paper errors show muted gray (--text3) not red, since 'not yet generated' is not an error"

patterns-established:
  - "Lazy script chain: ensureKatexAutoRender -> loadAutoRender -> callback for sequential CDN loading"
  - "Paper KV key prefix: paper:<filePath> (mirrors blueprint:<filePath> pattern)"
  - "Secondary link pattern: 9px underlined text below detail meta for demoted actions"

requirements-completed: [RENDER-01, RENDER-02, RENDER-03, RENDER-05, PIPE-02]

# Metrics
duration: 4min
completed: 2026-03-26
---

# Phase 12 Plan 01: Paper Rendering Infrastructure Summary

**Paper modal with LaTeX-style theorem environments (CSS counters), KaTeX auto-render for $/$$ math, Latin Modern font, /api/paper KV endpoint, and openPaper() sanitize-then-render pipeline**

## Performance

- **Duration:** 4 min
- **Started:** 2026-03-26T04:19:41Z
- **Completed:** 2026-03-26T04:23:58Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Created complete theorem environment CSS with auto-numbering (Theorem, Lemma, Proposition, Corollary, Definition, Example, Remark) sharing one counter, plus Proof (with QED tombstone) and Open Problem (amber border, difficulty badge)
- Built openPaper() pipeline: fetch from /api/paper, DOMPurify sanitize, then KaTeX auto-render with $/$$ delimiters and physics macros
- Swapped node title click from blueprint to paper; blueprint available as secondary 9px link

## Task Commits

Each task was committed atomically:

1. **Task 1: Create paper.js CSS and add /api/paper route and paper modal HTML** - `a76842f` (feat)
2. **Task 2: Add openPaper() rendering pipeline and swap detail panel link** - `0d6586d` (feat)

## Files Created/Modified
- `dashboard/src/styles/paper.js` - PAPER_CSS export with theorem environments, Latin Modern font, open problems, mobile responsive
- `dashboard/src/api/routes.js` - /api/paper route handler fetching from KV with paper: key prefix
- `dashboard/src/html/shell.js` - PAPER_CSS import, Latin Modern CDN link, #paper-modal HTML, openPaper() + ensureKatexAutoRender() + loadAutoRender(), paper-link/blueprint-secondary-link bindings, PAPER_CSS in buildSpaHtml

## Decisions Made
- Latin Modern Roman loaded via deferred CDN link (media="print" onload="this.media='all'") to prevent render-blocking per research pitfall 5
- KaTeX macros include \Hilb, \R, \C, \N, \Z for common physics/math symbols
- Error messages for "Paper not yet generated" use muted gray (--text3) instead of red since it is an expected state before paper generation runs
- Open problem environment uses amber border and "OPEN PROBLEM" header to be immediately visually scannable per context D-03

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
- esbuild required `--loader:.woff2=binary` flag (handled by project's esbuild.config.mjs); bare `npx esbuild` without the config failed on font imports. Used `npm run build` instead.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Paper rendering infrastructure is complete and ready for Phase 13 (paper generation)
- Any HTML paper content stored in KV with `paper:<filePath>` key will be fetched, sanitized, math-rendered, and displayed in the paper modal
- The `make papers` script (Phase 13) can generate papers knowing the rendering container is ready

---
*Phase: 12-paper-rendering-infrastructure*
*Completed: 2026-03-26*
