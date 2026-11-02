import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeGeometry

/-!
# Exact conditional incompatibility for finite-tube approximation

The coefficient error is controlled by one forward vacuum image. A fixed
operator-norm bound in the thin-tube approximation would therefore conflict
with the original uniform positive-rate bounded-region majorant for an actual
nonzero separated coefficient. That approximation remains an explicit unproved
premise. No timelike-envelope theorem or unconditional HK refutation is claimed.
-/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.FreeScalarFiniteTubeCovarianceReduction
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarNormControlledApproximation
open FreeScalarUniformCovarianceTransfer FreeScalarFiniteTubeGeometry
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarMassiveJointSupport FreeScalarLocalityBoundaryMatching

variable (m : ℝ) (hm : 0 < m)

/-- The actual vector-state covariance needs only the right operator's forward
vacuum image; the coefficient is the explicit constant two. -/
theorem covariance_error_le (A B D : Op m hm) :
    ‖vacuumCovariance m hm A B - vacuumCovariance m hm A D‖ ≤
      2 * ‖A‖ * ‖(B - D) (vacuum (OneParticleSpace m hm))‖ := by
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  let E := (B - D) Ω
  have hΩ : ‖Ω‖ = 1 := vacuum_norm _
  have hA : ‖A Ω‖ ≤ ‖A‖ := by simpa only [hΩ, mul_one] using A.le_opNorm Ω
  have hAs : ‖star A Ω‖ ≤ ‖A‖ := by
    simpa only [norm_star, hΩ, mul_one] using (star A).le_opNorm Ω
  have he : vacuumCovariance m hm A B - vacuumCovariance m hm A D =
      inner ℂ (star A Ω) E - inner ℂ Ω (A Ω) * inner ℂ Ω E := by
    have hsub (x y z : ScalarFockSpace m hm) :
        inner ℂ x (y - z) = inner ℂ x y - inner ℂ x z := inner_sub_right x y z
    simp only [vacuumCovariance_eq_inner_star, E, ContinuousLinearMap.sub_apply, Ω]
    rw [hsub, hsub (vacuum (OneParticleSpace m hm))]
    ring
  have hleft : ‖inner ℂ (star A Ω) E‖ ≤ ‖A‖ * ‖E‖ :=
    (norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_right hAs (norm_nonneg _))
  have hmean : ‖inner ℂ Ω (A Ω)‖ ≤ ‖A‖ := by
    exact (norm_inner_le_norm _ _).trans (by simpa only [hΩ, one_mul] using hA)
  have hright : ‖inner ℂ Ω E‖ ≤ ‖E‖ := by
    simpa only [hΩ, one_mul] using! norm_inner_le_norm Ω E
  rw [he]
  calc
    _ ≤ ‖inner ℂ (star A Ω) E‖ + ‖inner ℂ Ω (A Ω) * inner ℂ Ω E‖ := norm_sub_le _ _
    _ = ‖inner ℂ (star A Ω) E‖ + ‖inner ℂ Ω (A Ω)‖ * ‖inner ℂ Ω E‖ := by rw [norm_mul]
    _ ≤ ‖A‖ * ‖E‖ + ‖A‖ * ‖E‖ := add_le_add hleft
      (mul_le_mul hmean hright (norm_nonneg _) (norm_nonneg _))
    _ = _ := by dsimp only [E, Ω]; ring

