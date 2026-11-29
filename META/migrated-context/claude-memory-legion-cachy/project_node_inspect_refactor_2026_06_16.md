---
name: project_node_inspect_refactor_2026_06_16
description: "s664 — dashboard node-inspect audit+refactor: bug fixes, data-driven PILLAR_LINKS, collapsed-diagnostics IA, honest blank-modal fallback, 11 primary-lit links; full section-registry DEFERRED"
metadata: 
  node_type: memory
  type: project
  originSessionId: 10fccbc4-91e2-4445-abc2-3af3291e453a
---

**2026-06-16 (s664+)** — audited + refactored the dashboard node-inspect detail
panel (`renderDetail()` in `dashboard/src/html/shell.js`, ~lines 9064–10610, a
~1,540-line monolith). Shipped + committed + (attempted) deployed.

**Done & live:**
- **Two real HTML bugs fixed**: Hawking & Confinement `detail-section-title`
  had `title=` placed *after* the closing `>` — dead tooltip + literal
  `Hawking radiation" title="…"` text rendered to users for who-knows-how-long
  (every build was clean). Grep `>label" title="` to find this class.
- **Pillar links data-driven**: replaced 5 hardcoded prefix arrays + 5 near-
  identical HTML blocks (~98 lines) with module-scope `PILLAR_LINKS` +
  `matchPillars()` + `pillarLinkHtml()`. Guarded by new
  `scripts/check-pillar-links.py`. KEY: `PILLAR_LINKS` (UI "which paper to
  surface" set) and `docs/pillar-criteria.json` `scope_paths` (release-audit
  scope) had ALREADY diverged and encode *different truths* — do NOT merge;
  the guard reconciles via an allow-list of intentional UI-only prefixes.
- **IA / taste**: deep-diagnostics group (kolmogorov, physics metrics,
  integrity, audit, mathlib) now collapses under one `wrapDiagnostics()`
  "Diagnostics & metrics" `<details>` so the panel opens to a scannable core.
- **Honest blank-modal fallback**: `/api/paper` 404 → `_renderPaperFallback()`
  renders the module narrative + references inline (was a dead-end
  "Paper not yet generated"). 27 nodes have no `.papers-db` paper; the fallback
  covers them now. Real-paper generation (`generate-papers.py --file`, uses the
  nested `claude` CLI not the API) is the documented "queue" half — not run.
- **Ref dedup hardened**: `_refKey` got an ADDITIVE volume discriminator so
  Reed & Simon Vol I…IV no longer collapse; volume-less keys byte-identical
  (zero regression to existing cross-source merges).
