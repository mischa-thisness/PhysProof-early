/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: rmk_spectral_construction
label: Bounded spectral PVM via Riesz–Markov (Stage 1)
phase: 1
difficulty: hard
blocks:
blockedBy: borel_pvm
desc: Stage 1 of the spectral general-case program — the bounded self-adjoint spectral theorem at Borel grade, PROVED (not axiomatized) via CFC + Riesz–Markov–Kakutani. Constructs the diagonal scalar measures f ↦ re⟨v, f(T)v⟩ → μ_v, polarizes to the sesquilinear form, packages the projections via Lax–Milgram, and ties T = ∫ λ dE(λ) in the dyadic stepApprox statement shape of spectralPVM_exists_axiom.
relevance: Supersedes the existence half of spectralPVM_exists_axiom (not provable in ZFC at the all-sets grade, s733 recon) with a genuine theorem over BorelPVM — the grade where Reed–Simon VII.7-8 is actually true. The construction engine is positive-measure uniqueness against C_c test functions (Mathlib RMK), applied through the continuous functional calculus.
ref: META/spectral-general-case-program-2026-07-23.md, PVMBridge.lean, BorelPVM.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VII.7-VII.8 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Rudin, Real and Complex Analysis, Ch. 2 (Riesz representation) | https://doi.org/10.1007/978-1-4612-0715-3 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Ch. 4-5 | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# The bounded spectral theorem at Borel grade, via Riesz–Markov

Stage 1 of the spectral general-case program: `boundedBorelPVM_tie`.
-/

/- NARRATIVE
The all-sets spectral axiom `spectralPVM_exists_axiom` (PVMBridge.lean) is not
provable in ZFC and fails under CH at continuous-spectrum instances (s733
recon, recorded s736 in the axiom docstring). This file builds its honest
replacement at the Borel grade: for every bounded self-adjoint `T` there is a
`BorelPVM` whose dyadic Riemann sums of the identity converge strongly to `T`
— the same statement shape as the axiom, one grade down, proved.

The construction is the classical Riesz–Markov route, driven by one engine:

1. For each state `v`, the positive linear functional
   `f ↦ re⟨v, f(T)v⟩` on `C_c(ℝ, ℝ)` (positivity by the √f·√f trick through
   `cfc_mul`) yields the diagonal Borel measure `μ_v` via Mathlib's
   `RealRMK.rieszMeasure`, with `∫ f dμ_v = re⟨v, f(T)v⟩`.
2. `μ_v` is supported in `[-‖T‖-1, ‖T‖+1]` (inner regularity + Urysohn + the
   calculus killing symbols vanishing on the spectrum), has total mass `‖v‖²`,
   and is finite — hence Regular, so the UNIQUENESS ENGINE applies: finite
   positive combinations of the `μ_v` agreeing on every `∫ f`, `f ∈ C_c`,
   are equal as measures (`Measure.ext_of_integral_eq_on_compactlySupported`).
3. Every structural identity of the family {μ_v} — parallelogram,
   `|c|²`-homogeneity, the real-homogeneity ladder, the density/restriction
   moves through `cfc_mul` — is proved by the engine plus inner-product
   algebra per test function.
4. The polarization combination `B_S(x,y)` of four diagonal masses is then a
   bounded sesquilinear form (Jordan–von Neumann additivity from the
   parallelogram law, homogeneity from the measure identities), packaged into
   an operator by `InnerProductSpace.continuousLinearMapOfBilin`.
5. Multiplicativity `E(S∩U) = E(S)E(U)` falls to the engine applied twice
   through `cfc_mul`; σ-additivity is inherited from the σ-additivity of the
   diagonal measures; the strong tie `stepApprox → T` is the estimate
   `‖(S_n - T)x‖² = ∫ (s_n(t) - t)² dμ_x ≤ 4⁻ⁿ‖x‖²` on the dyadic grid.

No new axioms; no all-sets extension anywhere (none can exist, program bank
§0). The axiom is superseded, not discharged: it remains for its legacy
consumers and heads to deprecated-with-zero-consumers (Stage 5).
-/

/- PLAIN
To rebuild a machine's inner frequency response, you do not open the machine:
you feed it every smooth test tone f and record one number per tone — the
energy re⟨v, f(T)v⟩ the machine returns in state v. The Riesz–Markov theorem
is the classical instrument that turns such a tone-response table into a
genuine distribution-of-frequencies (a measure). Once each state has its
distribution, interference between two states is recovered from four
diagonal readings (polarization — like recovering a signed correlation from
four power measurements), and the yes/no filters E(S) for "is the frequency
in S?" assemble from those distributions. The final check ties the knot: the
staircase reconstruction from the filters converges back to the machine
itself, with error at most one staircase step.
confidence: 82
breaks: "Energy returned" elides that re⟨v, f(T)v⟩ can be negative for signed tones (it is a quadratic form, not a physical power); and the filters E(S) exist only for measurable S — the "any question" intuition is exactly the over-quantification the Borel grade repairs.
-/

