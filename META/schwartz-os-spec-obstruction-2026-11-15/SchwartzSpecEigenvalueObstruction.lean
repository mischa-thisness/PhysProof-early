/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Physics.QFT.Axioms.SchwartzMassiveControl
import PhysProof.Physics.QFT.Axioms.TemperedWightman
import PhysProof.Physics.QFT.HKClustering.WightmanFredenhagen
import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Physics.QFT.HKClustering.ZeroMomentumTheory
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-!
# The drafted Schwartz OS spec forces a sharp energy eigenvalue (META evidence)

Evidence for the open decision `s920-ostheory-test-function-restatement`, on the drafted
replacement `SchwartzOSReconstructionWithMassGapSpec`
(`PhysProof/Physics/QFT/Axioms/SchwartzMassiveControl.lean`) for the axiom
`os_reconstruction_with_mass_gap_and_nontriviality_axiom`. This file lives under `META/`.
It changes no in-tree statement, is imported by nothing and retires nothing.

## What is proved (pure kernel: `propext`, `Classical.choice`, `Quot.sound`)

1. `ae_eq_of_laplace_one_two`: a finite measure `μ` on `ℝ` with total mass `c` and Laplace
   samples `∫ e^{-t λ} dμ = e^{-m t} c` at `t = 1` and `t = 2` is concentrated at `m`. No
   support condition is assumed. The hinge is `∫ (e^{-λ} - e^{-m})² dμ = 0`.
2. `tie_massiveGaussian_eigen` (target 1): for every `WightmanTheory FI H`,
   `SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint m hm) qft` gives a vector `v ≠ 0`
   with `⟪Ω, v⟫ = 0` and `E_H({m}) v = v`, where `E_H = qft.spectralMeasureH.pvm` is the
   energy PVM. The proof uses the tie's vacuum, Gram and heat-semigroup clauses, the exact
   semigroup law `massiveGaussian_semigroup_law` and `S₁ = 0`. It does not use the spectral
   condition (W3), Lorentz covariance or the fields.
3. `tie_massiveGaussian_not_hasMassGap_above`: under the same tie, `hasMassGap m'` fails
   for every `m' > m`.
4. `spec_forces_sharp_energy_state` (implication form, no extra hypothesis):
   `SchwartzOSReconstructionWithMassGapSpec FI` implies, for every `m > 0`, a nontrivial
   `WightmanTheory FI H` with `hasMassGap m`, no gap above `m`, and an eigenvector of `P₀`
   with eigenvalue `m` orthogonal to the vacuum.
5. `not_spec_of_noEigenAt` and `not_spec_of_noPositiveEigen` (target 2, hypothesis form):
   if no `WightmanTheory FI H` (with `H : Type`) has an eigenvector of `P₀` at a positive
   energy, then `¬ SchwartzOSReconstructionWithMassGapSpec FI`. The sharp version needs the
   hypothesis at one mass `m` and only for theories with `hasMassGap m`.

## What is not proved

* The hypothesis `PositiveEnergyAtomsVanish FI` is **not proved here**, for any `FI`. It is
  the standard fact that the energy of a Lorentz-covariant theory has no eigenvalue other
  than `0`; it was rejected as a work item for session 1061 as very hard. No in-tree theorem
  decides it. So the refutation in item 5 is **hypothesis-form**: the spec is refuted if the
  hypothesis holds. The converse is not claimed; the spec could fail for other reasons.
* Where a proof of the hypothesis would start is an assessment, not a result. `PoincareCover`
  is the genuine semidirect product, so `poincareRep_mul` gives `U(L) U(a) U(L)⁻¹ = U(L a)`
  without any continuity in `L`. The likely missing in-tree pieces are (i) covariance of the
  joint energy-momentum PVM (`U(L) E(S) U(L)* = E(L S)`, from `poincareRep_mul` plus
  uniqueness of the spectral measure of the translation group) and (ii) the measure-class
  argument: by (i) the joint spectral type is Lorentz quasi-invariant, and a quasi-invariant
  σ-finite measure on the closed forward cone gives no weight to any hyperplane `{p₀ = E}`
  with `E > 0` (disintegration over Lorentz orbits). Quasi-invariance is essential: a bare
  finite measure can charge uncountably many boosted hyperplanes. (Lebesgue measure on the
  segment `{(1, 0, 0, t) : |t| < 1/2}` is carried by `{(Λp)₀ = 2}` for every boost `Λ` of
  rapidity `arccosh 2` in a direction of the `x`–`y` plane. An earlier version of this
  paragraph claimed the opposite for any σ-finite spectral type; review showed it false.)
* Nothing here concerns the O(4)-invariant Yukawa control (`SchwartzYukawaControl.lean`):
  its decay is an inequality, and the argument above needs the exact semigroup law.
* `SchwartzTwoPointTie` does not mention `qft.fieldMap` (scope note in
  `SchwartzMassiveControl.lean`). The obstruction already holds for that weak tie: only the
  vacuum and the energy PVM are used.

## The free field satisfies the per-theory hypothesis (optional target, proved)

6. `freeWightman_energy_proj_singleton_eq_zero`: the energy PVM of the in-tree free massive
   scalar `WightmanTie.freeWightman m hm` has no atom at any `E ≠ 0`. The `0`-particle sector
   has energy `0`; on the `(k+1)`-particle sector the level set
   `{p | 2π Σᵢ √(‖pᵢ‖² + m²) = E}` is null (`pi_energy_sum_levelSet`: Fubini over the first
   particle, whose slice is a sphere in `ℝ³`, null by `Measure.addHaar_sphere`).
7. `freeWightman_noEnergyEigenvectorAt` and `not_tie_massiveGaussian_freeWightman`: the free
   field satisfies `NoEnergyEigenvectorAt` at every `E ≠ 0`, so
   `¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM) (freeWightman m hm)` for all
   `M > 0` and `m > 0`. This checks the hypothesis on the in-tree free massive scalar, which
   is nontrivial and gapped (`freeWightman_isNontrivial`, `freeWightman_hasMassGap`). It does
   not prove `PositiveEnergyAtomsVanish`, which quantifies over all theories.

## Controls

* `one_laplace_sample_not_enough`: the measure `δ₀ + δ₂` satisfies the support, mass and
  `t = 1` Laplace conditions for `m = -log((1 + e⁻²)/2) > 0`, fails the `t = 2` condition,
  and is not concentrated at `m`. The second sample does work in item 1.
* `proj_singleton_ne_of_eigen` (pinning): the eigenvector produced at `m` is not also an
  eigenvector at any `m' ≠ m`. It does not refute "the tie gives an eigenvector at `m'`" for
  some other vector. A proof-script mutant asking for the eigenvalue at `2 m` fails to
  elaborate (recorded in the receipt); it tests this proof script, not the falsity of the
  mutated statement.
