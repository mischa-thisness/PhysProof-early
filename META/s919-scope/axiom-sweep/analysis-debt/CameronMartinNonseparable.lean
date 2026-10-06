import PhysProof.Analysis.FunctionalIntegral.GaussianMeasure
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Probability.Distributions.Gaussian.Real

set_option autoImplicit false

/-!
# s919 axiom sweep (analysis-debt): `cameron_martin_withDensity_axiom` has set-theoretic content

The axiom quantifies over every complete real inner product space `H` with its Borel
σ-algebra, with no separability hypothesis. Characteristic functionals determine Borel
measures only on separable spaces (Mathlib's `Measure.ext_of_charFun` assumes
`SecondCountableTopology`). On a non-separable Hilbert space, a Borel probability measure
that is not concentrated on a separable subspace can have exactly the characteristic
functional and moment generating function of a Gaussian while failing Cameron–Martin.
Such a measure exists as soon as some type carries a diffuse probability measure on its
full power set (a real-valued-measurable cardinal; Banach–Ulam / Solovay), which ZFC
neither proves nor refutes (relative to a measurable cardinal).

**Kernel-checked here (hypothesis form):** the axiom's statement, at universe 0, implies
that NO type with the discrete σ-algebra carries a diffuse probability measure. So the
axiom, as stated, is not provable in Lean (unless Lean refutes measurable cardinals) and
can never be retired by a proof; the textbook theorem needs `[SecondCountableTopology H]`
(or `[SeparableSpace H]`).

Construction. `H = ℓ²(Option κ)`, `e₀ = δ_none`, `v_a = δ_none + δ_some a`.
`μ = ν.bind (a ↦ law of g • v_a, g ∼ N(0,1))`. For every `w ∈ H`, `w (some a) = 0` for
`ν`-a.e. `a` (countable support, diffuse `ν`), so `⟪w, ·⟫` has law `N(0, (w none)²)`
under `μ`: `μ` is a `GaussianMeasure` with mean `0` and covariance `x ↦ ⟪e₀, x⟫ e₀`. Every
`μ`-sample satisfies `‖x‖² = 2 ⟪e₀, x⟫²`; after translating by `C e₀ = e₀` almost none do.
So the translated measure and the Cameron–Martin reweighting disagree on that closed set.
-/

namespace S919CM

open MeasureTheory ProbabilityTheory

/-- The axiom's statement, verbatim, at universe 0. -/
def CMStatement : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (k : H),
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (PhysProof.cameronMartinDensity μ k)

open private cameron_martin_withDensity_axiom from PhysProof.Analysis.FunctionalIntegral.GaussianMeasure

/-- Exact tie to the private axiom (instantiated at universe 0). -/
example : CMStatement := fun μ k => cameron_martin_withDensity_axiom μ k

/-- And to its public wrapper. -/
example : CMStatement := fun μ k => PhysProof.cameron_martin_withDensity μ k

section Construction

variable {κ : Type}

/-- `ℓ²(Option κ)`. -/
abbrev HH (κ : Type) : Type := ↥(lp (fun _ : Option κ => ℝ) 2)

noncomputable instance instMS (κ : Type) : MeasurableSpace (HH κ) := borel _

instance instBorel (κ : Type) : BorelSpace (HH κ) := ⟨rfl⟩

variable [DecidableEq κ]

/-- Standard basis vector. -/
noncomputable def ee (i : Option κ) : HH κ := lp.single (E := fun _ : Option κ => ℝ) 2 i (1 : ℝ)

/-- `v_a = δ_none + δ_some a`. -/
noncomputable def vv (a : κ) : HH κ := ee none + ee (some a)

theorem inner_ee_left (i : Option κ) (x : HH κ) : inner ℝ (ee i) x = x i := by
  rw [ee, lp.inner_single_left, real_inner_eq_re_inner]
  simp

theorem inner_ee_self (i : Option κ) : inner ℝ (ee i : HH κ) (ee i) = 1 := by
  rw [inner_ee_left]
  simp [ee]

