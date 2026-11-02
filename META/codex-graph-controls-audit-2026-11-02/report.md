# A graph that answers the same question in every view

Author: Codex graph controls worker. Investigation only; no session assigned.
Base: `2cb0de8a1f2fc27161648c3535d7a540ce60d19c` from fetched `origin/main`.
Branch: `codex/graph-controls-audit-2026-11-02`.

The toolbar now has two primary selectors, search, a visible matching count,
and an Options disclosure. Secondary filters and overlays stay available with
labels that describe their actual evidence. An active-options count prevents
hidden settings from being invisible state. The list and SVG share a predicate,
including source-reference searches and both spellings of the frontier flag.
Counts are relative to the selected lens, so a Frontier view cannot claim
matches that it excludes from its layout.

The audit found stale list state after search/filter changes, disagreement in
frontier membership and one-hop context, missing search/filter URL persistence,
and a timeline toggle that did not immediately update its URL. It also found
misleading labels: completed nodes were faded rather than hidden, Critical
meant curated milestones, and the audit overlay description hardcoded zero
affected nodes. The trust legend's interval labels did not match its existing
bucket mapping. The integration patch repairs these without changing the
underlying proof taxonomy or trust classification.

The fox/hedgehog inspector is a separate parent-owned edit. Its layout defect
comes from `.detail-empty` using a horizontal flex row. Stickbug is a decorative
animated canvas companion, with no graph-filter or proof function. The parent
will remove those inspector decorations and retain Surprise Me. The parent
also moves controls outside the SVG wrapper so they remain usable in phone
List mode.

Owned files are `dashboard/src/html/graph-runtime.js`,
`tests/graph-controls-audit.mjs`, and this evidence directory. The patch in
`client-integration.patch` is an integration artifact; this worker did not edit
the shared `client-app.js`. The parent owns applying it. `controls.css` contains
the recommended rules for the parent-owned stylesheet.

Validation before submission:

- `node tests/graph-controls-audit.mjs`: seven module checks passed.
- `node scripts/validate-dashboard-js.js`: source syntax, evaluated SPA scripts,
  and exported fragments passed. Built-worker check remained inconclusive in
  this module worktree because `dashboard/dist/index.js` was absent.
- `git apply --check META/codex-graph-controls-audit-2026-11-02/client-integration.patch`:
  passed against the base client.
- Parent reported the baseline production dashboard smoke passed all assertions.
  This is parent-provided evidence, not an independent worker smoke run.

The parent must run `node tests/graph-controls-audit.mjs --integrated` after
combining the patch and module, then the dashboard build and browser checks.
The existing `tests/design-system-browser.mjs` direct Frontier click needs to
open Options first. Preserve `tests/graph-permalink.mjs` and
`tests/node-graph-performance.cjs` checks, particularly SVG identity across
filtering and source-specific permalinks. No Lean source changed or Lean build
was claimed. Local checks, canonical integration and publication are separate.
