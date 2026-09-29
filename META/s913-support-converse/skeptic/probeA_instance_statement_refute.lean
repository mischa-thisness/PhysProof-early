import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

/-!
# `σ(∫ λ dE) ⊆ supp E` — the converse support lemma (s913, unit "build")

Session 913 proved `supp E ⊆ σ(T)`: a real resolvent point of `T = ∫ λ dE` has a spectral
band of projection zero around it (`BorelGradeUnbounded.lean` §10). This file proves the
converse at Borel grade: **if a band `(l − ε, l + ε)` has spectral projection zero, then
`l` is in the resolvent set of `∫ λ dE`** (`BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`,
P4), and from it the two support predicates of `ItFromBitBridge.lean`
(`SpectralMeasureSupportsSpectrumB`, `SpectralMeasureSupportsSpectrum`) are theorems of
their structures (P5).

The resolvent is built through the bounded Borel calculus: `R := ∫ g dE` with
`g(t) = (t − l)⁻¹` off the band and `0` on it (`bandInvSym`), bounded by `ε⁻¹`. The two
inverse identities `R (T − l) x = x` and `(T − l) R y = y` rest on

* **(P1)** the measure transform `μ_{T_g y} = ‖g‖² · μ_y` (`scalarPVMMeasureB_offDiagOpB`),
  which puts `R y` in the domain of `∫ λ dE` (`mem_unbDomainB_offDiagOpB`);
* **(P2)** the product rule with the bounded factor outside,
  `T_g (∫ f dE) x = T_{g f} x` for `x ∈ D_f` and `g f` bounded (`offDiagOpB_unbOpB`);
* **(P3)** the product rule with the bounded factor inside,
  `(∫ f dE) (T_g y) = T_{f g} y` for `f g` bounded (`unbOpB_offDiagOpB`);

and the symbol identity `(t − l) · g(t) = 1_{Bᶜ}(t)`, which with `E(B) = 0` gives
`E(Bᶜ) = 1`. P2 and P3 need no dominated convergence: `f_n = 1_{A_n} · f` for the sublevel
set `A_n = {|f| ≤ n}`, so `T_{g f_n} = T_{g f} ∘ E(A_n)`, and `E(A_n) x → x`.

Everything is pure kernel (`[propext, Classical.choice, Quot.sound]`); see the
`#print axioms` lines at the end. Charter Layer 1 (in-house spectral theory).
-/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symTrunc_tendsto norm_symTrunc_le symBddSet symBddSet_measurable symBddSet_monotone
  symBddSet_iUnion)

/-! ## §A Symbol helpers -/

/-- `‖a t · b t‖ ≤ Ca · Cb`. -/
theorem mul_bound_of_le {a b : ℝ → ℂ} {Ca Cb : ℝ}
    (hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca) (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) :
    ‖a t * b t‖ ≤ Ca * Cb := by
  rw [norm_mul]
  exact mul_le_mul (ha t) (hb t) (norm_nonneg _) hCa

/-- `1_S · g` is measurable. -/
theorem indicator_mul_measurable {S : Set ℝ} (hS : MeasurableSet S) {g : ℝ → ℂ}
    (hg : Measurable g) : Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t * g t :=
  (measurable_const.indicator hS).mul hg

/-- `‖1_S · g‖ ≤ C` whenever `‖g‖ ≤ C` and `0 ≤ C`. -/
theorem indicator_mul_bound {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hC : 0 ≤ C)
    (hg : ∀ t, ‖g t‖ ≤ C) (t : ℝ) : ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
  by_cases ht : t ∈ S
  · rw [Set.indicator_of_mem ht, one_mul]; exact hg t
  · rw [Set.indicator_of_notMem ht, zero_mul, norm_zero]; exact hC