/-- An explicit open obligation, not an axiom: one fixed finite norm bound works
for every tube index and every forward-vacuum approximation tolerance. -/
def TubeVacuumApproximation (D : Op m hm) (K : ℝ) : Prop :=
  ∀ n : ℕ, ∀ ε : ℝ, 0 < ε →
    ∃ Dn : regionAlgebra m hm (tubeSequence n), ‖(Dn : Op m hm)‖ ≤ K ∧
      ‖((Dn : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ < ε

/-- This is an incompatibility between distinct properties. The actual fixed-K
approximation is explicitly assumed and is not asserted by this theorem. -/
theorem no_bounded_estimate_of_tube_approximation
    (A : regionAlgebra m hm box) (D : regionAlgebra m hm separatedBox)
    (hne : vacuumCovariance m hm A D ≠ 0) (K : ℝ) (hK : 0 ≤ K)
    (happrox : TubeVacuumApproximation m hm D K)
    (Δ C : ℝ) (hΔ : 0 < Δ) (hC : 0 ≤ C) :
    ¬ BoundedCovarianceEstimate m hm Δ C := by
  intro hbounded
  have happ (n : ℕ) := happrox n ((1 : ℝ) / (n + 1)) (by positivity)
  choose Dn hDn hclose using happ
  have heps : Tendsto (fun n : ℕ => (1 : ℝ) / (n + 1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have hlimit : Tendsto (fun n => vacuumCovariance m hm A (Dn n)) atTop
      (𝓝 (vacuumCovariance m hm A D)) := by
    apply Metric.tendsto_nhds.mpr
    intro ε hε
    have ht : Tendsto (fun n : ℕ => 2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)))
        atTop (𝓝 0) := by simpa only [mul_zero] using heps.const_mul (2 * ‖(A : Op m hm)‖)
    filter_upwards [Metric.tendsto_nhds.mp ht ε hε] with n hn
    rw [dist_eq_norm]
    have hb := covariance_error_le m hm A (Dn n) D
    have hh : ‖vacuumCovariance m hm A (Dn n) - vacuumCovariance m hm A D‖ ≤
        2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)) :=
      hb.trans (mul_le_mul_of_nonneg_left (hclose n).le (by positivity))
    have hn' : 2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)) < ε := by
      simpa only [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity :
        0 ≤ 2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)))] using hn
    exact hh.trans_lt hn'
  have hb (n : ℕ) : ‖vacuumCovariance m hm A (Dn n)‖ ≤
      C * ‖(A : Op m hm)‖ * K * Real.exp (-Δ * separation n) := by
    have hn : 8 ≤ (n : ℝ) + 8 := by have := Nat.cast_nonneg (α := ℝ) n; linarith
    have hh := hbounded box (tubeSequence n) box_bounded (tube_bounded hn)
      A (Dn n) (tube_locality hn) (separation n) (separation_pos n) (sequence_separation n)
    exact hh.trans (by gcongr; exact hDn n)
  have hzero : Tendsto (fun n => vacuumCovariance m hm A (Dn n)) atTop (𝓝 0) :=
    squeeze_zero_norm hb (by simpa only [abs_of_nonneg hK, mul_zero] using
      (rate_tendsto_zero hΔ).const_mul (C * ‖(A : Op m hm)‖ * |K|))
  exact hne (tendsto_nhds_unique hlimit hzero)

/-- The zero operator has exact zero approximants, but no nonzero covariance.
This control cannot discharge the approximation premise for the nonzero witness. -/
theorem zero_approximation_control : TubeVacuumApproximation m hm 0 0 := by
  intro n ε hε
  refine ⟨0, ?_, ?_⟩
  · change ‖(0 : Op m hm)‖ ≤ 0
    simp
  · change ‖((0 : Op m hm) - 0) (vacuum (OneParticleSpace m hm))‖ < ε
    rw [sub_self]
    change ‖(0 : ScalarFockSpace m hm)‖ < ε
    simpa using hε

/-- Exact approximation of zero coexists with zero covariance, in contrast to
 the genuinely nonzero actual pair in the following theorem. -/
theorem zero_control (A : Op m hm) :
    TubeVacuumApproximation m hm 0 0 ∧ vacuumCovariance m hm A 0 = 0 :=
  ⟨zero_approximation_control m hm,
    (FreeScalarUniformCovarianceTransfer.zero_covariance_control m hm A).2⟩