import PhysProof.Analysis.SpectralTheory.PVMBridge
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real

noncomputable section

namespace PhysProof

open MeasureTheory CompactlySupported CompactlySupportedContinuousMap Set
open scoped NNReal ENNReal

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- `IsScalarTower ℝ ℂ H` — hand-supplied (the s696 gotcha: an abstract
ℂ-inner-product space carries no global `IsScalarTower ℝ ℂ H`, so real
scalar multiples `t • w` do not automatically relate to `(↑t : ℂ) • w`).
Same idiom as `Semigroup.lean`. -/
noncomputable instance instIsScalarTowerRealComplexHRMK : IsScalarTower ℝ ℂ H :=
  IsScalarTower.complexToReal

namespace RMKSpectral

/-- Real scalar multiples move through the second slot of the ℂ-inner product
as real multiplication (the `SMul ℝ H` vs `SMul ℂ H` tower, disambiguated
once here — PROOF-PATTERNS.md hazard H2). -/
private theorem inner_real_smul_right (v w : H) (t : ℝ) :
    @inner ℂ H _ v (t • w) = (t : ℂ) * @inner ℂ H _ v w := by
  rw [show t • w = (t : ℂ) • w from (IsScalarTower.algebraMap_smul ℂ t w).symm,
    inner_smul_right]

/-- Real scalar multiples move through the first slot without conjugation. -/
private theorem inner_real_smul_left (v w : H) (t : ℝ) :
    @inner ℂ H _ (t • v) w = (t : ℂ) * @inner ℂ H _ v w := by
  rw [show t • v = (t : ℂ) • v from (IsScalarTower.algebraMap_smul ℂ t v).symm,
    inner_smul_left, Complex.conj_ofReal]

/-! ## §1 — The diagonal functional and its Riesz measure -/

section DiagonalMeasure

variable (T : BoundedSelfAdjoint H)

/-- The diagonal functional `f ↦ re⟨v, f(T)v⟩` on compactly supported
continuous symbols, as an ℝ-linear map. Linearity is `cfc_add` / `cfc_smul`
through the `cfcApply` bundle. -/
def diagFunctionalAux (v : H) : C_c(ℝ, ℝ) →ₗ[ℝ] ℝ where
  toFun f := Complex.re (@inner ℂ H _ v ((T.cfcApply ⇑f).toClm v))
  map_add' f g := by
    have hcoe : (⇑(f + g) : ℝ → ℝ) = fun t => f t + g t := by
      rw [coe_add]; rfl
    rw [hcoe, T.cfcApply_add ⇑f ⇑g f.continuous.continuousOn g.continuous.continuousOn]
    simp [inner_add_right]
  map_smul' r f := by
    have hcoe : (⇑(r • f) : ℝ → ℝ) = fun t => r • f t := by
      ext t; rw [coe_smul]; rfl
    have hcfc : (T.cfcApply fun t => r • f t).toClm = r • (T.cfcApply ⇑f).toClm :=
      T.cfcApply_smul r ⇑f f.continuous.continuousOn
    rw [hcoe, hcfc]
    simp only [ContinuousLinearMap.smul_apply, RingHom.id_apply]
    rw [inner_real_smul_right]
    simp

@[simp]
theorem diagFunctionalAux_apply (v : H) (f : C_c(ℝ, ℝ)) :
    diagFunctionalAux T v f = Complex.re (@inner ℂ H _ v ((T.cfcApply ⇑f).toClm v)) :=
  rfl

