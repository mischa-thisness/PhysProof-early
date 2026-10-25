import PhysProof.Analysis.ComplexAnalysis.RealAxisGluing
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityBoundaryMatching

/-!
# Analytic gluing of actual local free scalar correlations

The actual upper and lower continuations agree by locality throughout an earned
coordinate-time collar. Continuous analytic gluing gives one analytic function
on the plane cut along the two remaining real rays, with the inherited spectral
bound on both half-planes. The concrete bounded-box control has two nonscalar
observables with positive variance. Their cross coefficient is not asserted
nonzero, and no uniform spacelike Haag--Kastler estimate is claimed.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarAnalyticGluing
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarComplexTimeCorrelation
open FreeScalarLocalityBoundaryMatching FreeScalarCompactLocalMode FreeScalarEuclideanDecay
open RealAxisGluing

variable (m : ℝ) (hm : 0 < m)

/-- The actual two spectral continuations, joined using their common local boundary. -/
def continuation (A B : globalAlgebra m hm) : ℂ → ℂ :=
  glue (observableCorrelation m hm A B) (lower m hm A B)

/-- The actual centered vacuum legs give the upper-half-plane constant. -/
def legBound (A B : globalAlgebra m hm) : ℝ :=
  ‖centered m hm ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
    (vacuum (OneParticleSpace m hm)))‖ *
  ‖centered m hm ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
    (vacuum (OneParticleSpace m hm)))‖

theorem legBound_nonneg (A B : globalAlgebra m hm) : 0 ≤ legBound m hm A B :=
  mul_nonneg (norm_nonneg _) (norm_nonneg _)

theorem continuation_upper (A B : globalAlgebra m hm) {z : ℂ} (hz : 0 ≤ z.im) :
    continuation m hm A B z = observableCorrelation m hm A B z :=
  glue_upper _ _ z hz

theorem continuation_lower (A B : globalAlgebra m hm) {z : ℂ} (hz : z.im < 0) :
    continuation m hm A B z = lower m hm A B z := glue_lower _ _ z hz

/-- The real restriction is the original public-action, vacuum-subtracted coefficient. -/
theorem continuation_real (A B : globalAlgebra m hm) (t : ℝ) :
    continuation m hm A B t =
      vacuumState m hm (A * action m hm (timeElement t) B) -
        vacuumState m hm A * vacuumState m hm B := by
  rw [continuation_upper m hm A B (by simp), observableCorrelation_real]
  rfl

/-- The two genuine gap estimates combine with an explicit maximum of vacuum-leg constants. -/
theorem norm_continuation_le (A B : globalAlgebra m hm) (z : ℂ) :
    ‖continuation m hm A B z‖ ≤
      max (legBound m hm A B) (legBound m hm B A) *
        Real.exp (-(2 * Real.pi * m) * |z.im|) := by
  by_cases hz : 0 ≤ z.im
  · rw [continuation_upper m hm A B hz, abs_of_nonneg hz]
    have h := norm_correlation_le m hm
      ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
        (vacuum (OneParticleSpace m hm)))
      ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (vacuum (OneParticleSpace m hm))) hz
    change ‖observableCorrelation m hm A B z‖ ≤ _ at h
    have he : Real.exp (-(2 * Real.pi * m) * z.im) *
        ‖centered m hm ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
          (vacuum (OneParticleSpace m hm)))‖ *
        ‖centered m hm ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
          (vacuum (OneParticleSpace m hm)))‖ =
        legBound m hm A B * Real.exp (-(2 * Real.pi * m) * z.im) := by
      unfold legBound
      ring
    exact (h.trans_eq he).trans
      (mul_le_mul_of_nonneg_right (le_max_left _ _) (Real.exp_pos _).le)
  · have hn : z.im < 0 := lt_of_not_ge hz
    rw [continuation_lower m hm A B hn, abs_of_neg hn]
    have h := norm_lower_le m hm A B hn.le
    have he : Real.exp ((2 * Real.pi * m) * z.im) *
        ‖centered m hm ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
          (vacuum (OneParticleSpace m hm)))‖ *
        ‖centered m hm ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
          (vacuum (OneParticleSpace m hm)))‖ =
        legBound m hm B A * Real.exp (-(2 * Real.pi * m) * -z.im) := by
      simp only [legBound, neg_mul_neg]
      ring
    exact (h.trans_eq he).trans
      (mul_le_mul_of_nonneg_right (le_max_right _ _) (Real.exp_pos _).le)

