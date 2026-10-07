import PhysProof.Physics.QFT.FreeField.ScalarField
set_option autoImplicit false
set_option Elab.async false

noncomputable section
namespace PhysProof
open MeasureTheory Filter Topology

/-- Time translation by `t` as a PoincareCover element. -/
abbrev timeShift (t : ℝ) : PoincareCover := ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))

lemma poincareActTestFn_timeShift_apply (t : ℝ) (f : SchwartzSpace4)
    (x : EuclideanSpace ℝ (Fin 4)) :
    poincareActTestFn (timeShift t) f x =
      f (x + -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))) := by
  have h1 : ((sl2c_to_lorentz (1 : SL2C))⁻¹ : RestrictedLorentzGroup).val = 1 := by
    rw [map_one, inv_one, RestrictedLorentzGroup.one_val]
  show f.toFun _ = f _
  simp only [h1, Matrix.one_mulVec]
  congr 1

#check @poincareActTestFn_timeShift_apply

lemma inner_timeShift_embed (m : ℝ) (hm : 0 < m) (t : ℝ) (p : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ _ _ (-((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))) (massShellEmbed m hm p)
      = -(t * onShellEnergy m hm p) := by
  rw [inner_neg_left]
  congr 1
  simp [PiLp.inner_apply, Fin.sum_univ_four, massShellEmbed]
  exact (RCLike.inner_apply' (𝕜 := ℝ) t _).trans (by simp)

/-- **Fourier shift on the mass shell.** Time-translating the test function by `t`
multiplies its mass-shell restriction by `exp(-2πi t ω_p)`. -/
lemma massShellRestrictionFn_timeShift (m : ℝ) (hm : 0 < m) (t : ℝ) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        massShellRestrictionFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))
  have hfun : (⇑(toComplexSchwartz (poincareActTestFn (timeShift t) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    show (Complex.ofRealCLM ∘ ⇑(poincareActTestFn (timeShift t) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_timeShift_apply]
    rfl
  unfold massShellRestrictionFn
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourier_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : Measure (EuclideanSpace ℝ (Fin 4)))
    (innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [innerₗ_apply_apply]
  rw [inner_timeShift_embed, Circle.smul_def, Real.fourierChar_apply, smul_eq_mul]
  congr 2
  push_cast
  ring

#check @massShellRestrictionFn_timeShift
#print axioms massShellRestrictionFn_timeShift

section Fock
open BoseFockSpace
variable {h : Type} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- One-particle embedding `a ↦ a†(a)Ω`. -/
def oneP (a : h) : BoseFockSpace h := creation h a (vacuum h)

lemma vacuum_succ_zero (k : ℕ) : (vacuum h).1 (k + 1) = 0 := by
  simp only [vacuum]
  exact lp.single_apply_ne 2 0 _ (by omega : k + 1 ≠ 0)

lemma oneP_succ_succ (b : h) (k : ℕ) : (oneP b).1 (k + 2) = 0 := by
  have := creation_vacuum_component h b (k + 2)
  exact this

lemma inner_oneP (a b : h) :
    @inner ℂ (BoseFockSpace h) _ (oneP a) (oneP b) = @inner ℂ h _ a b := by
  have hΦ : Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h a k ((vacuum h).1 k)) 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply (Set.finite_singleton 1).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    rcases k with _ | _ | k
    · exact absurd rfl hk
    · rfl
    · exact absurd (by
        change creationH h a (k + 1) ((vacuum h).1 (k + 1)) = 0
        rw [vacuum_succ_zero]; exact map_zero _) hk
  have hΨ : Memℓp (fun n => annihilationH h a n ((oneP b).1 (n + 1))) 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply (Set.finite_singleton 0).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    rcases k with _ | k
    · rfl
    · exact absurd (by rw [oneP_succ_succ]; exact map_zero _) hk
  have hadj := creation_adjoint h a (vacuum h) (oneP b) hΦ hΨ
  have hccr := ccr_vacuum h a b
  rw [vacuum_annihilation, creation_zero, sub_zero] at hccr
  have hvv : @inner ℂ (BoseFockSpace h) _ (vacuum h) (vacuum h) = 1 := by
    rw [inner_self_eq_norm_sq_to_K, vacuum_norm]; simp
  calc @inner ℂ (BoseFockSpace h) _ (oneP a) (oneP b)
      = @inner ℂ (BoseFockSpace h) _ (vacuum h) (annihilation h a (oneP b)) := hadj
    _ = @inner ℂ (BoseFockSpace h) _ (vacuum h) ((@inner ℂ h _ a b) • vacuum h) := by
        rw [← hccr]; rfl
    _ = @inner ℂ h _ a b := by rw [inner_smul_right, hvv, mul_one]

/-- `oneP` is an isometric (affine-linear) embedding: distances of the
difference-quotient shape are preserved. -/
lemma norm_oneP_quot (c : ℂ) (a b k : h) :
    ‖c • (oneP a - oneP b) - oneP k‖ = ‖c • (a - b) - k‖ := by
  have hX : @inner ℂ (BoseFockSpace h) _ (c • (oneP a - oneP b) - oneP k)
      (c • (oneP a - oneP b) - oneP k) =
      @inner ℂ h _ (c • (a - b) - k) (c • (a - b) - k) := by
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, inner_oneP]
  rw [norm_eq_sqrt_re_inner (𝕜 := ℂ), norm_eq_sqrt_re_inner (𝕜 := ℂ), hX]

end Fock

#print axioms inner_oneP
#print axioms norm_oneP_quot

section L2
variable {α : Type} [MeasurableSpace α] {μ : Measure α}

lemma L2_norm_sq_eq_integral (v : Lp ℂ 2 μ) (G : α → ℂ) (hv : (v : α → ℂ) =ᵐ[μ] G) :
    ‖v‖ ^ 2 = ∫ a, ‖G a‖ ^ 2 ∂μ := by
  rw [← inner_self_eq_norm_sq (𝕜 := ℂ), MeasureTheory.L2.inner_def]
  refine (congrArg _ (integral_congr_ae (g := fun a => ((‖G a‖ ^ 2 : ℝ) : ℂ)) ?_)).trans ?_
  · filter_upwards [hv] with a ha
    rw [ha, inner_self_eq_norm_sq_to_K]; push_cast; rfl
  · rw [integral_complex_ofReal]; rfl

lemma memLp_two_integrable_sq {F : α → ℂ} (hF : MemLp F 2 μ) :
    Integrable (fun a => ‖F a‖ ^ 2) μ := by
  have := hF.integrable_norm_rpow (by norm_num) (by norm_num)
  simpa [Real.rpow_two] using this
end L2

variable (m : ℝ) (hm : 0 < m)

/-- the real multiplier `r(p) = -2π ω_p` -/
def rMul (p : EuclideanSpace ℝ (Fin 3)) : ℝ := -(2 * Real.pi) * onShellEnergy m hm p

lemma rMul_tg : Function.HasTemperateGrowth (rMul m hm) :=
  (Function.HasTemperateGrowth.const (-(2 * Real.pi))).mul (onShellEnergy_hasTemperateGrowth m hm)

/-- `K = r · f̃` is in L²(dΩ_m): it is a Schwartz function (temperate multiplier). -/
lemma memLp_K (f : SchwartzSpace4) :
    MemLp (fun p => (rMul m hm p : ℂ) * massShellRestrictionFn m hm f p) 2
      (massShellMeasure m hm) := by
  set g := SchwartzMap.smulLeftCLM ℂ (rMul m hm) (massShellRestrictionSchwartz m hm f)
  have hg : (⇑g : EuclideanSpace ℝ (Fin 3) → ℂ) =
      fun p => (rMul m hm p : ℂ) * massShellRestrictionFn m hm f p := by
    funext p
    rw [SchwartzMap.smulLeftCLM_apply_apply (rMul_tg m hm), massShellRestrictionSchwartz_eq]
    rfl
  rw [← hg]
  exact g.memLp 2 (massShellMeasure m hm)

/-- Difference-quotient multiplier `Q t p = (it)⁻¹ (e^{-2πitω} - 1) - r(p)`. -/
def Qm (t : ℝ) (p : EuclideanSpace ℝ (Fin 3)) : ℂ :=
  ((t : ℂ) * Complex.I)⁻¹ *
    (Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1)
    - (rMul m hm p : ℂ)

lemma Qm_continuous (t : ℝ) : Continuous (Qm m hm t) := by
  have hω := (onShellEnergy_contDiff m hm).continuous
  unfold Qm rMul
  fun_prop

lemma Qm_bound (t : ℝ) (ht : t ≠ 0) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖Qm m hm t p‖ ≤ 4 * Real.pi * onShellEnergy m hm p := by
  have hω := (onShellEnergy_pos m hm p).le
  have h1 : ‖Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1‖
      ≤ ‖(-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ)‖ := Real.norm_exp_I_mul_ofReal_sub_one_le
  have h2 : ‖((t : ℂ) * Complex.I)⁻¹‖ = |t|⁻¹ := by
    rw [norm_inv, norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs]
  have ht' : 0 < |t| := abs_pos.mpr ht
  unfold Qm
  calc ‖((t : ℂ) * Complex.I)⁻¹ *
        (Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1)
        - (rMul m hm p : ℂ)‖
      ≤ ‖((t : ℂ) * Complex.I)⁻¹ *
        (Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1)‖
        + ‖(rMul m hm p : ℂ)‖ := norm_sub_le _ _
    _ ≤ |t|⁻¹ * ‖(-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ)‖ + 2 * Real.pi * onShellEnergy m hm p := by
        rw [norm_mul, h2]
        gcongr
        rw [Complex.norm_real, Real.norm_eq_abs, rMul, abs_mul, abs_neg,
          abs_of_pos (by positivity : (0:ℝ) < 2 * Real.pi), abs_of_nonneg hω]
    _ = 4 * Real.pi * onShellEnergy m hm p := by
        rw [Real.norm_eq_abs, abs_neg, abs_mul, abs_mul,
          abs_of_pos (by positivity : (0:ℝ) < 2 * Real.pi), abs_of_nonneg hω]
        field_simp
        ring

lemma Qm_tendsto (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => Qm m hm t p) (𝓝[≠] 0) (𝓝 0) := by
  set w := onShellEnergy m hm p
  -- g t = exp(I * ↑(-(2π t w)))
  set g : ℝ → ℂ := fun t => Complex.exp (Complex.I * ((-(2 * Real.pi * t * w) : ℝ) : ℂ))
  have hlin : HasDerivAt (fun t : ℝ => (-(2 * Real.pi * t * w) : ℝ)) (-(2 * Real.pi * w)) 0 := by
    have := ((hasDerivAt_id (0:ℝ)).const_mul (2 * Real.pi)).mul_const w
    have := this.neg
    simpa using this
  have hg : HasDerivAt g (Complex.exp (Complex.I * ((-(2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((-(2 * Real.pi * w) : ℝ) : ℂ))) 0 :=
    ((hlin.ofReal_comp).const_mul Complex.I).cexp
  have hslope := hasDerivAt_iff_tendsto_slope.mp hg
  have hg0 : g 0 = 1 := by simp [g]
  have hlim := hslope.const_mul (-Complex.I)
  have heq : ∀ t : ℝ, (-Complex.I) * slope g 0 t =
      ((t : ℂ) * Complex.I)⁻¹ * (g t - 1) := by
    intro t
    rw [slope_def_module, hg0, sub_zero]
    change -Complex.I * (((t⁻¹ : ℝ) : ℂ) * (g t - 1)) = _
    rw [mul_inv_rev, Complex.inv_I]
    push_cast
    ring
  have hval : (-Complex.I) * (Complex.exp (Complex.I * ((-(2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((-(2 * Real.pi * w) : ℝ) : ℂ))) = (rMul m hm p : ℂ) := by
    simp only [mul_zero, zero_mul, neg_zero, Complex.ofReal_zero, Complex.exp_zero, one_mul]
    rw [rMul]
    push_cast
    ring_nf
    rw [Complex.I_sq]
    ring
  rw [hval] at hlim
  have hlim2 := hlim.sub_const (rMul m hm p : ℂ)
  rw [sub_self] at hlim2
  refine hlim2.congr (fun t => ?_)
  rw [heq]
  rfl

lemma Qm_sq_bound (t : ℝ) (ht : t ≠ 0) (F : EuclideanSpace ℝ (Fin 3) → ℂ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    ‖‖Qm m hm t p * F p‖ ^ 2‖ ≤ 4 * ‖(rMul m hm p : ℂ) * F p‖ ^ 2 := by
  have hb := Qm_bound m hm t ht p
  have hω := (onShellEnergy_pos m hm p).le
  have hb2 : ‖Qm m hm t p‖ ^ 2 ≤ (4 * Real.pi * onShellEnergy m hm p) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) hb 2
  have hF2 : 0 ≤ ‖F p‖ ^ 2 := by positivity
  have hr : ‖(rMul m hm p : ℂ)‖ = 2 * Real.pi * onShellEnergy m hm p := by
    rw [Complex.norm_real, Real.norm_eq_abs, rMul, abs_mul, abs_neg,
      abs_of_pos (by positivity : (0:ℝ) < 2 * Real.pi), abs_of_nonneg hω]
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), norm_mul, norm_mul, mul_pow, mul_pow, hr]
  calc ‖Qm m hm t p‖ ^ 2 * ‖F p‖ ^ 2
      ≤ (4 * Real.pi * onShellEnergy m hm p) ^ 2 * ‖F p‖ ^ 2 :=
        mul_le_mul_of_nonneg_right hb2 hF2
    _ = 4 * ((2 * Real.pi * onShellEnergy m hm p) ^ 2 * ‖F p‖ ^ 2) := by ring

lemma Qm_sq_tendsto (F : EuclideanSpace ℝ (Fin 3) → ℂ) (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => ‖Qm m hm t p * F p‖ ^ 2) (𝓝[≠] 0) (𝓝 0) := by
  have := (((Qm_tendsto m hm p).mul_const (F p)).norm).pow 2
  rw [zero_mul, norm_zero, zero_pow two_ne_zero] at this
  exact this

lemma sq_aesm (f : SchwartzSpace4) (t : ℝ) : AEStronglyMeasurable
    (fun p => ‖Qm m hm t p * massShellRestrictionFn m hm f p‖ ^ 2) (massShellMeasure m hm) := by
  have hF := massShellRestrictionFn_memLp m hm f
  exact ((Qm_continuous m hm t).aestronglyMeasurable.mul hF.aestronglyMeasurable).norm.pow 2

lemma nhdsNe_cg : (𝓝[≠] (0:ℝ)).IsCountablyGenerated := inferInstance

lemma bound_integrable (f : SchwartzSpace4) : Integrable (fun p => 4 * ‖(rMul m hm p : ℂ) * massShellRestrictionFn m hm f p‖ ^ 2) (massShellMeasure m hm) :=
  (memLp_two_integrable_sq (memLp_K m hm f)).const_mul 4

lemma integral_Qm_tendsto (f : SchwartzSpace4) :
    Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm t p * massShellRestrictionFn m hm f p‖ ^ 2
      ∂(massShellMeasure m hm)) (𝓝[≠] 0) (𝓝 0) := by
  have key : Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm t p * massShellRestrictionFn m hm f p‖ ^ 2
      ∂(massShellMeasure m hm)) (𝓝[≠] 0) (𝓝 (∫ _p, (0:ℝ) ∂(massShellMeasure m hm))) :=
    tendsto_integral_filter_of_dominated_convergence
      (fun p => 4 * ‖(rMul m hm p : ℂ) * massShellRestrictionFn m hm f p‖ ^ 2)
      (Eventually.of_forall (fun t => sq_aesm m hm f t))
      (by
        filter_upwards [self_mem_nhdsWithin] with t ht
        exact Eventually.of_forall (fun p => Qm_sq_bound m hm t ht _ p))
      (bound_integrable m hm f)
      (Eventually.of_forall (fun p => Qm_sq_tendsto m hm _ p))
  rw [integral_zero] at key
  exact key

/-- `massShellRestriction` viewed in `Lp` (the carrier of `OneParticleSpace`). -/
def msrL (f : SchwartzSpace4) : Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f

/-- **The L² difference quotient converges** to `K = -2πω f̃`. -/
lemma L2_quot_tendsto (f : SchwartzSpace4) :
    Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) -
            msrL m hm f) -
        (memLp_K m hm f).toLp _‖) (𝓝[≠] 0) (𝓝 0) := by
  set F := massShellRestrictionFn m hm f
  have hae : ∀ t : ℝ,
      (⇑(((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) -
            msrL m hm f) -
        (memLp_K m hm f).toLp _) : EuclideanSpace ℝ (Fin 3) → ℂ)
        =ᵐ[massShellMeasure m hm] fun p => Qm m hm t p * F p := by
    intro t
    have e1 := MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm (poincareActTestFn (timeShift t) f))
    have e2 := MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)
    have e3 := MemLp.coeFn_toLp (memLp_K m hm f)
    filter_upwards [Lp.coeFn_sub (((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) -
            msrL m hm f))
        ((memLp_K m hm f).toLp _),
      Lp.coeFn_smul (((t : ℂ) * Complex.I)⁻¹)
          (msrL m hm (poincareActTestFn (timeShift t) f) -
            msrL m hm f),
      Lp.coeFn_sub (msrL m hm (poincareActTestFn (timeShift t) f))
            (msrL m hm f),
      e1, e2, e3] with p h1 h2 h3 h4 h5 h6
    rw [h1, Pi.sub_apply, h2, Pi.smul_apply, h3, Pi.sub_apply]
    unfold msrL massShellRestriction at *
    rw [h4, h5, h6, massShellRestrictionFn_timeShift, smul_eq_mul]
    simp only [Qm, F]
    ring
  have hsq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) -
            msrL m hm f) -
        (memLp_K m hm f).toLp _‖ =
      Real.sqrt (∫ p, ‖Qm m hm t p * F p‖ ^ 2 ∂(massShellMeasure m hm)) := by
    intro t
    rw [← L2_norm_sq_eq_integral _ _ (hae t), Real.sqrt_sq (norm_nonneg _)]
  simp_rw [hsq]
  have := (Real.continuous_sqrt.tendsto 0).comp (integral_Qm_tendsto m hm f)
  simpa using this


