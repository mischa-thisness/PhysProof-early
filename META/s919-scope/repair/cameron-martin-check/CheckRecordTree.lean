import PhysProof.Analysis.FunctionalIntegral.GaussianMeasure
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Probability.Distributions.Gaussian.Real

set_option autoImplicit false

/-!
# s919 repair record: why `cameron_martin_withDensity_axiom` now assumes separability

Session 919 added `[SecondCountableTopology H]` to `cameron_martin_withDensity_axiom`,
`cameron_martin_withDensity` and `cameron_martin`
(`PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean`). This file is the evidence,
kept outside the library: a countermodel against the PRE-s919 statements, stated over
those statements verbatim as `Prop`-valued definitions, so it refers to no axiom and
compiles identically before and after the repair lands.

It is adapted from the s919 scout probe
`META/s919-scope/axiom-sweep/analysis-debt/CameronMartinNonseparable.lean` (whose two
`example` ties and live corollary `live_axiom_forbids_rvm` quote the pre-s919 axiom and
stop elaborating once the repair lands). The construction section is copied verbatim.

The axiom quantified over every complete real inner product space `H` with its Borel
sigma-algebra. Characteristic functionals determine Borel measures only on separable
spaces (Mathlib's `Measure.ext_of_charFun` assumes `SecondCountableTopology`). On a
non-separable Hilbert space a Borel probability measure that is not concentrated on a
separable subspace can have exactly the characteristic functional and moment generating
function of a Gaussian while failing Cameron-Martin. Such a measure exists as soon as
some type carries a diffuse probability measure on its full power set (a
real-valued-measurable cardinal; Banach-Ulam, Solovay 1971), which ZFC neither proves nor
refutes (relative to a measurable cardinal).

**Kernel-checked here (hypothesis form, closure = the three kernel axioms):**

* `cm_statement_forbids_rvm`: the pre-s919 `cameron_martin_withDensity` statement implies
  that no type carries a diffuse probability measure on all of its subsets.
* `cm_ac_statement_forbids_rvm`: the same for the pre-s919 `cameron_martin` statement
  (absolute continuity only), so both theorems needed the hypothesis, not only the axiom.
* `countermodel_space_not_secondCountable`: the countermodel's space `ℓ²(Option κ)` is
  NOT second countable whenever `κ` carries a diffuse probability measure, so the s919
  hypothesis excludes exactly the countermodel and the argument does not reach the
  repaired statement.
* `cmStatement_imp_sep`: the pre-s919 statement implies the s919 one (a one-line
  specialisation, recorded so the direction of the repair is explicit; no content).

Construction. `H = ℓ²(Option κ)`, `e₀ = δ_none`, `v_a = δ_none + δ_some a`.
`μ = ν.bind (a ↦ law of g • v_a, g ∼ N(0,1))`. For every `w ∈ H`, `w (some a) = 0` for
`ν`-a.e. `a` (countable support, diffuse `ν`), so `⟪w, ·⟫` has law `N(0, (w none)²)`
under `μ`: `μ` is a `GaussianMeasure` with mean `0` and covariance `x ↦ ⟪e₀, x⟫ e₀`. Every
`μ`-sample satisfies `‖x‖² = 2 ⟪e₀, x⟫²`; after translating by `C e₀ = e₀` almost none do.
So the translated measure and the Cameron-Martin reweighting disagree on that closed set,
and the translate is not even absolutely continuous with respect to `μ`.
-/

namespace S919CM

open MeasureTheory ProbabilityTheory

/-- The PRE-s919 `cameron_martin_withDensity_axiom` statement, verbatim, at universe 0
(no separability hypothesis). -/
def CMStatement : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (k : H),
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (PhysProof.cameronMartinDensity μ k)

/-- The PRE-s919 `cameron_martin` statement (absolute continuity), verbatim, at universe 0. -/
def CMACStatement : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (h : H), h ∈ PhysProof.CameronMartinSpace μ →
    μ.measure.map (· + h) ≪ μ.measure

/-- The s919 (repaired) statement at universe 0: the same identity on separable `H`. -/
def CMStatementSep : Prop :=
  ∀ {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H]
    (μ : PhysProof.GaussianMeasure H) (k : H),
    μ.measure.map (· + μ.covariance k) = μ.measure.withDensity (PhysProof.cameronMartinDensity μ k)

/-- The repair only drops cases: the old statement specialises to the new one. -/
theorem cmStatement_imp_sep (hCM : CMStatement) : CMStatementSep :=
  fun μ k => hCM μ k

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

/-- **Main result (hypothesis form).** The pre-s919 Cameron-Martin statement forbids every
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

/-- Corollary: the pre-s919 statement implies there is no countably additive diffuse
probability measure defined on ALL subsets of a type (no real-valued-measurable cardinal;
e.g. no extension of a diffuse probability to every subset of `ℝ`, the Banach-Ulam
measure problem), which ZFC does not prove if measurable cardinals are consistent
(Solovay 1971). -/
theorem cm_statement_forbids_rvm (hCM : CMStatement) (κ : Type) :
    ¬ ∃ ν : @Measure κ ⊤, @IsProbabilityMeasure κ ⊤ ν ∧ ∀ a, ν {a} = 0 := by
  rintro ⟨ν, hν, hdiff⟩
  letI : MeasurableSpace κ := ⊤
  haveI : DiscreteMeasurableSpace κ := ⟨fun _ => trivial⟩
  exact cm_statement_forbids_diffuse_discrete_measure hCM κ ν hdiff

/-- The pre-s919 `cameron_martin` (absolute continuity) statement forbids every diffuse
probability measure on a discrete measurable space: in the countermodel the translate by
`C e₀ = e₀` gives the closed set `Tᶜ` mass `1`, while the original measure gives it `0`. -/
theorem cm_ac_statement_forbids_diffuse_discrete_measure (hAC : CMACStatement)
    (κ : Type) [MeasurableSpace κ] [DiscreteMeasurableSpace κ]
    (ν : Measure κ) [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) : False := by
  classical
  haveI : NoAtoms ν := ⟨hdiff⟩
  have hC : (gaussK ν).covariance (ee none) = (ee none : HH κ) := by
    show CC (ee none) = ee none
    rw [CC_apply, ← inner_ee_left, inner_ee_self, one_smul]
  have hmem : (ee none : HH κ) ∈ PhysProof.CameronMartinSpace (gaussK ν) :=
    ⟨ee none, hC⟩
  have h := hAC (gaussK ν) (ee none) hmem
  have hmeasure : (gaussK ν).measure = muK ν := rfl
  rw [hmeasure] at h
  have h1 := map_translate_TT_compl (κ := κ) ν
  rw [h (muK_TT_compl ν)] at h1
  exact zero_ne_one h1

/-- Corollary: the pre-s919 `cameron_martin` statement also implies there is no
real-valued-measurable cardinal. -/
theorem cm_ac_statement_forbids_rvm (hAC : CMACStatement) (κ : Type) :
    ¬ ∃ ν : @Measure κ ⊤, @IsProbabilityMeasure κ ⊤ ν ∧ ∀ a, ν {a} = 0 := by
  rintro ⟨ν, hν, hdiff⟩
  letI : MeasurableSpace κ := ⊤
  haveI : DiscreteMeasurableSpace κ := ⟨fun _ => trivial⟩
  exact cm_ac_statement_forbids_diffuse_discrete_measure hAC κ ν hdiff

/-- Distinct basis vectors of `ℓ²(Option κ)` are at distance `√2`, so at least `1`. -/
theorem one_le_dist_ee {κ : Type} [DecidableEq κ] {i j : Option κ} (hij : i ≠ j) :
    1 ≤ dist (ee i : HH κ) (ee j) := by
  have hsq : dist (ee i : HH κ) (ee j) ^ 2 = 2 := by
    rw [dist_eq_norm, ← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right,
      inner_sub_right, inner_ee_self, inner_ee_self, inner_ee_ne hij, inner_ee_ne (Ne.symm hij)]
    norm_num
  nlinarith [dist_nonneg (x := (ee i : HH κ)) (y := ee j)]

/-- If `ℓ²(Option κ)` is second countable then `κ` is countable: the balls of radius `1/2`
around the `e_some a` are pairwise disjoint and open. -/
theorem countable_of_secondCountable_HH (κ : Type) [SecondCountableTopology (HH κ)] :
    Countable κ := by
  classical
  refine Pairwise.countable_of_isOpen_disjoint
    (s := fun a : κ => Metric.ball (ee (some a) : HH κ) (1 / 2)) ?_
    (fun _ => Metric.isOpen_ball) (fun _ => ⟨_, Metric.mem_ball_self (by norm_num)⟩)
  intro a b hab
  have hd := one_le_dist_ee (κ := κ) (i := some a) (j := some b) (by simpa using hab)
  exact Metric.ball_disjoint_ball (by linarith)

/-- A type carrying a diffuse probability measure is uncountable. -/
theorem not_countable_of_diffuse (κ : Type) [MeasurableSpace κ] (ν : Measure κ)
    [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) : ¬ Countable κ := by
  intro hc
  haveI : NoAtoms ν := ⟨hdiff⟩
  have h0 : ν Set.univ = 0 := Set.countable_univ.measure_zero ν
  simp at h0

/-- **The s919 hypothesis excludes the countermodel.** If `κ` carries a diffuse probability
measure (as a real-valued-measurable cardinal does, on its full power set), then
`ℓ²(Option κ)` is not second countable, so the repaired statement (`CMStatementSep`) is
not reached by the countermodel. -/
theorem countermodel_space_not_secondCountable (κ : Type) [MeasurableSpace κ]
    (ν : Measure κ) [IsProbabilityMeasure ν] (hdiff : ∀ a, ν {a} = 0) :
    ¬ SecondCountableTopology (HH κ) := fun h => by
  haveI := h
  exact not_countable_of_diffuse κ ν hdiff (countable_of_secondCountable_HH κ)

end S919CM

#print axioms S919CM.cmStatement_imp_sep
#print axioms S919CM.cm_statement_forbids_diffuse_discrete_measure
#print axioms S919CM.cm_statement_forbids_rvm
#print axioms S919CM.cm_ac_statement_forbids_diffuse_discrete_measure
#print axioms S919CM.cm_ac_statement_forbids_rvm
#print axioms S919CM.countermodel_space_not_secondCountable

-- ============================================================
-- Adversarial ties against the TREE (pre-s919) olean.
-- The old public theorems inhabit the record's Prop defs, so the record's
-- hypothesis-form theorems really are about the pre-s919 statements.
example : S919CM.CMStatement := fun μ k => PhysProof.cameron_martin_withDensity μ k
example : S919CM.CMACStatement := fun μ h hh => PhysProof.cameron_martin μ h hh

/-- Live (pre-s919) corollary: the tree's axiom forbids RVM cardinals. -/
theorem s919check_live_forbids_rvm (κ : Type) :
    ¬ ∃ ν : @MeasureTheory.Measure κ ⊤, @MeasureTheory.IsProbabilityMeasure κ ⊤ ν ∧
      ∀ a, ν {a} = 0 :=
  S919CM.cm_statement_forbids_rvm (fun μ k => PhysProof.cameron_martin_withDensity μ k) κ
#print axioms s919check_live_forbids_rvm

-- The record's GaussianMeasure countermodel is a genuine structure value: print its closure.
#print axioms S919CM.gaussK
#print axioms S919CM.muK_TT_compl
#print axioms S919CM.map_translate_TT_compl
#check @PhysProof.cameron_martin_withDensity
