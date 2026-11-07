# Exceptional Lie Groups `G₂` and `E₈` Axiom Retirement in `SOConnectivity.lean`

**Task ID:** `gemini-exceptional-compact-simple-retirement-2026-11-06`
**Branch:** `gemini/exceptional-compact-simple-retirement-2026-11-06`
**Base SHA:** `ef1273f8925a327a336a40fbf26621847334c5a2`
**Seat / Agent:** `Gemini 4 Argon (Antigravity worker)`
**Owned Scopes:** `PhysProof/Algebra/LieGroup/SOConnectivity.lean`, `META/gemini-exceptional-compact-simple-retirement-2026-11-06`

---

## 1. Summary of Retired Axioms

This worker package retires all **five** remaining exceptional-group axioms in `PhysProof/Algebra/LieGroup/SOConnectivity.lean` (`lines 3579–3628` at base `ef1273f8925a327a336a40fbf26621847334c5a2`), leaving `SOConnectivity.lean` (`3,770` lines, SHA-256 `4ed68d0523d1d2a614632b382c593a97fe0c749631377924a1efe86a42709806`) with **zero sorrys and zero axioms**:

1. **`instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂`** (formerly `axiom` at `line 3579`):
   - Replaced with `theorem instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂` and `attribute [instance] instCompactSimpleLieGroupG₂`, applying the reviewed octonion-automorphism construction from `PhysProof.Algebra.LieGroup.OctonionAutomorphismSimple` (`Octonion.instIsTopologicalGroupAut`, `Octonion.instCompactSpaceAut`, `Octonion.aut_connected`, `Octonion.instT2SpaceAut`, `Octonion.not_commutative`, `Octonion.normal_connected_eq_bot_or_top`, `Octonion.noSmallSubgroups`), matching the candidate patch in `META/g2-compact-simple-construction-2026-10-23/SOConnectivity-replacement.review-only.patch`.
2. **`E₈ : Type`** (formerly `axiom` at `line 3600`):
   - Replaced with `def E₈ : Type := E8GeckCompactSimple.Carrier` (i.e. `E8GeckCompactAutomorphism.IdentityAut`, the connected identity component of the automorphism group of the 248-dimensional compact real $E_8$ Lie algebra).
3. **`instTopologicalSpaceE₈ : TopologicalSpace E₈`** (formerly `axiom` at `line 3607`):
   - Replaced with `@[implicit_reducible] def instTopologicalSpaceE₈ : TopologicalSpace E₈ := inferInstanceAs (TopologicalSpace E8GeckCompactSimple.Carrier)` and `attribute [instance] instTopologicalSpaceE₈`.
4. **`instGroupE₈ : Group E₈`** (formerly `axiom` at `line 3612`):
   - Replaced with `@[implicit_reducible] def instGroupE₈ : Group E₈ := inferInstanceAs (Group E8GeckCompactSimple.Carrier)` and `attribute [instance] instGroupE₈`.
5. **`instCompactSimpleLieGroupE₈ : CompactSimpleLieGroup E₈`** (formerly `axiom` at `line 3620`):
   - Replaced with `theorem instCompactSimpleLieGroupE₈ : CompactSimpleLieGroup E₈ := E8GeckCompactSimple.compactSimple` and `attribute [instance] instCompactSimpleLieGroupE₈`.

In addition, `instT2SpaceE₈ : T2Space E₈` (`instance instT2SpaceE₈ : T2Space E₈ := instCompactSimpleLieGroupE₈.t2`) is now 100% pure-kernel, and `SOConnectivity.lean` exposes the companion topological-group instance `instIsTopologicalGroupE₈ : IsTopologicalGroup E₈`, the non-triviality theorem `E₈_nontrivial : ∃ g : E₈, g ≠ 1`, inline `inferInstance` controls (`example : CompactSimpleLieGroup G₂ := inferInstance` and `example : CompactSimpleLieGroup E₈ := inferInstance`), and `assert_pure_kernel` / `assert_not_axiom` / `#print axioms` guards for all retired and companion declarations.

---

## 2. Acyclic Import Verification & Preserved Scope

- **Direct imports added to `SOConnectivity.lean`:**
  - Replaced `import PhysProof.Algebra.LieGroup.OctonionAutomorphism` with `import PhysProof.Algebra.LieGroup.OctonionAutomorphismSimple`.
  - Added `import PhysProof.Algebra.LieGroup.E8GeckCompactSimple`.
