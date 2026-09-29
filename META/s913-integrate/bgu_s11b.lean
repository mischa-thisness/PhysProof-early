import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## §11b The resolvent and the bounded transform are the Borel calculus

The two residual pairs of the s913 identification sweep (`META/s913-verify/identify/table.md`,
rows B19 and B20), closed by the s913 landing-verify identify lens
(`META/s913-land-verify/identify/lensX_03_B19_resolvent.lean`, `lensX_04_B20_boundedTransform.lean`)
and landed here with their final names.

* **B19.** `T.resolvent z` is the bounded Borel calculus of any weak-grade representing PVM
  at the resolvent symbol `(t − z)⁻¹`, as an OPERATOR equality. Both sides are left inverses
  of `T − z` on the domain (`resolvent_left_inverse_of_representsBW`), and `z ∈ ρ(T)` makes
  `T − z` onto `H`, so they agree everywhere; no density argument is needed.
* **B20.** The bounded transform `B = T(1 + T²)^{-1/2}` IS `∫ ψ dE_T`, `ψ(λ) = λ/√(1+λ²)`,
  at THE spectral measure of `T`: `B = cfc(clip)(B)` because `σ(B) ⊆ [−1, 1]`; §11 identifies
  `cfc(clip)(B)` with the Borel calculus of the RMK PVM of `B` at `clip` (clip is bounded but
  not compactly supported, which is why §11 is stated for every bounded `C(ℝ, ℝ)` symbol);
  and the push-forward along `φ = ψ⁻¹` turns `clip` into `ψ` off the null junk set
  `{1 ≤ |s|}`. -/

namespace BoundedTransformLift

/-- **B19, operator form.** For any Borel PVM representing `T` at weak grade and any
non-real `z` in the resolvent set, the abstract resolvent IS the bounded Borel integral of
the resolvent symbol. -/
theorem resolvent_eq_integralBoundedB_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ)
    (hz : z.im ≠ 0) (hres : z ∈ T.resolventSet)
    (hC : (0 : ℝ) ≤ 1 / |z.im|)
    (hf : ∀ t : ℝ, ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im|)
    (huc : UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹)) :
    T.resolvent z hres
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|) hC hf huc := by
  ext y
  obtain ⟨x, hx1, hx2⟩ := hres.2.choose_spec y
  have hR : T.resolvent z hres y = (x : H) := hx2
  rw [hR, ← hx1]
  exact (resolvent_left_inverse_of_representsBW T hsa E hbw z hz hC hf huc x).symm

/-- B19 with the binders discharged: self-adjointness puts every non-real `z` in the
resolvent set (`selfAdjoint_nonreal_in_resolventSet`); the symbol facts are
`resolventSymbol_norm_le` and `resolventSymbol_uniformContinuous`. -/
theorem resolvent_eq_integralBoundedB_of_representsBW' (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ)
    (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|)
          (by positivity) (resolventSymbol_norm_le hz) (resolventSymbol_uniformContinuous hz) :=
  resolvent_eq_integralBoundedB_of_representsBW T hsa E hbw z hz _ _ _ _

/-- B19 at `offDiagOpB`, through `integralBoundedB_eq_offDiagOpB`. -/
theorem resolvent_eq_offDiagOpB_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ)
    (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.offDiagOpB E (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) := by
  rw [resolvent_eq_integralBoundedB_of_representsBW' T hsa E hbw z hz,
    BorelPVM.integralBoundedB_eq_offDiagOpB]

/-- B19 at THE spectral measure of `T` (`spectralBorelPVMUnbounded`, which represents `T` by
`representsBW_lift`). -/
theorem resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] (z : ℂ) (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa) (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) :=
  resolvent_eq_offDiagOpB_of_representsBW T hsa _ (representsBW_lift T hsa) z hz

open RMKSpectral BoundedSelfAdjoint in
/-- The clip `s ↦ max (−1) (min 1 s)`: continuous, bounded by `1`, the identity on `[−1, 1]`. -/
noncomputable def unitClip : C(ℝ, ℝ) := ⟨fun s => max (-1) (min 1 s), by fun_prop⟩

theorem unitClip_apply_of_abs_le_one {s : ℝ} (hs : |s| ≤ 1) : unitClip s = s := by
  simp only [unitClip, ContinuousMap.coe_mk]
  rw [abs_le] at hs
  rw [min_eq_right hs.2, max_eq_right hs.1]