* `noEnergyEigenvectorAt_of_vacuum_spans`, `vacuumWightmanTheory_noEnergyEigenvectorAt`:
  the per-theory predicate holds on the in-tree inhabitant `vacuumWightmanTheory` at every
  `E ≠ 0`. That inhabitant has no mass gap, so this checks the predicate, not the spec.
* `zeroMomentumModel_energy_proj_singleton_eq_zero`, `zeroMomentumModel_noEnergyEigenvectorAt`,
  `not_tie_massiveGaussian_zeroMomentumModel`: stress test on the in-tree pathological gapped
  model `WightmanTie.ZeroMomentumModel.theory` (`HKClustering/ZeroMomentumTheory.lean`: every
  field of `WightmanTheory`, `hasMassGap Δ`, a degenerate zero eigenvalue, zero smeared
  fields, so not `isNontrivial`). Its energy PVM also has no atom at `E ≠ 0`, so the Gaussian
  control does not tie to it either. That model is in the range of the hypothesis of
  `not_spec_of_noEigenAt`, which quantifies over all gapped theories, nontrivial or not.
-/

set_option autoImplicit false

noncomputable section

open MeasureTheory

namespace PhysProof.SchwartzSpecObstruction

open PhysProof.Physics.QFT.Axioms

/-! ## 1. Laplace rigidity from two samples -/

/-- **Laplace rigidity from two samples.** Let `μ` be a finite measure on `ℝ` with total mass
`c`. If `∫ e^{-t λ} dμ(λ) = e^{-m t} c` at `t = 1` and at `t = 2`, then `μ` is concentrated at
`m`. No support condition on `μ` is needed.