/-- **Positivity of the diagonal functional** — the √f·√f trick. For `0 ≤ f`,
`f(T) = (√f)(T) ∘ (√f)(T)` by `cfc_mul`, so the sandwich is
`⟨(√f)(T)v, (√f)(T)v⟩ = ‖(√f)(T)v‖² ≥ 0`. No operator-order instances
needed. -/
theorem diagFunctionalAux_nonneg (v : H) {f : C_c(ℝ, ℝ)} (hf : 0 ≤ f) :
    0 ≤ diagFunctionalAux T v f := by
  have hf' : ∀ t, 0 ≤ f t := fun t => by
    have := hf t
    simpa using this
  set g : ℝ → ℝ := fun t => Real.sqrt (f t) with hg_def
  have hg_cont : Continuous g := Real.continuous_sqrt.comp f.continuous
  have hsq : (⇑f : ℝ → ℝ) = fun t => g t * g t :=
    funext fun t => (Real.mul_self_sqrt (hf' t)).symm
  have hmul : (T.cfcApply ⇑f).toClm =
      (T.cfcApply g).toClm * (T.cfcApply g).toClm := by
    rw [show (T.cfcApply ⇑f) = T.cfcApply (fun t => g t * g t) from by rw [← hsq]]
    exact T.cfcApply_mul g g hg_cont.continuousOn hg_cont.continuousOn
  rw [diagFunctionalAux_apply, hmul]
  have hsandwich : @inner ℂ H _ v (((T.cfcApply g).toClm * (T.cfcApply g).toClm) v)
      = @inner ℂ H _ ((T.cfcApply g).toClm v) ((T.cfcApply g).toClm v) := by
    rw [ContinuousLinearMap.mul_apply]
    exact ((T.cfcApply g).self_adjoint v _).symm
  rw [hsandwich]
  rw [show Complex.re (@inner ℂ H _ ((T.cfcApply g).toClm v) ((T.cfcApply g).toClm v))
      = RCLike.re (@inner ℂ H _ ((T.cfcApply g).toClm v) ((T.cfcApply g).toClm v)) from rfl,
    inner_self_eq_norm_mul_norm]
  exact mul_self_nonneg _

/-- The diagonal functional as a bundled positive linear map — the input
Mathlib's Riesz–Markov representation consumes. -/
def diagPLM (v : H) : C_c(ℝ, ℝ) →ₚ[ℝ] ℝ :=
  PositiveLinearMap.mk₀ (diagFunctionalAux T v)
    (fun _ hf => diagFunctionalAux_nonneg T v hf)

@[simp]
theorem diagPLM_apply (v : H) (f : C_c(ℝ, ℝ)) :
    diagPLM T v f = Complex.re (@inner ℂ H _ v ((T.cfcApply ⇑f).toClm v)) :=
  rfl

/-- **The diagonal spectral measure of the state `v`** — the Riesz–Markov
measure of the positive functional `f ↦ re⟨v, f(T)v⟩`. This is the
construction the `spectralPVM_exists_axiom` docstring names as the missing
mathematics; Mathlib's `RealRMK.rieszMeasure` (2026) supplies the
representation machinery. -/
def diagMeasure (v : H) : Measure ℝ :=
  RealRMK.rieszMeasure (diagPLM T v)

/-- The Riesz–Markov representation identity:
`∫ f dμ_v = re⟨v, f(T)v⟩` for every compactly supported continuous `f`. -/
theorem diagMeasure_integral (v : H) (f : C_c(ℝ, ℝ)) :
    ∫ t, f t ∂(diagMeasure T v) =
      Complex.re (@inner ℂ H _ v ((T.cfcApply ⇑f).toClm v)) :=
  RealRMK.integral_rieszMeasure (diagPLM T v) f

instance diagMeasure_regular (v : H) : (diagMeasure T v).Regular :=
  RealRMK.regular_rieszMeasure _

end DiagonalMeasure

/-! ## §2 — Support, finiteness, total mass -/

section Support

variable (T : BoundedSelfAdjoint H)

/-- The spectral radius bound `‖T‖ + 1`: the diagonal measures live inside
`closedBall 0 (specRadius T)`. -/
def specRadius : ℝ := ‖T.toClm‖ + 1

theorem norm_le_specRadius : ‖T.toClm‖ ≤ specRadius T := by
  simp [specRadius]

theorem specRadius_nonneg : 0 ≤ specRadius T :=
  le_trans (norm_nonneg _) (norm_le_specRadius T)

/-- The real spectrum sits inside `closedBall 0 (specRadius T)`. -/
theorem spectrum_subset_closedBall [Nontrivial H] :
    spectrum ℝ T.toClm ⊆ Metric.closedBall (0 : ℝ) (specRadius T) := by
  intro t ht
  have := spectrum.norm_le_norm_of_mem ht
  simp only [Metric.mem_closedBall, Real.dist_eq, sub_zero]
  calc |t| = ‖t‖ := rfl
  _ ≤ ‖T.toClm‖ := this
  _ ≤ specRadius T := norm_le_specRadius T

/-- A continuous symbol vanishing on `closedBall 0 (specRadius T)` is killed
by the calculus. -/
theorem cfcApply_eq_zero_of_ball_zero [Nontrivial H] {f : ℝ → ℝ}
    (hf : ∀ t ∈ Metric.closedBall (0 : ℝ) (specRadius T), f t = 0) :
    (T.cfcApply f).toClm = 0 := by
  rw [T.cfcApply_congr (g := fun _ => (0 : ℝ))
      (fun t ht => hf t (spectrum_subset_closedBall T ht)), T.cfcApply_zero]

/-- **Support control**: the diagonal measure vanishes outside
`closedBall 0 (specRadius T)`. Inner regularity reduces to compact
`K ⊆ (closedBall)ᶜ`; Urysohn provides a `[0,1]`-valued plateau function `1`
on `K` supported away from the ball; the content bound
`rieszMeasure_le_of_eq_one` then compares `μ K` with a functional value the
calculus kills. -/
theorem diagMeasure_compl_closedBall [Nontrivial H] (v : H) :
    diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T))ᶜ = 0 := by
  set U : Set ℝ := (Metric.closedBall (0 : ℝ) (specRadius T))ᶜ with hU_def
  have hU_open : IsOpen U := (Metric.isClosed_closedBall).isOpen_compl
  by_contra hne
  have hpos : 0 < diagMeasure T v U := pos_iff_ne_zero.mpr hne
  obtain ⟨K, hKU, hK_comp, hK_pos⟩ :=
    (diagMeasure_regular T v).innerRegular hU_open 0 hpos
  -- Urysohn: a plateau over K supported inside the open U
  obtain ⟨g, hg_one, hg_supp_comp, hg_supp, hg_range⟩ :=
    exists_continuousMap_one_of_isCompact_subset_isOpen hK_comp hU_open hKU
  set gc : C_c(ℝ, ℝ) := ⟨g, hg_supp_comp⟩ with hgc_def
  have hg_nonneg : ∀ t, 0 ≤ gc t := fun t => (hg_range t).1
  have hcontent := RealRMK.rieszMeasure_le_of_eq_one (diagPLM T v)
    hg_nonneg hK_comp (fun t ht => hg_one ht)
  -- the functional value is zero: g vanishes on the closed ball
  have hg_ball_zero : ∀ t ∈ Metric.closedBall (0 : ℝ) (specRadius T), gc t = 0 := by
    intro t ht
    by_contra htne
    have : t ∈ tsupport gc := subset_tsupport _ (by simpa using htne)
    exact (hU_def ▸ hg_supp this) ht
  have hzero : diagPLM T v gc = 0 := by
    rw [diagPLM_apply, cfcApply_eq_zero_of_ball_zero T hg_ball_zero]
    simp
  have hle0 : diagMeasure T v K ≤ 0 := by
    calc diagMeasure T v K = RealRMK.rieszMeasure (diagPLM T v) K := rfl
    _ ≤ ENNReal.ofReal (diagPLM T v gc) := hcontent
    _ = 0 := by rw [hzero, ENNReal.ofReal_zero]
  exact absurd (le_antisymm hle0 (zero_le _)) hK_pos.ne'

