---
name: project_cpttheorem_orphaned
description: "CPTTheorem.lean (flagship Wightman-axioms module) is orphaned from PhysProof.lean — nothing imports it, so lake build never builds it and its assert_no_sorry self-checks aren't enforced"
metadata: 
  node_type: memory
  type: project
  originSessionId: efc01fd6-a787-45f2-9996-70e40c8744d1
---

**BROADER (s573):** CPTTheorem is one of **14 orphaned modules** (of 246).
**6 zero-impact ones were wired in + are now green** (KillingForm,
ExteriorDerivative, TrianglePattern [needed a `@[nolint checkUnivs]` fix],
AreaTheoremGW250114, ImpossibilityTriangle, HydrogenSpectrum). **8 remain**
(Mischa's call): CPTTheorem (~73 sorrys), AnalyticVector (+1 axiom, ST-A3),
CybenkoLemma1 (+1 axiom), 3 Validation tests (FundamentalConstantsTest has a
duplicate-decl clash with AsymptoticFreedomTest → partially superseded, needs
dedup not import), FockSpaceContinuityHarness, Interactive.Explore. See
`META/orphaned-modules-audit-2026-05-29.md` for the full categorized list +
reproducible BFS method + recommended `globs` fix. Most urgent siblings:
`Analysis.UnboundedOperator.AnalyticVector` (**ST-A3's own in_progress file**),
plus KillingForm, ExteriorDerivative, TrianglePattern. `lean_lib PhysProof` has
no `globs`, so `lake build` only compiles `PhysProof.lean`'s import closure.

**s573 finding (NEEDS MISCHA DECISION).** `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean`
— the CPT theorem on the Wightman-axioms road, with a full `assert_no_sorry`
footer (lines ~1937–1948) — is **not imported by `PhysProof.lean` and never has
been** (`git log -S "Axioms.CPTTheorem" -- PhysProof.lean` is empty). Nothing in
the repo imports it; other files (PoincareGroup, StonesTheorem, Reconstruction)
only mention it in docstrings. So the default `lake build` (root-reachable only;
the lean_lib has no `globs`) does **not** build it, and its footer self-checks +
any regressions are invisible to the standard build / CI.

No "do-not-import / WIP" note in the file → likely an oversight, not deliberate.

**Why I did NOT just wire it in (one-line `import` to PhysProof.lean):** the file
has ~73 `sorry` occurrences. If some are live open sorrys not currently counted
(it isn't built), adding it to root could materially shift the project's headline
honest-count metrics (Open sorry count, axiom count) and the build surface. That
is a Mischa call, not a unilateral autopilot change. Verified it DOES build
cleanly on top of the project (scratch import succeeded), and its 9
forward-tube / Bargmann-Hall-Wightman witness theorems are genuinely pure-kernel
(checked with `assert_pure_kernel`, see [[project_assert_not_axiom]]).

**Recommended fix (Mischa's call):** add `import
PhysProof.Physics.QFT.Axioms.CPTTheorem` to `PhysProof.lean` (regression-protect
the flagship module + enforce its self-checks), re-run sorry-scan to reconcile
counts, then optionally add a `CPTKernelAudit.lean` pure-kernel certificate for
the 9 witness theorems (I drafted + verified it this session, then removed it
pending this decision). Check the other QFT/Axioms siblings for the same orphan
pattern while at it.

## Former index line (preserved verbatim at the s646 trim)

- [project_cpttheorem_orphaned.md](project_cpttheorem_orphaned.md) — **s573** — 14 modules orphaned from PhysProof.lean (lake build skips them); 6 zero-impact wired in s573, 8 remain (CPTTheorem/AnalyticVector/etc.) NEEDS MISCHA. See META/orphaned-modules-audit-2026-05-29.md.
