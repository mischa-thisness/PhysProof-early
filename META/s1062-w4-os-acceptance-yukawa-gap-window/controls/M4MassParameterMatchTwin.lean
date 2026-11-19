import «META».«s1062-w4-os-acceptance-yukawa-gap-window».YukawaGapWindow

/-!
TWIN of M4 -- EXPECTED TO PASS (positive control). The same script at the Yukawa mass `2π·1`.
-/

set_option autoImplicit false

open PhysProof PhysProof.Physics.QFT.Axioms PhysProof.S1062YukawaGapWindow

example (Δ : ℝ) :
    SchwartzOSMassGapHypotheses
        (yukawaSchwartzTwoPoint (2 * Real.pi * 1) (FreeScalarSchwartzTie.yukawaMass_pos 1 one_pos))
        Δ ↔
      (WightmanTie.freeWightman 1 one_pos).hasMassGap Δ := by
  refine (yukawa_massGapHypotheses_iff _ Δ).trans
    ((WightmanTie.freeWightman_hasMassGap_iff 1 one_pos).trans ?_).symm
  constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨h1, by nlinarith [Real.pi_gt_three]⟩