/-- The nonzero pair is earned in the actual fixed separated box algebras.
Only its tube approximation remains conditional in the incompatibility conclusion. -/
theorem actual_pair_incompatibility_control :
    ∃ A : regionAlgebra m hm box, ∃ D : regionAlgebra m hm separatedBox,
      vacuumCovariance m hm A D ≠ 0 ∧
      ∀ K : ℝ, 0 ≤ K → TubeVacuumApproximation m hm D K →
        ∀ Δ C : ℝ, 0 < Δ → 0 ≤ C → ¬ BoundedCovarianceEstimate m hm Δ C := by
  obtain ⟨C, _, _, _, x, hx, D, he, _, hne⟩ := separated_box_nonzero_control m hm
  have hn : vacuumCovariance m hm (star C) D ≠ 0 := by
    simpa only [vacuumCovariance_eq_public, FreeScalarSubregionClustering.localCovariance] using! hne
  exact ⟨star C, D, hn, fun K hK happ Δ C₀ hΔ hC =>
    no_bounded_estimate_of_tube_approximation m hm (star C) D hn K hK happ Δ C₀ hΔ hC⟩

/-- Every uncompleted `BoundedCovarianceEstimate` implies its completed-region
counterpart `CausallyCompleteBoundedCovarianceEstimate` at the same exponential
rate `Δ` and prefactor `C`, because `O ⊆ causalCompletion O` and
`V ⊆ causalCompletion V` make the completed separation hypothesis at least as
strong as the uncompleted one. -/
theorem causallyCompleteBoundedCovarianceEstimate_of_boundedCovarianceEstimate
    (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) :
    CausallyCompleteBoundedCovarianceEstimate m hm Δ C := by
  intro O V hO hV A B hlocal d hd hsep
  exact hbounded O V hO hV A B hlocal d hd fun x hx y hy =>
    hsep x (subset_causalCompletion O hx) y (subset_causalCompletion V hy)

/-- The Lorentz interval equals minus the squared time component plus the
squared Euclidean spatial norm. -/
theorem lorentz_eq_spatial_norm_sq (q : MinkowskiSpace) :
    lorentzInner q q = -(q 0) ^ 2 + ‖spatialPart q‖ ^ 2 := by
  have hs : ‖spatialPart q‖ ^ 2 = (q 1) ^ 2 + (q 2) ^ 2 + (q 3) ^ 2 := by
    simpa [spatialPart, Fin.sum_univ_three] using EuclideanSpace.real_norm_sq_eq (spatialPart q)
  rw [lorentz_square]
  linarith

