import DensitySkeleton

/-! Non-vacuity controls for the density chain. Each is a kernel theorem; none is an input. -/

noncomputable section
open MeasureTheory Set
open scoped Topology

namespace PhysProof.DensityRoute

open FreeScalarKleinGordonRegularization FreeScalarLocalRealKleinGordon
open FreeScalarFiniteTubeGeometry FreeScalarSeparatedCovarianceNonzero
open FreeScalarCompactLocalMode DensityProbe

/-- The transmutation law is carried by a genuinely nonzero solution, not only by `u = 0`. -/
theorem transmutation_control (m : ℝ) (hm : 0 < m) :
    ∃ u : ℝ → E3 → ℝ, GaussianTransmutation (Real.pi ^ 2 * m ^ 2) u ∧ u 0 0 ≠ 0 := by
  refine ⟨fun t x => regularizedCoefficient m hm (modeVector m hm) (modeTest m hm) (t, x),
    regularizedCoefficient_transmutation m hm _ _, ?_⟩
  exact (positive_mode_control m hm).2.2.ne'

/-- The hypothesis of `tube_annihilator_propagates` is met by a nonzero vector: `i` times a test
vector of the unit box, which is spacelike to every tube. So the propagation theorem is not
vacuous, and its conclusion on this vector is the known spacelike orthogonality to the remote box. -/
theorem annihilator_control (m : ℝ) (hm : 0 < m) (n : ℕ) :
    ∃ v : OneParticleSpace m hm, v ≠ 0 ∧
      ∀ f : SchwartzSpace4, Function.support f ⊆ WithLp.ofLp ⁻¹' tubeSequence n →
        realFunctional m hm v f = 0 := by
  refine ⟨Complex.I • modeVector m hm, ?_, ?_⟩
  · exact smul_ne_zero Complex.I_ne_zero (modeVector_ne_zero m hm)
  · intro f hf
    have hn : (8 : ℝ) ≤ (n : ℝ) + 8 := by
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

#print axioms transmutation_control
#print axioms annihilator_control

end PhysProof.DensityRoute