Proof: if `λ ↦ e^{-2λ}` is integrable, then so is `e^{-λ} ≤ 1 + e^{-2λ}`, and
`∫ (e^{-λ} - e^{-m})² dμ = e^{-2m} c - 2 e^{-m} e^{-m} c + e^{-2m} c = 0`. The integrand is
nonnegative, so `e^{-λ} = e^{-m}` almost everywhere, hence `λ = m` almost everywhere. If
`e^{-2λ}` is not integrable, its Bochner integral is `0` by convention, so `e^{-2m} c = 0`,
`c = 0`, and `μ = 0`. `one_laplace_sample_not_enough` shows the `t = 2` sample is needed.
(An earlier version assumed `μ (Iio 0) = 0`; an independent verifier showed it redundant, and
it was dropped, which strengthens the lemma.) -/
theorem ae_eq_of_laplace_one_two {μ : Measure ℝ} [IsFiniteMeasure μ] {m c : ℝ}
    (hc : μ.real Set.univ = c)
    (h1 : ∫ t, Real.exp (-(1 * t)) ∂μ = Real.exp (-m * 1) * c)
    (h2 : ∫ t, Real.exp (-(2 * t)) ∂μ = Real.exp (-m * 2) * c) :
    ∀ᵐ t ∂μ, t = m := by
  by_cases hi : Integrable (fun t => Real.exp (-(2 * t))) μ
  · have hi1 : Integrable (fun t => Real.exp (-(1 * t))) μ := by
      refine ((integrable_const (1 : ℝ)).add hi).mono'
        (by fun_prop : Continuous fun t => Real.exp (-(1 * t))).aestronglyMeasurable ?_
      refine ae_of_all _ fun t => ?_
      rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
      show Real.exp (-(1 * t)) ≤ 1 + Real.exp (-(2 * t))
      rcases le_total 0 t with ht | ht
      · have : Real.exp (-(1 * t)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
        linarith [Real.exp_pos (-(2 * t))]
      · have : Real.exp (-(1 * t)) ≤ Real.exp (-(2 * t)) := Real.exp_le_exp.mpr (by linarith)
        linarith
    have hsq : ∀ t : ℝ, (Real.exp (-(1 * t)) - Real.exp (-m * 1)) ^ 2 =
        Real.exp (-(2 * t)) - 2 * Real.exp (-m * 1) * Real.exp (-(1 * t)) +
          Real.exp (-m * 2) := by
      intro t
      have e1 : Real.exp (-(2 * t)) = Real.exp (-(1 * t)) ^ 2 := by
        rw [sq, ← Real.exp_add]
        ring_nf
      have e2 : Real.exp (-m * 2) = Real.exp (-m * 1) ^ 2 := by
        rw [sq, ← Real.exp_add]
        ring_nf
      rw [e1, e2]
      ring
    have hgint : Integrable (fun t => (Real.exp (-(1 * t)) - Real.exp (-m * 1)) ^ 2) μ := by
      simp_rw [hsq]
      exact (hi.sub (hi1.const_mul (2 * Real.exp (-m * 1)))).add (integrable_const _)
    have hzero : ∫ t, (Real.exp (-(1 * t)) - Real.exp (-m * 1)) ^ 2 ∂μ = 0 := by
      simp_rw [hsq]
      rw [integral_add ?_ (integrable_const _), integral_sub ?_ ?_, integral_const_mul,
        integral_const, h1, h2, hc, smul_eq_mul]
      · have e2 : Real.exp (-m * 2) = Real.exp (-m * 1) ^ 2 := by
          rw [sq, ← Real.exp_add]
          ring_nf
        rw [e2]
        ring
      · exact hi
      · exact hi1.const_mul _
      · exact hi.sub (hi1.const_mul _)
    have hae := (integral_eq_zero_iff_of_nonneg (fun t => sq_nonneg _) hgint).mp hzero
    filter_upwards [hae] with t ht
    have h0 : (Real.exp (-(1 * t)) - Real.exp (-m * 1)) ^ 2 = 0 := ht
    have h0' : Real.exp (-(1 * t)) = Real.exp (-m * 1) :=
      sub_eq_zero.mp ((pow_eq_zero_iff two_ne_zero).mp h0)
    have := Real.exp_injective h0'
    linarith
  · -- Not integrable: the Bochner integral is `0`, so `c = 0`, so `μ = 0`.
    rw [integral_undef hi] at h2
    have hc0 : c = 0 := by
      have := Real.exp_pos (-m * 2)
      rcases mul_eq_zero.mp h2.symm with h | h
      · linarith
      · exact h
    have hμ0 : μ = 0 := by
      rw [hc0, measureReal_def, ENNReal.toReal_eq_zero_iff] at hc
      rcases hc with h | h
      · exact Measure.measure_univ_eq_zero.mp h
      · exact absurd h (measure_ne_top μ _)
    rw [hμ0, ae_zero]
    exact Filter.eventually_bot

/-! ## 2. From a concentrated scalar spectral measure to an eigenvector -/

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- If the scalar spectral measure `μ_v(S) = ‖E(S) v‖²` of a Borel PVM is concentrated at `m`,
then `E({m}) v = v`: from `μ_v({m}ᶜ) = 0` we get `E({m}ᶜ) v = 0`, and
`E({m}ᶜ) v = v - E({m}) v` (`BorelPVM.proj_compl`). -/
theorem proj_singleton_apply_eq_self_of_ae (E : BorelPVM H) {v : H} {m : ℝ}
    (h : ∀ᵐ t ∂(BorelPVM.scalarPVMMeasureB E v), t = m) :
    (E.proj {m} (measurableSet_singleton m)).toClm v = v := by
  have h0 : BorelPVM.scalarPVMMeasureB E v {m}ᶜ = 0 := by
    rw [ae_iff] at h
    have hset : {t : ℝ | ¬ t = m} = {m}ᶜ := by
      ext t
      simp
    rwa [hset] at h
  rw [BorelPVM.scalarPVMMeasureB_apply E v _ (measurableSet_singleton m).compl] at h0
  have hle := ENNReal.ofReal_eq_zero.mp h0
  have hn : ‖(E.proj {m}ᶜ (measurableSet_singleton m).compl).toClm v‖ = 0 := by
    nlinarith [norm_nonneg ((E.proj {m}ᶜ (measurableSet_singleton m).compl).toClm v)]
  rw [E.proj_compl (measurableSet_singleton m) v] at hn
  exact (sub_eq_zero.mp (norm_eq_zero.mp hn)).symm

/-- **Pinning.** A nonzero vector fixed by `E({m})` is not fixed by `E({m'})` for any
`m' ≠ m`, since `E({m'}) E({m}) = E(∅) = 0`. So the eigenvector that `tie_massiveGaussian_eigen`
produces at `m` is not also an eigenvector at any `m' ≠ m`. This does not refute the statement
"the tie gives some `w ≠ 0` with `E({m'}) w = w`": a different vector could witness it, and if no
theory ties to the Gaussian control that statement is vacuously true. -/
theorem proj_singleton_ne_of_eigen (E : BorelPVM H) {v : H} (hv : v ≠ 0) {m m' : ℝ}
    (hmm : m' ≠ m) (hvm : (E.proj {m} (measurableSet_singleton m)).toClm v = v) :
    (E.proj {m'} (measurableSet_singleton m')).toClm v ≠ v := by
  intro hvm'
  apply hv
  have hinter := E.proj_inter {m'} {m} (measurableSet_singleton m') (measurableSet_singleton m)
  have hempty : ({m'} ∩ {m} : Set ℝ) = ∅ := by
    ext t
    simp only [Set.mem_inter_iff, Set.mem_singleton_iff, Set.mem_empty_iff_false, iff_false,
      not_and]
    intro h1 h2
    exact hmm (h1 ▸ h2)
  have h0 : E.proj ({m'} ∩ {m}) ((measurableSet_singleton m').inter (measurableSet_singleton m)) =
      OrthogonalProjection.zero :=
    (E.proj_congr hempty _ MeasurableSet.empty).trans E.proj_empty
  calc v = (E.proj {m'} (measurableSet_singleton m')).toClm
        ((E.proj {m} (measurableSet_singleton m)).toClm v) := by rw [hvm, hvm']
    _ = (E.proj ({m'} ∩ {m}) ((measurableSet_singleton m').inter
          (measurableSet_singleton m))).toClm v := by rw [hinter]; rfl
    _ = 0 := by rw [h0]; simp [OrthogonalProjection.zero]

/-! ## 3. The tie with the anisotropic Gaussian control forces a sharp energy state -/

/-- **Target 1: the Gaussian tie forces an energy eigenvector at `m`.**
For every Wightman theory `qft`, if `SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint m hm) qft`
holds, there is a vector `v ≠ 0` orthogonal to the vacuum with `E_H({m}) v = v`, where
`E_H = qft.spectralMeasureH.pvm` is the spectral measure of the Hamiltonian `P₀`.

Take the tie's witness `f` and put `v = R f`. Then `⟪Ω, v⟫ = S₁ f = 0`, so `v ≠ 0` by the tie's
fourth clause. The heat-semigroup clause at `g = f` and `offDiagIntegralB_self` give
`∫ e^{-τ λ} dμ_v = S₂(θf, T_τ f) = e^{-mτ} S₂(θf, f) = e^{-mτ} ‖v‖²` for every `τ ≥ 0`
(`massiveGaussian_semigroup_law` and the Gram clause). `ae_eq_of_laplace_one_two` at
`τ = 1, 2` concentrates `μ_v` at `m`. No Lorentz covariance, no field and no spectral condition
(W3) is used: only `qft.vacuum` and the energy PVM `qft.spectralMeasureH.pvm`. -/
theorem tie_massiveGaussian_eigen {FI : Type*} [Fintype FI] [DecidableEq FI]
    {m : ℝ} (hm : 0 < m) (qft : PhysProof.WightmanTheory FI H)
    (htie : SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint m hm) qft) :
    ∃ v : H, v ≠ 0 ∧ @inner ℂ H _ qft.vacuum v = 0 ∧
      (qft.spectralMeasureH.pvm.proj {m} (measurableSet_singleton m)).toClm v = v := by
  obtain ⟨R, h1, h2, h3, ⟨f, hf, hne⟩⟩ := htie
  have hΩv : @inner ℂ H _ qft.vacuum (R f) = 0 := by
    rw [h1 f hf]
    simp
  refine ⟨R f, ?_, hΩv, ?_⟩
  · intro h0
    apply hne
    rw [hΩv, zero_smul, sub_zero, h0]
  set E := qft.spectralMeasureH.pvm
  set μ := BorelPVM.scalarPVMMeasureB E (R f) with hμ
  set c : ℝ := (massiveGaussianSchwartzTwoPoint m hm).S₂ (timeReflect f) f with hc_def
  -- Total mass `‖R f‖² = S₂(θf, f)` (Gram clause of the tie).
  have hnorm : c = ‖R f‖ ^ 2 := by
    have hre := @norm_sq_eq_re_inner ℂ H _ _ _ (R f)
    rw [h2 f f hf hf, RCLike.re_to_complex, Complex.ofReal_re] at hre
    exact hre.symm
  have hc : μ.real Set.univ = c := by
    rw [measureReal_def, hμ, BorelPVM.scalarPVMMeasureB_univ,
      ENNReal.toReal_ofReal (mul_self_nonneg _), hnorm, sq]
  -- The Laplace transform of `μ` is a pure exponential (heat clause + semigroup law).
  have hlap : ∀ τ : ℝ, 0 ≤ τ → ∫ t, Real.exp (-(τ * t)) ∂μ = Real.exp (-m * τ) * c := by
    intro τ hτ
    have h33 := h3 τ hτ f f hf hf
    rw [BorelPVM.offDiagIntegralB_self, integral_complex_ofReal,
      massiveGaussian_semigroup_law hm hf hf hτ] at h33
    exact_mod_cast h33
  exact proj_singleton_apply_eq_self_of_ae E
    (ae_eq_of_laplace_one_two hc (hlap 1 (by norm_num)) (hlap 2 (by norm_num)))

/-- **Sharpness: no gap above `m`.** Under the Gaussian tie, `hasMassGap m'` fails for every
`m' > m`: the gap would kill `E_H({m})` because `{m} ⊆ (0, m')`, and with it the eigenvector
of `tie_massiveGaussian_eigen`. -/
theorem tie_massiveGaussian_not_hasMassGap_above {FI : Type*} [Fintype FI] [DecidableEq FI]
    {m : ℝ} (hm : 0 < m) (qft : PhysProof.WightmanTheory FI H)
    (htie : SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint m hm) qft)
    {m' : ℝ} (hm' : m < m') : ¬ qft.hasMassGap m' := by
  intro hgap
  obtain ⟨v, hv, -, hvm⟩ := tie_massiveGaussian_eigen hm qft htie
  have h0 := hgap.2.1 {m} (measurableSet_singleton m)
    (fun t ht => by rw [Set.mem_singleton_iff.mp ht]; exact ⟨hm, hm'⟩)
  apply hv
  rw [← hvm, h0]
  simp [OrthogonalProjection.zero]

/-! ## 4. What the drafted specification demands, and the hypothesis-form refutation -/

/-- **The spec forces a theory with a sharp positive energy (implication form).**
If `SchwartzOSReconstructionWithMassGapSpec FI` holds, then for every `m > 0` there is a
nontrivial `WightmanTheory FI H` with `hasMassGap m`, with no gap above `m`, and with a nonzero
vector orthogonal to the vacuum on which `P₀` has the eigenvalue `m`. The spec is applied to
`massiveGaussianSchwartzTwoPoint m hm`, whose hypotheses hold by
`massiveGaussian_satisfies_massGapHypotheses`. No further hypothesis is used. -/
theorem spec_forces_sharp_energy_state (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (hspec : SchwartzOSReconstructionWithMassGapSpec FI) {m : ℝ} (hm : 0 < m) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (qft : PhysProof.WightmanTheory FI H),
      qft.isNontrivial ∧ qft.hasMassGap m ∧ (∀ m', m < m' → ¬ qft.hasMassGap m') ∧
      ∃ v : H, v ≠ 0 ∧ @inner ℂ H _ qft.vacuum v = 0 ∧
        (qft.spectralMeasureH.pvm.proj {m} (measurableSet_singleton m)).toClm v = v := by
  obtain ⟨H, _, _, _, qft, hnt, hgap, htie⟩ :=
    hspec (massiveGaussianSchwartzTwoPoint m hm) m (massiveGaussian_satisfies_massGapHypotheses hm)
  exact ⟨H, _, _, _, qft, hnt, hgap,
    fun _ hm' => tie_massiveGaussian_not_hasMassGap_above hm qft htie hm',
    tie_massiveGaussian_eigen hm qft htie⟩

/-- The Hamiltonian `P₀` of `qft` has no eigenvector with eigenvalue `E`: every vector fixed by
the spectral projection `E_H({E})` is zero. -/
def NoEnergyEigenvectorAt {FI : Type*} [Fintype FI] [DecidableEq FI]
    (qft : PhysProof.WightmanTheory FI H) (E : ℝ) : Prop :=
  ∀ v : H, (qft.spectralMeasureH.pvm.proj {E} (measurableSet_singleton E)).toClm v = v → v = 0

/-- **The hypothesis of the hypothesis-form refutation (not proved here).** No Wightman theory
with field index `FI` on a Hilbert space `H : Type` has an eigenvector of `P₀` at a positive
energy. This is the expected behaviour of a Lorentz-covariant theory; it is a hypothesis in this
file, and no in-tree theorem proves or refutes it. -/
def PositiveEnergyAtomsVanish (FI : Type) [Fintype FI] [DecidableEq FI] : Prop :=
  ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : PhysProof.WightmanTheory FI H) (E : ℝ), 0 < E → NoEnergyEigenvectorAt qft E

/-- **Hypothesis-form refutation at one mass.** If, for one `m > 0`, no Wightman theory with
`hasMassGap m` has an eigenvector of `P₀` at `m`, then the drafted spec is false. The hypothesis
is used once, on the theory that `spec_forces_sharp_energy_state` produces. -/
theorem not_spec_of_noEigenAt (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI]
    {m : ℝ} (hm : 0 < m)
    (hno : ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
      (qft : PhysProof.WightmanTheory FI H), qft.hasMassGap m → NoEnergyEigenvectorAt qft m) :
    ¬ SchwartzOSReconstructionWithMassGapSpec FI := by
  intro hspec
  obtain ⟨H, _, _, _, qft, -, hgap, -, v, hv, -, hvm⟩ := spec_forces_sharp_energy_state FI hspec hm
  exact hv (hno H qft hgap v hvm)

/-- **Target 2: hypothesis-form refutation.** If positive energy atoms vanish in every Wightman
theory with field index `FI`, then `¬ SchwartzOSReconstructionWithMassGapSpec FI`. Only the
instance `E = 1` of the hypothesis is used (`not_spec_of_noEigenAt` at `m = 1`). The hypothesis
`PositiveEnergyAtomsVanish FI` is not proved here. -/
theorem not_spec_of_noPositiveEigen (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (hno : PositiveEnergyAtomsVanish FI) : ¬ SchwartzOSReconstructionWithMassGapSpec FI :=
  not_spec_of_noEigenAt FI one_pos (fun H _ _ _ qft _ => hno H qft 1 one_pos)

/-! ## 5. Controls -/

/-- **Control: one Laplace sample does not pin the measure.** `μ = δ₀ + δ₂` has no mass below
`0`, total mass `2`, and `∫ e^{-λ} dμ = 1 + e^{-2} = e^{-m} · 2` for `m = -log((1 + e^{-2})/2)`,
which is positive. It fails the `t = 2` sample and is not concentrated at `m`. So the `h2`
hypothesis of `ae_eq_of_laplace_one_two` is load-bearing, even for measures supported on
`[0, ∞)`. -/
theorem one_laplace_sample_not_enough :
    ∃ (μ : Measure ℝ) (_ : IsFiniteMeasure μ) (m c : ℝ), 0 < m ∧
      μ (Set.Iio 0) = 0 ∧ μ.real Set.univ = c ∧
      ∫ t, Real.exp (-(1 * t)) ∂μ = Real.exp (-m * 1) * c ∧
      ∫ t, Real.exp (-(2 * t)) ∂μ ≠ Real.exp (-m * 2) * c ∧
      ¬ (∀ᵐ t ∂μ, t = m) := by
  set q : ℝ := (1 + Real.exp (-2)) / 2 with hq
  have hq0 : 0 < q := by positivity
  have hq1 : q < 1 := by
    have : Real.exp (-2) < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
    rw [hq]; linarith
  have hm : 0 < -Real.log q := by
    have := Real.log_neg hq0 hq1
    linarith
  have hexpm : Real.exp (-(-Real.log q)) = q := by
    rw [neg_neg, Real.exp_log hq0]
  refine ⟨Measure.dirac 0 + Measure.dirac 2, inferInstance, -Real.log q, 2, hm, ?_, ?_, ?_, ?_, ?_⟩
  · simp [Measure.add_apply, Measure.dirac_apply', measurableSet_Iio]
  · simp [measureReal_def]
    norm_num
  · rw [integral_add_measure (integrable_dirac (by simp)) (integrable_dirac (by simp)),
      integral_dirac, integral_dirac, mul_one, hexpm, hq]
    simp
  · rw [integral_add_measure (integrable_dirac (by simp)) (integrable_dirac (by simp)),
      integral_dirac, integral_dirac]
    have e : Real.exp (-(-Real.log q) * 2) = q ^ 2 := by
      rw [show -(-Real.log q) * 2 = -(-Real.log q) + -(-Real.log q) by ring, Real.exp_add,
        hexpm, sq]
    rw [e, hq]
    intro h
    have e4 : Real.exp (-(2 * 2)) = Real.exp (-2) ^ 2 := by
      rw [sq, ← Real.exp_add]; norm_num
    rw [mul_zero, neg_zero, Real.exp_zero, e4] at h
    have hlt : Real.exp (-2) < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
    have hpos : 0 < (1 - Real.exp (-2)) ^ 2 := by
      have : 0 < 1 - Real.exp (-2) := by linarith
      positivity
    nlinarith
  · intro h
    rw [ae_iff] at h
    have hmne : (0 : ℝ) ≠ -Real.log q := ne_of_lt hm
    have hle : (Measure.dirac (0 : ℝ)) {t : ℝ | ¬ t = -Real.log q} ≤
        ((Measure.dirac (0 : ℝ) + Measure.dirac (2 : ℝ)) : Measure ℝ)
          {t : ℝ | ¬ t = -Real.log q} := by
      rw [Measure.add_apply]
      exact le_self_add
    rw [h, Measure.dirac_apply_of_mem (show (0 : ℝ) ∈ {t : ℝ | ¬ t = -Real.log q} from hmne)]
      at hle
    simp at hle

/-- **Control: the per-theory predicate holds on vacuum-spanned theories.** If every vector is
a multiple of the vacuum, `P₀` has no eigenvector at any `E ≠ 0`: the vacuum lies in
`E_H({0})` (`WightmanTie.vacuum_mem_zero`), and `E_H({E}) E_H({0}) = 0`. -/
theorem noEnergyEigenvectorAt_of_vacuum_spans {FI : Type*} [Fintype FI] [DecidableEq FI]
    (qft : PhysProof.WightmanTheory FI H) (hspan : ∀ v : H, ∃ c : ℂ, v = c • qft.vacuum)
    {E : ℝ} (hE : E ≠ 0) : NoEnergyEigenvectorAt qft E := by
  intro v hv
  obtain ⟨c, rfl⟩ := hspan v
  set P := qft.spectralMeasureH.pvm
  have h0 := PhysProof.WightmanTie.vacuum_mem_zero qft
  have hinter := P.proj_inter {E} {0} (measurableSet_singleton E) (measurableSet_singleton 0)
  have hempty : ({E} ∩ {0} : Set ℝ) = ∅ := by
    ext t
    simp only [Set.mem_inter_iff, Set.mem_singleton_iff, Set.mem_empty_iff_false, iff_false,
      not_and]
    intro h1 h2
    exact hE (h1 ▸ h2)
  have hz : P.proj ({E} ∩ {0}) ((measurableSet_singleton E).inter (measurableSet_singleton 0)) =
      OrthogonalProjection.zero :=
    (P.proj_congr hempty _ MeasurableSet.empty).trans P.proj_empty
  have hΩ : (P.proj {E} (measurableSet_singleton E)).toClm qft.vacuum = 0 := by
    calc (P.proj {E} (measurableSet_singleton E)).toClm qft.vacuum
        = (P.proj {E} (measurableSet_singleton E)).toClm
            ((P.proj {0} (measurableSet_singleton 0)).toClm qft.vacuum) := by rw [h0]
      _ = (P.proj ({E} ∩ {0}) ((measurableSet_singleton E).inter
            (measurableSet_singleton 0))).toClm qft.vacuum := by rw [hinter]; rfl
      _ = 0 := by rw [hz]; simp [OrthogonalProjection.zero]
  rw [map_smul, hΩ, smul_zero] at hv
  exact hv.symm

/-- The in-tree inhabitant `vacuumWightmanTheory` (`H = ℂ`, `Ω = 1`) satisfies the per-theory
predicate at every `E ≠ 0`. It has no mass gap, so this does not touch the spec. -/
theorem vacuumWightmanTheory_noEnergyEigenvectorAt {E : ℝ} (hE : E ≠ 0) :
    NoEnergyEigenvectorAt vacuumWightmanTheory E :=
  noEnergyEigenvectorAt_of_vacuum_spans _ (fun v => ⟨v, by
    change v = v • (1 : ℂ)
    rw [smul_eq_mul, mul_one]⟩) hE

/-! ## 5b. The free massive scalar has no energy atom away from `0` -/

/-- The one-particle energy `√(‖p‖² + m²)` is measurable. -/
theorem measurable_massShellEnergy (m : ℝ) : Measurable (MassShellLorentz.energy m) := by
  unfold MassShellLorentz.energy
  fun_prop

/-- Level sets of the one-particle energy are Lebesgue-null: `√(‖p‖² + m²) = c` forces
`‖p‖ = √(c² - m²)`, a sphere in `ℝ³`. -/
theorem volume_energy_levelSet (m c : ℝ) :
    (volume : Measure MassShellLorentz.Momentum)
      {p | MassShellLorentz.energy m p = c} = 0 := by
  apply measure_mono_null (t := Metric.sphere (0 : MassShellLorentz.Momentum)
    (Real.sqrt (c ^ 2 - m ^ 2)))
  · intro p hp
    simp only [Set.mem_ofPred_eq] at hp
    rw [mem_sphere_zero_iff_norm]
    have h1 : ‖p‖ ^ 2 + m ^ 2 = c ^ 2 := by
      rw [← hp, MassShellLorentz.energy, Real.sq_sqrt (by positivity)]
    rw [show c ^ 2 - m ^ 2 = ‖p‖ ^ 2 by linarith, Real.sqrt_sq (norm_nonneg p)]
  · exact Measure.addHaar_sphere volume 0 _

/-- The same level sets are null for the Lorentz-invariant mass-shell measure, which is a
density against Lebesgue measure. -/
theorem measure_energy_levelSet (m c : ℝ) :
    MassShellLorentz.measure m {p | MassShellLorentz.energy m p = c} = 0 :=
  withDensity_absolutelyContinuous _ _ (volume_energy_levelSet m c)

/-- **Level sets of the total energy of `k + 1` free particles are null** for the product
mass-shell measure. Fubini over the first particle (`measurePreserving_piFinSuccAbove`,
`Measure.prod_apply_symm`): for fixed other momenta the slice is a one-particle level set. -/
theorem pi_energy_sum_levelSet (m E : ℝ) (k : ℕ) :
    (Measure.pi fun _ : Fin (k + 1) => MassShellLorentz.measure m)
      {p | ∑ i, MassShellLorentz.energy m (p i) = E} = 0 := by
  have hmp := measurePreserving_piFinSuccAbove
    (fun _ : Fin (k + 1) => MassShellLorentz.measure m) 0
  set T : Set (MassShellLorentz.Momentum × (Fin k → MassShellLorentz.Momentum)) :=
    {q | MassShellLorentz.energy m q.1 + ∑ j, MassShellLorentz.energy m (q.2 j) = E} with hT
  have hS : {p : Fin (k + 1) → MassShellLorentz.Momentum |
      ∑ i, MassShellLorentz.energy m (p i) = E} =
      (MeasurableEquiv.piFinSuccAbove (fun _ : Fin (k + 1) => MassShellLorentz.Momentum) 0) ⁻¹'
        T := by
    ext p
    simp only [Set.mem_ofPred_eq, Set.mem_preimage, hT]
    rw [Fin.sum_univ_succ]
    rfl
  have hTm : MeasurableSet T := by
    apply measurableSet_eq_fun _ measurable_const
    exact ((measurable_massShellEnergy m).comp measurable_fst).add
      (Finset.measurable_sum _ fun j _ =>
        (measurable_massShellEnergy m).comp ((measurable_pi_apply j).comp measurable_snd))
  rw [hS, hmp.measure_preimage_equiv, Measure.prod_apply_symm hTm]
  have hinner : ∀ y : Fin k → MassShellLorentz.Momentum,
      MassShellLorentz.measure m ((fun x => (x, y)) ⁻¹' T) = 0 := by
    intro y
    apply measure_mono_null _ (measure_energy_levelSet m
      (E - ∑ j, MassShellLorentz.energy m (y j)))
    intro x hx
    simp only [Set.mem_preimage, hT, Set.mem_ofPred_eq] at hx
    simp only [Set.mem_ofPred_eq]
    linarith
  simp [hinner]

/-- **The free field's energy PVM has no atom at `E ≠ 0`.** The energy PVM of
`WightmanTie.freeWightman m hm` is the time marginal of the direct sum of the `n`-particle
sector PVMs (`freeWightman_pvm_eq`), each a compression of an indicator multiplier on
`L²((mass-shell measure)ⁿ)`. The `0`-particle sector has energy `0 ≠ E`; on the `(k+1)`-particle
sector the preimage of `{E}` is null by `pi_energy_sum_levelSet`. -/
theorem freeWightman_energy_proj_singleton_eq_zero (m : ℝ) (hm : 0 < m) {E : ℝ} (hE : E ≠ 0) :
    (WightmanTie.freeWightman m hm).spectralMeasureH.pvm.proj {E} (measurableSet_singleton E) =
      OrthogonalProjection.zero := by
  rw [WightmanTie.freeWightman_pvm_eq]
  apply DirectSumBorelPVM.directSum_proj_eq_zero
  intro n
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_ae
  cases n with
  | zero =>
    refine ae_of_all _ fun p hp => hE ?_
    have h0 : MassShellSpectrum.totalMomentum m 0 p 0 = E := hp
    rw [MassShellSpectrum.totalMomentum_time] at h0
    simpa using h0.symm
  | succ k =>
    rw [ae_iff]
    apply measure_mono_null _ (pi_energy_sum_levelSet m (E / (2 * Real.pi)) k)
    intro p hp
    simp only [Set.mem_ofPred_eq, not_not] at hp ⊢
    have h0 : MassShellSpectrum.totalMomentum m (k + 1) p 0 = E := hp
    rw [MassShellSpectrum.totalMomentum_time] at h0
    rw [← h0]
    field_simp

/-- **The free field satisfies the per-theory hypothesis** at every `E ≠ 0`. This is a check of
`PositiveEnergyAtomsVanish` on an in-tree nontrivial gapped theory (`freeWightman_hasMassGap`,
`freeWightman_isNontrivial`), not a proof of it. -/
theorem freeWightman_noEnergyEigenvectorAt (m : ℝ) (hm : 0 < m) {E : ℝ} (hE : E ≠ 0) :
    NoEnergyEigenvectorAt (WightmanTie.freeWightman m hm) E := by
  intro v hv
  rw [freeWightman_energy_proj_singleton_eq_zero m hm hE] at hv
  simpa [OrthogonalProjection.zero] using hv.symm

/-- **Optional target: the Gaussian control never ties to the free field.** For all `M > 0`
and `m > 0`, `¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM) (freeWightman m hm)`:
the tie would force an energy eigenvector at `M` (`tie_massiveGaussian_eigen`), and the free
field has none. -/
theorem not_tie_massiveGaussian_freeWightman {M : ℝ} (hM : 0 < M) (m : ℝ) (hm : 0 < m) :
    ¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM) (WightmanTie.freeWightman m hm) := by
  intro htie
  obtain ⟨v, hv, -, hvM⟩ := tie_massiveGaussian_eigen hM _ htie
  exact hv (freeWightman_noEnergyEigenvectorAt m hm hM.ne' v hvM)

/-! ## 5c. Stress test: the in-tree pathological gapped model has no energy atom away from `0` -/

/-- **The degenerate gapped model's energy PVM has no atom at `E ≠ 0`.**
`WightmanTie.ZeroMomentumModel.theory Δ hΔ` (`HKClustering/ZeroMomentumTheory.lean`) fills every
field of `WightmanTheory` and has `hasMassGap Δ`, with zero smeared fields and a degenerate zero
eigenvalue of `P₀`. Its Hilbert space is `L²(Lebesgue + δ₀)` on `ℝ⁴` and its energy is the
multiplier `q(p)₀`, equal to `p₀` on the band and `0` off it. So `{q(p)₀ = E} ⊆ {p₀ = E}`, a
hyperplane: Lebesgue-null (`Measure.pi_hyperplane`) and missing the atom at `0` since `E ≠ 0`. -/
theorem zeroMomentumModel_energy_proj_singleton_eq_zero (Δ : ℝ) (hΔ : 0 < Δ) {E : ℝ}
    (hE : E ≠ 0) :
    (WightmanTie.ZeroMomentumModel.theory Δ hΔ).spectralMeasureH.pvm.proj {E}
      (measurableSet_singleton E) = OrthogonalProjection.zero := by
  refine MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_ae
    (μ := WightmanTie.ZeroMomentumModel.meas) (WightmanTie.ZeroMomentumModel.q Δ)
    (WightmanTie.ZeroMomentumModel.measurable_q Δ) ((fun p => p 0) ⁻¹' {E})
    ((measurable_pi_apply 0) (measurableSet_singleton E)) ?_
  have hmeas : MeasurableSet {p : WightmanTie.ZeroMomentumModel.X | p 0 = E} :=
    measurableSet_eq_fun (measurable_pi_apply 0) measurable_const
  have hvol : (volume : Measure WightmanTie.ZeroMomentumModel.X)
      {p : WightmanTie.ZeroMomentumModel.X | p 0 = E} = 0 :=
    Measure.pi_hyperplane (fun _ : Fin 4 => (volume : Measure ℝ)) 0 E
  have hdirac : (Measure.dirac (0 : WightmanTie.ZeroMomentumModel.X))
      {p : WightmanTie.ZeroMomentumModel.X | p 0 = E} = 0 := by
    rw [Measure.dirac_apply' _ hmeas, Set.indicator_of_notMem]
    intro h
    exact hE (by simpa using h.symm)
  have hnull : WightmanTie.ZeroMomentumModel.meas
      {p : WightmanTie.ZeroMomentumModel.X | p 0 = E} = 0 := by
    simp only [WightmanTie.ZeroMomentumModel.meas, Measure.add_apply, hvol, hdirac, add_zero]
  rw [ae_iff]
  apply measure_mono_null _ hnull
  intro p hp
  simp only [Set.mem_preimage, Set.mem_singleton_iff, not_not, Set.mem_ofPred_eq] at hp ⊢
  by_cases hb : p ∈ WightmanTie.ZeroMomentumModel.band Δ
  · rwa [WightmanTie.ZeroMomentumModel.q_of_mem hb] at hp
  · rw [WightmanTie.ZeroMomentumModel.q_of_not_mem hb] at hp
    exact absurd hp.symm (by simpa using hE)

/-- **The degenerate gapped model satisfies the per-theory hypothesis** at every `E ≠ 0`. It is
a gapped `WightmanTheory`, so it lies in the range of the hypothesis of `not_spec_of_noEigenAt`.
This checks the hypothesis on that model; it does not prove `PositiveEnergyAtomsVanish`. -/
theorem zeroMomentumModel_noEnergyEigenvectorAt (Δ : ℝ) (hΔ : 0 < Δ) {E : ℝ} (hE : E ≠ 0) :
    NoEnergyEigenvectorAt (WightmanTie.ZeroMomentumModel.theory Δ hΔ) E := by
  intro v hv
  rw [zeroMomentumModel_energy_proj_singleton_eq_zero Δ hΔ hE] at hv
  simpa [OrthogonalProjection.zero] using hv.symm

/-- **The Gaussian control does not tie to the degenerate gapped model either.** For all
`M > 0` and `Δ > 0`,
`¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM) (ZeroMomentumModel.theory Δ hΔ)`. -/
theorem not_tie_massiveGaussian_zeroMomentumModel {M : ℝ} (hM : 0 < M) (Δ : ℝ) (hΔ : 0 < Δ) :
    ¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint M hM)
      (WightmanTie.ZeroMomentumModel.theory Δ hΔ) := by
  intro htie
  obtain ⟨v, hv, -, hvM⟩ := tie_massiveGaussian_eigen hM _ htie
  exact hv (zeroMomentumModel_noEnergyEigenvectorAt Δ hΔ hM.ne' v hvM)

/-! ## 6. Inline checks, concrete instances and kernel guards -/

#check @ae_eq_of_laplace_one_two
#check @proj_singleton_apply_eq_self_of_ae
#check @proj_singleton_ne_of_eigen
#check @tie_massiveGaussian_eigen
#check @tie_massiveGaussian_not_hasMassGap_above
#check @spec_forces_sharp_energy_state
#check @NoEnergyEigenvectorAt
#check @PositiveEnergyAtomsVanish
#check @not_spec_of_noEigenAt
#check @not_spec_of_noPositiveEigen
#check @one_laplace_sample_not_enough
#check @noEnergyEigenvectorAt_of_vacuum_spans
#check @vacuumWightmanTheory_noEnergyEigenvectorAt
#check @measurable_massShellEnergy
#check @volume_energy_levelSet
#check @measure_energy_levelSet
#check @pi_energy_sum_levelSet
#check @freeWightman_energy_proj_singleton_eq_zero
#check @freeWightman_noEnergyEigenvectorAt
#check @not_tie_massiveGaussian_freeWightman
#check @zeroMomentumModel_energy_proj_singleton_eq_zero
#check @zeroMomentumModel_noEnergyEigenvectorAt
#check @not_tie_massiveGaussian_zeroMomentumModel

/-- Target 1 at `m = 1`, on any Wightman theory. -/
example {FI : Type*} [Fintype FI] [DecidableEq FI] (qft : PhysProof.WightmanTheory FI H)
    (htie : SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint 1 one_pos) qft) :
    ∃ v : H, v ≠ 0 ∧ @inner ℂ H _ qft.vacuum v = 0 ∧
      (qft.spectralMeasureH.pvm.proj {1} (measurableSet_singleton 1)).toClm v = v :=
  tie_massiveGaussian_eigen one_pos qft htie

/-- The eigenvector of target 1 at `m = 1` is not an eigenvector at `2`. -/
example {FI : Type*} [Fintype FI] [DecidableEq FI] (qft : PhysProof.WightmanTheory FI H)
    (htie : SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint 1 one_pos) qft) :
    ∃ v : H, v ≠ 0 ∧
      (qft.spectralMeasureH.pvm.proj {2} (measurableSet_singleton 2)).toClm v ≠ v := by
  obtain ⟨v, hv, -, hv1⟩ := tie_massiveGaussian_eigen one_pos qft htie
  exact ⟨v, hv, proj_singleton_ne_of_eigen _ hv (by norm_num) hv1⟩

/-- Under the tie at `m = 1`, there is no mass gap `2`. -/
example {FI : Type*} [Fintype FI] [DecidableEq FI] (qft : PhysProof.WightmanTheory FI H)
    (htie : SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint 1 one_pos) qft) :
    ¬ qft.hasMassGap 2 :=
  tie_massiveGaussian_not_hasMassGap_above one_pos qft htie (by norm_num)

/-- Target 2 for the scalar field index `Unit`. -/
example (hno : PositiveEnergyAtomsVanish Unit) : ¬ SchwartzOSReconstructionWithMassGapSpec Unit :=
  not_spec_of_noPositiveEigen Unit hno

/-- The spec at `FI = Unit`, mass `1`, produces a sharp-energy scalar theory. -/
example (hspec : SchwartzOSReconstructionWithMassGapSpec Unit) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (qft : PhysProof.WightmanTheory Unit H),
      qft.isNontrivial ∧ qft.hasMassGap 1 ∧ (∀ m', 1 < m' → ¬ qft.hasMassGap m') ∧
      ∃ v : H, v ≠ 0 ∧ @inner ℂ H _ qft.vacuum v = 0 ∧
        (qft.spectralMeasureH.pvm.proj {1} (measurableSet_singleton 1)).toClm v = v :=
  spec_forces_sharp_energy_state Unit hspec one_pos

/-- The predicate holds on `vacuumWightmanTheory` at `E = 1`. -/
example : NoEnergyEigenvectorAt vacuumWightmanTheory 1 :=
  vacuumWightmanTheory_noEnergyEigenvectorAt one_ne_zero

/-- The Gaussian control at mass `1` does not tie to the free field at mass `1`. -/
example : ¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint 1 one_pos)
    (WightmanTie.freeWightman 1 one_pos) :=
  not_tie_massiveGaussian_freeWightman one_pos 1 one_pos

/-- The free field at mass `1` has no energy eigenvector at its own gap `2π`. -/
example : NoEnergyEigenvectorAt (WightmanTie.freeWightman 1 one_pos) (2 * Real.pi * 1) :=
  freeWightman_noEnergyEigenvectorAt 1 one_pos (by positivity)

/-- The free field is a nontrivial gapped theory satisfying the per-theory hypothesis at its
gap, so the hypothesis of `not_spec_of_noEigenAt` holds on it (at mass `2π`). -/
example : (WightmanTie.freeWightman 1 one_pos).isNontrivial ∧
    (WightmanTie.freeWightman 1 one_pos).hasMassGap (2 * Real.pi * 1) ∧
    NoEnergyEigenvectorAt (WightmanTie.freeWightman 1 one_pos) (2 * Real.pi * 1) :=
  ⟨WightmanTie.freeWightman_isNontrivial 1 one_pos, WightmanTie.freeWightman_hasMassGap 1 one_pos,
    freeWightman_noEnergyEigenvectorAt 1 one_pos (by positivity)⟩

/-- The degenerate gapped model at `Δ = 1` has no energy eigenvector at `1`, and the Gaussian
control at mass `1` does not tie to it. -/
example : NoEnergyEigenvectorAt (WightmanTie.ZeroMomentumModel.theory 1 one_pos) 1 ∧
    ¬ SchwartzTwoPointTie (massiveGaussianSchwartzTwoPoint 1 one_pos)
      (WightmanTie.ZeroMomentumModel.theory 1 one_pos) :=
  ⟨zeroMomentumModel_noEnergyEigenvectorAt 1 one_pos one_ne_zero,
    not_tie_massiveGaussian_zeroMomentumModel one_pos 1 one_pos⟩

/-- The support-free rigidity lemma on a concrete point mass: `δ₃` with mass `1` and the
samples `e^{-3}`, `e^{-6}` is concentrated at `3`. -/
example : ∀ᵐ t ∂(Measure.dirac (3 : ℝ)), t = 3 :=
  ae_eq_of_laplace_one_two (m := 3) (c := 1) (by simp [measureReal_def])
    (by rw [integral_dirac]; ring_nf) (by rw [integral_dirac]; ring_nf)

#print axioms ae_eq_of_laplace_one_two
#print axioms proj_singleton_apply_eq_self_of_ae
#print axioms proj_singleton_ne_of_eigen
#print axioms tie_massiveGaussian_eigen
#print axioms tie_massiveGaussian_not_hasMassGap_above
#print axioms spec_forces_sharp_energy_state
#print axioms NoEnergyEigenvectorAt
#print axioms PositiveEnergyAtomsVanish
#print axioms not_spec_of_noEigenAt
#print axioms not_spec_of_noPositiveEigen
#print axioms one_laplace_sample_not_enough
#print axioms noEnergyEigenvectorAt_of_vacuum_spans
#print axioms vacuumWightmanTheory_noEnergyEigenvectorAt
#print axioms measurable_massShellEnergy
#print axioms volume_energy_levelSet
#print axioms measure_energy_levelSet
#print axioms pi_energy_sum_levelSet
#print axioms freeWightman_energy_proj_singleton_eq_zero
#print axioms freeWightman_noEnergyEigenvectorAt
#print axioms not_tie_massiveGaussian_freeWightman
#print axioms zeroMomentumModel_energy_proj_singleton_eq_zero
#print axioms zeroMomentumModel_noEnergyEigenvectorAt
#print axioms not_tie_massiveGaussian_zeroMomentumModel

assert_no_sorry ae_eq_of_laplace_one_two
assert_no_sorry proj_singleton_apply_eq_self_of_ae
assert_no_sorry proj_singleton_ne_of_eigen
assert_no_sorry tie_massiveGaussian_eigen
assert_no_sorry tie_massiveGaussian_not_hasMassGap_above
assert_no_sorry spec_forces_sharp_energy_state
assert_no_sorry NoEnergyEigenvectorAt
assert_no_sorry PositiveEnergyAtomsVanish
assert_no_sorry not_spec_of_noEigenAt
assert_no_sorry not_spec_of_noPositiveEigen
assert_no_sorry one_laplace_sample_not_enough
assert_no_sorry noEnergyEigenvectorAt_of_vacuum_spans
assert_no_sorry vacuumWightmanTheory_noEnergyEigenvectorAt
assert_no_sorry measurable_massShellEnergy
assert_no_sorry volume_energy_levelSet
assert_no_sorry measure_energy_levelSet
assert_no_sorry pi_energy_sum_levelSet
assert_no_sorry freeWightman_energy_proj_singleton_eq_zero
assert_no_sorry freeWightman_noEnergyEigenvectorAt
assert_no_sorry not_tie_massiveGaussian_freeWightman
assert_no_sorry zeroMomentumModel_energy_proj_singleton_eq_zero
assert_no_sorry zeroMomentumModel_noEnergyEigenvectorAt
assert_no_sorry not_tie_massiveGaussian_zeroMomentumModel

assert_pure_kernel ae_eq_of_laplace_one_two
assert_pure_kernel proj_singleton_apply_eq_self_of_ae
assert_pure_kernel proj_singleton_ne_of_eigen
assert_pure_kernel tie_massiveGaussian_eigen
assert_pure_kernel tie_massiveGaussian_not_hasMassGap_above
assert_pure_kernel spec_forces_sharp_energy_state
assert_pure_kernel NoEnergyEigenvectorAt
assert_pure_kernel PositiveEnergyAtomsVanish
assert_pure_kernel not_spec_of_noEigenAt
assert_pure_kernel not_spec_of_noPositiveEigen
assert_pure_kernel one_laplace_sample_not_enough
assert_pure_kernel noEnergyEigenvectorAt_of_vacuum_spans
assert_pure_kernel vacuumWightmanTheory_noEnergyEigenvectorAt
assert_pure_kernel measurable_massShellEnergy
assert_pure_kernel volume_energy_levelSet
assert_pure_kernel measure_energy_levelSet
assert_pure_kernel pi_energy_sum_levelSet
assert_pure_kernel freeWightman_energy_proj_singleton_eq_zero
assert_pure_kernel freeWightman_noEnergyEigenvectorAt
assert_pure_kernel not_tie_massiveGaussian_freeWightman
assert_pure_kernel zeroMomentumModel_energy_proj_singleton_eq_zero
assert_pure_kernel zeroMomentumModel_noEnergyEigenvectorAt
assert_pure_kernel not_tie_massiveGaussian_zeroMomentumModel

end PhysProof.SchwartzSpecObstruction