/-- Every point of the fixed remote box `separatedBox` lies in the double causal
complement `causalCompletion (tube T)` of every finite tube with `8 ≤ T`. Any
point spacelike separated from `tube T` is spacelike separated from both
`pastEndpoint T` and `futureEndpoint T`, forcing its spatial distance from
`tubeCenter T` to exceed `|z 0| + (T - 1)` and hence to remain spacelike
separated from every point inside the endpoint diamond margin `separatedBox`. -/
theorem separatedBox_subset_causalCompletion_tube {T : ℝ} (hT : 8 ≤ T) :
    separatedBox ⊆ causalCompletion (tube T) := by
  intro a ha z hz
  have hp : 0 < lorentzInner (z - pastEndpoint T) (z - pastEndpoint T) :=
    hz (pastEndpoint T) (endpoints_mem hT).1
  have hf : 0 < lorentzInner (z - futureEndpoint T) (z - futureEndpoint T) :=
    hz (futureEndpoint T) (endpoints_mem hT).2
  have hsp_past : spatialPart (z - pastEndpoint T) = spatialPart (z - tubeCenter T) := by
    ext i; fin_cases i <;> simp [spatialPart, pastEndpoint, tubeCenter]
  have hsp_fut : spatialPart (z - futureEndpoint T) = spatialPart (z - tubeCenter T) := by
    ext i; fin_cases i <;> simp [spatialPart, futureEndpoint, tubeCenter]
  have ht_past : (z - pastEndpoint T) 0 = z 0 + (T - 1) := by
    simp [pastEndpoint]; ring
  have ht_fut : (z - futureEndpoint T) 0 = z 0 - (T - 1) := by
    simp [futureEndpoint]
  rw [lorentz_eq_spatial_norm_sq, hsp_past, ht_past] at hp
  rw [lorentz_eq_spatial_norm_sq, hsp_fut, ht_fut] at hf
  have hR_nonneg : 0 ≤ ‖spatialPart (z - tubeCenter T)‖ := norm_nonneg _
  have hz_pos : z 0 + (T - 1) < ‖spatialPart (z - tubeCenter T)‖ := by nlinarith
  have hz_neg : -z 0 + (T - 1) < ‖spatialPart (z - tubeCenter T)‖ := by nlinarith
  have hmargin := diamond_margin hT ha
  have ha_pos : a 0 ≤ |a 0| := le_abs_self (a 0)
  have ha_neg : -a 0 ≤ |a 0| := neg_le_abs (a 0)
  have hsp_decomp : spatialPart (z - tubeCenter T) =
      spatialPart (a - tubeCenter T) - spatialPart (a - z) := by
    ext i; simp [spatialPart]
  have htri : ‖spatialPart (z - tubeCenter T)‖ ≤
      ‖spatialPart (a - tubeCenter T)‖ + ‖spatialPart (a - z)‖ := by
    rw [hsp_decomp]
    exact norm_sub_le _ _
  have hdiff_pos : (a - z) 0 < ‖spatialPart (a - z)‖ := by
    change a 0 - z 0 < ‖spatialPart (a - z)‖
    linarith
  have hdiff_neg : -((a - z) 0) < ‖spatialPart (a - z)‖ := by
    change -(a 0 - z 0) < ‖spatialPart (a - z)‖
    linarith
  change 0 < lorentzInner (a - z) (a - z)
  rw [lorentz_eq_spatial_norm_sq]
  nlinarith

/-- For every tube index `n`, the fixed remote box `separatedBox` is contained
in the causal completion `causalCompletion (tubeSequence n)`. -/
theorem separatedBox_subset_causalCompletion_tubeSequence (n : ℕ) :
    separatedBox ⊆ causalCompletion (tubeSequence n) := by
  have hn : 8 ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  exact separatedBox_subset_causalCompletion_tube hn

/-- Whereas the uncompleted regions `box` and `tubeSequence n` have growing
all-pairs Lorentz separation `separation n ^ 2 = n + 8`, their causal
completions `causalCompletion box` and `causalCompletion (tubeSequence n)`
always contain the fixed pair `(0, separatedCenter)` at invariant squared
separation `576 = 24 ^ 2`. -/
theorem causalCompletion_tubeSequence_fixed_pair_576 (n : ℕ) :
    (0 : MinkowskiSpace) ∈ causalCompletion box ∧
      separatedCenter ∈ causalCompletion (tubeSequence n) ∧
      lorentzInner ((0 : MinkowskiSpace) - separatedCenter)
        ((0 : MinkowskiSpace) - separatedCenter) = 576 := by
  refine ⟨subset_causalCompletion box zero_mem_box, ?_, ?_⟩
  · apply separatedBox_subset_causalCompletion_tubeSequence n
    rw [separatedBox_eq_ball]
    exact Metric.mem_ball_self (by norm_num)
  · rw [lorentz_square]
    norm_num [separatedCenter, Matrix.cons_val_two, Matrix.cons_val_three]

