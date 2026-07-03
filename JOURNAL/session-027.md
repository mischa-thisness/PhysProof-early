# Session 027 — 2026-03-15

## Goal
Deep analysis of sorry-db and all Lean source files. Resolve architecture issues identified by analysis.

## What we advanced
- `hasClassicalLimit` — replaced definition-sorry (vacuous Prop) with real definition: action bounded below + minimizer exists + nontrivial. Main theorem no longer vacuously satisfiable.
- W7 `locality` — replaced `True` placeholder with real microcausality axiom: field operators at spacelike-separated points commute (using `lorentzInner` for separation).

## What I advanced but didn't complete
- W6 `covariance` still `True` — needs spin representation infrastructure
- Dual `hasMassGap` unification (eigenvalue-based in WightmanAxioms vs PVM-based in SpectralMeasure) — identified but not fixed
- `fieldOps` bounded→unbounded migration — identified, `OperatorValuedDistribution` infrastructure exists, not yet applied
- 28 blanket `import Mathlib` — all straightforward to replace, deferred to dedicated session

## Files modified
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` — hasClassicalLimit real definition, W7 locality real axiom
- `PhysProof/Physics/QFT/FreeField/ScalarField.lean` — locality field updated from trivial to sorry
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` — added PVMBridge import (fixes import inversion)
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — fixed dashboard metadata (blockedBy: spectrum)
- `PhysProof/Analysis/SpectralTheory/PVMBridge.lean` — fixed dashboard metadata (blocks: spectral_thm, blockedBy: spectral_measure)
- `.sorry-db` — triage of 70 unknown-difficulty sorrys

## Sorry status changes
- `hasClassicalLimit` open → done (definition-sorry → real Prop)
- W7 `locality` was `True` (trivially done) → now real axiom (new sorry in ScalarField)
- Net: 192 → 186 open, 61 → 71 done (across sessions 026+027)

## What worked / what didn't
- **Worked:** Parallel agent architecture — 5 agents in parallel (Mathlib PR research, PVMBridge audit, WightmanAxioms audit, difficulty triage, blanket import audit) completed in ~5 minutes
- **Worked:** `lorentzInner` from Convention.lean integrates cleanly into the locality axiom
- **Worked:** `hasClassicalLimit` as necessary conditions (bounded below, minimizer, nontrivial) — simple, honest, non-vacuous
- **Didn't work:** Initial attempt to define hasClassicalLimit via Schwinger-Dyson equations — requires distributional infrastructure we don't have

## Formalization insights
- Mathlib has `CFC.rpow` supporting negative exponents for invertible nonneg operators — `(I+T^2)^{-1/2}` is feasible for `boundedTransform`
- Mathlib PR #36520 (compact SA spectral theorem) is open, awaiting review by j-loreaux
- No PVMs, C0-semigroups, or Hille-Yosida in Mathlib — PhysProof is building novel infrastructure
- The PVMBridge import was inverted: SpectralTheorem needs PVMBridge (for bounded transform), not the other way around
- Definition-level sorrys (Prop := sorry) are worse than theorem-level sorrys — they make downstream proofs vacuously true
- The Clay problem statement by Jaffe-Witten does NOT explicitly require a "classical limit" — the gauge structure is encoded in the field content type

## In plain language
Picture a safety inspection form where two of the boxes came pre-stamped "OK" no matter what — so signing off the whole form proved nothing, since anything built on top passed for free. This session erased those two rubber-stamp boxes and wrote real pass conditions in their place: one box now demands the system actually settle to a genuine lowest resting point and not be an empty shell (the classical-limit condition), and the other demands that two switches placed far apart truly cannot affect each other (the locality/microcausality axiom for spacelike-separated fields). It also fixed a cross-reference where two manuals cited each other backwards (the inverted PVMBridge import), and sorted a pile of 70 unlabeled to-do items by difficulty.
Analogy confidence: 82/100

## What should happen next
1. Batch easy sorrys: TightBinding.lean (4 trivial/easy), LatticeGaugeTheory.lean (3 easy), CondensedMatter definitions
2. Unify dual `hasMassGap` definitions (eigenvalue-based -> spectral/PVM-based)
3. Begin PVMBridge `boundedTransform` using Mathlib's `CFC.rpow`
4. Consider migrating `fieldOps` to unbounded operators using existing `OperatorValuedDistribution`