/-! ### Spectral side: a PVM with no mass on `(-∞,0)` has nonnegative first moments -/

section SpecSide
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

lemma re_offDiag_id_nonneg (E : BorelPVM H)
    (hE : E.proj (Set.Iio 0) measurableSet_Iio = OrthogonalProjection.zero) (x : H) :
    0 ≤ (BorelPVM.offDiagIntegralB E (fun t => (t : ℂ)) x x).re := by
  have hμ : ∀ v : H, E.scalarPVMMeasureB v (Set.Iio 0) = 0 := by
    intro v
    rw [BorelPVM.scalarPVMMeasureB_apply E v _ measurableSet_Iio, hE]
    simp [OrthogonalProjection.zero]
  have hnn : ∀ v : H, 0 ≤ ∫ t, t ∂(E.scalarPVMMeasureB v) := by
    intro v
    apply integral_nonneg_of_ae
    have := measure_eq_zero_iff_ae_notMem.mp (hμ v)
    filter_upwards [this] with t ht
    simpa using ht
  have h0 : E.scalarPVMMeasureB 0 = 0 := by
    refine Measure.ext (fun S hS => ?_)
    rw [BorelPVM.scalarPVMMeasureB_apply E 0 S hS]
    simp
  unfold BorelPVM.offDiagIntegralB
  rw [sub_self, h0, integral_zero_measure, integral_complex_ofReal, integral_complex_ofReal,
    integral_complex_ofReal]
  have ha := hnn (x + x)
  rw [Complex.div_ofNat_re]
  simp only [sub_zero, Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.sub_re,
    Complex.I_re, mul_zero, Complex.sub_im, Complex.ofReal_im, Complex.I_im, mul_one, sub_self,
    add_zero]
  positivity