/-- Because `(0, separatedCenter)` belongs to
`causalCompletion box × causalCompletion (tubeSequence n)` with invariant
squared separation `576` for every `n`, the completed-region separation
condition `separation n ^ 2 ≤ lorentzInner (x - y) (x - y)` fails on
`causalCompletion box` and `causalCompletion (tubeSequence n)` for all
`n ≥ 569` (`separation n ^ 2 = n + 8 ≥ 577 > 576`). Thus `tubeSequence n` does
not trigger the separation hypothesis of `CausallyCompleteBoundedCovarianceEstimate`
with growing `separation n`. -/
theorem not_causalCompletion_sequence_separation {n : ℕ} (hn : 569 ≤ n) :
    ¬ (∀ x ∈ causalCompletion box, ∀ y ∈ causalCompletion (tubeSequence n),
        separation n ^ 2 ≤ lorentzInner (x - y) (x - y)) := by
  intro hsep
  obtain ⟨h0, hsc, h576⟩ := causalCompletion_tubeSequence_fixed_pair_576 n
  have hle := hsep 0 h0 separatedCenter hsc
  rw [separation_sq, h576] at hle
  have hn' : (569 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  linarith

/-- Antitonicity of `causalComplement` plus `(O'')' = O'` implies that every
point spacelike separated from `tube T` (`8 ≤ T`) is automatically spacelike
separated from `separatedBox`. -/
theorem causalComplement_tube_subset_causalComplement_separatedBox {T : ℝ} (hT : 8 ≤ T) :
    causalComplement (tube T) ⊆ causalComplement separatedBox := by
  simpa only [causalComplement_causalCompletion] using
    causalComplement_antitone (separatedBox_subset_causalCompletion_tube hT)

/-- Monotonicity and idempotence of `causalCompletion` lift
`separatedBox ⊆ causalCompletion (tube T)` to full causal-completion inclusion
`causalCompletion separatedBox ⊆ causalCompletion (tube T)` for `8 ≤ T`. -/
theorem causalCompletion_separatedBox_subset_causalCompletion_tube {T : ℝ} (hT : 8 ≤ T) :
    causalCompletion separatedBox ⊆ causalCompletion (tube T) := by
  simpa only [causalCompletion_idempotent] using
    causalCompletion_mono (separatedBox_subset_causalCompletion_tube hT)

/-- For every tube index `n`, the causal completion of `separatedBox` is
contained in the causal completion of `tubeSequence n`. -/
theorem causalCompletion_separatedBox_subset_causalCompletion_tubeSequence (n : ℕ) :
    causalCompletion separatedBox ⊆ causalCompletion (tubeSequence n) := by
  have hn : 8 ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  exact causalCompletion_separatedBox_subset_causalCompletion_tube hn

/-- Diagonal extraction from `TubeVacuumApproximation`: evaluating the uniform
tolerance quantifier at `ε_n = 1 / (n + 1)` yields a single diagonal sequence
`Dn : ∀ n, regionAlgebra m hm (tubeSequence n)` with uniform norm bound `K`
and vanishing forward-vacuum approximation error. -/
theorem tube_approximation_yields_diagonal_sequence
    (D : Op m hm) (K : ℝ) (happrox : TubeVacuumApproximation m hm D K) :
    ∃ Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n),
      (∀ n, ‖(Dn n : Op m hm)‖ ≤ K) ∧
      Tendsto (fun n => ‖((Dn n : Op m hm) - D)
        (vacuum (OneParticleSpace m hm))‖) atTop (𝓝 0) := by
  have happ (n : ℕ) := happrox n ((1 : ℝ) / (n + 1)) (by positivity)
  choose Dn hDn hclose using happ
  refine ⟨Dn, hDn, ?_⟩
  exact squeeze_zero (fun _ => norm_nonneg _) (fun n => (hclose n).le)
    tendsto_one_div_add_atTop_nhds_zero_nat