/-- The truncation is the indicator of the sublevel set times the symbol:
`symTrunc f n = 1_{A_n} · f` with `A_n = {|f| ≤ n}`. -/
theorem symTrunc_eq_indicator_mul (f : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    symTrunc f n t = (symBddSet f n).indicator (fun _ => (1 : ℂ)) t * f t := by
  by_cases ht : t ∈ symBddSet f n
  · have ht' : ‖f t‖ ≤ (n : ℝ) := ht
    rw [Set.indicator_of_mem ht, one_mul, symTrunc_eq_of_le ht']
  · have ht' : ¬ ‖f t‖ ≤ (n : ℝ) := ht
    rw [Set.indicator_of_notMem ht, zero_mul]
    simp [symTrunc, ht']

/-! ## §B (P1) The measure transform `μ_{T_g y} = ‖g‖² · μ_y` -/

/-- **(P1) The scalar spectral measure of `T_g y` is `μ_y` with density `‖g‖²`.**
On a measurable `S`: `μ_{T_g y}(S) = ‖E(S) T_g y‖² = ‖T_{1_S g} y‖² = ∫_S ‖g‖² dμ_y`. -/
theorem scalarPVMMeasureB_offDiagOpB (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (y : H) :
    scalarPVMMeasureB E (offDiagOpB E g hg hgb y)
      = (scalarPVMMeasureB E y).withDensity (fun t => ENNReal.ofReal (‖g t‖ ^ 2)) := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hgb 0)
  refine Measure.ext (fun S hS => ?_)
  rw [withDensity_apply _ hS, scalarPVMMeasureB_apply E _ S hS]
  have hms := indicator_mul_measurable hS hg
  have hbs := indicator_mul_bound (S := S) hC hgb
  have hproj : (E.proj S hS).toClm (offDiagOpB E g hg hgb y)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs y := by
    have h := offDiagOpB_proj_left_of E g hg hgb hS hms hbs
    exact congrArg (fun L : H →L[ℂ] H => L y) h
  rw [hproj, ← sq, norm_offDiagOpB_apply_sq]
  have hint : Integrable (fun t => ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ^ 2)
      (scalarPVMMeasureB E y) :=
    (integrable_const (C ^ 2)).mono' (hms.norm.pow_const 2).aestronglyMeasurable
      (Eventually.of_forall fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (hbs t) 2)
  rw [ofReal_integral_eq_lintegral_ofReal hint (Eventually.of_forall fun t => by positivity),
    ← lintegral_indicator hS]
  congr 1
  funext t
  by_cases ht : t ∈ S
  · rw [Set.indicator_of_mem ht, Set.indicator_of_mem ht, one_mul]
  · rw [Set.indicator_of_notMem ht, Set.indicator_of_notMem ht, zero_mul, norm_zero]
    simp

/-- **`T_g y` lies in the domain of `∫ f dE` whenever `f · g` is bounded.** By (P1),
`∫ ‖f‖² dμ_{T_g y} = ∫ ‖f g‖² dμ_y ≤ Cp² ‖y‖²`. -/
theorem mem_unbDomainB_offDiagOpB (E : BorelPVM H) (f g : ℝ → ℂ) {Cg Cp : ℝ}
    (hf : Measurable f) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ Cg)
    (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) (y : H) :
    offDiagOpB E g hg hgb y ∈ unbDomainB E f := by
  show Integrable _ (scalarPVMMeasureB E (offDiagOpB E g hg hgb y))
  rw [scalarPVMMeasureB_offDiagOpB E g hg hgb y,
    integrable_withDensity_iff (hg.norm.pow_const 2).ennreal_ofReal
      (Eventually.of_forall fun t => ENNReal.ofReal_lt_top)]
  have hfun : (fun t => ‖f t‖ ^ 2 * (ENNReal.ofReal (‖g t‖ ^ 2)).toReal)
      = fun t => ‖f t * g t‖ ^ 2 := by
    funext t
    rw [ENNReal.toReal_ofReal (by positivity), norm_mul, mul_pow]
  rw [hfun]
  exact (integrable_const (Cp ^ 2)).mono' ((hf.mul hg).norm.pow_const 2).aestronglyMeasurable
    (Eventually.of_forall fun t => by
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbp t) 2)

/-! ## §C (P2) The product rule, bounded factor outside -/

/-- `T_{g · f_n} = T_{g f} ∘ E(A_n)`: the truncated product is the full product cut down
by the sublevel projection, since `f_n = 1_{A_n} f`. -/
theorem offDiagOpB_mul_symTrunc (E : BorelPVM H) (f g : ℝ → ℂ) {Cp Cn : ℝ}
    (hf : Measurable f)
    (hmp : Measurable fun t => g t * f t) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) (n : ℕ)
    (hmn : Measurable fun t => g t * symTrunc f n t)
    (hbn : ∀ t, ‖g t * symTrunc f n t‖ ≤ Cn) :
    offDiagOpB E (fun t => g t * symTrunc f n t) hmn hbn
      = (offDiagOpB E (fun t => g t * f t) hmp hbp).comp
          (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm := by
  have hCp : 0 ≤ Cp := (norm_nonneg _).trans (hbp 0)
  have hS := symBddSet_measurable hf n
  rw [offDiagOpB_proj_right_of E (fun t => g t * f t) hmp hbp hS
    (indicator_mul_measurable hS hmp) (indicator_mul_bound hCp hbp)]
  refine offDiagOpB_congr E (funext fun t => ?_) _ _ _ _
  rw [symTrunc_eq_indicator_mul]
  ring

/-- **(P2) Product rule, bounded factor outside:** for `x ∈ D_f`, `g` bounded and `g f`
bounded, `T_g ((∫ f dE) x) = T_{g f} x`. Both sides are limits along the truncations:
`T_g (T_{f_n} x) = T_{g f_n} x = T_{g f} (E(A_n) x)`, and `E(A_n) x → x`. -/
theorem offDiagOpB_unbOpB (E : BorelPVM H) (f g : ℝ → ℂ) {Cg Cp : ℝ}
    (hf : Measurable f) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable fun t => g t * f t) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp)
    {x : H} (hx : x ∈ unbDomainB E f) :
    offDiagOpB E g hg hgb (unbOpB E f hf x)
      = offDiagOpB E (fun t => g t * f t) hmp hbp x := by
  have hCg : 0 ≤ Cg := (norm_nonneg _).trans (hgb 0)
  have hL : Tendsto (fun n : ℕ => offDiagOpB E g hg hgb
      (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x))
      atTop (nhds (offDiagOpB E g hg hgb (unbOpB E f hf x))) :=
    ((offDiagOpB E g hg hgb).continuous.tendsto _).comp (tendsto_unbOpB E f hf hx)
  refine tendsto_nhds_unique hL ?_
  have hterm : ∀ n : ℕ, offDiagOpB E g hg hgb
      (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x)
      = offDiagOpB E (fun t => g t * f t) hmp hbp
          ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm x) := by
    intro n
    have hmn : Measurable fun t => symTrunc f n t * g t := (symTrunc_measurable hf n).mul hg
    have hbn : ∀ t, ‖symTrunc f n t * g t‖ ≤ (n : ℝ) * Cg :=
      mul_bound_of_le (Nat.cast_nonneg n) (symTrunc_norm_le f n) hgb
    have hmul := offDiagOpB_mul E g (symTrunc f n) hg hgb (symTrunc_measurable hf n)
      (symTrunc_norm_le f n) hmn hbn
    have h1 := congrArg (fun L : H →L[ℂ] H => L x) hmul
    simp only [ContinuousLinearMap.comp_apply] at h1
    rw [h1]
    have hmn' : Measurable fun t => g t * symTrunc f n t := hg.mul (symTrunc_measurable hf n)
    have hbn' : ∀ t, ‖g t * symTrunc f n t‖ ≤ Cg * n :=
      mul_bound_of_le hCg hgb (symTrunc_norm_le f n)
    rw [offDiagOpB_congr E (funext fun t => mul_comm (symTrunc f n t) (g t)) hmn hbn hmn' hbn',
      offDiagOpB_mul_symTrunc E f g hf hmp hbp n hmn' hbn']
    rfl
  simp only [hterm]
  exact ((offDiagOpB E (fun t => g t * f t) hmp hbp).continuous.tendsto _).comp
    (tendsto_proj_of_monotone_univB E (symBddSet_measurable hf) (symBddSet_monotone f)
      (symBddSet_iUnion f) x)