end SpecSide

/-! ### The one-particle expectation of `K` is strictly negative -/

lemma re_inner_K_neg (f : SchwartzSpace4) (hf : massShellRestriction m hm f ≠ 0) :
    (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm f).toLp _) (msrL m hm f)).re < 0 := by
  set F := massShellRestrictionFn m hm f with hFdef
  have hF := massShellRestrictionFn_memLp m hm f
  have e2 : (⇑(msrL m hm f) : EuclideanSpace ℝ (Fin 3) → ℂ) =ᵐ[massShellMeasure m hm] F := by
    unfold msrL massShellRestriction
    exact MemLp.coeFn_toLp hF
  have e1 := MemLp.coeFn_toLp (memLp_K m hm f)
  have hae : (fun p => @inner ℂ ℂ _ (((memLp_K m hm f).toLp _ : Lp ℂ 2 (massShellMeasure m hm)) p)
      ((msrL m hm f) p)) =ᵐ[massShellMeasure m hm]
      fun p => (((rMul m hm p) * ‖F p‖ ^ 2 : ℝ) : ℂ) := by
    filter_upwards [e1, e2] with p h1 h2
    rw [h1, h2, RCLike.inner_apply']
    simp only [map_mul, Complex.conj_ofReal]
    rw [mul_assoc, Complex.conj_mul']
    push_cast
    ring
  rw [MeasureTheory.L2.inner_def]
  refine lt_of_eq_of_lt (congrArg _ (integral_congr_ae hae)) ?_
  first
    | rw [integral_complex_ofReal]
    | rw [integral_ofReal]
    | erw [integral_complex_ofReal]
    | simp only [integral_complex_ofReal]
    | simp only [integral_ofReal]
  change ∫ p, rMul m hm p * ‖F p‖ ^ 2 ∂(massShellMeasure m hm) < 0
  have hint1 : Integrable (fun p => rMul m hm p * ‖F p‖ ^ 2) (massShellMeasure m hm) := by
    have := ((MeasureTheory.L2.integrable_inner (𝕜 := ℂ) ((memLp_K m hm f).toLp _)
      (msrL m hm f)).congr hae).re
    refine this.congr (Eventually.of_forall fun p => ?_)
    exact RCLike.ofReal_re (K := ℂ) _
  have hint2 : Integrable (fun p => (-(2 * Real.pi) * m) * ‖F p‖ ^ 2) (massShellMeasure m hm) :=
    (memLp_two_integrable_sq hF).const_mul _
  have hle : ∫ p, rMul m hm p * ‖F p‖ ^ 2 ∂(massShellMeasure m hm) ≤
      ∫ p, (-(2 * Real.pi) * m) * ‖F p‖ ^ 2 ∂(massShellMeasure m hm) := by
    refine integral_mono hint1 hint2 (fun p => ?_)
    have hω := onShellEnergy_ge_mass m hm p
    have : rMul m hm p ≤ -(2 * Real.pi) * m := by
      unfold rMul; nlinarith [Real.pi_pos]
    exact mul_le_mul_of_nonneg_right this (by positivity)
  have hpos : 0 < ∫ p, ‖F p‖ ^ 2 ∂(massShellMeasure m hm) := by
    rw [← L2_norm_sq_eq_integral (msrL m hm f) F e2]
    have : msrL m hm f ≠ 0 := hf
    positivity
  rw [integral_const_mul] at hle
  have h3 : 0 < (2 * Real.pi) * m * ∫ p, ‖F p‖ ^ 2 ∂(massShellMeasure m hm) := by
    have := Real.pi_pos
    positivity
  linarith

#print axioms re_offDiag_id_nonneg
#print axioms re_inner_K_neg

/-! ### Assembly: covariance + vacuum invariance + Stone tie + joint spectral tie
    + spectral condition are jointly unsatisfiable for the concrete Segal field. -/

set_option maxHeartbeats 1000000 in
/-- **Hypothesis form (no project axiom in the statement).** For ANY choice of the opaque
data `U` (Poincaré representation), `P` (energy–momentum operators), `hsa`, `JS` (joint
spectral measure), the five properties asserted by the free-scalar axioms
`_vacuum_invariant`, `_covariance`, `_translations_generated`, `_jointSpectralMeasure`
(as the structure value `JS`) and `_spectralCondition` cannot all hold: covariance at the
vacuum forces `U(t e₀)` to act on one-particle vectors `a†(f̃)Ω` as multiplication by
`exp(-2πi t ω_p)` (Mathlib's `e^{-2πi⟨x,ξ⟩}` Fourier kernel restricted to the forward
shell `ξ = (ω_p, p)`), so the Stone generator `P₀` has `Re⟨P₀ψ,ψ⟩ = -2π∫ω|f̃|² < 0`,
while the spectral condition puts the `P₀`-marginal on `[0,∞)`, forcing `Re⟨P₀ψ,ψ⟩ ≥ 0`. -/
theorem free_scalar_spectral_sign_inconsistent (m : ℝ) (hm : 0 < m)
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hsa : ∀ μ, (P μ).IsSelfAdjoint)
    (JS : JointSpectralMeasureB P hsa)
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) = BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • segalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans : ∀ (μ : Fin 4), ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P μ) ∧ (P μ).IsExtensionOf G.generator)
    (hspec : ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      JS.pvm.proj S hS = OrthogonalProjection.zero) : False := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  obtain ⟨G, hGU, _hGext, hPext⟩ := htrans 0
  let kL : OneParticleSpace m hm := (memLp_K m hm f).toLp _
  let ψ : ScalarFockSpace m hm := oneP (massShellRestriction m hm f)
  -- (1) covariance at the vacuum pins the time-translation group on ψ
  have hUψ : ∀ t : ℝ, (G.U t).toClm ψ =
      oneP (massShellRestriction m hm (poincareActTestFn (timeShift t) f)) := by
    intro t
    rw [hGU t]
    have hc := hcov (timeShift t) () f (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [hvac] at hc
    simp only [Finset.univ_unique, Finset.sum_singleton, one_smul] at hc
    rw [segalFieldFn_vacuum, segalFieldFn_vacuum] at hc
    exact hc
  -- (2) ψ lies in the domain of the Stone generator, with value a†(K)Ω
  have hlim : Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm ψ - ψ))
      (𝓝[≠] 0) (𝓝 (oneP kL)) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    refine (L2_quot_tendsto m hm f).congr (fun t => ?_)
    rw [hUψ t]
    exact (norm_oneP_quot _ _ _ _).symm
  have hψdom : ψ ∈ G.generator.domain := ⟨oneP kL, hlim⟩
  have hgenval : G.generator.toFun ⟨ψ, hψdom⟩ = oneP kL :=
    tendsto_nhds_unique hψdom.choose_spec hlim
  -- (3) P 0 extends the generator, so P₀ψ = a†(K)Ω
  obtain ⟨⟨ψ', hψ'⟩, hpair⟩ := hPext ⟨⟨ψ, hψdom⟩, rfl⟩
  have hx : ψ' = ψ := congrArg Prod.fst hpair
  subst hx
  have hv : (P 0).toFun ⟨ψ, hψ'⟩ = oneP kL := (congrArg Prod.snd hpair).trans hgenval
  -- (4) first-moment tie of the P₀-marginal
  have htie := (JS.represents 0).2 ⟨ψ, hψ'⟩ ⟨ψ, hψ'⟩
  -- (5) the spectral condition kills the P₀-marginal on (-∞, 0)
  have hSC : (JS.pvm.marginalPVMB 0).proj (Set.Iio 0) measurableSet_Iio =
      OrthogonalProjection.zero := by
    refine hspec ((fun p : Fin 4 → ℝ => p 0) ⁻¹' Set.Iio 0)
      (measurableSet_Iio.preimage (measurable_pi_apply 0)) ?_
    intro p hp hV
    exact absurd hV.1 (not_le.mpr hp)
  have hnn := re_offDiag_id_nonneg _ hSC ψ
  rw [← htie, hv] at hnn
  have hin : @inner ℂ (ScalarFockSpace m hm) _ (oneP kL) ψ =
      @inner ℂ (OneParticleSpace m hm) _ kL (massShellRestriction m hm f) :=
    inner_oneP _ _
  have hnn' : 0 ≤ (@inner ℂ (OneParticleSpace m hm) _ kL (massShellRestriction m hm f)).re := by
    rw [← hin]; exact hnn
  exact absurd hnn' (not_le.mpr (re_inner_K_neg m hm f hf))

#print axioms free_scalar_spectral_sign_inconsistent

open private freeScalarField_poincareRep_axiom freeScalarField_vacuum_invariant_axiom
  freeScalarField_energyMomentumOp_axiom freeScalarField_momentum_selfAdjoint_axiom
  freeScalarField_jointSpectralMeasure_axiom freeScalarField_spectralCondition_axiom
  freeScalarField_covariance_axiom freeScalarField_translations_generated_axiom
  from PhysProof.Physics.QFT.FreeField.ScalarField

/-- **Live form.** The library's own free-scalar axioms derive `False` (for every `m > 0`). -/
theorem free_scalar_axioms_derive_false (m : ℝ) (hm : 0 < m) : False :=
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_energyMomentumOp_axiom m hm)
    (freeScalarField_momentum_selfAdjoint_axiom m hm)
    (freeScalarField_jointSpectralMeasure_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm)
    (freeScalarField_translations_generated_axiom m hm)
    (freeScalarField_spectralCondition_axiom m hm)

