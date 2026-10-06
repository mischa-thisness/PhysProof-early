import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! refute-identify-I1-c, probe 03. Question: can the Physics-layer `timeEvolution O t`
(`NormedSpace.exp ((-i t) • O.op)`) be identified with the Borel-grade Stone operator
`stoneOpB (spectralBorelPVM (obsToBSA O)) (-t)` with ONLY the tools in the tree at
b17079352 (Mathlib `cfc_comp_smul` / `cfc_real_eq_complex`, the real-symbol §11 bridge
`cfcApply_eq_offDiagOpB_spectralBorelPVM`, and the `offDiagOpB` linearity lemmas)?
The identify lens recorded the `cfc_comp_smul` step UNCHECKABLE and said the PhysProof
half "needs a complex-symbol version of §11 or a cos/sin split". Here the split is by
re/im of the symbol, which avoids every trigonometric identity. -/

namespace PhysProof

open BorelPVM RMKSpectral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The Physics-layer `Observable` as the spectral-theory `BoundedSelfAdjoint`. -/
noncomputable def lensR_obsToBSA (O : Observable H) : BoundedSelfAdjoint H where
  toClm := O.op
  self_adjoint := fun x y => by
    have h := O.isSelfAdj
    rw [IsSelfAdjoint, ContinuousLinearMap.star_eq_adjoint] at h
    rw [← ContinuousLinearMap.adjoint_inner_left, h]

/-- Step 1 — the step the identify lens recorded UNCHECKABLE. `cfc_comp_smul` takes
`(s) (f) (a)`; the identify probe passed `(s) (a) (f)`. -/
theorem lensR_timeEvolution_eq_cfc (O : Observable H) (t : ℝ) :
    timeEvolution O t
      = cfc (fun z : ℂ => Complex.exp ((-Complex.I * (t : ℂ)) * z)) O.op := by
  unfold timeEvolution
  have hsa : IsSelfAdjoint O.op := O.isSelfAdj
  have hn : IsStarNormal ((-Complex.I * (t : ℂ)) • O.op) := hsa.isStarNormal.smul _
  rw [← CFC.complex_exp_eq_normedSpace_exp (a := (-Complex.I * (t : ℂ)) • O.op) hn,
    ← cfc_comp_smul (-Complex.I * (t : ℂ)) Complex.exp O.op
      Complex.continuous_exp.continuousOn hsa.isStarNormal]
  rfl

#print axioms lensR_timeEvolution_eq_cfc

/-- The symbol `e^{-itλ}` on the real line. -/
noncomputable def lensR_sym (t : ℝ) (s : ℝ) : ℂ :=
  Complex.exp ((-Complex.I * (t : ℂ)) * (s : ℂ))

theorem lensR_norm_sym (t s : ℝ) : ‖lensR_sym t s‖ = 1 := by
  unfold lensR_sym
  rw [Complex.norm_exp]
  simp

/-- Real part of the symbol, as a continuous map. -/
noncomputable def lensR_reSym (t : ℝ) : C(ℝ, ℝ) :=
  ⟨fun s => (lensR_sym t s).re, by unfold lensR_sym; fun_prop⟩

/-- Imaginary part of the symbol, as a continuous map. -/
noncomputable def lensR_imSym (t : ℝ) : C(ℝ, ℝ) :=
  ⟨fun s => (lensR_sym t s).im, by unfold lensR_sym; fun_prop⟩

theorem lensR_reSym_bound (t : ℝ) : ∀ s, ‖((lensR_reSym t s : ℝ) : ℂ)‖ ≤ 1 := fun s => by
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact (Complex.abs_re_le_norm _).trans (le_of_eq (lensR_norm_sym t s))

theorem lensR_imSym_bound (t : ℝ) : ∀ s, ‖((lensR_imSym t s : ℝ) : ℂ)‖ ≤ 1 := fun s => by
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact (Complex.abs_im_le_norm _).trans (le_of_eq (lensR_norm_sym t s))