/-- Any exponential norm-growth budget `K * exp(α * separation n)` with growth
rate `α` strictly below the clustering rate `Δ` (`α < Δ`) still has vanishing
weighted cost after multiplication by `exp(-Δ * separation n)`. -/
theorem subrate_budget_tendsto_zero (K α Δ : ℝ) (hαΔ : α < Δ) :
    Tendsto (fun n => (K * Real.exp (α * separation n)) *
      Real.exp (-Δ * separation n)) atTop (𝓝 0) := by
  have heq (n : ℕ) : (K * Real.exp (α * separation n)) *
      Real.exp (-Δ * separation n) = K * Real.exp (-(Δ - α) * separation n) := by
    rw [mul_assoc, ← Real.exp_add]
    congr 1
    ring
  simp_rw [heq]
  simpa only [mul_zero] using (rate_tendsto_zero (sub_pos.mpr hαΔ)).const_mul K

/-- Pointwise finite-index lower bound under `BoundedCovarianceEstimate`: at
every tube index `n`, the target covariance norm minus the forward-vacuum
approximation error `2 * ‖A‖ * ‖(Dn n - D) Ω‖` is bounded above by the
clustering majorant `C * ‖A‖ * ‖Dn n‖ * exp(-Δ * separation n)`. -/
theorem pointwise_weighted_norm_lower_bound_of_bounded_estimate
    (A : regionAlgebra m hm box) (D : Op m hm)
    (Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n))
    (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) (n : ℕ) :
    ‖vacuumCovariance m hm A D‖ -
        2 * ‖(A : Op m hm)‖ *
          ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ ≤
      C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ *
        Real.exp (-Δ * separation n) := by
  have hn : 8 ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  have hmaj := hbounded box (tubeSequence n) box_bounded (tube_bounded hn)
    A (Dn n) (tube_locality hn) (separation n) (separation_pos n) (sequence_separation n)
  have herr := covariance_error_le m hm A (Dn n) D
  have htri : ‖vacuumCovariance m hm A D‖ -
      ‖vacuumCovariance m hm A (Dn n) - vacuumCovariance m hm A D‖ ≤
      ‖vacuumCovariance m hm A (Dn n)‖ := by
    have h := norm_sub_le (vacuumCovariance m hm A (Dn n))
      (vacuumCovariance m hm A (Dn n) - vacuumCovariance m hm A D)
    rw [sub_sub_cancel] at h
    linarith
  linarith

/-- Pointwise exponential norm-growth necessity under `BoundedCovarianceEstimate`:
multiplying `pointwise_weighted_norm_lower_bound_of_bounded_estimate` by
`exp(Δ * separation n)` shows that at every tube index `n`, `C * ‖A‖ * ‖Dn n‖`
is at least `(‖cov(A, D)‖ - 2 ‖A‖ ‖(Dn n - D) Ω‖) * exp(Δ * separation n)`. -/
theorem pointwise_exp_norm_lower_bound_of_bounded_estimate
    (A : regionAlgebra m hm box) (D : Op m hm)
    (Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n))
    (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) (n : ℕ) :
    (‖vacuumCovariance m hm A D‖ -
        2 * ‖(A : Op m hm)‖ *
          ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖) *
      Real.exp (Δ * separation n) ≤
      C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ := by
  have hw := pointwise_weighted_norm_lower_bound_of_bounded_estimate
    m hm A D Dn Δ C hbounded n
  have hmul := mul_le_mul_of_nonneg_right hw (Real.exp_nonneg (Δ * separation n))
  have hexp : Real.exp (-Δ * separation n) * Real.exp (Δ * separation n) = 1 := by
    rw [← Real.exp_add]
    convert Real.exp_zero using 1
    ring
  calc
    (‖vacuumCovariance m hm A D‖ -
        2 * ‖(A : Op m hm)‖ *
          ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖) *
      Real.exp (Δ * separation n)
      ≤ (C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ *
          Real.exp (-Δ * separation n)) * Real.exp (Δ * separation n) := hmul
    _ = C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ *
          (Real.exp (-Δ * separation n) * Real.exp (Δ * separation n)) := by ring
    _ = C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ := by rw [hexp, mul_one]

