/-
Copyright (c) 2026 PhysProof contributors. Released under CC0 as described in LICENSE.
Authors: PhysProof contributors
-/
import PhysProof.Analysis.UnboundedOperator.UnitaryBorelConjugation
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Projection.Basic
import PhysProof.Util.AssertPureKernel

/-! # Spectral projections preserve evolution-invariant closed subspaces

A closed complex subspace invariant under every real-time spectral exponential
is reducing: negative times provide the adjoint invariance. Its orthogonal
projection therefore commutes with the evolution, then with the full Stone
generator and every Borel spectral projection by spectral uniqueness.

The theorem includes the zero Hilbert space, assumes no spectral-projection
invariance, and uses no physical model or all-sets spectral-measure axiom.
-/

noncomputable section
namespace PhysProof.BorelPVMInvariantSubspace
open Filter Topology
variable {K : Type*} [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

/-- The actual orthogonal projection onto a complete subspace. -/
def subspaceProjection (L : Submodule ℂ K) [CompleteSpace L] : OrthogonalProjection K where
  toClm := L.starProjection
  idempotent := by
    ext x
    exact L.starProjection_eq_self_iff.mpr (L.starProjection_apply_mem x)
  self_adjoint := L.inner_starProjection_left_eq_right

/-- Two-sided spectral evolution invariance makes the orthogonal projection
    commute with the evolution. Negative time supplies the adjoint invariance. -/
theorem subspaceProjection_commute_expOp (E : BorelPVM K)
    (L : Submodule ℂ K) [CompleteSpace L]
    (hinv : ∀ t x, x ∈ L → E.expOp t x ∈ L) (t : ℝ) :
    Commute (subspaceProjection L).toClm (E.expOp t) := by
  change L.starProjection * E.expOp t = E.expOp t * L.starProjection
  ext x
  apply L.eq_starProjection_of_mem_of_inner_eq_zero
  · exact hinv t _ (L.starProjection_apply_mem x)
  · intro w hw
    change inner ℂ (E.expOp t x - E.expOp t (L.starProjection x)) w = 0
    rw [← map_sub, ← ContinuousLinearMap.adjoint_inner_right, BorelPVM.expOp_adjoint]
    exact L.starProjection_inner_eq_zero x _ (hinv (-t) w hw)

/-- A closed subspace invariant under the actual all-time spectral exponential
    is invariant under every Borel spectral projection. No generator or
    projection invariance is assumed in this conclusion. -/
theorem projection_mem_of_expOp_invariant (E : BorelPVM K)
    (L : Submodule ℂ K) (hL : IsClosed (L : Set K))
    (hinv : ∀ t x, x ∈ L → E.expOp t x ∈ L)
    (S : Set ℝ) (hS : MeasurableSet S) (x : K) (hx : x ∈ L) :
    (E.proj S hS).toClm x ∈ L := by
  rcases subsingleton_or_nontrivial K with hsub | hnon
  · letI := hsub
    rw [Subsingleton.elim ((E.proj S hS).toClm x) 0]
    exact L.zero_mem
  · letI := hnon
    letI : CompleteSpace L := hL.completeSpace_coe
    let P := subspaceProjection L
    let G := E.unitaryGroup
    let F : SpectralMeasureB G.generator (stones_theorem_reverse G) :=
      ⟨E, BorelPVM.representsBW_of_eq_unbOperatorB _ _ E
        (BorelPVM.unitaryGroup_generator E)⟩
    have hcomm : ∀ t, Commute
        (UnitaryBorelConjugation.unitaryEquiv
          (UnitaryBorelConjugation.projectionReflection P) : K →L[ℂ] K)
        (G.U t).toClm := by
      intro t
      exact (UnitaryBorelConjugation.commute_projectionReflection_iff P (E.expOp t)).mpr
        (subspaceProjection_commute_expOp E L hinv t)
    have hp := UnitaryBorelConjugation.spectralMeasureB_proj_commute
      (UnitaryBorelConjugation.unitaryEquiv (UnitaryBorelConjugation.projectionReflection P))
      F (UnitaryBorelConjugation.commutes_generator _ G hcomm) S hS
    have hproj : Commute P.toClm (E.proj S hS).toClm :=
      (UnitaryBorelConjugation.commute_projectionReflection_iff P _).mp hp
    apply L.starProjection_eq_self_iff.mp
    have he := congrArg (fun A : K →L[ℂ] K => A x) hproj.eq
    change L.starProjection ((E.proj S hS).toClm x) =
      (E.proj S hS).toClm (L.starProjection x) at he
    simpa only [L.starProjection_eq_self_iff.mpr hx] using he

assert_pure_kernel projection_mem_of_expOp_invariant

namespace Controls

private abbrev Two := EuclideanSpace ℂ (Fin 2)

/-- An actual proper closed subspace of a two-dimensional Hilbert space. -/
def axis : Submodule ℂ Two := (EuclideanSpace.proj (1 : Fin 2)).ker

theorem axis_closed : IsClosed (axis : Set Two) :=
  (EuclideanSpace.proj (1 : Fin 2)).isClosed_ker

theorem axis_proper : axis ≠ ⊤ := by
  intro h
  have hm : EuclideanSpace.single (1 : Fin 2) (1 : ℂ) ∈ axis := by
    rw [h]
    trivial
  simp [axis, LinearMap.mem_ker] at hm

/-- The single-atom spectral evolution is an actual nonconstant scalar phase. -/
theorem dirac_exp_apply (a t : ℝ) (x : K) :
    (BorelPVM.dirac a : BorelPVM K).expOp t x = expFun t a • x := by
  apply ext_inner_left ℂ
  intro y
  rw [BorelPVM.expOp, BorelPVM.offDiagOpB_inner, BorelPVM.offDiagIntegralB_dirac,
    inner_smul_right]

theorem dirac_preserves_axis (t : ℝ) (x : Two) (hx : x ∈ axis) :
    (BorelPVM.dirac 1 : BorelPVM Two).expOp t x ∈ axis := by
  rw [dirac_exp_apply]
  exact axis.smul_mem _ hx

/-- The main theorem acts on a proper subspace containing a nonzero state. -/
theorem axis_spectral_control (S : Set ℝ) (hS : MeasurableSet S) :
    ((BorelPVM.dirac 1 : BorelPVM Two).proj S hS).toClm
      (EuclideanSpace.single 0 1) ∈ axis := by
  apply projection_mem_of_expOp_invariant _ axis axis_closed dirac_preserves_axis
  simp [axis, LinearMap.mem_ker]

/-- The positive control is not restricted to identity dynamics. -/
theorem axis_evolution_nonidentity :
    (BorelPVM.dirac 1 : BorelPVM Two).expOp (Real.pi / 2)
      (EuclideanSpace.single 0 1) ≠ EuclideanSpace.single 0 1 := by
  intro h
  have he := congrArg (fun x : Two => x 0) h
  rw [dirac_exp_apply] at he
  have he' : Complex.I = 1 := by
    simpa [expFun, mul_comm Complex.I, Complex.exp_pi_div_two_mul_I] using he
  have hi := congrArg Complex.im he'
  norm_num at hi

end Controls

assert_pure_kernel Controls.axis_closed
assert_pure_kernel Controls.axis_proper
assert_pure_kernel Controls.dirac_exp_apply
assert_pure_kernel Controls.dirac_preserves_axis
assert_pure_kernel Controls.axis_spectral_control
assert_pure_kernel Controls.axis_evolution_nonidentity

#check @subspaceProjection
#check @subspaceProjection_commute_expOp
#check @projection_mem_of_expOp_invariant
assert_pure_kernel subspaceProjection
assert_pure_kernel subspaceProjection_commute_expOp
#print axioms projection_mem_of_expOp_invariant

end PhysProof.BorelPVMInvariantSubspace
