import DensitySkeleton
import DensityCausalControl

/-! Skeptic's junk-value checks. Nothing here feeds the chain.

* `spike_transmutation`: `GaussianTransmutation κ u` by itself is satisfiable by a function that is not a
  solution of anything, at EVERY `κ`, because the integrals see only a null set. So the law alone carries no
  information about `u`; all the meaning is in the extra hypotheses of the UC theorem.
* `uc_false_without_continuity`: the abstract UC theorem is FALSE if its continuity hypothesis is dropped.
  So `hcont` is load-bearing, and `coefficient_vanishes_on_diamond` must discharge it honestly. It does, with
  `contDiff_regularizedCoefficient`.
* `uc_hypothesis_on_nonzero_solution`: the hypothesis of the propagation theorem is met by a vector whose
  functional is nonzero on some test, so the theorem is not about the zero solution. -/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.DensitySkeptic

open DensityRoute FreeScalarLocalRealKleinGordon FreeScalarFiniteTubeGeometry
open FreeScalarKleinGordonRegularization FreeScalarCompactLocalMode

/-- One at the spacetime origin, zero elsewhere. Bounded, not continuous, not a solution. -/
def spike : ℝ → E3 → ℝ := fun t x => if t = 0 ∧ x = 0 then 1 else 0

theorem spike_transmutation (κ : ℝ) : GaussianTransmutation κ spike := by
  intro t c l _
  have h1 : ∫ x : E3, Real.exp (-l * ‖x - c‖ ^ 2) * spike t x = 0 := by
    apply integral_eq_zero_of_ae
    have hne : ∀ᵐ x : E3, x ≠ 0 := by
      simp [ae_iff, measure_singleton]
    filter_upwards [hne] with x hx
    simp [spike, hx]
  have h2 : ∫ τ : ℝ, Real.exp (-l * τ ^ 2) * spike (t + τ) c = 0 := by
    apply integral_eq_zero_of_ae
    have hne : ∀ᵐ τ : ℝ, τ ≠ -t := by
      simp [ae_iff, measure_singleton]
    filter_upwards [hne] with τ hτ
    have : t + τ ≠ 0 := fun h => hτ (by linarith)
    simp [spike, this]
  rw [h1, h2, mul_zero]

/-- **The abstract UC theorem is false without continuity.** -/
theorem uc_false_without_continuity :
    ¬ ∀ (κ : ℝ) (u : ℝ → E3 → ℝ), GaussianTransmutation κ u →
      ∀ C : ℝ, (∀ t x, |u t x| ≤ C) →
      ∀ T' ε : ℝ, 0 < ε → ∀ c₀ : E3,
        (∀ t x, |t| < T' → ‖x - c₀‖ < ε → u t x = 0) →
        ∀ t x, |t| + ‖x - c₀‖ < T' → u t x = 0 := by
  intro h
  let e : E3 := EuclideanSpace.single 0 1
  have he : ‖e‖ = 1 := by simp [e]
  have hbd : ∀ t x, |spike t x| ≤ 1 := by
    intro t x
    by_cases hx : t = 0 ∧ x = 0 <;> simp [spike, hx]
  have hvan : ∀ t x, |t| < (2 : ℝ) → ‖x - e‖ < 1 / 2 → spike t x = 0 := by
    intro t x _ hx
    have hx0 : x ≠ 0 := by
      rintro rfl
      rw [zero_sub, norm_neg, he] at hx
      norm_num at hx
    simp [spike, hx0]
  have hz := h 0 spike (spike_transmutation 0) 1 hbd 2 (1 / 2) (by norm_num) e hvan 0 0
    (by rw [abs_zero, zero_add, zero_sub, norm_neg, he]; norm_num)
  simp [spike] at hz

/-- **The propagation theorem is about a nonzero solution.** `i` times the unit-box mode annihilates
every tube test, and its functional is nonzero on the time-shifted mode. So the regularized coefficient
built from it vanishes on the cylinder, by locality, and is not the zero function. -/
theorem uc_hypothesis_on_nonzero_solution (m : ℝ) (hm : 0 < m) (n : ℕ) :
    ∃ v : OneParticleSpace m hm,
      (∀ f : SchwartzSpace4, Function.support f ⊆ WithLp.ofLp ⁻¹' tubeSequence n →
        realFunctional m hm v f = 0) ∧
      ∃ g : SchwartzSpace4, realFunctional m hm v g ≠ 0 := by
  obtain ⟨a, _, _, hne⟩ := mode_symplectic_ne m hm
  refine ⟨Complex.I • modeVector m hm, fun f hf => ?_,
    poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm), ?_⟩
  · have hn : (8 : ℝ) ≤ (n : ℝ) + 8 := by
      have := Nat.cast_nonneg (α := ℝ) n
      linarith
    have hsp : (inner ℂ (modeVector m hm) (massShellRestriction m hm f)).im = 0 := by
      apply PauliJordan.im_massShell_inner_eq_zero_of_spacelike
      intro x y hx hy
      have hxb : WithLp.ofLp x ∈ box := (mode_positive_control m hm).2.1 hx
      have hyt : WithLp.ofLp y ∈ tube ((n : ℝ) + 8) := hf hy
      have h := tube_locality hn hyt _ hxb
      rw [FreeScalarLocalityNeighborhood.lorentz_sub_comm] at h
      exact h
    have hI : inner ℂ (Complex.I • modeVector m hm) (massShellRestriction m hm f) =
        starRingEnd ℂ Complex.I * inner ℂ (modeVector m hm) (massShellRestriction m hm f) :=
      inner_smul_left _ _ _
    rw [realFunctional_apply, hI]
    simp [Complex.mul_re, hsp]
  · have hI : inner ℂ (Complex.I • modeVector m hm)
        (massShellRestriction m hm (poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm))) =
        starRingEnd ℂ Complex.I * inner ℂ (modeVector m hm)
          (massShellRestriction m hm (poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm))) :=
      inner_smul_left _ _ _
    rw [realFunctional_apply, hI]
    simpa [Complex.mul_re] using hne

#print axioms spike_transmutation
#print axioms uc_false_without_continuity
#print axioms uc_hypothesis_on_nonzero_solution

end PhysProof.DensitySkeptic