#print axioms free_scalar_axioms_derive_false

/-- The concrete `freeScalarField` WightmanTheory value itself carries the contradiction:
its own fields (no `open private` needed) instantiate the hypothesis form. -/
theorem freeScalarField_wightman_derives_false (m : ℝ) (hm : 0 < m) : False :=
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField m hm).poincareRep
    (freeScalarField m hm).energyMomentumOp
    (freeScalarField m hm).momentum_selfAdjoint
    (freeScalarField m hm).jointSpectralMeasure
    (freeScalarField m hm).vacuum_invariant
    (fun g α f x hx => (freeScalarField_covariance_axiom m hm) g α f x hx)
    (freeScalarField m hm).translations_generated
    (freeScalarField m hm).spectralCondition

#print axioms freeScalarField_wightman_derives_false

#print axioms L2_quot_tendsto
#print axioms Qm_tendsto
#print axioms Qm_bound
#print axioms memLp_K
#print axioms L2_norm_sq_eq_integral

/-! ## s919 adversarial verification additions (free-scalar-verify)

Everything above this line is the scout's probe verbatim (minus `end PhysProof`).
Below: independent exact-statement checks, live negations whose closures EXCLUDE the
axiom under test, an attribution control, and a hypothesis-usage meta check. -/

/-- Verbatim copy of ScalarField.lean:819-823 (body). -/
abbrev VacInvStmt (m : ℝ) (hm : 0 < m) : Prop :=
    ∀ (g : PoincareCover),
      freeScalarField_poincareRep_axiom m hm g
        (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      BoseFockSpace.vacuum (OneParticleSpace m hm)

/-- Verbatim copy of ScalarField.lean:890-892 (body) -- the axiom under test. -/
abbrev SpecCondStmt (m : ℝ) (hm : 0 < m) : Prop :=
    ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      (freeScalarField_jointSpectralMeasure_axiom m hm).pvm.proj S hS = OrthogonalProjection.zero

/-- Verbatim copy of ScalarField.lean:1112-1118 (body). -/
abbrev CovStmt (m : ℝ) (hm : 0 < m) : Prop :=
    ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4)
      (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
      freeScalarField_poincareRep_axiom m hm g (segalFieldFn m hm f x) =
      ∑ _β : Unit, (1 : ℂ) •
        segalFieldFn m hm (poincareActTestFn g f)
          (freeScalarField_poincareRep_axiom m hm g x)

/-- Verbatim copy of ScalarField.lean:1153-1163 (body). -/
abbrev TransStmt (m : ℝ) (hm : 0 < m) : Prop :=
    ∀ (μ : Fin 4),
      ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm =
          freeScalarField_poincareRep_axiom m hm
            ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf
          (freeScalarField_energyMomentumOp_axiom m hm μ) ∧
        (freeScalarField_energyMomentumOp_axiom m hm μ).IsExtensionOf
          G.generator

/-- Verbatim copy of ScalarField.lean:883-885 (type). -/
abbrev JSStmt (m : ℝ) (hm : 0 < m) : Type :=
    JointSpectralMeasureB (freeScalarField_energyMomentumOp_axiom m hm)
      (freeScalarField_momentum_selfAdjoint_axiom m hm)

-- (V1) each verbatim copy IS the axiom's elaborated type (defeq, kernel-checked)
example : type_of% @freeScalarField_spectralCondition_axiom =
    ∀ (m : ℝ) (hm : 0 < m), SpecCondStmt m hm := rfl
example : type_of% @freeScalarField_covariance_axiom =
    ∀ (m : ℝ) (hm : 0 < m), CovStmt m hm := rfl
example : type_of% @freeScalarField_translations_generated_axiom =
    ∀ (m : ℝ) (hm : 0 < m), TransStmt m hm := rfl
example : type_of% @freeScalarField_vacuum_invariant_axiom =
    ∀ (m : ℝ) (hm : 0 < m), VacInvStmt m hm := rfl
example : type_of% @freeScalarField_jointSpectralMeasure_axiom =
    ∀ (m : ℝ) (hm : 0 < m), JSStmt m hm := rfl
example (m : ℝ) (hm : 0 < m) : SpecCondStmt m hm := freeScalarField_spectralCondition_axiom m hm

-- (V2) structural (alpha-equivalence, `Expr.eqv`) comparison of the stored axiom
-- types against the verbatim copies; private names are located by suffix in the env.
open Lean Meta in
#eval show MetaM Unit from do
  let env ← getEnv
  let find (s : String) : List Name := env.constants.fold
    (fun acc n _ => if n.toString.endsWith ("." ++ s) then n :: acc else acc) []
  for (s, ab) in [("freeScalarField_spectralCondition_axiom", ``SpecCondStmt),
                  ("freeScalarField_covariance_axiom", ``CovStmt),
                  ("freeScalarField_translations_generated_axiom", ``TransStmt),
                  ("freeScalarField_vacuum_invariant_axiom", ``VacInvStmt),
                  ("freeScalarField_jointSpectralMeasure_axiom", ``JSStmt)] do
    match find s with
    | [axN] =>
      let ci ← getConstInfo axN
      let isAx := match ci with | .axiomInfo _ => true | _ => false
      let abV := (← getConstInfo ab).value!
      let ok ← forallBoundedTelescope ci.type (some 2) fun xs b => pure (b == abV.beta xs)
      IO.println s!"{axN}: isAxiom={isAx} structuralMatch={ok}"
    | l => IO.println s!"{s}: found {l.length} candidates {l}"

/-- (V3) The OTHER library axioms refute the exact statement of
`_spectralCondition_axiom`. Its closure must NOT contain that axiom. -/
theorem spectralCondition_stmt_refuted_by_rest (m : ℝ) (hm : 0 < m) :
    ¬ SpecCondStmt m hm := fun h =>
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_energyMomentumOp_axiom m hm)
    (freeScalarField_momentum_selfAdjoint_axiom m hm)
    (freeScalarField_jointSpectralMeasure_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm)
    (freeScalarField_translations_generated_axiom m hm)
    h

