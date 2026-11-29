---
name: project_desktop_uiux_audit_2026_06_15
description: Desktop UI/UX audit of the dashboard + all P1/P2/P3 fixes implemented & deployed (2026-06-15); reusable Playwright capture harness in .work/desktop-audit/
metadata: 
  node_type: memory
  type: project
  originSessionId: d4c9d810-2787-4442-81f9-29110f76eeb3
---

**2026-06-15** — Ran a full **desktop (≥1024px) UI/UX audit** of physproof.thisness.us and
implemented + deployed **all 40 confirmed P1/P2/P3 findings** (commits `81a9e0062` + `a71b9f326`).

**Reusable harness** (`.work/desktop-audit/`, untracked/ephemeral — regenerate if gone):
- `capture.py` — Playwright (`.venv/bin/python`, chromium at ~/.cache/ms-playwright) captures every
  route at 1366/1920/2560 (fold + full-page) + DOM metrics (overflow / contrast / tiny-font /
  content-utilisation / console errors) + interaction states (Cmd-K, welcome card).
- `capture_dark.py` — dark-theme companion (`color_scheme="dark"`).
- `verify.py [--url]` — re-capture changed routes (light + dark) against local `wrangler dev` or live.
- `REPORT.md` — the synthesized prioritized findings report.

**Key gotchas learned:**
- Site theme = CSS `light-dark()` keyed to `prefers-color-scheme`; headless chromium defaults to
  **light**, so default captures are LIGHT — must set `color_scheme="dark"` to see the dark theme.
- The harness `lowContrast` metric is **noisy** (effective-bg estimator picks the wrong background on
  dark pages → false positives). ALWAYS confirm contrast visually; an adversarial verify pass killed
  38/78 raw findings (mostly metric false-positives + mouse-clickable "tap target" nits).
- Local `wrangler dev` has **empty KV** → data-driven views (live/sorrys/axiom-sim/honest-history)
  render empty; verify those against live POST-deploy. Glossary/papers/nav/welcome verify locally.
- **Axiom data** (`/api/intelligence`) carries name/file/line/level/level_name/reason for all 166 but
  **0 dependents / 0 retirement_plan / 0 justification** → the axiom-simulator's dependency view is
  data-limited; the detail pane now surfaces `reason` + `file:line` instead. Populating dependents
  needs `make axiom-stratification` to emit graph edges.

**What shipped:** glossary now theme-aware (was hard-dark; see [[project_glossary]]); header gained a
visible ⌘K pill + ☰ More dropdown for the 7 desktop-hidden routes; `/live` narrative column capped
(minmax(0,640px) 1fr); `/sorrys` grid widened to min(96vw,1800px); subpage stats compaction on
non-Graph routes; axiom-sim sort control + enriched pane; honest-history gridlines/ticks; shared
`statusPill()`; welcome card recentered; awareness masthead reflowed; paper datelines de-uppercased;
disclaimer/abstract differentiated; field-essay TOC contrast. Build via esbuild, deploy via
`make deploy` (auto-bundles papers, post-deploy Puppeteer verify). See [[feedback_deploy_vs_push]].