/-- Finite-index half-covariance threshold: at any tube index `n` where the
forward-vacuum approximation error satisfies
`2 * ‖A‖ * ‖(Dn n - D) Ω‖ ≤ ‖cov(A, D)‖ / 2`, `BoundedCovarianceEstimate m hm Δ C`
forces the full-rate exponential lower bound
`(‖cov(A, D)‖ / 2) * exp(Δ * separation n) ≤ C * ‖A‖ * ‖Dn n‖`. -/
theorem half_covariance_exp_norm_lower_bound_of_bounded_estimate
    (A : regionAlgebra m hm box) (D : Op m hm)
    (Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n))
    (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) (n : ℕ)
    (htol : 2 * ‖(A : Op m hm)‖ *
      ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ ≤
        ‖vacuumCovariance m hm A D‖ / 2) :
    (‖vacuumCovariance m hm A D‖ / 2) * Real.exp (Δ * separation n) ≤
      C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ := by
  have hp := pointwise_exp_norm_lower_bound_of_bounded_estimate
    m hm A D Dn Δ C hbounded n
  have hdiff : ‖vacuumCovariance m hm A D‖ / 2 ≤
      ‖vacuumCovariance m hm A D‖ -
        2 * ‖(A : Op m hm)‖ *
          ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ := by linarith
  exact (mul_le_mul_of_nonneg_right hdiff (Real.exp_nonneg _)).trans hp