theorem inner_ee_ne {i j : Option κ} (h : i ≠ j) : inner ℝ (ee i : HH κ) (ee j) = 0 := by
  rw [inner_ee_left]
  simp [ee, Ne.symm h]

theorem inner_e0_ea (a : κ) : inner ℝ (ee none : HH κ) (ee (some a)) = 0 :=
  inner_ee_ne (by simp)

theorem inner_ea_e0 (a : κ) : inner ℝ (ee (some a) : HH κ) (ee none) = 0 :=
  inner_ee_ne (by simp)

theorem inner_e0_vv (a : κ) : inner ℝ (ee none : HH κ) (vv a) = 1 := by
  rw [vv, inner_add_right, inner_ee_self, inner_e0_ea, add_zero]

theorem norm_vv_sq (a : κ) : ‖(vv a : HH κ)‖ ^ 2 = 2 := by
  rw [← real_inner_self_eq_norm_sq, vv, inner_add_left, inner_add_right, inner_add_right,
    inner_ee_self, inner_ee_self, inner_e0_ea, inner_ea_e0]
  norm_num

theorem inner_vv_right (w : HH κ) (a : κ) : inner ℝ w (vv a) = w none + w (some a) := by
  rw [real_inner_comm, vv, inner_add_left, inner_ee_left, inner_ee_left]

theorem continuous_smul_vv (a : κ) : Continuous (fun g : ℝ => g • (vv a : HH κ)) :=
  continuous_id.smul continuous_const

theorem measurable_smul_vv (a : κ) : Measurable (fun g : ℝ => g • (vv a : HH κ)) :=
  (continuous_smul_vv a).measurable

theorem measurable_inner_left (w : HH κ) : Measurable (fun x : HH κ => inner ℝ w x) :=
  (continuous_const.inner continuous_id).measurable

/-- The kernel `a ↦ law of g • v_a`, `g ∼ N(0,1)`. -/
noncomputable def KK (a : κ) : Measure (HH κ) :=
  (gaussianReal 0 1).map (fun g : ℝ => g • vv a)

instance (a : κ) : IsProbabilityMeasure (KK a) :=
  Measure.isProbabilityMeasure_map (measurable_smul_vv a).aemeasurable

variable [MeasurableSpace κ] [DiscreteMeasurableSpace κ]

/-- The pathological "Gaussian". -/
noncomputable def muK (ν : Measure κ) : Measure (HH κ) := ν.bind KK

theorem muK_apply (ν : Measure κ) {S : Set (HH κ)} (hS : MeasurableSet S) :
    muK ν S = ∫⁻ a, KK a S ∂ν :=
  Measure.bind_apply hS (Measurable.of_discrete (f := (KK : κ → Measure (HH κ)))).aemeasurable

instance (ν : Measure κ) [IsProbabilityMeasure ν] : IsProbabilityMeasure (muK ν) := by
  constructor
  rw [muK_apply ν MeasurableSet.univ]
  simp

/-- Countable support: for `ν`-a.e. `a`, `w (some a) = 0`. -/
theorem ae_coeff_zero (ν : Measure κ) [NoAtoms ν] (w : HH κ) : ∀ᵐ a ∂ν, w (some a) = 0 := by
  have hsum : Summable (fun i => ‖w i‖ ^ (2 : ENNReal).toReal) :=
    (lp.memℓp w).summable (by norm_num)
  have hc : (Function.support (fun i => ‖w i‖ ^ (2 : ENNReal).toReal)).Countable :=
    hsum.countable_support
  have hc' : {a : κ | w (some a) ≠ 0}.Countable := by
    refine (hc.preimage (Option.some_injective κ)).mono ?_
    intro a ha
    simp only [Set.mem_setOf_eq] at ha
    simp only [Set.mem_preimage, Function.mem_support]
    have : ‖w (some a)‖ ≠ 0 := norm_ne_zero_iff.mpr ha
    exact fun h0 => this (by
      have h2 : (2 : ENNReal).toReal = 2 := by norm_num
      rw [h2] at h0
      exact pow_eq_zero_iff (n := 2) (by norm_num) |>.mp (by exact_mod_cast h0))
  rw [ae_iff]
  simpa using hc'.measure_zero ν