#print axioms spectralCondition_stmt_refuted_by_rest

/-- (V4) Attribution control: the SAME derivation refutes `_covariance_axiom`'s exact
statement from the rest (spectralCondition included). Closure must NOT contain covariance. -/
theorem covariance_stmt_refuted_by_rest (m : ℝ) (hm : 0 < m) :
    ¬ CovStmt m hm := fun h =>
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_energyMomentumOp_axiom m hm)
    (freeScalarField_momentum_selfAdjoint_axiom m hm)
    (freeScalarField_jointSpectralMeasure_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
    h
    (freeScalarField_translations_generated_axiom m hm)
    (freeScalarField_spectralCondition_axiom m hm)

#print axioms covariance_stmt_refuted_by_rest

/-- (V4') Same control for `_translations_generated_axiom`. -/
theorem translations_stmt_refuted_by_rest (m : ℝ) (hm : 0 < m) :
    ¬ TransStmt m hm := fun h =>
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_energyMomentumOp_axiom m hm)
    (freeScalarField_momentum_selfAdjoint_axiom m hm)
    (freeScalarField_jointSpectralMeasure_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm)
    h
    (freeScalarField_spectralCondition_axiom m hm)

#print axioms translations_stmt_refuted_by_rest

-- (V5) Which hypotheses does the hypothesis-form proof term actually use?
-- (A dead `hspec` would mean the contradiction does not involve the axiom under test.)
open Lean Meta in
#eval show MetaM Unit from do
  let n := ``free_scalar_spectral_sign_inconsistent
  let env ← getEnv
  let some ci := env.find? n | IO.println s!"{n}: not found"
  let kind := match ci with
    | .thmInfo _ => "thm" | .axiomInfo _ => "axiom" | .defnInfo _ => "defn"
    | .opaqueInfo _ => "opaque" | _ => "other"
  IO.println s!"{n}: kind={kind}"
  let v? : Option Expr := match ci with
    | .thmInfo t => some t.value | .defnInfo d => some d.value | _ => none
  match v? with
  | none => IO.println "no value available"
  | some v =>
    lambdaTelescope v fun xs body => do
      for x in xs do
        IO.println s!"{← x.fvarId!.getUserName}: usedInProof={body.containsFVar x.fvarId!}"

end PhysProof
