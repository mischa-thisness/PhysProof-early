# Low-Confidence Theorem Hardening Dossier — Session 579

**Date:** 2026-05-30 · **Trigger:** user directive "harden low-confidence theorems"
**Method:** 21 Opus auditors (one per low-confidence file) + 21 Opus default-reject
skeptics, run as a Workflow pipeline (audit → adversarial verify). Agents were
read-only; every edit was applied and built by hand under the honesty discipline.

## Scope

Candidate set: the 21 files with file-confidence ≤ 66/100 in `.file-confidence.json`
(s498 audit, 81 sessions stale at s579). The 9 with `statement_integrity: partial`
were the priority. "Hardening" = strengthen or protect the *honesty* of a theorem:
catch vacuous/circular/weak statements (the s573/s574 closed-body-detector gap),
enforce the companion convention *where warranted*, and correct stale/overclaiming
documentation. **No statement was ever weakened; no permanent admission was touched.**

## Headline result

The closed-body honesty detectors were already clean (`silent: 0`). The audit's
value was in what scanners structurally miss: **87 findings**, of which the
load-bearing ones are **7 statement-bugs** (vacuous conclusions the body-scanners
can't see) and **18+ companion-boundary decisions**.

## Applied this session (build-verified)

### A. Statement strengthening (real hardening — a vacuous "done" → a true claim)
| Theorem | File | Before | After |
|---|---|---|---|
| `n20q_entropy_bound` | DimensionalEmergence | `numQuestions ≤ numQuestions := le_refl _` (a number ≤ itself) | `Fintype.card (Fin numQuestions → Bool) = 2 ^ numQuestions` (counts the answer space — "≤ numQuestions bits"), proved `simp [Fintype.card_pi]` |

### B. Vacuity surfaced at the statement level (Level-1 doc honesty)
Five companions whose *bodies* were honestly flagged but whose *docstrings*
overclaimed ("— OPEN", "substantive content"). Docstrings now match reality:
- `HolographicEntropy.{bousso,casini,holographic_principle,entanglement_is_geometry}_…_unconditional`
  — 4 vacuous ∃-at-floor / identity companions; docstrings now flag the vacuity and
  point to the axiom-discharged headline that carries the genuine open content.
- `LatticeLimit.latticeGapSurvivesContinuumLimit_unconditional` — docstring claimed
  "non-vacuous, tied to LatticeMassGap" but the statement is a gameable bare ∃; now
  reconciled with the proof-body admission.

### C. Stale-documentation corrections (honesty; comments only)
- `RiemannHypothesis` header falsely said "all theorems sorry'd" → file is sorry-free.
- `TuringComplete` falsely said "two sorrys remain" in `singleStepSimulation` → proved, `assert_no_sorry`-guarded.
- `ClusterExpansion` `weakCoupling_massGap` / `cluster_expansion_exponentialDecay` now
  flag pressure-bound-vs-spectral-gap and the `polymerDistance := 1` constant placeholder.
- `PVMIntegration` documents the `integralBounded` axiom dependency and the
  `assert_no_sorry`-checks-only-`sorryAx`-not-axioms distinction.
- `AdjointBundle` flags the identity `adjointAction` placeholder.

### D. Smoke tests (CLAUDE.md principle 6) — `#check`/`example` pinning public signatures
WheelerDeWitt, SymmetryRecovery, GaugeQuotient, DimensionalEmergence,
ClassicalSequentialGrowth, WickRotation, LatticeLimit, AssociatedBundle, PrincipalBundle.

## In progress
- **`csg_preserves_causet`** (ClassicalSequentialGrowth) — was a size-only ∃
  ignoring `C.order`, `S`, and the downward-closure hypothesis `_hdown` (unused).
  Being hardened to a genuine **order-extension** theorem (new top element whose past
  is exactly `S`; `hdown` becomes load-bearing for transitivity) in an isolated
  worktree. Full proof expected; will land separately.

## Proposed — Level 2 (`prop-2026-05-31-001`)
**Restate or retire the 4 vacuous HolographicEntropy `*_unconditional` companions.**
They are trivially true under "OPEN" docstrings, violating WITNESS-DEPTH.md point 3.
The honest fix (restate against an independent quantity + `sorry`, moving the
`assert_no_sorry` guards; or retire and rely on the headline opaque-axiom pattern)
changes the s247 honest-count contract on a Targets capstone → not auto-applied.

## Documented, deliberately NOT done — the honest companion boundary

The single most important discrimination this audit made: **most "missing
`_unconditional` companions" should never be added.** Adding a `sorry` companion to
a named axiom that stands for an established result fakes intent to prove a classical
theorem from scratch.

- **19 `missing-companion-UNWARRANTED`** — textbook results / structural placeholders
  where a companion would be dishonest: e.g. `spinfoam*` (7, opaque-Prop idiom),
  `hartle_hawking_no_boundary` / `page_wootters_mechanism` / `wdw_vs_stone` (frontier
  physics axioms), `rideoutSorkinClassification`, `hodgeStar_hodgeStar`,
  `global_section_iff_trivial`, the PVM Mathlib-debt axioms, etc.
- **2 "warranted" companions that are actually AVOID-pattern** —
  `SymmetryRecovery.{wilsonAction_classical_limit, continuum_limit_implies_poincare}`
  discharge **opaque Props**. A companion would be `theorem …_unconditional : Holds := sorry`
  — discharging the *same opaque Prop* via `sorry` instead of the axiom. That is the
  "Nonempty-of-opaque-axiom" pattern on the briefing AVOID list (0% win rate, 5
  failures). Net-neutral theatre; **not done.** (This resolves the briefing's
  "3 L4 placeholders without companions" flag: the honest answer is that opaque-Prop
  placeholders should *not* get companions — the named axiom IS the honest end state.)

## Remaining open items (for a future session)
- `NegativeTwentyQuestions.consistent : ∀ k, True` — a vacuous *structure field* under
  a docstring claiming "each answer is consistent." Fixing needs a real consistency
  predicate (design decision). Flagged, not changed.
- 6 statement-bugs blocked on infra/proof (the 4 HolographicEntropy companions →
  proposal; LatticeLimit → TransferMatrix eigenvalue export; `csg` → in progress).
- 23 further report-only doc-hardenings (lower-confidence proposed edits, not auto-applied).
- The s498 confidence audit is 81 sessions stale — a re-rate (the 8-agent s438 protocol)
  would refresh the map before the next sweep.