/-! ## §D (P3) The product rule, bounded factor inside -/

/-- **(P3) Product rule, bounded factor inside:** for `g` bounded and `f g` bounded,
`(∫ f dE) (T_g y) = T_{f g} y` (with `T_g y ∈ D_f` by `mem_unbDomainB_offDiagOpB`).
Along the truncations `T_{f_n} (T_g y) = T_{g f_n} y = T_{f g} (E(A_n) y) → T_{f g} y`. -/
theorem unbOpB_offDiagOpB (E : BorelPVM H) (f g : ℝ → ℂ) {Cg Cp : ℝ}
    (hf : Measurable f) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable fun t => f t * g t) (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) (y : H) :
    unbOpB E f hf (offDiagOpB E g hg hgb y)
      = offDiagOpB E (fun t => f t * g t) hmp hbp y := by
  have hCg : 0 ≤ Cg := (norm_nonneg _).trans (hgb 0)
  have hmem : offDiagOpB E g hg hgb y ∈ unbDomainB E f :=
    mem_unbDomainB_offDiagOpB E f g hf hg hgb hbp y
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf hmem) ?_
  have hmp' : Measurable fun t => g t * f t := hg.mul hf
  have hbp' : ∀ t, ‖g t * f t‖ ≤ Cp := fun t => by rw [mul_comm]; exact hbp t
  have hterm : ∀ n : ℕ,
      offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (offDiagOpB E g hg hgb y)
      = offDiagOpB E (fun t => f t * g t) hmp hbp
          ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm y) := by
    intro n
    have hmn : Measurable fun t => g t * symTrunc f n t := hg.mul (symTrunc_measurable hf n)
    have hbn : ∀ t, ‖g t * symTrunc f n t‖ ≤ Cg * n :=
      mul_bound_of_le hCg hgb (symTrunc_norm_le f n)
    have hmul := offDiagOpB_mul E (symTrunc f n) g (symTrunc_measurable hf n)
      (symTrunc_norm_le f n) hg hgb hmn hbn
    have h1 := congrArg (fun L : H →L[ℂ] H => L y) hmul
    simp only [ContinuousLinearMap.comp_apply] at h1
    rw [h1, offDiagOpB_mul_symTrunc E f g hf hmp' hbp' n hmn hbn,
      offDiagOpB_congr E (funext fun t => mul_comm (g t) (f t)) hmp' hbp' hmp hbp]
    rfl
  simp only [hterm]
  exact ((offDiagOpB E (fun t => f t * g t) hmp hbp).continuous.tendsto _).comp
    (tendsto_proj_of_monotone_univB E (symBddSet_measurable hf) (symBddSet_monotone f)
      (symBddSet_iUnion f) y)