/-- Each linear functional `⟪w, ·⟫` is `N(0, (w none)²)` under `muK ν`. -/
theorem map_inner_muK (ν : Measure κ) [IsProbabilityMeasure ν] [NoAtoms ν] (w : HH κ) :
    (muK ν).map (fun x => inner ℝ w x) = gaussianReal 0 ⟨(w none) ^ 2, sq_nonneg _⟩ := by
  ext S hS
  rw [Measure.map_apply (measurable_inner_left w) hS,
    muK_apply ν (measurable_inner_left w hS)]
  have hae : ∀ᵐ a ∂ν, KK a ((fun x => inner ℝ w x) ⁻¹' S)
      = gaussianReal 0 ⟨(w none) ^ 2, sq_nonneg _⟩ S := by
    filter_upwards [ae_coeff_zero ν w] with a ha
    rw [← Measure.map_apply (measurable_inner_left w) hS, KK,
      Measure.map_map (measurable_inner_left w) (measurable_smul_vv a)]
    have hfun : ((fun x => inner ℝ w x) ∘ fun g : ℝ => g • (vv a : HH κ))
        = fun g => g * (w none) := by
      funext g
      simp only [Function.comp, inner_smul_right, inner_vv_right, ha, add_zero]
    rw [hfun, gaussianReal_map_mul_const, mul_zero, mul_one]
    rfl
  rw [lintegral_congr_ae hae, lintegral_const, measure_univ, mul_one]

/-- The covariance: rank-one projection onto `e₀`. -/
noncomputable def CC : HH κ →L[ℝ] HH κ := (innerSL ℝ (ee none : HH κ)).smulRight (ee none)

theorem CC_apply (x : HH κ) : CC x = x none • (ee none : HH κ) := by
  simp [CC, inner_ee_left]

theorem inner_CC (x : HH κ) : inner ℝ x (CC x) = (x none) ^ 2 := by
  rw [CC_apply, inner_smul_right, real_inner_comm, inner_ee_left]
  ring

/-- `muK ν` is a `GaussianMeasure` (mean 0, covariance `CC`). -/
noncomputable def gaussK (ν : Measure κ) [IsProbabilityMeasure ν] [NoAtoms ν] :
    PhysProof.GaussianMeasure (HH κ) where
  mean := 0
  covariance := CC
  covariance_pos := fun x => by rw [inner_CC]; positivity
  covariance_symm := fun x y => by
    rw [CC_apply, CC_apply, inner_smul_right, inner_smul_left, real_inner_comm (ee none) x,
      inner_ee_left, inner_ee_left]
    simp [mul_comm]
  measure := muK ν
  isProbability := inferInstance
  charFunction := by
    intro ξ
    have hmap := map_inner_muK ν ξ
    have hφ : AEMeasurable (fun x : HH κ => inner ℝ ξ x) (muK ν) :=
      (measurable_inner_left ξ).aemeasurable
    have hf : AEStronglyMeasurable (fun t : ℝ => Complex.exp ((t : ℂ) * Complex.I))
        ((muK ν).map (fun x => inner ℝ ξ x)) :=
      (by fun_prop : Continuous fun t : ℝ => Complex.exp ((t : ℂ) * Complex.I)).aestronglyMeasurable
    have h1 := integral_map hφ hf
    rw [hmap] at h1
    rw [charFun_apply]
    have h2 : (fun x : HH κ => Complex.exp ((inner ℝ x ξ : ℂ) * Complex.I))
        = fun x => Complex.exp ((inner ℝ ξ x : ℂ) * Complex.I) := by
      funext x; rw [real_inner_comm]
    rw [h2, ← h1]
    have hcf := charFun_gaussianReal (μ := 0) (v := ⟨(ξ none) ^ 2, sq_nonneg _⟩) 1
    rw [charFun_apply_real] at hcf
    simp only [Complex.ofReal_one, one_mul] at hcf
    rw [hcf, inner_CC]
    simp
    rw [← Complex.ofReal_pow]
    rfl
  mgf := by
    intro k
    have hmap := map_inner_muK ν k
    have hint : Integrable (fun t : ℝ => Real.exp t) (gaussianReal 0 ⟨(k none) ^ 2, sq_nonneg _⟩) := by
      simpa using integrable_exp_mul_gaussianReal (μ := 0) (v := ⟨(k none) ^ 2, sq_nonneg _⟩) 1
    have hφ : AEMeasurable (fun x : HH κ => inner ℝ k x) (muK ν) :=
      (measurable_inner_left k).aemeasurable
    refine ⟨?_, ?_⟩
    · rw [← hmap] at hint
      exact (integrable_map_measure Real.continuous_exp.aestronglyMeasurable hφ).mp hint
    · have h1 := integral_map hφ
        (Real.continuous_exp.aestronglyMeasurable (μ := (muK ν).map (fun x => inner ℝ k x)))
      rw [hmap] at h1
      rw [← h1]
      have hm := congrFun (mgf_id_gaussianReal (μ := 0) (v := ⟨(k none) ^ 2, sq_nonneg _⟩)) 1
      simp only [mgf, id, one_mul] at hm
      rw [hm, inner_CC]
      simp only [inner_zero_right]
      ring_nf
      rfl

/-- The closed set `‖x‖² = 2 ⟪e₀, x⟫²`. -/
def TT : Set (HH κ) := {x | ‖x‖ ^ 2 = 2 * (inner ℝ (ee none : HH κ) x) ^ 2}

theorem measurableSet_TT : MeasurableSet (TT : Set (HH κ)) := by
  refine (isClosed_eq (continuous_norm.pow 2)
    (continuous_const.mul ((continuous_const.inner continuous_id).pow 2))).measurableSet

theorem smul_vv_mem_TT (a : κ) (g : ℝ) : g • (vv a : HH κ) ∈ (TT : Set (HH κ)) := by
  simp only [TT, Set.mem_setOf_eq, norm_smul, mul_pow, norm_vv_sq, inner_smul_right, inner_e0_vv,
    Real.norm_eq_abs, sq_abs]
  ring

theorem translate_mem_TT_iff (a : κ) (g : ℝ) :
    g • (vv a : HH κ) + ee none ∈ (TT : Set (HH κ)) ↔ g = -1 / 2 := by
  have hn : ‖g • (vv a : HH κ) + ee none‖ ^ 2 = (g + 1) ^ 2 + g ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [vv, smul_add, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right,
      inner_ee_self, inner_e0_ea, inner_ea_e0, conj_trivial]
    ring
  have hi : inner ℝ (ee none : HH κ) (g • vv a + ee none) = g + 1 := by
    rw [inner_add_right, inner_smul_right, inner_e0_vv, inner_ee_self, mul_one]
  simp only [TT, Set.mem_setOf_eq, hn, hi]
  constructor
  · intro h; linarith
  · intro h; subst h; ring

theorem muK_TT_compl (ν : Measure κ) : muK ν (TT : Set (HH κ))ᶜ = 0 := by
  rw [muK_apply ν measurableSet_TT.compl]
  have : ∀ a, KK a (TT : Set (HH κ))ᶜ = 0 := by
    intro a
    rw [KK, Measure.map_apply (measurable_smul_vv a) measurableSet_TT.compl]
    have hempty : (fun g : ℝ => g • (vv a : HH κ)) ⁻¹' (TT : Set (HH κ))ᶜ = ∅ := by
      ext g
      simp only [Set.mem_preimage, Set.mem_compl_iff, Set.mem_empty_iff_false, iff_false, not_not]
      exact smul_vv_mem_TT a g
    rw [hempty, measure_empty]
  simp [this]

theorem map_translate_TT_compl (ν : Measure κ) [IsProbabilityMeasure ν] :
    (muK ν).map (· + (ee none : HH κ)) (TT : Set (HH κ))ᶜ = 1 := by
  have hmeas : Measurable (· + (ee none : HH κ)) := measurable_add_const _
  rw [Measure.map_apply hmeas measurableSet_TT.compl,
    muK_apply ν (hmeas measurableSet_TT.compl)]
  have : ∀ a, KK a ((· + (ee none : HH κ)) ⁻¹' (TT : Set (HH κ))ᶜ) = 1 := by
    intro a
    rw [KK, Measure.map_apply (measurable_smul_vv a) (hmeas measurableSet_TT.compl)]
    have hset : (fun g : ℝ => g • (vv a : HH κ)) ⁻¹' ((· + (ee none : HH κ)) ⁻¹' (TT : Set (HH κ))ᶜ)
        = {(-1 / 2 : ℝ)}ᶜ := by
      ext g
      simp only [Set.mem_preimage, Set.mem_compl_iff, Set.mem_singleton_iff]
      rw [translate_mem_TT_iff]
    rw [hset]
    haveI := noAtoms_gaussianReal (μ := 0) (v := 1) one_ne_zero
    rw [prob_compl_eq_one_sub (measurableSet_singleton _), measure_singleton, tsub_zero]
  rw [lintegral_congr this]
  simp

end Construction

/-- **Main result (hypothesis form).** The Cameron–Martin axiom's statement forbids every
diffuse probability measure on a discrete measurable space. -/
theorem cm_statement_forbids_diffuse_discrete_measure (hCM : CMStatement)
    (κ : Type) [MeasurableSpace κ] [DiscreteMeasurableSpace κ]
    (ν : Measure κ) [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) : False := by
  classical
  haveI : NoAtoms ν := ⟨hdiff⟩
  have h := hCM (gaussK ν) (ee none)
  have hC : (gaussK ν).covariance (ee none) = (ee none : HH κ) := by
    show CC (ee none) = ee none
    rw [CC_apply, ← inner_ee_left, inner_ee_self, one_smul]
  have hmeasure : (gaussK ν).measure = muK ν := rfl
  rw [hC, hmeasure] at h
  have h1 := map_translate_TT_compl (κ := κ) ν
  rw [h, withDensity_apply _ measurableSet_TT.compl,
    Measure.restrict_eq_zero.mpr (muK_TT_compl ν), lintegral_zero_measure] at h1
  exact zero_ne_one h1

/-- Corollary: the axiom's statement implies there is no countably additive diffuse
probability measure defined on ALL subsets of a type — e.g. no extension of a diffuse
probability to every subset of `ℝ` (the Banach–Ulam measure problem), a statement ZFC
does not prove if measurable cardinals are consistent (Solovay 1971). -/
theorem cm_statement_forbids_rvm (hCM : CMStatement) (κ : Type) :
    ¬ ∃ ν : @Measure κ ⊤, @IsProbabilityMeasure κ ⊤ ν ∧ ∀ a, ν {a} = 0 := by
  rintro ⟨ν, hν, hdiff⟩
  letI : MeasurableSpace κ := ⊤
  haveI : DiscreteMeasurableSpace κ := ⟨fun _ => trivial⟩
  exact cm_statement_forbids_diffuse_discrete_measure hCM κ ν hdiff

/-- Live form: from the axiom itself. -/
theorem live_axiom_forbids_rvm (κ : Type) :
    ¬ ∃ ν : @Measure κ ⊤, @IsProbabilityMeasure κ ⊤ ν ∧ ∀ a, ν {a} = 0 :=
  cm_statement_forbids_rvm (fun μ k => PhysProof.cameron_martin_withDensity μ k) κ

end S919CM

#print axioms S919CM.cm_statement_forbids_diffuse_discrete_measure
#print axioms S919CM.cm_statement_forbids_rvm
#print axioms S919CM.live_axiom_forbids_rvm
