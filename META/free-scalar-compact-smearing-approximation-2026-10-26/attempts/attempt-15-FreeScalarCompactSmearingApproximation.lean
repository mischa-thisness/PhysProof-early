import PhysProof.Analysis.Distribution.SchwartzCutoffApproximation
import PhysProof.Physics.QFT.FreeField.SegalSmearingStrongContinuity
import PhysProof.Physics.QFT.FreeField.FreeScalarCompactLocalMode

/-!
# Compact-smearing approximation inside actual free-scalar algebras

The original region may be unbounded. Compact cutoffs converge in Schwartz topology,
then in the actual mass-shell Hilbert space, and finally strongly for the actual
Stone groups. No operator-norm convergence or density of all local operators is assumed.
-/

noncomputable section
open Set Filter MeasureTheory
open scoped Topology

namespace PhysProof.FreeScalarCompactSmearingApproximation
open BoseFockSpace SchwartzCutoffApproximation

/-- The existing real-to-complex embedding is the continuous postcomposition map. -/
theorem toComplexSchwartz_eq (f : SchwartzSpace4) :
    toComplexSchwartz f = SchwartzMap.postcompCLM Complex.ofRealCLM f := by
  ext x
  rfl

/-- The actual Fourier restriction, before passing to its L² class, is continuous. -/
theorem continuous_shellSchwartz (m : ℝ) (hm : 0 < m) :
    Continuous (massShellRestrictionSchwartz m hm) := by
  have hc : Continuous toComplexSchwartz := by
    simpa only [toComplexSchwartz_eq] using
      (SchwartzMap.postcompCLM (E := PauliJordan.Position) Complex.ofRealCLM).continuous
  exact (SchwartzMap.compCLM ℂ (massShellEmbed_hasTemperateGrowth m hm)
    (massShellEmbed_polynomialBound m hm)).continuous.comp
      (FourierTransform.continuous_fourierInv.comp hc)

/-- Equality is with the public L² restriction, including its actual measure. -/
theorem massShellRestriction_eq_toLp (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestriction m hm f =
      (massShellRestrictionSchwartz m hm f).toLp 2 (massShellMeasure m hm) := by
  apply MemLp.toLp_congr
  exact EventuallyEq.of_eq (funext (massShellRestrictionSchwartz_eq m hm f)).symm

/-- The public mass-shell restriction is continuous in the Schwartz topology. -/
theorem continuous_massShellRestriction (m : ℝ) (hm : 0 < m) :
    Continuous (massShellRestriction m hm) := by
  simpa only [massShellRestriction_eq_toLp] using
    SchwartzMap.continuous_toLp.comp (continuous_shellSchwartz m hm)

/-- Compact cutoffs converge in the actual one-particle Hilbert norm. -/
theorem massShellRestriction_tendsto_cutoff (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    Tendsto (fun n => massShellRestriction m hm (cutoff n f)) atTop
      (𝓝 (massShellRestriction m hm f)) :=
  (continuous_massShellRestriction m hm).continuousAt.tendsto.comp (tendsto_cutoff f)

/-- The operator is exactly the existing Segal generator of the actual local algebra. -/
def generator (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ) :
    ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm :=
  ((segalUnitaryGroup (massShellRestriction m hm f)).U t).toClm

/-- The region bound is fixed by the cutoff index, independently of the operator. -/
def boundedRegion (O : Set PauliJordan.Position) (n : ℕ) : Set PauliJordan.Position :=
  O ∩ Metric.closedBall 0 (2 * radius n)

theorem boundedRegion_bounded (O : Set PauliJordan.Position) (n : ℕ) :
    Bornology.IsBounded (boundedRegion O n) :=
  Metric.isBounded_closedBall.subset inter_subset_right

theorem boundedRegion_subset (O : Set PauliJordan.Position) (n : ℕ) :
    boundedRegion O n ⊆ O := inter_subset_left

theorem generator_cutoff_mem (m : ℝ) (hm : 0 < m) {O : Set PauliJordan.Position}
    (f : SchwartzSpace4) (hf : Function.support f ⊆ O) (t : ℝ) (n : ℕ) :
    generator m hm (cutoff n f) t ∈ FreeScalarLocalAlgebras.algebra m hm (boundedRegion O n) :=
  FreeScalarLocalAlgebras.generator_mem m hm _ _ (cutoff_support_region n f hf) t

theorem generator_norm_apply (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) : ‖generator m hm f t Ψ‖ = ‖Ψ‖ :=
  segalUnitaryGroup_norm _ _ _

theorem generator_norm (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ) :
    ‖generator m hm f t‖ = 1 := by
  apply le_antisymm
  · apply ContinuousLinearMap.opNorm_le_bound (by norm_num)
    intro Ψ
    simp only [generator_norm_apply, one_mul, le_refl]
  · have he := (generator m hm f t).le_opNorm (vacuum (OneParticleSpace m hm))
    simpa only [generator_norm_apply, vacuum_norm, mul_one] using he

/-- Strong continuity is earned for all real times and all completed Fock vectors. -/
theorem continuous_generator (m : ℝ) (hm : 0 < m) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) : Continuous (fun f => generator m hm f t Ψ) :=
  (SegalSmearingStrongContinuity.continuous_smearing t Ψ).comp
    (continuous_massShellRestriction m hm)

theorem generator_tendsto_cutoff (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => generator m hm (cutoff n f) t Ψ) atTop (𝓝 (generator m hm f t Ψ)) :=
  (continuous_generator m hm t Ψ).continuousAt.tendsto.comp (tendsto_cutoff f)

theorem generator_star (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ) :
    star (generator m hm f t) = generator m hm f (-t) := segalUnitaryGroup_star _ _

theorem generator_star_tendsto_cutoff (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (t : ℝ)
    (Ψ : ScalarFockSpace m hm) :
    Tendsto (fun n => star (generator m hm (cutoff n f) t) Ψ) atTop
      (𝓝 (star (generator m hm f t) Ψ)) := by
  simpa only [generator_star] using generator_tendsto_cutoff m hm f (-t) Ψ

assert_pure_kernel toComplexSchwartz_eq
assert_pure_kernel continuous_shellSchwartz
assert_pure_kernel massShellRestriction_eq_toLp
assert_pure_kernel continuous_massShellRestriction
assert_pure_kernel massShellRestriction_tendsto_cutoff
assert_pure_kernel generator
assert_pure_kernel boundedRegion
assert_pure_kernel boundedRegion_bounded
assert_pure_kernel boundedRegion_subset
assert_pure_kernel generator_cutoff_mem
assert_pure_kernel generator_norm_apply
assert_pure_kernel generator_norm
assert_pure_kernel continuous_generator
assert_pure_kernel generator_tendsto_cutoff
assert_pure_kernel generator_star
assert_pure_kernel generator_star_tendsto_cutoff
#print axioms continuous_massShellRestriction
#print axioms generator_tendsto_cutoff
#print axioms generator_star_tendsto_cutoff

end PhysProof.FreeScalarCompactSmearingApproximation
