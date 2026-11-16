/-
Mutant controls for PhysProof/Physics/QFT/Axioms/OSHalfSpaceBridge.lean.
Task claude-os-halfspace-bridge-2026-11-15 (session 1061 worker). NOT library code:
this file is expected to FAIL to elaborate. Each `theorem` below re-runs the bridge's
own proof (first `Iff.rfl`-based, then an unfolding `simp`) against a one-edit mutant of
`positiveHalfSpace`, or the support bridge against a mutant support predicate. Every one
must be rejected; the observed errors are recorded in receipt.json under `controls`.
-/
import PhysProof.Analysis.FunctionalIntegral.ReflectionPositivity
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader

namespace PhysProof.OSHalfSpaceMutant

/-- Mutant 1: closed boundary (`≥` for `>`). -/
def closedHalfSpace : Set EuclideanSpace4 := {x | x 0 ≥ 0}
/-- Mutant 2: wrong coordinate (index 1 for index 0). -/
def spatialHalfSpace : Set EuclideanSpace4 := {x | x 1 > 0}
/-- Mutant 3: flipped sign (negative time). -/
def negativeTimeHalfSpace : Set EuclideanSpace4 := {x | x 0 < 0}

theorem m1_rfl : ReflPos.positiveTimeHalfSpace = closedHalfSpace :=
  Set.ext fun _ => Iff.rfl
theorem m1_simp : ReflPos.positiveTimeHalfSpace = closedHalfSpace := by
  ext x; simp [ReflPos.positiveTimeHalfSpace, closedHalfSpace]

theorem m2_rfl : ReflPos.positiveTimeHalfSpace = spatialHalfSpace :=
  Set.ext fun _ => Iff.rfl
theorem m2_simp : ReflPos.positiveTimeHalfSpace = spatialHalfSpace := by
  ext x; simp [ReflPos.positiveTimeHalfSpace, spatialHalfSpace]

theorem m3_rfl : ReflPos.positiveTimeHalfSpace = negativeTimeHalfSpace :=
  Set.ext fun _ => Iff.rfl
theorem m3_simp : ReflPos.positiveTimeHalfSpace = negativeTimeHalfSpace := by
  ext x; simp [ReflPos.positiveTimeHalfSpace, negativeTimeHalfSpace]

/-- Mutant 4: the support bridge with the boundary dropped (`0 ≤ x 0`). -/
theorem m4_rfl (f : EuclideanSpace4 → ℝ) :
    ReflPos.supportedInPositiveTime f ↔ ∀ x, f x ≠ 0 → 0 ≤ x 0 :=
  Iff.rfl
theorem m4_simp (f : EuclideanSpace4 → ℝ) :
    ReflPos.supportedInPositiveTime f ↔ ∀ x, f x ≠ 0 → 0 ≤ x 0 := by
  simp [ReflPos.supportedInPositiveTime, ReflPos.positiveTimeHalfSpace]

/-- Positive control in the same file: the unmutated bridge, same two proofs. These two
must elaborate, so the failures above are due to the mutation, not to the harness. -/
theorem ok_rfl : ReflPos.positiveTimeHalfSpace = positiveHalfSpace :=
  Set.ext fun _ => Iff.rfl
theorem ok_simp : ReflPos.positiveTimeHalfSpace = positiveHalfSpace := by
  ext x; simp [ReflPos.positiveTimeHalfSpace, positiveHalfSpace]

end PhysProof.OSHalfSpaceMutant