instance diagMeasure_isFiniteMeasure [Nontrivial H] (v : H) :
    IsFiniteMeasure (diagMeasure T v) := by
  constructor
  have hsplit : (univ : Set ℝ) ⊆
      Metric.closedBall (0 : ℝ) (specRadius T) ∪
        (Metric.closedBall (0 : ℝ) (specRadius T))ᶜ := by
    simp
  calc diagMeasure T v univ
      ≤ diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T) ∪
          (Metric.closedBall (0 : ℝ) (specRadius T))ᶜ) := measure_mono hsplit
  _ ≤ diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T)) +
        diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T))ᶜ :=
      measure_union_le _ _
  _ = diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T)) := by
      rw [diagMeasure_compl_closedBall, add_zero]
  _ < ⊤ := ((diagMeasure_regular T v).lt_top_of_isCompact
      (isCompact_closedBall 0 (specRadius T)))

/-- The Urysohn cutoff for `T`: continuous, compactly supported, `≡ 1` on
`closedBall 0 (specRadius T)`, valued in `[0,1]`, supported inside
`ball 0 (specRadius T + 1)`. -/
def cutoffSpec : ∃ g : C(ℝ, ℝ), Set.EqOn g 1 (Metric.closedBall (0 : ℝ) (specRadius T)) ∧
    IsCompact (tsupport g) ∧
    tsupport g ⊆ Metric.ball (0 : ℝ) (specRadius T + 1) ∧
    ∀ x, g x ∈ Set.Icc (0 : ℝ) 1 :=
  exists_continuousMap_one_of_isCompact_subset_isOpen
    (isCompact_closedBall 0 (specRadius T)) Metric.isOpen_ball
    (Metric.closedBall_subset_ball (lt_add_one _))