/-- Step 2 — the complex CFC of `e^{-itz}` on a self-adjoint operator splits into two
REAL CFCs (`cfc_real_eq_complex` + `cfc_congr` on the real spectrum). -/
theorem lensR_cfc_split (O : Observable H) (t : ℝ) :
    cfc (fun z : ℂ => Complex.exp ((-Complex.I * (t : ℂ)) * z)) O.op
      = cfc (R := ℝ) (p := IsSelfAdjoint) ⇑(lensR_reSym t) O.op
          + Complex.I • cfc (R := ℝ) (p := IsSelfAdjoint) ⇑(lensR_imSym t) O.op := by
  have hsa : IsSelfAdjoint O.op := O.isSelfAdj
  rw [cfc_real_eq_complex ⇑(lensR_reSym t) hsa, cfc_real_eq_complex ⇑(lensR_imSym t) hsa,
    ← cfc_const_mul Complex.I (fun x : ℂ => ((lensR_imSym t x.re : ℝ) : ℂ)) O.op,
    ← cfc_add (fun x : ℂ => ((lensR_reSym t x.re : ℝ) : ℂ))
      (fun x : ℂ => Complex.I * ((lensR_imSym t x.re : ℝ) : ℂ))]
  refine cfc_congr fun z hz => ?_
  have hz' : z = (z.re : ℂ) := hsa.mem_spectrum_eq_re hz
  conv_lhs => rw [hz']
  simp only [lensR_reSym, lensR_imSym, ContinuousMap.coe_mk, lensR_sym]
  rw [mul_comm Complex.I, Complex.re_add_im]

#print axioms lensR_cfc_split

/-- Step 3 — the real CFC of the observable IS the Borel calculus of its RMK PVM
(the landed §11 bridge, at `T := obsToBSA O`; `cfcApply` unfolds to `cfc (R := ℝ)`). -/
theorem lensR_cfcR_eq_offDiagOpB (O : Observable H) [Nontrivial H] (g : C(ℝ, ℝ)) {C : ℝ}
    (hb : ∀ s, ‖((g s : ℝ) : ℂ)‖ ≤ C) :
    cfc (R := ℝ) (p := IsSelfAdjoint) ⇑g O.op
      = offDiagOpB (spectralBorelPVM (lensR_obsToBSA O)) (fun s => ((g s : ℝ) : ℂ))
          (Complex.continuous_ofReal.comp g.continuous).measurable hb :=
  cfcApply_eq_offDiagOpB_spectralBorelPVM (lensR_obsToBSA O) g hb

/-- Step 4 — the identification: `timeEvolution O t = stoneOpB E_O (−t)`. -/
theorem lensR_timeEvolution_eq_stoneOpB (O : Observable H) [Nontrivial H] (t : ℝ) :
    timeEvolution O t = stoneOpB (spectralBorelPVM (lensR_obsToBSA O)) (-t) := by
  set E := spectralBorelPVM (lensR_obsToBSA O) with hE
  -- the two real symbols and their complex casts
  set c₁ : ℝ → ℂ := fun s => ((lensR_reSym t s : ℝ) : ℂ) with hc₁
  set c₂ : ℝ → ℂ := fun s => ((lensR_imSym t s : ℝ) : ℂ) with hc₂
  have hm₁ : Measurable c₁ := (Complex.continuous_ofReal.comp (lensR_reSym t).continuous).measurable
  have hm₂ : Measurable c₂ := (Complex.continuous_ofReal.comp (lensR_imSym t).continuous).measurable
  have hb₁ : ∀ s, ‖c₁ s‖ ≤ 1 := lensR_reSym_bound t
  have hb₂ : ∀ s, ‖c₂ s‖ ≤ 1 := lensR_imSym_bound t
  have hmI : Measurable fun s => Complex.I • c₂ s := hm₂.const_smul Complex.I
  have hbI : ∀ s, ‖Complex.I • c₂ s‖ ≤ 1 := fun s => by
    rw [norm_smul, Complex.norm_I, one_mul]; exact hb₂ s
  have hmS : Measurable fun s => c₁ s + Complex.I • c₂ s := hm₁.add hmI
  have hbS : ∀ s, ‖c₁ s + Complex.I • c₂ s‖ ≤ 2 := fun s =>
    (norm_add_le _ _).trans (by linarith [hb₁ s, hbI s])
  -- the symbol identity e^{i(−t)s} = re + i·im
  have hfun : expFun (-t) = fun s => c₁ s + Complex.I • c₂ s := by
    funext s
    have h1 : Complex.I * ((-t : ℝ) : ℂ) * (s : ℂ) = (-Complex.I * (t : ℂ)) * (s : ℂ) := by
      push_cast; ring
    simp only [expFun, hc₁, hc₂, lensR_reSym, lensR_imSym, ContinuousMap.coe_mk, lensR_sym,
      smul_eq_mul]
    rw [h1, mul_comm Complex.I, Complex.re_add_im]
  rw [lensR_timeEvolution_eq_cfc, lensR_cfc_split,
    lensR_cfcR_eq_offDiagOpB O (lensR_reSym t) (lensR_reSym_bound t),
    lensR_cfcR_eq_offDiagOpB O (lensR_imSym t) (lensR_imSym_bound t),
    stoneOpB_def,
    offDiagOpB_congr E hfun (expFun_measurable (-t)) (expFun_bdd_one (-t)) hmS hbS,
    offDiagOpB_add E c₁ (fun s => Complex.I • c₂ s) hm₁ hb₁ hmI hbI hmS hbS,
    offDiagOpB_const_smul E Complex.I c₂ hm₂ hb₂ hmI hbI]

#print axioms lensR_timeEvolution_eq_stoneOpB

/-- The group form, at the packaged Borel-grade Stone group. -/
theorem lensR_timeEvolution_eq_stoneGroupB (O : Observable H) [Nontrivial H] (t : ℝ) :
    timeEvolution O t = ((stoneGroupB (spectralBorelPVM (lensR_obsToBSA O))).U (-t)).toClm := by
  rw [lensR_timeEvolution_eq_stoneOpB]
  rfl

#print axioms lensR_timeEvolution_eq_stoneGroupB

end PhysProof