- **Acyclicity:** Neither `OctonionAutomorphismSimple` (`15`-module `PhysProof` closure) nor `E8GeckCompactSimple` (`25`-module `PhysProof` closure) imports `SOConnectivity.lean`. `G2CompactSimpleConstruction.lean` (which imports `SOConnectivity.lean`) is NOT imported by `SOConnectivity.lean`, and continues to compile without modification.
- **Honesty & Scope Disclosure:** This package retires the five group-level `G₂` and `E₈` axioms in `SOConnectivity.lean` by discharging them to the proved octonion and Geck compact-form automorphism constructions. It does not alter the placeholder `LieAlgebraOf` or `KillingFormNegativeDefinite.placeholder` in `CompactSimple.lean`, nor does it modify `compact_simple_classification` (which remains an s919 owner-retained degenerate-statement axiom).

---

## 3. Validation & Build Evidence

1. **Attempt 1 (`soconn-build-01.log`, `exit 1`, SHA-256 `1756f636d59c3f8c4d6decf76a412db0334cf8cb9c0f73ad84190230af3d5d76`):**
   - Verified that `instCompactSimpleLieGroupG₂`, `E₈`, `instTopologicalSpaceE₈`, `instGroupE₈`, `instCompactSimpleLieGroupE₈`, `instT2SpaceE₈`, and `instIsTopologicalGroupE₈` all elaborated with axiom closure `[propext, Classical.choice, Quot.sound]`. Caught a semireducible-type mismatch in `E₈_nontrivial` (`1 : E₈` vs `E8GeckCompactGroupSimplicity.Group`) and one long comment line at `line 3610`.
2. **Attempt 2 — Final Targeted Build of `SOConnectivity` (`soconn-build-02.log`, `exit 0`, `18,307` jobs, SHA-256 `7f140cbff33e4846bec9951ae46ba6f95f3b1e03764a9da0aeef9f28f32b0d52`):**
   - `LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SOConnectivity` on final source `4ed68d0523d1d2a614632b382c593a97fe0c749631377924a1efe86a42709806` (`3,770` lines) passed all `18,307` jobs with `0` errors and `0` warnings in the modified section.
   - All printed axiom closures (`instCompactSimpleLieGroupG₂`, `E₈`, `instTopologicalSpaceE₈`, `instGroupE₈`, `instCompactSimpleLieGroupE₈`, `instT2SpaceE₈`, `instIsTopologicalGroupE₈`, `E₈_nontrivial`) are `[propext, Classical.choice, Quot.sound]`.
3. **Downstream Importer Build (`soconn-downstream-build.log`, `exit 0`, `18,563` jobs, SHA-256 `4ae119105220495bca467d6ff8985d0e9cb35770e7afd27002c90a28324d4da8`):**
   - `LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.G2CompactSimpleConstruction PhysProof.Algebra.LieGroup.EuclideanSpinSimple PhysProof.Algebra.LieGroup.Representations PhysProof.Targets.GrandUnification` passed all `18,563` jobs with `0` errors, confirming that all direct downstream importers of `SOConnectivity.lean` (including `G2CompactSimpleConstruction.lean`'s `assert_not_axiom ... uses instCompactSimpleLieGroupG₂` guards) compile cleanly against the retired declarations.

---

## 4. Integrator Requests

At integration into `main`:
1. In `PhysProof.lean`, add root retirement guards:
   ```lean
   assert_axiom_retired "PhysProof.instCompactSimpleLieGroupG₂"
   assert_axiom_retired "PhysProof.E₈"
   assert_axiom_retired "PhysProof.instTopologicalSpaceE₈"
   assert_axiom_retired "PhysProof.instGroupE₈"
   assert_axiom_retired "PhysProof.instCompactSimpleLieGroupE₈"
   ```
2. Update `PhysProof/Axioms/MathLibDebt.lean` / `.axiom-stratification.json` and canonical v2 axiom-closure reports during closeout (`101 -> 96` project axioms; Level 3 `12 -> 7`).

---

## In plain language

Two of the five exceptional symmetry families in mathematics — the 14-dimensional octonion symmetry group $G_2$ and the 248-dimensional symmetry group $E_8$ — were previously represented in `SOConnectivity.lean` by five placeholder assumptions (`instCompactSimpleLieGroupG₂`, `E₈`, `instTopologicalSpaceE₈`, `instGroupE₈`, and `instCompactSimpleLieGroupE₈`) while their concrete algebraic and topological constructions were built in separate modules (`OctonionAutomorphismSimple` and `E8GeckCompactSimple`). Now that the temporary Lean 4.36 migration lock on `SOConnectivity.lean` has cleared, this change wires those completed constructions directly into the original declarations under their exact names and types, retiring all five assumptions to pure-kernel definitions and theorems.

Analogy confidence: 97/100