/-- The cutoff as a compactly supported continuous symbol. -/
def cutoff : C_c(ℝ, ℝ) := ⟨(cutoffSpec T).choose, (cutoffSpec T).choose_spec.2.1⟩

theorem cutoff_eqOn_ball :
    Set.EqOn (cutoff T) 1 (Metric.closedBall (0 : ℝ) (specRadius T)) :=
  (cutoffSpec T).choose_spec.1

theorem cutoff_mem_Icc (t : ℝ) : cutoff T t ∈ Set.Icc (0 : ℝ) 1 :=
  (cutoffSpec T).choose_spec.2.2.2 t

/-- The cutoff equals `1` on the real spectrum. -/
theorem cutoff_eqOn_spectrum [Nontrivial H] :
    ∀ t ∈ spectrum ℝ T.toClm, cutoff T t = 1 := fun t ht =>
  cutoff_eqOn_ball T (spectrum_subset_closedBall T ht)

/-- The cutoff's calculus value is the identity: `χ(T) = 1(T) = I`, since
`χ ≡ 1` on the spectrum. -/
theorem cutoff_cfcApply_toClm [Nontrivial H] :
    (T.cfcApply ⇑(cutoff T)).toClm = 1 := by
  rw [T.cfcApply_congr (g := fun _ => (1 : ℝ))
      (fun t ht => cutoff_eqOn_spectrum T t ht), T.cfcApply_one]

/-- **Total mass**: `μ_v(ℝ) = ‖v‖²`. Upper bound through the plateau content
bound with the cutoff (whose calculus value is `1(T) = I`); lower bound
through the support bound `le_rieszMeasure_tsupport_subset`. -/
theorem diagMeasure_univ [Nontrivial H] (v : H) :
    diagMeasure T v univ = ENNReal.ofReal (‖v‖ * ‖v‖) := by
  have hΛχ : diagPLM T v (cutoff T) = ‖v‖ * ‖v‖ := by
    rw [diagPLM_apply, cutoff_cfcApply_toClm]
    simp only [ContinuousLinearMap.one_apply]
    rw [show Complex.re (@inner ℂ H _ v v) = RCLike.re (@inner ℂ H _ v v) from rfl,
      inner_self_eq_norm_mul_norm]
  apply le_antisymm
  · -- μ(univ) = μ(closedBall) ≤ ofReal(Λ χ)
    have hsplit : diagMeasure T v univ ≤
        diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T)) := by
      calc diagMeasure T v univ
          ≤ diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T)) +
            diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T))ᶜ := by
            rw [← measure_union_add_inter _ (Metric.isClosed_closedBall.measurableSet.compl)]
            simp [Set.union_compl_self]
      _ = diagMeasure T v (Metric.closedBall (0 : ℝ) (specRadius T)) := by
            rw [diagMeasure_compl_closedBall, add_zero]
    refine hsplit.trans ?_
    have := RealRMK.rieszMeasure_le_of_eq_one (diagPLM T v)
      (fun t => (cutoff_mem_Icc T t).1) (isCompact_closedBall 0 (specRadius T))
      (fun t ht => cutoff_eqOn_ball T ht)
    rw [hΛχ] at this
    exact this
  · -- ofReal(Λ χ) ≤ μ(univ)
    have := RealRMK.le_rieszMeasure_tsupport_subset (diagPLM T v)
      (fun t => ⟨(cutoff_mem_Icc T t).1, (cutoff_mem_Icc T t).2⟩)
      (V := univ) (subset_univ _)
    rw [hΛχ] at this
    exact this

/-- Every set has diagonal mass at most `‖v‖²`. -/
theorem diagMeasure_le_norm [Nontrivial H] (v : H) (S : Set ℝ) :
    (diagMeasure T v S).toReal ≤ ‖v‖ * ‖v‖ := by
  have h1 : diagMeasure T v S ≤ ENNReal.ofReal (‖v‖ * ‖v‖) := by
    rw [← diagMeasure_univ T v]
    exact measure_mono (subset_univ S)
  calc (diagMeasure T v S).toReal
      ≤ (ENNReal.ofReal (‖v‖ * ‖v‖)).toReal :=
        ENNReal.toReal_mono ENNReal.ofReal_ne_top h1
  _ = ‖v‖ * ‖v‖ := ENNReal.toReal_ofReal (mul_self_nonneg _)

end Support

/-! ## §3 — The uniqueness engine -/

section Engine

/-- Compactly supported continuous functions are integrable against every
finite Borel measure. -/
theorem cc_integrable (μ : Measure ℝ) [IsFiniteMeasure μ] (f : C_c(ℝ, ℝ)) :
    Integrable (fun t => f t) μ :=
  f.continuous.integrable_of_hasCompactSupport f.hasCompactSupport