/-! ## §E The band-inverse symbol -/

/-- **The resolvent symbol at a real `l`, cut off on the band `B = (l − ε, l + ε)`:**
`(t − l)⁻¹` off the band and `0` on it. -/
noncomputable def bandInvSym (l ε : ℝ) : ℝ → ℂ :=
  (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun t => ((t : ℂ) - (l : ℂ))⁻¹)

theorem bandInvSym_measurable (l ε : ℝ) : Measurable (bandInvSym l ε) :=
  Measurable.indicator ((Complex.measurable_ofReal.sub measurable_const).inv)
    measurableSet_Ioo.compl

/-- Off the band `|t − l| ≥ ε`, so the symbol is bounded by `ε⁻¹`. -/
theorem bandInvSym_norm_le (l ε : ℝ) (hε : 0 < ε) (t : ℝ) : ‖bandInvSym l ε t‖ ≤ ε⁻¹ := by
  unfold bandInvSym
  by_cases ht : t ∈ (Set.Ioo (l - ε) (l + ε))ᶜ
  · rw [Set.indicator_of_mem ht, norm_inv]
    have hsub : ((t : ℂ) - (l : ℂ)) = ((t - l : ℝ) : ℂ) := by push_cast; ring
    rw [hsub, Complex.norm_real, Real.norm_eq_abs]
    have hε' : ε ≤ |t - l| := by
      simp only [Set.mem_compl_iff, Set.mem_Ioo, not_and_or, not_lt] at ht
      rcases ht with h | h
      · rw [abs_of_nonpos (by linarith)]; linarith
      · rw [abs_of_nonneg (by linarith)]; linarith
    exact inv_anti₀ hε hε'
  · rw [Set.indicator_of_notMem ht, norm_zero]; positivity