/-- Eventual full-rate exponential norm lower bound: if `BoundedCovarianceEstimate m hm Δ C`
holds for a pair `(A, D)` with `vacuumCovariance m hm A D ≠ 0`, then any sequence
`Dn : ∀ n, regionAlgebra m hm (tubeSequence n)` whose forward vacuum image
converges to `D Ω` must eventually satisfy the full-rate exponential norm lower
bound `(‖cov(A, D)‖ / 2) * exp(Δ * separation n) ≤ C * ‖A‖ * ‖Dn n‖`. -/
theorem eventually_exp_norm_lower_bound_of_bounded_estimate
    (A : regionAlgebra m hm box) (D : Op m hm)
    (Dn : ∀ n : ℕ, regionAlgebra m hm (tubeSequence n))
    (hne : vacuumCovariance m hm A D ≠ 0)
    (herror : Tendsto
      (fun n => ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖)
      atTop (𝓝 0))
    (Δ C : ℝ) (hbounded : BoundedCovarianceEstimate m hm Δ C) :
    ∀ᶠ n in atTop,
      (‖vacuumCovariance m hm A D‖ / 2) * Real.exp (Δ * separation n) ≤
        C * ‖(A : Op m hm)‖ * ‖(Dn n : Op m hm)‖ := by
  have hpos : 0 < ‖vacuumCovariance m hm A D‖ / 2 :=
    half_pos (norm_pos_iff.mpr hne)
  have hscaled : Tendsto (fun n => 2 * ‖(A : Op m hm)‖ *
      ‖((Dn n : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖) atTop (𝓝 0) := by
    simpa only [mul_zero] using herror.const_mul (2 * ‖(A : Op m hm)‖)
  filter_upwards [hscaled.eventually (gt_mem_nhds hpos)] with n hn
  exact half_covariance_exp_norm_lower_bound_of_bounded_estimate
    m hm A D Dn Δ C hbounded n (le_of_lt hn)

#check covariance_error_le
#check TubeVacuumApproximation
#check actual_pair_incompatibility_control
#check causallyCompleteBoundedCovarianceEstimate_of_boundedCovarianceEstimate
#check separatedBox_subset_causalCompletion_tube
#check separatedBox_subset_causalCompletion_tubeSequence
#check causalCompletion_tubeSequence_fixed_pair_576
#check not_causalCompletion_sequence_separation
#check causalComplement_tube_subset_causalComplement_separatedBox
#check causalCompletion_separatedBox_subset_causalCompletion_tube
#check causalCompletion_separatedBox_subset_causalCompletion_tubeSequence
#check tube_approximation_yields_diagonal_sequence
#check subrate_budget_tendsto_zero
#check pointwise_weighted_norm_lower_bound_of_bounded_estimate
#check pointwise_exp_norm_lower_bound_of_bounded_estimate
#check half_covariance_exp_norm_lower_bound_of_bounded_estimate
#check eventually_exp_norm_lower_bound_of_bounded_estimate
example : separatedCenter ∈ causalCompletion (tubeSequence 0) :=
  (causalCompletion_tubeSequence_fixed_pair_576 0).2.1
example : ¬ (∀ x ∈ causalCompletion box, ∀ y ∈ causalCompletion (tubeSequence 569),
    separation 569 ^ 2 ≤ lorentzInner (x - y) (x - y)) :=
  not_causalCompletion_sequence_separation (le_refl 569)
example : causalCompletion separatedBox ⊆ causalCompletion (tubeSequence 0) :=
  causalCompletion_separatedBox_subset_causalCompletion_tubeSequence 0
example : Tendsto (fun n => (3 * Real.exp ((1 : ℝ) * separation n)) *
    Real.exp (-(2 : ℝ) * separation n)) atTop (𝓝 0) :=
  subrate_budget_tendsto_zero 3 1 2 (by norm_num)

assert_pure_kernel covariance_error_le
assert_pure_kernel TubeVacuumApproximation
assert_pure_kernel no_bounded_estimate_of_tube_approximation
assert_pure_kernel zero_approximation_control
assert_pure_kernel zero_control
assert_pure_kernel actual_pair_incompatibility_control
assert_pure_kernel causallyCompleteBoundedCovarianceEstimate_of_boundedCovarianceEstimate
assert_pure_kernel lorentz_eq_spatial_norm_sq
assert_pure_kernel separatedBox_subset_causalCompletion_tube
assert_pure_kernel separatedBox_subset_causalCompletion_tubeSequence
assert_pure_kernel causalCompletion_tubeSequence_fixed_pair_576
assert_pure_kernel not_causalCompletion_sequence_separation
assert_pure_kernel causalComplement_tube_subset_causalComplement_separatedBox
assert_pure_kernel causalCompletion_separatedBox_subset_causalCompletion_tube
assert_pure_kernel causalCompletion_separatedBox_subset_causalCompletion_tubeSequence
assert_pure_kernel tube_approximation_yields_diagonal_sequence
assert_pure_kernel subrate_budget_tendsto_zero
assert_pure_kernel pointwise_weighted_norm_lower_bound_of_bounded_estimate
assert_pure_kernel pointwise_exp_norm_lower_bound_of_bounded_estimate
assert_pure_kernel half_covariance_exp_norm_lower_bound_of_bounded_estimate
assert_pure_kernel eventually_exp_norm_lower_bound_of_bounded_estimate
#print axioms covariance_error_le
#print axioms no_bounded_estimate_of_tube_approximation
#print axioms zero_approximation_control
#print axioms zero_control
#print axioms actual_pair_incompatibility_control
#print axioms causallyCompleteBoundedCovarianceEstimate_of_boundedCovarianceEstimate
#print axioms separatedBox_subset_causalCompletion_tube
#print axioms causalCompletion_tubeSequence_fixed_pair_576
#print axioms not_causalCompletion_sequence_separation
#print axioms causalComplement_tube_subset_causalComplement_separatedBox
#print axioms causalCompletion_separatedBox_subset_causalCompletion_tube
#print axioms causalCompletion_separatedBox_subset_causalCompletion_tubeSequence
#print axioms tube_approximation_yields_diagonal_sequence
#print axioms subrate_budget_tendsto_zero
#print axioms pointwise_weighted_norm_lower_bound_of_bounded_estimate
#print axioms pointwise_exp_norm_lower_bound_of_bounded_estimate
#print axioms half_covariance_exp_norm_lower_bound_of_bounded_estimate
#print axioms eventually_exp_norm_lower_bound_of_bounded_estimate
end PhysProof.FreeScalarFiniteTubeCovarianceReduction