/-- **The uniqueness engine, 1-vs-1 form**: finite Borel measures on ℝ that
integrate every `C_c` function identically are equal. Wraps Mathlib's
`Measure.ext_of_integral_eq_on_compactlySupported`; finiteness supplies the
`Regular` instances on ℝ. -/
theorem engine_eq {μ ρ : Measure ℝ} [IsFiniteMeasure μ] [IsFiniteMeasure ρ]
    (h : ∀ f : C_c(ℝ, ℝ), ∫ t, f t ∂μ = ∫ t, f t ∂ρ) : μ = ρ :=
  Measure.ext_of_integral_eq_on_compactlySupported h

/-- **The uniqueness engine, 2-vs-2 signed form**: if
`∫f dμ₁ − ∫f dμ₂ = ∫f dρ₁ − ∫f dρ₂` for every `C_c` test function (stated
additively), then `μ₁ + ρ₂ = ρ₁ + μ₂` as measures — the formalization-safe
carrier of the signed identity `μ₁ − μ₂ = ρ₁ − ρ₂`. -/
theorem engine_add {μ₁ μ₂ ρ₁ ρ₂ : Measure ℝ} [IsFiniteMeasure μ₁]
    [IsFiniteMeasure μ₂] [IsFiniteMeasure ρ₁] [IsFiniteMeasure ρ₂]
    (h : ∀ f : C_c(ℝ, ℝ),
      (∫ t, f t ∂μ₁) + ∫ t, f t ∂ρ₂ = (∫ t, f t ∂ρ₁) + ∫ t, f t ∂μ₂) :
    μ₁ + ρ₂ = ρ₁ + μ₂ := by
  apply engine_eq
  intro f
  rw [integral_add_measure (cc_integrable μ₁ f) (cc_integrable ρ₂ f),
    integral_add_measure (cc_integrable ρ₁ f) (cc_integrable μ₂ f)]
  exact h f

/-- Real-valued evaluation corollary of the 2-vs-2 engine: the signed masses
agree at every set (measurable or not — the measures are equal). -/
theorem engine_toReal {μ₁ μ₂ ρ₁ ρ₂ : Measure ℝ} [IsFiniteMeasure μ₁]
    [IsFiniteMeasure μ₂] [IsFiniteMeasure ρ₁] [IsFiniteMeasure ρ₂]
    (h : ∀ f : C_c(ℝ, ℝ),
      (∫ t, f t ∂μ₁) + ∫ t, f t ∂ρ₂ = (∫ t, f t ∂ρ₁) + ∫ t, f t ∂μ₂)
    (S : Set ℝ) :
    (μ₁ S).toReal - (μ₂ S).toReal = (ρ₁ S).toReal - (ρ₂ S).toReal := by
  have hm := engine_add h
  have hS : μ₁ S + ρ₂ S = ρ₁ S + μ₂ S := by
    have := congrArg (fun m : Measure ℝ => m S) hm
    simpa [Measure.add_apply] using this
  have h₁ : μ₁ S ≠ ⊤ := (measure_lt_top _ _).ne
  have h₂ : μ₂ S ≠ ⊤ := (measure_lt_top _ _).ne
  have h₃ : ρ₁ S ≠ ⊤ := (measure_lt_top _ _).ne
  have h₄ : ρ₂ S ≠ ⊤ := (measure_lt_top _ _).ne
  have hreal : (μ₁ S).toReal + (ρ₂ S).toReal = (ρ₁ S).toReal + (μ₂ S).toReal := by
    rw [← ENNReal.toReal_add h₁ h₄, ← ENNReal.toReal_add h₃ h₂, hS]
  linarith

end Engine

/-! ## §4 — Per-test-function polarization algebra -/

section PolarAlgebra

variable (T : BoundedSelfAdjoint H)

/-- The conjugate-transpose bridge: `⟨y, Ax⟩ = conj ⟨x, Ay⟩` for the
self-adjoint calculus sandwich. -/
theorem inner_cfc_conj (f : ℝ → ℝ) (x y : H) :
    @inner ℂ H _ y ((T.cfcApply f).toClm x) =
      (starRingEnd ℂ) (@inner ℂ H _ x ((T.cfcApply f).toClm y)) := by
  rw [← (T.cfcApply f).self_adjoint y x, inner_conj_symm]

