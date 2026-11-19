import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
MUTANT M4 -- EXPECTED TO FAIL (negative control). Match the Euclidean window at the mass
PARAMETER (Yukawa mass 1) with the gap window of `freeWightman 1`, whose sharp gap is `2π`.
After both window theorems the goal is `0 < Δ ∧ Δ ≤ 2π·1 ↔ 0 < Δ ∧ Δ ≤ 1`; the direction
`Δ ≤ 2π → Δ ≤ 1` is false and `nlinarith` fails there. The `2π` of Mathlib's Fourier
normalization is load-bearing.
-/

set_option autoImplicit false

open PhysProof PhysProof.Physics.QFT.Axioms PhysProof.S1062YukawaGapWindow

example (Δ : ℝ) :
    SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) Δ ↔
      (WightmanTie.freeWightman 1 one_pos).hasMassGap Δ := by
  refine (yukawa_massGapHypotheses_iff _ Δ).trans
    ((WightmanTie.freeWightman_hasMassGap_iff 1 one_pos).trans ?_).symm
  constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨h1, by nlinarith [Real.pi_gt_three]⟩
