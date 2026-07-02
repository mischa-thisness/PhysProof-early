# Session 401 — 2026-05-04

## Goal

Iter-4 of the autonomous loop. Briefing reported regime=LAND
(charter informational). Per s397 charter the iteration redirects
to `make build-queue`. Open question from iter-1's journal:
"are there other consolidation-bystander axioms in PhysProof?"
Iter-4's task: a wider Stage-0 sweep across all axioms outside
`mathlibDebtItems`, looking for the iter-1 pattern (Prop existential
with same-file `_witness` / `_zero_witness` / `nonempty` companion
that already proves the conclusion).

## What we proved

No new theorems. NEGATIVE-RESULT iteration: the iter-1 pattern is
not a recurring class.

## What we advanced but didn't complete

Surveyed all 133 axioms outside `PhysProof/Axioms/MathLibDebt.lean`,
across 30 files in Algebra, Analysis, Foundations, Geometry,
Physics, and Targets. Bucketed by retirement obstacle:

- **~12 opaque-Prop placeholders** (Lie smoothness family in
  `Connection.lean`, `Curvature.lean`, `Representations.lean`;
  `ClebschGordanEquivariantIso` in `SU2Irreps.lean`). The opaque
  has no body; the property cannot be inhabited without supplying
  one. Already audited s346 iter-20 as "opaque + axiom shape is
  the honest minimum."
- **~20 OS / Wightman / lattice physics existentials**
  (`adjointFieldMap_exists_axiom`, `mathlib_debt_limit_*`,
  `os_reconstruction_with_mass_gap_and_nontriviality_axiom`,
  `transferMatrix_contraction_axiom`, etc.). Real existential
  content tied to specific physics — Riesz boundedness, cluster
  decomposition, Schur test. Charter Layer 9-12 build work.
- **~5 paper-§6 falsifier axioms** in `SheafOfSorries.lean`
  (`correspondence_falsifier_*`). Deliberately unproved — proving
  them would falsify the paper's §6 disclaimer. Permanent by
  design, like the §8 admissions.
- **~7 Lean4Lean kernel-metatheory axioms** (`IsDefEq.*`,
  `typeCheck_sound`, `isType_through_adapter`). Discharged
  upstream in Lean4Lean (Carneiro arXiv:2403.14064). PhysProof's
  scaffold awaits the v4.30 Lean4Lean release.
- **~6 Killing-Cartan / classification axioms** —
  `compact_simple_classification` (300 pages of root-system
  theory), `G₂` / `E₈` definitional axioms in
  `SOConnectivity.lean`. Charter Layer 6 build (~8 k LOC).
- **~80 Pregeometry / specialized axioms** without existential
  conclusions. These are *value-form* axioms (asserting specific
  values for inductive data) with no `∃` to discharge.

The iter-1 hit (`pathVelocity_coords_property`) was a singular
case: the s346 iter-18 pass consolidated two value/constraint
axioms into a Prop existential, and the existential turned out
to be trivially provable while the architectural-upgrade docstring
focused readers on the eventual MFDeriv replacement (a different
concern).

## What worked / what didn't

- **Worked:** the survey was bounded and informative. ~30k tokens to confirm the iter-1 hit was a one-off across 133 axioms. The buckets above are useful taxonomy for future hunts.
- **Didn't:** no new retirement landed. But a confirmed negative result is itself substantive — it locks in iter-1's discharge as exhaustive of this particular pattern in the current codebase.

## Proof patterns

**"Negative results have shapes too."** The 133-axiom landscape
sorts cleanly into 6 buckets, and each bucket has a distinct
retirement path (in-house build, opaque-body supply, upstream
Lean4Lean, paper revision). The taxonomy is useful for *future*
sweeps: when a charter layer (e.g. Layer 6 Killing-Cartan)
lands, that bucket's axioms become candidates. Until then,
they're correctly classified as architectural blockers, not
oversight-bystanders.

## Difficulty calibration

TRIVIAL (survey, no proof attempts). ~30k tokens.

## Literature

None. Pure axiom-landscape audit.

## In plain language
This session is like going through a filing cabinet of 133 IOUs — each one a fact the library currently takes on faith instead of proving — and sorting every slip into labeled folders by the reason it can't be paid off yet: this batch needs a part that hasn't been built, that batch is a permanent keepsake you're meant never to cash, another is waiting on a delivery from an outside supplier. After sorting all of them, the auditor confirms not a single IOU can be settled today, so the real product is the labeling itself — turning a slow rummage into a quick lookup the next time one of these becomes payable. It also double-checks that an earlier lucky payoff was a genuine one-off, not the first of a common type.
Analogy confidence: 85/100

## Open questions

1. **A "consolidation-bystander" detector?** The iter-1 pattern
   (Prop existential paired with same-file `_witness` theorem) is
   distinctive enough to detect via grep + companion-name matching.
   Future sessions where many axioms get added could use such a
   detector to ensure consolidation passes don't leave bystanders
   like the s346 iter-18 case. Out of scope for iter-4 (would need
   a new Python script + integration into `make honesty`).
2. **The 6-bucket taxonomy.** Worth recording in `docs/AXIOM-DISCHARGE-PROTOCOL.md`
   as guidance for future Stage-0 hunters: where to look, what's
   already eliminated.

## Session audit

- Survey covered 30 files, 133 axioms, 0 new candidates found.
- Build: still clean (no Lean changes in iter-2/3/4).
- Iter-1 retirement remains the only mathematical content this loop
  has produced; iter-2/3/4 are all consequence-cleanup of iter-1.

## Reference

- **Commits**: zero in iter-4 (negative result; the SVG + journal
  commit will land via `git add`).
- **Files surveyed**: 30 across `PhysProof/Algebra/`,
  `PhysProof/Analysis/`, `PhysProof/Foundations/`,
  `PhysProof/Geometry/`, `PhysProof/Physics/`, `PhysProof/Targets/`.
- **Charter relationship**: confirms that the remaining 133
  non-mathlib-debt axioms are correctly classified as architectural
  / Layer-N build work, not Stage-0 oversights.
- **Loop status as of iter-4 close**: 6 substantive commits across
  4 iterations, 1 axiom retired, 0 regressions, build clean.