/-- **The symbol identity `(t − l) · g(t) = 1_{Bᶜ}(t)`.** -/
theorem sub_mul_bandInvSym (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    ((t : ℂ) - (l : ℂ)) * bandInvSym l ε t
      = (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t := by
  unfold bandInvSym
  by_cases ht : t ∈ (Set.Ioo (l - ε) (l + ε))ᶜ
  · rw [Set.indicator_of_mem ht, Set.indicator_of_mem ht]
    have hne : ((t : ℂ) - (l : ℂ)) ≠ 0 := by
      intro h
      have htl : t = l := by exact_mod_cast sub_eq_zero.mp h
      simp only [Set.mem_compl_iff, Set.mem_Ioo, not_and_or, not_lt] at ht
      rcases ht with h' | h' <;> linarith
    exact mul_inv_cancel₀ hne
  · rw [Set.indicator_of_notMem ht, Set.indicator_of_notMem ht, mul_zero]

/-- `g · λ = 1_{Bᶜ} + l · g`, since `t = (t − l) + l`. -/
theorem bandInvSym_mul_idℂ (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    bandInvSym l ε t * idℂ t
      = (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t
        + (l : ℂ) • bandInvSym l ε t := by
  rw [← sub_mul_bandInvSym l ε hε t, smul_eq_mul]
  simp only [idℂ]
  ring

/-- `‖g · λ‖ ≤ 1 + |l| ε⁻¹`. -/
theorem bandInvSym_mul_idℂ_norm_le (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    ‖bandInvSym l ε t * idℂ t‖ ≤ 1 + |l| * ε⁻¹ := by
  rw [bandInvSym_mul_idℂ l ε hε t]
  refine (norm_add_le _ _).trans ?_
  have h1 : ‖(Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 :=
    indicatorB_one_bdd _ t
  have h2 : ‖(l : ℂ) • bandInvSym l ε t‖ ≤ |l| * ε⁻¹ := by
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (bandInvSym_norm_le l ε hε t) (abs_nonneg l)
  linarith

/-- The symbol `l • g` is measurable. -/
theorem bandInvSym_smul_measurable (l ε : ℝ) :
    Measurable fun t => (l : ℂ) • bandInvSym l ε t :=
  (bandInvSym_measurable l ε).const_smul (l : ℂ)

/-- `‖l • g‖ ≤ |l| ε⁻¹`. -/
theorem bandInvSym_smul_norm_le (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    ‖(l : ℂ) • bandInvSym l ε t‖ ≤ |l| * ε⁻¹ := by
  rw [norm_smul, Complex.norm_real, Real.norm_eq_abs]
  exact mul_le_mul_of_nonneg_left (bandInvSym_norm_le l ε hε t) (abs_nonneg l)

/-- **The operator identity `T_{g λ} = E(Bᶜ) + l • T_g`**, from the symbol identity
`g λ = 1_{Bᶜ} + l g` and additivity, the indicator law and homogeneity of the calculus. -/
theorem offDiagOpB_bandInvSym_mul_idℂ (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε) :
    offDiagOpB E (fun t => bandInvSym l ε t * idℂ t)
        ((bandInvSym_measurable l ε).mul idℂ_measurable) (bandInvSym_mul_idℂ_norm_le l ε hε)
      = (E.proj (Set.Ioo (l - ε) (l + ε))ᶜ measurableSet_Ioo.compl).toClm
        + (l : ℂ) • offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε)
            (bandInvSym_norm_le l ε hε) := by
  have hms : Measurable fun t => (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t
      + (l : ℂ) • bandInvSym l ε t :=
    (indicatorB_one_measurable measurableSet_Ioo.compl).add (bandInvSym_smul_measurable l ε)
  have hbs : ∀ t, ‖(Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t
      + (l : ℂ) • bandInvSym l ε t‖ ≤ 1 + |l| * ε⁻¹ := fun t => by
    rw [← bandInvSym_mul_idℂ l ε hε t]
    exact bandInvSym_mul_idℂ_norm_le l ε hε t
  rw [offDiagOpB_congr E (funext fun t => bandInvSym_mul_idℂ l ε hε t) _ _ hms hbs,
    offDiagOpB_add E _ _ (indicatorB_one_measurable measurableSet_Ioo.compl)
      (indicatorB_one_bdd _) (bandInvSym_smul_measurable l ε) (bandInvSym_smul_norm_le l ε hε)
      hms hbs,
    offDiagOpB_indicator E measurableSet_Ioo.compl,
    offDiagOpB_const_smul E (l : ℂ) (bandInvSym l ε) (bandInvSym_measurable l ε)
      (bandInvSym_norm_le l ε hε)]

/-- `E(Bᶜ) y = y` when `E(B) = 0`. -/
theorem proj_compl_apply_of_proj_eq_zero (E : BorelPVM H) {B : Set ℝ} (hB : MeasurableSet B)
    (h0 : E.proj B hB = OrthogonalProjection.zero) (y : H) :
    (E.proj Bᶜ hB.compl).toClm y = y := by
  rw [proj_compl E hB y, h0]
  simp [OrthogonalProjection.zero]

/-- `R y ∈ D(∫ λ dE)`. -/
theorem mem_unbDomainB_bandInvSym (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε) (y : H) :
    offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε) y
      ∈ unbDomainB E idℂ :=
  mem_unbDomainB_offDiagOpB E idℂ (bandInvSym l ε) idℂ_measurable (bandInvSym_measurable l ε)
    (bandInvSym_norm_le l ε hε)
    (fun t => by rw [mul_comm]; exact bandInvSym_mul_idℂ_norm_le l ε hε t) y

/-- **Left inverse:** `R ((∫ λ dE − l) x) = x` for `x ∈ D(∫ λ dE)`, when `E(B) = 0`.
By (P2), `R (∫ λ dE) x = T_{g λ} x = E(Bᶜ) x + l R x`. -/
theorem bandInv_left_inverse (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero)
    {x : H} (hx : x ∈ unbDomainB E idℂ) :
    offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
        (unbOpB E idℂ idℂ_measurable x - (l : ℂ) • x) = x := by
  rw [map_sub, map_smul,
    offDiagOpB_unbOpB E idℂ (bandInvSym l ε) idℂ_measurable (bandInvSym_measurable l ε)
      (bandInvSym_norm_le l ε hε) ((bandInvSym_measurable l ε).mul idℂ_measurable)
      (bandInvSym_mul_idℂ_norm_le l ε hε) hx,
    offDiagOpB_bandInvSym_mul_idℂ E l ε hε]
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply]
  rw [add_sub_cancel_right]
  exact proj_compl_apply_of_proj_eq_zero E measurableSet_Ioo h0 x

/-- **Right inverse:** `(∫ λ dE − l) (R y) = y`, when `E(B) = 0`.
By (P3), `(∫ λ dE) (R y) = T_{λ g} y = E(Bᶜ) y + l R y`. -/
theorem bandInv_right_inverse (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero)
    (y : H) :
    unbOpB E idℂ idℂ_measurable
        (offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε) y)
      - (l : ℂ) • offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε)
          (bandInvSym_norm_le l ε hε) y = y := by
  rw [unbOpB_offDiagOpB E idℂ (bandInvSym l ε) idℂ_measurable (bandInvSym_measurable l ε)
      (bandInvSym_norm_le l ε hε) (idℂ_measurable.mul (bandInvSym_measurable l ε))
      (fun t => by rw [mul_comm]; exact bandInvSym_mul_idℂ_norm_le l ε hε t) y,
    offDiagOpB_congr E (funext fun t => mul_comm (idℂ t) (bandInvSym l ε t)) _ _
      ((bandInvSym_measurable l ε).mul idℂ_measurable) (bandInvSym_mul_idℂ_norm_le l ε hε),
    offDiagOpB_bandInvSym_mul_idℂ E l ε hε]
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply]
  rw [add_sub_cancel_right]
  exact proj_compl_apply_of_proj_eq_zero E measurableSet_Ioo h0 y

/-! ## §F (P4) The headline: a zero band puts `l` in the resolvent set -/

/-- **`σ(∫ λ dE) ⊆ supp E`, at Borel grade.** If the spectral projection of the band
`(l − ε, l + ε)` is zero, then `l` lies in the resolvent set of `∫ λ dE`: the bounded
operator `R = ∫ g dE` (`bandInvSym`) is a two-sided inverse of `∫ λ dE − l` on the domain
(`bandInv_left_inverse`, `bandInv_right_inverse`), which is exactly the definition of
`resolventSet`. The converse of `exists_band_proj_zero_of_mem_resolventSet` (s913 §10). -/
theorem mem_resolventSet_of_proj_Ioo_eq_zero (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  set T := unbOperatorB E idℂ idℂ_measurable with hT
  set R := offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
    with hR
  have hleft : ∀ x : T.domain, R (T.shiftByScalar (l : ℂ) x) = (x : H) := by
    intro x
    show R (unbOpB E idℂ idℂ_measurable (x : H) - (l : ℂ) • (x : H)) = (x : H)
    exact bandInv_left_inverse E l ε hε h0 x.2
  have hmem : ∀ y : H, R y ∈ T.domain := fun y => mem_unbDomainB_bandInvSym E l ε hε y
  have hright : ∀ y : H, T.shiftByScalar (l : ℂ) ⟨R y, hmem y⟩ = y := by
    intro y
    show unbOpB E idℂ idℂ_measurable (R y) - (l : ℂ) • R y = y
    exact bandInv_right_inverse E l ε hε h0 y
  rw [UnboundedOperator.resolventSet, Set.mem_setOf_eq]
  refine ⟨⟨fun x₁ x₂ h => ?_, fun y => ⟨⟨R y, hmem y⟩, hright y⟩⟩,
    R, fun y => ⟨⟨R y, hmem y⟩, hright y, rfl⟩⟩
  apply Subtype.ext
  calc (x₁ : H) = R (T.shiftByScalar (l : ℂ) x₁) := (hleft x₁).symm
    _ = R (T.shiftByScalar (l : ℂ) x₂) := by rw [h]
    _ = (x₂ : H) := hleft x₂

end BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## §G (P5) The two support predicates are theorems of their structures -/

/-- **Every Borel spectral measure supports the spectrum:** a real spectral point `l` of
`T` has nonzero spectral projection on every band `(l − ε, l + ε)`. Contrapositive of
`BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` after `T = ∫ λ dE`
(`eq_unbOperatorB_of_representsBW`). -/
theorem spectralMeasureB_supportsSpectrumB {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) : SpectralMeasureSupportsSpectrumB E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm E.represents
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm l ε hε h0
  rw [← hT] at hres
  have hl' : ((l : ℝ) : ℂ) ∉ T.resolventSet := hl
  exact hl' hres

/-- **Every legacy `SpectralMeasure` supports the spectrum.** The all-sets projection of
the band IS the Borel projection of the restriction (`toBorelPVM_proj` is `rfl`), and
`T = ∫ λ dE_B` by `eq_unbOperatorB_of_spectralMeasure`. -/
theorem spectralMeasure_supportsSpectrum {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : SpectralMeasureSupportsSpectrum E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  have hl' : ((l : ℝ) : ℂ) ∉ T.resolventSet := hl
  exact hl' hres

/-! ## Inline checks -/

/-- The two halves together: for a Borel PVM, a real `l` is in the spectrum of `∫ λ dE`
iff every band around it carries spectral mass. -/
example (E : BorelPVM H) (l : ℝ) :
    ((l : ℝ) : ℂ) ∈ (BorelPVM.unbOperatorB E idℂ idℂ_measurable).spectrum
      ↔ ∀ ε : ℝ, 0 < ε →
        E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero := by
  constructor
  · intro hl ε hε h0
    exact hl (BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E l ε hε h0)
  · intro h hres
    obtain ⟨δ, hδ, hz⟩ := BorelPVM.exists_band_proj_zero_of_mem_resolventSet E l hres
    exact h δ hδ hz

#print axioms BorelPVM.scalarPVMMeasureB_offDiagOpB
#print axioms BorelPVM.mem_unbDomainB_offDiagOpB
#print axioms BorelPVM.offDiagOpB_unbOpB
#print axioms BorelPVM.unbOpB_offDiagOpB
#print axioms BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero
#print axioms spectralMeasureB_supportsSpectrumB
#print axioms spectralMeasure_supportsSpectrum

end PhysProof

/-! ## SKEPTIC PROBE A — S2 non-vacuity on `N_max`, S3 statement checks, S4 kernel refutations
Appended verbatim after the deliverable (which ends with `end PhysProof`). -/

namespace PhysProof

section S3
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

#check @BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero
#check @spectralMeasureB_supportsSpectrumB
#check @spectralMeasure_supportsSpectrum
#print SpectralMeasureSupportsSpectrum
#print SpectralMeasureSupportsSpectrumB
#print UnboundedOperator.resolventSet

/-- S3: the legacy P5 conclusion IS the literal `ItFromBitBridge` predicate (definitional). -/
example {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) :
    SpectralMeasureSupportsSpectrum E ↔
      ∀ l : ℝ, (↑l : ℂ) ∈ T.spectrum → ∀ ε : ℝ, 0 < ε →
        E.pvm.proj (Set.Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero := Iff.rfl

/-- S3: the Borel P5 conclusion IS the literal `ItFromBitBridge` predicate (definitional). -/
example {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasureB T hsa) :
    SpectralMeasureSupportsSpectrumB E ↔
      ∀ l : ℝ, (↑l : ℂ) ∈ T.spectrum → ∀ ε : ℝ, 0 < ε →
        E.pvm.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero :=
  Iff.rfl

/-- S3: P4's conclusion unfolds to bijectivity of `∫λdE − l` on its domain + a bounded inverse. -/
example (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    Function.Bijective ((BorelPVM.unbOperatorB E idℂ idℂ_measurable).shiftByScalar (l : ℂ)) ∧
      ∃ R : H →L[ℂ] H, ∀ y : H, ∃ x : (BorelPVM.unbOperatorB E idℂ idℂ_measurable).domain,
        (BorelPVM.unbOperatorB E idℂ idℂ_measurable).shiftByScalar (l : ℂ) x = y ∧ R y = (x : H) :=
  BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E l ε hε h0

end S3

section S2
open UnboundedOperator

/-- `1 ∈ σ(N_max)`, as a real cast (from `numberOperatorMax_spectrum_eq`, s600 arc). -/
theorem skeptic_one_mem_spectrum_numberOperatorMax :
    ((1 : ℝ) : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq, Complex.ofReal_one]
  exact ⟨1, by norm_num⟩

/-- **S2 headline (legacy grade):** for the number operator on ℓ², via the deliverable's P5,
the spectral projection of `(1 − ε, 1 + ε)` is nonzero for every `ε > 0`. -/
theorem skeptic_numberOperatorMax_band_at_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)).pvm.proj
      (Set.Ioo (1 - ε) (1 + ε)) ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum (T := numberOperatorMax)
    (diagOpMaxSpectralMeasure _ _) 1 skeptic_one_mem_spectrum_numberOperatorMax ε hε

/-- `N_max` has no spectrum in `(0, 1)` (copied from retire_05). -/
theorem skeptic_Ioo01_notMem_spectrum :
    ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) 1 → (↑r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro r hr hz
  rcases numberOperatorMax_spectrum_gap hz with h | ⟨_, h⟩
  · have : r = 0 := by exact_mod_cast h
    linarith [hr.1]
  · rw [Complex.ofReal_re] at h
    linarith [hr.2]

/-- Contrast: at `l = 1/2 ∉ σ(N_max)` the band `(1/4, 3/4)` has projection ZERO (retired s913
theorem). So the S2 fact is a property of spectral points, not of every band. -/
theorem skeptic_numberOperatorMax_band_at_half_eq_zero :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)).pvm.proj
      (Set.Ioo ((1 : ℝ) / 2 - 1 / 4) (1 / 2 + 1 / 4)) = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) (diagOpMaxSpectralMeasure _ _) 0 1 one_pos
    skeptic_Ioo01_notMem_spectrum _ (fun x hx => ⟨by linarith [hx.1], by linarith [hx.2]⟩)

instance skepticNontrivialDiagH : Nontrivial DiagH :=
  ⟨⟨stdHilbertBasis 0, 0, stdHilbertBasis.orthonormal.ne_zero 0⟩⟩

/-- **S2 at Borel grade:** the canonical Borel spectral measure of `N_max` (a construction since
s781) has nonzero projection on every band around `1`, via the deliverable's Borel P5. -/
theorem skeptic_numberOperatorMax_canonicalB_band_at_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (canonicalSpectralMeasureB numberOperatorMax numberOperatorMax_isSelfAdjoint).pvm.proj
      (Set.Ioo (1 - ε) (1 + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero :=
  spectralMeasureB_supportsSpectrumB
    (canonicalSpectralMeasureB numberOperatorMax numberOperatorMax_isSelfAdjoint) 1
    skeptic_one_mem_spectrum_numberOperatorMax ε hε

end S2

section S4
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Mutant M1 of `SpectralMeasureSupportsSpectrum`: positivity of `ε` dropped. -/
def SkepticMutantM1 {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Prop :=
  ∀ l : ℝ, (↑l : ℂ) ∈ T.spectrum → ∀ ε : ℝ,
    E.pvm.proj (Set.Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

/-- Mutant M2 of `SpectralMeasureSupportsSpectrum`: spectral membership of `l` dropped. -/
def SkepticMutantM2 {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Prop :=
  ∀ l : ℝ, ∀ ε : ℝ, 0 < ε →
    E.pvm.proj (Set.Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

/-- **Kernel refutation of M1** at `N_max`, `l = 1`, `ε = 0`: the band `(1, 1)` is empty. -/
theorem skeptic_mutantM1_refuted :
    ¬ SkepticMutantM1
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)) := by
  intro h
  have h1 := h 1 skeptic_one_mem_spectrum_numberOperatorMax 0
  apply h1
  rw [sub_zero, add_zero, Set.Ioo_self]
  exact (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
    (diagOpMax_isSelfAdjoint_direct _)).pvm.proj_empty

/-- **Kernel refutation of M2** at `N_max`, `l = 1/2 ∉ σ`, `ε = 1/4`. -/
theorem skeptic_mutantM2_refuted :
    ¬ SkepticMutantM2
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)) := by
  intro h
  exact h (1 / 2) (1 / 4) (by norm_num) skeptic_numberOperatorMax_band_at_half_eq_zero

/-- **Kernel refutation of the `hε`-dropped P4**: with `ε = 0` the band is empty, the
hypothesis is free, and the conclusion would put `1 ∈ ρ(N_max)`. -/
theorem skeptic_P4_no_hε_refuted :
    ¬ ∀ (E : BorelPVM DiagH) (l ε : ℝ),
        E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero →
        ((l : ℝ) : ℂ) ∈ (BorelPVM.unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  intro h
  set E := diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)
    with hE
  have hT : numberOperatorMax = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure numberOperatorMax (diagOpMax_isSelfAdjoint_direct _) E
  have h0 : E.pvm.toBorelPVM.proj (Set.Ioo ((1 : ℝ) - 0) (1 + 0)) measurableSet_Ioo
      = OrthogonalProjection.zero := by
    rw [E.pvm.toBorelPVM.proj_congr (by simp : Set.Ioo ((1 : ℝ) - 0) (1 + 0) = ∅) _
      MeasurableSet.empty]
    exact E.pvm.toBorelPVM.proj_empty
  have hres := h E.pvm.toBorelPVM 1 0 h0
  rw [← hT] at hres
  exact skeptic_one_mem_spectrum_numberOperatorMax hres

end S4

end PhysProof

#print axioms PhysProof.skeptic_numberOperatorMax_band_at_one_ne_zero
#print axioms PhysProof.skeptic_numberOperatorMax_band_at_half_eq_zero
#print axioms PhysProof.skeptic_numberOperatorMax_canonicalB_band_at_one_ne_zero
#print axioms PhysProof.skeptic_mutantM1_refuted
#print axioms PhysProof.skeptic_mutantM2_refuted
#print axioms PhysProof.skeptic_P4_no_hε_refuted