- **11 primary-lit links added** to `@dashboard links:` blocks (cross_entropy_kl
  KL-1951, source_coding Shannon-1948, ym_equations YM-1954, 8 Wheeler nodes →
  Wheeler-1990 via PhilPapers WHEIPQ — book chapter, NO journal DOI, refused the
  research-agent's unverified Zenodo DOI). Coverage 253/283 → 266/285 narrow.
  Internal-tooling nodes (gap_corr_*, bf_*, assert_*, audit certs) honestly LEFT
  link-less. Existing `links:` lines use raw `&`, NOT `&amp;`.
- **Import graph refreshed**: `.module-import-graph.json` was 19d stale →
  238/454 → 296/576 modules/edges (feeds the panel's "Lean imports (real)").

**Non-obvious findings:**
- **Honest count already wired**: dashboard reads `stats.done` (=677) +
  `intelData.proof_kind.counts.genuine`, NOT `done_historical` (=812). `.sorry-db`
  already carries `provenance_census` (present/vanished/missing/axiomatized) and
  a `proof_kind: 'stale'` bucket (134). So the 812→677 reconciliation
  (commit e260ffb2c) is DONE at data level — Stage A "reconcile stale-done" was
  really "verify the panel surfaces 677", which it does. See [[project_honesty_validation_audit_2026_06_16]].
- **Constants-drift was a non-issue**: 0 undated raw-constant fragments in the
  narratives (empirical values live in `/api/data` + Validation tests, which
  carry their own provenance). "Date the citation in-text" had nothing to fix.
- **Backtick-in-comment template-literal trap**: shell.js is one giant
  `HTML_BODY` template literal (from ~line 44 to `export function buildSpaHtml`).
  A backtick ANYWHERE inside it — even in a `//` comment — terminates the string
  and breaks esbuild. `scripts/validate-dashboard-js.js` does NOT catch it
  (checks brace/escape balance + known patterns); only the esbuild build does.
  Build is the real parser; the validator is necessary-not-sufficient.

**REGISTRY DECOMPOSITION — group-level + context-once DONE (s667 continuation),
per-section still pending.** Shipped + verified-byte-identical + live:
- `buildDetailCtx(n)` — per-node context (sorry records + aggregate kind/tag/
  typecheck/axiom-candidate fields + blocked-by/blocks lists) computed ONCE in a
  pure module-scope fn (was inline atop the 1,466-line renderDetail); locals
  re-bound so section code is untouched.
- `_detailGroups` table — the former hardcoded 4-line group concatenation
  (the `_secStateStrategy/_secContext/_secDeep/_secMathlib/_secBottom` reassembly
  ~line 10578) is now a sorted reduce over a {id,order,body,collapse} table:
  ordering + the diagnostics collapse are DATA. NOTE the substring-snapshot
  CARVING (`_mark`/`html.substring`) is RETAINED — it correctly group-accumulates
  and is not worth the risk to remove.
- **Crash fix (surfaced by the harness):** the File-Confidence card did
  `(_ax.axioms || []).map` but the newer rubric stores the axioms axis as a
  NUMBER — `.map` threw, breaking renderDetail entirely for any rated file
  (bf_compiler/adjoint/spectral_thm). Now Array.isArray-guarded. Was shipping live.
- **Regression test (COMMITTED):** `tests/node-inspect-regression.js` +
  `make node-inspect-test` — launches wrangler dev, proxies real prod
  `/api/{state,intelligence,references,narratives}` via request interception,
  renders EVERY node's panel, asserts renderDetail never throws + no malformed
  `>label" title=` tags + every panel non-empty + pillar/diagnostics markers.
  288/288 clean. Soft-skips offline. THIS is the test class that catches the
  numeric-axioms-.map crash class; renderDetail otherwise has zero coverage
  (smoke never selects a node; dev KV has no node data, so it proxies prod).
  (Throwaway byte-diff variant: `.work/panel-snapshot.js`.)
- **Stray-backtick lint (COMMITTED):** `scripts/validate-dashboard-js.js` Check 8
  — the HTML_BODY template literal must hold exactly 2 unescaped backticks
  (open+close); any other is a stray that breaks the build. Catches the
  backtick-in-comment trap at validate time instead of only at esbuild.

PER-SECTION SPLIT — DONE + LIVE (s667 continuation, commit 73d16d2b3). renderDetail
is now a ~29-line DRIVER over `var DETAIL_SECTIONS` (32 `sec_<id>(ctx)` fns + 1
`mount_stones_rock_beads` onMount); buildDetailCtx expanded with 10 shared derived
vars (sorryNames/worstTriage/trustInfo/fc/condWarnings/allSorrysPI/nodeSorrysPI/
grounding/bodyExperiments); the substring-snapshot carving (`_mark`/`_secDeep`…) is
GONE. Each sec fn holds its section's VERBATIM code incl. its own if-guard (returns
'' when guard fails) → no behaviour moved. Method: a parallel-reader Workflow
produced the blueprint (section list + shared-var hoist map + gotchas), then a
background Opus agent executed the extraction against an ALL-288-NODE byte-diff gate
(`.work/golden-snap` vs `.work/after-snap` via `.work/panel-snapshot.js`, port 8796,
frozen `.work/golden/api-*.json` fixtures). Independently re-verified: all-288 panels
byte-identical, 290/290 no-throw, validate+smoke green.
PROVENANCE NOTE: my agent staged shell.js; a concurrent aware-sun session's
`git commit` SWEPT it into 73d16d2b3 ("promotional banner") — classic
[[project_concurrent_committer_main]] shared-index sweep. Work is durable, pushed
both remotes, live — but committed under a banner-titled commit, not my refactor
message. Did NOT amend (forbidden on pushed main + concurrent committers).
Only deferred item now: the style-token CSS layer (invisible cleanup, low ROI).

Verification: each step gated by `npm run build` + `node scripts/validate-dashboard-js.js`
+ `node tests/dashboard-smoke.js`. The smoke test does NOT select a node, so it
never exercises `renderDetail()` — a dev-server runtime check is impractical
(dev KV lacks production node data; smoke stubs `/api/`). Relied on static bundle
greps + the fact the 3 new fns are provably non-throwing over string inputs.
Related: [[feedback_dashboard]] (template-literal traps), [[project_graph_view_overhaul]].