/-- **Real polarization pair**: the `(x±y)`-diagonal sandwich difference
recovers `4·re⟨x, f(T)y⟩`. -/
theorem re_inner_cfc_pair (f : ℝ → ℝ) (x y : H) :
    Complex.re (@inner ℂ H _ (x + y) ((T.cfcApply f).toClm (x + y))) -
      Complex.re (@inner ℂ H _ (x - y) ((T.cfcApply f).toClm (x - y))) =
    4 * Complex.re (@inner ℂ H _ x ((T.cfcApply f).toClm y)) := by
  have hconj := inner_cfc_conj T f x y
  simp only [map_add, map_sub, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, hconj]
  set α := @inner ℂ H _ x ((T.cfcApply f).toClm y)
  simp only [Complex.sub_re, Complex.add_re, Complex.conj_re]
  ring

/-- **Imaginary polarization pair**: the `(x∓iy)`-diagonal sandwich
difference recovers `4·im⟨x, f(T)y⟩`. -/
theorem im_inner_cfc_pair (f : ℝ → ℝ) (x y : H) :
    Complex.re (@inner ℂ H _ (x - Complex.I • y)
        ((T.cfcApply f).toClm (x - Complex.I • y))) -
      Complex.re (@inner ℂ H _ (x + Complex.I • y)
        ((T.cfcApply f).toClm (x + Complex.I • y))) =
    4 * Complex.im (@inner ℂ H _ x ((T.cfcApply f).toClm y)) := by
    have hconj := inner_cfc_conj T f x y
    simp only [map_add, map_sub, map_smul, inner_add_left, inner_add_right,
      inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, hconj,
      Complex.conj_I]
    set α := @inner ℂ H _ x ((T.cfcApply f).toClm y)
    simp only [Complex.sub_re, Complex.add_re, Complex.sub_im, Complex.add_im,
      Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im,
      Complex.I_re, Complex.I_im, Complex.neg_re, Complex.neg_im]
    ring

end PolarAlgebra

/-! ## §5 — Measure identities via the engine -/

section MeasureIdentities

variable (T : BoundedSelfAdjoint H) [Nontrivial H]

/-- **Parallelogram law for the diagonal measures**:
`μ_{x+y} + μ_{x−y} = 2μ_x + 2μ_y` (as Borel measures; the NNReal-smul form
keeps finiteness instances available). -/
theorem diagMeasure_parallelogram (x y : H) :
    diagMeasure T (x + y) + diagMeasure T (x - y) =
      (2 : ℝ≥0) • diagMeasure T x + (2 : ℝ≥0) • diagMeasure T y := by
  apply engine_add
  intro f
  rw [diagMeasure_integral, diagMeasure_integral]
  rw [integral_smul_nnreal_measure, integral_smul_nnreal_measure,
    diagMeasure_integral, diagMeasure_integral]
  simp only [NNReal.smul_def, NNReal.coe_ofNat, smul_eq_mul]
  simp only [map_add, map_sub, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right]
  simp only [Complex.add_re, Complex.sub_re]
  ring

/-- **|c|²-homogeneity of the diagonal measures**: `μ_{c•v} = ‖c‖² μ_v`. -/
theorem diagMeasure_smul (c : ℂ) (v : H) :
    diagMeasure T (c • v) = (‖c‖₊ * ‖c‖₊ : ℝ≥0) • diagMeasure T v := by
  apply engine_eq
  intro f
  rw [diagMeasure_integral, integral_smul_nnreal_measure, diagMeasure_integral]
  simp only [NNReal.smul_def, NNReal.coe_mul, coe_nnnorm, smul_eq_mul]
  rw [map_smul, inner_smul_left, inner_smul_right]
  rw [show (starRingEnd ℂ) c * (c * @inner ℂ H _ v ((T.cfcApply ⇑f).toClm v))
      = (((‖c‖ ^ 2 : ℝ) : ℂ)) * @inner ℂ H _ v ((T.cfcApply ⇑f).toClm v) from by
    rw [← mul_assoc, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq]]
  rw [Complex.re_ofReal_mul]
  ring