theorem norm_unitClip_le_one (s : ℝ) : ‖((unitClip s : ℝ) : ℂ)‖ ≤ 1 := by
  simp only [unitClip, ContinuousMap.coe_mk, Complex.norm_real, Real.norm_eq_abs]
  rw [abs_le]
  exact ⟨le_max_left _ _, max_le (by norm_num) (min_le_left _ _)⟩

theorem invBoundedTransformFun_measurable : Measurable invBoundedTransformFun := by
  unfold invBoundedTransformFun
  fun_prop

/-- The squash symbol `ψ(λ) = λ/√(1+λ²)`, as a complex symbol, is measurable. -/
theorem boundedTransformSymbol_measurable :
    Measurable (fun t : ℝ => ((invBoundedTransformFun t : ℝ) : ℂ)) :=
  Complex.continuous_ofReal.measurable.comp invBoundedTransformFun_measurable

/-- ... and bounded by `1`. -/
theorem norm_boundedTransformSymbol_le_one (t : ℝ) :
    ‖((invBoundedTransformFun t : ℝ) : ℂ)‖ ≤ 1 := by
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact (BorelPVM.abs_boundedTransformSymbol_lt_one t).le

open RMKSpectral BoundedSelfAdjoint in
/-- The diagonal identity behind B20: `⟪v, (∫ clip dE_B) v⟫ = ∫ ψ dμ^{E_T}_v`, where `E_B` is
the RMK PVM of the bounded transform and `E_T = φ_* E_B` the spectral measure of `T`. -/
theorem inner_offDiagOpB_unitClip (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (v : H) :
    @inner ℂ H _ v (BorelPVM.offDiagOpB (spectralBorelPVM (boundedTransform T hsa))
        (fun s => ((unitClip s : ℝ) : ℂ))
        (Complex.continuous_ofReal.comp unitClip.continuous).measurable norm_unitClip_le_one v)
      = ∫ t, ((invBoundedTransformFun t : ℝ) : ℂ)
          ∂(BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) v) := by
  rw [BorelPVM.offDiagOpB_inner, BorelPVM.offDiagIntegralB_self, integral_complex_ofReal,
    integral_complex_ofReal, integral_scalarPVMMeasureB_lift T hsa v invBoundedTransformFun_measurable]
  congr 1
  refine integral_congr_ae ?_
  have hae : {t : ℝ | 1 ≤ |t|}ᶜ ∈ ae
      (BorelPVM.scalarPVMMeasureB (spectralBorelPVM (boundedTransform T hsa)) v) :=
    compl_mem_ae_iff.mpr (scalarPVMMeasureB_junk_eq_zero T hsa v)
  filter_upwards [hae] with s hs
  simp only [Set.mem_compl_iff, Set.mem_setOf_eq, not_le] at hs
  rw [inv_fwd_compose_eq_id hs, unitClip_apply_of_abs_le_one hs.le]

open RMKSpectral BoundedSelfAdjoint in
/-- **B20 as an operator equality**: the bounded transform IS the Borel calculus of THE
spectral measure of `T` at the squash symbol `ψ(λ) = λ/√(1+λ²)`. -/
theorem boundedTransformClm_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    boundedTransformClm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) boundedTransformSymbol_measurable
          norm_boundedTransformSymbol_le_one := by
  have h1 : boundedTransformClm T hsa = ((boundedTransform T hsa).cfcApply ⇑unitClip).toClm := by
    show (boundedTransform T hsa).toClm = _
    rw [← cfcApply_id (boundedTransform T hsa)]
    exact cfcApply_congr (boundedTransform T hsa)
      (fun t ht => (unitClip_apply_of_abs_le_one
        (abs_le_one_of_mem_spectrum_boundedTransform hsa ht)).symm)
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) unitClip
    norm_unitClip_le_one]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (inner_offDiagOpB_unitClip T hsa))

open RMKSpectral BoundedSelfAdjoint in
/-- B20 for the `BoundedSelfAdjoint` packaging `boundedTransform`. -/
theorem boundedTransform_toClm_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    (boundedTransform T hsa).toClm
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) boundedTransformSymbol_measurable
          norm_boundedTransformSymbol_le_one :=
  boundedTransformClm_eq_offDiagOpB T hsa

end BoundedTransformLift

end PhysProof

#print axioms PhysProof.BoundedTransformLift.resolvent_eq_integralBoundedB_of_representsBW
#print axioms PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded
#print axioms PhysProof.BoundedTransformLift.boundedTransformClm_eq_offDiagOpB
#print axioms PhysProof.BoundedTransformLift.boundedTransform_toClm_eq_offDiagOpB