theorem norm_continuation_le_max (A B : globalAlgebra m hm) (z : ℂ) :
    ‖continuation m hm A B z‖ ≤ max (legBound m hm A B) (legBound m hm B A) := by
  apply (norm_continuation_le m hm A B z).trans
  apply mul_le_of_le_one_right (le_trans (legBound_nonneg m hm A B) (le_max_left _ _))
  apply Real.exp_le_one_iff.mpr
  exact mul_nonpos_of_nonpos_of_nonneg (by have := Real.pi_pos; nlinarith) (abs_nonneg _)

/-- The geometric collar earns matching boundary values and hence actual analyticity. -/
theorem analyticOnNhd_continuation (O V : Set MinkowskiSpace) (r : ℝ)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    AnalyticOnNhd ℂ (continuation m hm (embed m hm O A) (embed m hm V B))
      (collarDomain r) :=
  analyticOnNhd_glue r (continuousOn_observableCorrelation m hm _ _)
    (continuousOn_lower m hm _ _) (analyticOnNhd_observableCorrelation m hm _ _)
    (analyticOnNhd_lower m hm _ _) (local_boundary_match m hm O V r hcollar A B)

/-- The glued function is continuous through the real collar, from all complex directions. -/
theorem continuation_boundary_value (O V : Set MinkowskiSpace) (r : ℝ)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    (t : ℝ) (ht : |t| < r) :
    Tendsto (continuation m hm (embed m hm O A) (embed m hm V B)) (𝓝 (t : ℂ))
      (𝓝 (vacuumState m hm
        (embed m hm O A * action m hm (timeElement t) (embed m hm V B)) -
          vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B))) := by
  rw [← continuation_real]
  exact (analyticOnNhd_continuation m hm O V r hcollar A B (t : ℂ)
    (Or.inr (by simpa using ht))).continuousAt

/-- The actual bounded boxes give a fixed nonempty analytic collar. -/
theorem boxes_analytic (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox) :
    AnalyticOnNhd ℂ (continuation m hm (embed m hm box A) (embed m hm rightBox B))
      (collarDomain 1) :=
  analyticOnNhd_continuation m hm box rightBox 1 boxes_time_collar A B

/-- Two genuine nonscalar local observables with positive self-variance and a bounded
analytic continuation. No nonzero separated cross coefficient is included. -/
theorem local_pair_analytic_control :
    ∃ (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox) (M : ℝ),
      0 < M ∧
      vacuumState m hm (embed m hm box A) = 0 ∧
      vacuumState m hm (embed m hm rightBox B) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm box A) * embed m hm box A)).re ∧
      0 < (vacuumState m hm (star (embed m hm rightBox B) * embed m hm rightBox B)).re ∧
      (∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      action m hm spaceElement (embed m hm box A) = embed m hm rightBox B ∧
      AnalyticOnNhd ℂ (continuation m hm (embed m hm box A) (embed m hm rightBox B))
        (collarDomain 1) ∧
      ∀ z : ℂ, ‖continuation m hm (embed m hm box A) (embed m hm rightBox B) z‖ ≤
        M * Real.exp (-(2 * Real.pi * m) * |z.im|) := by
  obtain ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, hAB, _⟩ := local_pair_control m hm
  let C := max (legBound m hm (embed m hm box A) (embed m hm rightBox B))
    (legBound m hm (embed m hm rightBox B) (embed m hm box A))
  have hC : 0 ≤ C := (legBound_nonneg m hm _ _).trans (le_max_left _ _)
  refine ⟨A, B, C+1, by linarith, hA0, hB0, hAp, hBp, hAn, hBn, hAB,
    boxes_analytic m hm A B, ?_⟩
  intro z
  exact (norm_continuation_le m hm _ _ z).trans
    (mul_le_mul_of_nonneg_right (show C ≤ C+1 by linarith) (Real.exp_pos _).le)

#check continuation
#check analyticOnNhd_continuation
#check local_pair_analytic_control
assert_pure_kernel continuation
assert_pure_kernel legBound
assert_pure_kernel legBound_nonneg
assert_pure_kernel continuation_upper
assert_pure_kernel continuation_lower
assert_pure_kernel continuation_real
assert_pure_kernel norm_continuation_le
assert_pure_kernel norm_continuation_le_max
assert_pure_kernel analyticOnNhd_continuation
assert_pure_kernel continuation_boundary_value
assert_pure_kernel boxes_analytic
assert_pure_kernel local_pair_analytic_control
#print axioms norm_continuation_le
#print axioms analyticOnNhd_continuation
#print axioms continuation_boundary_value
#print axioms local_pair_analytic_control

end PhysProof.FreeScalarAnalyticGluing
