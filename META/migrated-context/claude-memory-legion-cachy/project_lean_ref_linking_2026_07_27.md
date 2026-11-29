---
name: project_lean_ref_linking_2026_07_27
description: "s744 — universal Lean-reference linking + source-viewer overhaul: decl index at /api/decl-index, one shared String.raw module for SPA and the 18 standalone pages, and five bugs found by reading the path end to end (incl. a computed-then-discarded lineClass)"
metadata:
  type: project
  originSessionId: b724bfd8-9139-4ce5-abc0-b1de0db48997
  modified: 2026-07-27T19:02:22.860Z
---

**s744 (2026-07-27)** — made every Lean source reference clickable on every
surface, and turned the source viewer from a dead end into something navigable.

**The gap was never the viewer.** It already had Shiki, sorry badges, search,
shareable `?file=…#L42` URLs. What was missing:

- **Declaration names had no resolver at all.** They are the project's most
  common self-reference — 579 distinct resolvable ones in the last 40 journals,
  311 in heartbeats — far more than `.lean` paths. `resolveTargetFile` only knew
  sorry decl_names and node ids.
- **1118 references in the 13 papers / 4 essays / glossary were dead**, because
  those are standalone HTML pages served from `src/index.js` and `openLeanFile`
  only ever existed inside the SPA.

**What to reuse:**

- `scripts/build-decl-index.py` → `.decl-index.json` (gitignored, regenerated at
  deploy). 8093 decls / 342 files. Namespace-prefix table nearly halves raw size
  vs. inlining qualified names (395 KB vs 654 KB). Also carries per-file
  outlines, the 4 detector reports' marks, axiom trust levels, the import graph,
  and `git log --name-only` provenance in ONE walk (not 342 invocations).
- `dashboard/src/lib/lean-refs.js` uses **`String.raw`** for the injected client
  payload — that makes it immune to the HTML-template-literal backslash-eating
  trap ([[feedback_dashboard]]) with no double-escaping discipline needed. Reuse
  this pattern for any future injected script.
- Standalone pages get the module via a memoized `withLeanRefs()` wrapper around
  each `new Response(X_HTML, …)` in `src/index.js`. Memoize — the concat is not
  free on a 350 KB paper body.
- `tests/render-lean-viewer.mjs` extends the s740 offline recipe
  ([[project_offline_spa_render_harness]]) with **request interception on a fake
  https origin** instead of `setContent`. This matters: `setContent` gives an
  opaque origin, so relative `fetch()` never reaches the interceptor AND
  `history.replaceState` throws SecurityError.

**Five bugs, all from reading the path end to end rather than from a report:**

1. `/api/file` regex required a slash after `PhysProof`, so the header logo's
   "view root import file" 400'd — and `PhysProof.lean` was never in KV anyway,
   because the sync globs the `PhysProof/` *directory* and the root file sits
   beside it.
2. `resolveTargetFile`'s last-resort **substring** scan over node paths linked
   the loop-control target `loop` → `HardwareInTheLoop.lean` and `complete` →
   `TuringComplete.lean`. Confident, wrong, silent.
3. **`annotateLeanHtml` computed `lineClass` and then emitted a hardcoded
   `"lean-line"`** — the sorry gutter bars it carefully builds had never once
   rendered. Dead code that looks live is the hardest class to spot.
4. Sorry detection was `\bsorry\b` on raw text: 1152 lines match, ~690 are real
   tokens. Every docstring about a permanent admission wore the amber
   "unproved" bar.
5. The prose path regex excluded underscores in path segments.

**Design rule that shaped everything:** never linkify what the index does not
confirm. Ambiguous basenames (`Basic.lean`, `Spectrum.lean`,
`QuantumInfoBridge.lean` — 3 collide) resolve to nothing rather than a coin
flip; Mathlib tactics like `norm_num` stay plain. In a project about honesty
regarding what a claim points at, a confidently wrong link is worse than text.

**Two rendering traps found only by screenshotting, not by any gate:**

- **Every module opens with a long `/- @dashboard ... -/` metadata block.** Any
  Lean tokenizer that only knows `--` comments will paint that English prose
  ("in", "by", "with", "open", "instance", "theorem") as keywords — and it is
  the first thing a reader sees on every file. Carry block-comment depth across
  lines. This also broke `scan_imports` in the index builder: stopping at the
  first non-import line found 339 of 1061 import edges.
- At phone width the viewer toolbar stacks to `flex-direction:column`, which
  removes the sibling width constraint on `.lean-title` — a long path then
  pushed the modal 32 px past the viewport instead of ellipsizing. Needs an
  explicit `width:100%` in the ≤599px block. Document-level overflow stayed 0,
  so the standard mobile-audit metric did not catch it.

**The honesty win:** the four detector reports
(`.conditional-form-report.json`, `.axiom-discharge-report.json`,
`.exfalso-vacuous-report.json`, `.unused-hypothesis-report.json`, 232 findings)
plus `.axiom-stratification.json` (163) all already carried `file` + `line` and
were never rendered anywhere near the code they indict. They are gutter marks
now. The source view showed one dimension of a five-dimension framework.