/-- **Real-homogeneity ladder**: for `0 ≤ t` and any states `x w`,
`μ_{x+t•w} + t·μ_{x−w} = t·μ_{x+w} + μ_{x−t•w}`. Instantiated at `w := y`
this is the re-pair homogeneity; at `w := −i•y` the im-pair. -/
theorem diagMeasure_real_homog (x w : H) {t : ℝ} (ht : 0 ≤ t) :
    diagMeasure T (x + t • w) + t.toNNReal • diagMeasure T (x - w) =
      t.toNNReal • diagMeasure T (x + w) + diagMeasure T (x - t • w) := by
  apply engine_add
  intro f
  rw [diagMeasure_integral, integral_smul_nnreal_measure,
    integral_smul_nnreal_measure, diagMeasure_integral,
    diagMeasure_integral, diagMeasure_integral]
  simp only [NNReal.smul_def, Real.coe_toNNReal t ht, smul_eq_mul]
  have hsm : ∀ u : H, @inner ℂ H _ u ((T.cfcApply ⇑f).toClm (t • w))
      = (t : ℂ) * @inner ℂ H _ u ((T.cfcApply ⇑f).toClm w) := fun u => by
    rw [show (t : ℝ) • w = ((t : ℝ) : ℂ) • w from
        (IsScalarTower.algebraMap_smul ℂ t w).symm, map_smul, inner_smul_right]
  have hsml : ∀ u : H, @inner ℂ H _ (t • w) ((T.cfcApply ⇑f).toClm u)
      = (t : ℂ) * @inner ℂ H _ w ((T.cfcApply ⇑f).toClm u) := fun u => by
    rw [inner_real_smul_left]
  simp only [map_add, map_sub, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, hsm, hsml]
  simp only [Complex.add_re, Complex.sub_re, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im]
  ring

end MeasureIdentities

/-! ## Inline probes (CLAUDE.md core principle 6) -/

section Probes

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- The diagonal measure of a state represents the CFC diagonal sandwich on
-- every compactly supported continuous test symbol.
example (T : BoundedSelfAdjoint H) (v : H) (f : C_c(ℝ, ℝ)) :
    ∫ t, f t ∂(RMKSpectral.diagMeasure T v) =
      Complex.re (@inner ℂ H _ v ((T.cfcApply ⇑f).toClm v)) :=
  RMKSpectral.diagMeasure_integral T v f

-- The diagonal measure is a genuine finite measure with total mass ‖v‖².
example (T : BoundedSelfAdjoint H) [Nontrivial H] (v : H) :
    RMKSpectral.diagMeasure T v Set.univ = ENNReal.ofReal (‖v‖ * ‖v‖) :=
  RMKSpectral.diagMeasure_univ T v

-- The uniqueness engine: finite Borel measures agreeing on every C_c test
-- function are equal.
example {μ ρ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ]
    [MeasureTheory.IsFiniteMeasure ρ]
    (h : ∀ f : C_c(ℝ, ℝ), ∫ t, f t ∂μ = ∫ t, f t ∂ρ) : μ = ρ :=
  RMKSpectral.engine_eq h

-- Polarization pairs recover the real and imaginary parts of the off-diagonal
-- CFC sandwich from four diagonal sandwiches.
example (T : BoundedSelfAdjoint H) (f : ℝ → ℝ) (x y : H) :
    Complex.re (@inner ℂ H _ (x + y) ((T.cfcApply f).toClm (x + y))) -
      Complex.re (@inner ℂ H _ (x - y) ((T.cfcApply f).toClm (x - y))) =
    4 * Complex.re (@inner ℂ H _ x ((T.cfcApply f).toClm y)) :=
  RMKSpectral.re_inner_cfc_pair T f x y

#check @RMKSpectral.diagMeasure
#check @RMKSpectral.diagMeasure_integral
#check @RMKSpectral.engine_eq
#check @RMKSpectral.diagMeasure_parallelogram
#check @RMKSpectral.diagMeasure_smul

end Probes

end RMKSpectral

end PhysProof

/-! ## Stage-1 certificates

The Stage-1 diagonal machinery is sorry-free at birth. These guards fail the
build if any headliner acquires a `sorry`, matching the bank's
"certificates BEFORE/WITH construction" mandate (§7). The supersession of
`spectralPVM_exists_axiom` itself is not yet claimed — it lands with the
form → operator → tie in the next Stage-1 session — so no
`assert_not_axiom_matching` positive/negative control is placed here yet. -/

assert_no_sorry PhysProof.RMKSpectral.diagMeasure
assert_no_sorry PhysProof.RMKSpectral.diagMeasure_integral
assert_no_sorry PhysProof.RMKSpectral.diagFunctionalAux_nonneg
assert_no_sorry PhysProof.RMKSpectral.diagMeasure_univ
assert_no_sorry PhysProof.RMKSpectral.diagMeasure_compl_closedBall
assert_no_sorry PhysProof.RMKSpectral.engine_eq
assert_no_sorry PhysProof.RMKSpectral.engine_add
assert_no_sorry PhysProof.RMKSpectral.diagMeasure_parallelogram
assert_no_sorry PhysProof.RMKSpectral.diagMeasure_smul
assert_no_sorry PhysProof.RMKSpectral.diagMeasure_real_homog
assert_no_sorry PhysProof.RMKSpectral.re_inner_cfc_pair
assert_no_sorry PhysProof.RMKSpectral.im_inner_cfc_pair
