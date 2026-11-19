import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman

/-!
TWIN of M2 -- EXPECTED TO PASS. The same script as `M2StrictSharpness.lean` with `<` back to
`≤` (`not_lt` to `not_le`, `lt_trans` to `lt_of_lt_of_le`). So M2 fails on its claim.
-/

open Set

example (m : ℝ) (hm : 0 < m) (Δ : ℝ) :
    (PhysProof.freeScalarField m hm).spectralMeasureH.pvm.proj (Ioo 0 Δ) measurableSet_Ioo =
      PhysProof.OrthogonalProjection.zero ↔ Δ ≤ 2 * Real.pi * m := by
  constructor
  · intro h0
    by_contra hlt
    have hε : 0 < (Δ - 2 * Real.pi * m) / 2 := by linarith [not_le.mp hlt]
    have hM : 0 < 2 * Real.pi * m := by positivity
    exact PhysProof.FreeScalarCPTWightman.window_proj_ne_zero m hm hε
      (PhysProof.BorelPVM.proj_subset_zero _ measurableSet_Icc measurableSet_Ioo
        (fun x hx => ⟨lt_of_lt_of_le hM hx.1, by linarith [hx.2]⟩) h0)
  · intro hle
    exact (PhysProof.FreeScalarCPTWightman.pvm_hasGap m hm).2.1 _ _
      (fun x hx => ⟨hx.1, lt_of_lt_of_le hx.2 hle⟩)
