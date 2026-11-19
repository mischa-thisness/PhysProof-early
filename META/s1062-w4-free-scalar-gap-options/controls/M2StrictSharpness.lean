import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Option (b) with the inequality made strict: `E((0, Δ)) = 0 ↔ Δ < 2πm`. The script is the one of
`proj_Ioo_eq_zero_iff` with `not_le` replaced by `not_lt`. It fails only at the boundary: from
`2πm ≤ Δ` the window width `(Δ - 2πm)/2` need not be positive, so `linarith` cannot close
`hε` (observed output in `receipt.json`). The backward direction still passes. The twin
`M2StrictSharpnessTwin.lean` is the same script with `≤` and passes.
-/

open Set

example (m : ℝ) (hm : 0 < m) (Δ : ℝ) :
    (PhysProof.freeScalarField m hm).spectralMeasureH.pvm.proj (Ioo 0 Δ) measurableSet_Ioo =
      PhysProof.OrthogonalProjection.zero ↔ Δ < 2 * Real.pi * m := by
  constructor
  · intro h0
    by_contra hlt
    have hε : 0 < (Δ - 2 * Real.pi * m) / 2 := by linarith [not_lt.mp hlt]
    have hM : 0 < 2 * Real.pi * m := by positivity
    exact PhysProof.FreeScalarCPTWightman.window_proj_ne_zero m hm hε
      (PhysProof.BorelPVM.proj_subset_zero _ measurableSet_Icc measurableSet_Ioo
        (fun x hx => ⟨lt_of_lt_of_le hM hx.1, by linarith [hx.2]⟩) h0)
  · intro hle
    exact (PhysProof.FreeScalarCPTWightman.pvm_hasGap m hm).2.1 _ _
      (fun x hx => ⟨hx.1, lt_trans hx.2 hle⟩)
