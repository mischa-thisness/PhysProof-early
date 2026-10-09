import PhysProof.Physics.Quantum.CoulombSymmetry
import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSpectrum
import PhysProof.Analysis.UnboundedOperator.UnitaryConjugation
import Mathlib.Analysis.Fourier.LpSpace
import Mathlib.Analysis.Distribution.FourierMultiplier

/-!
# The self-adjoint free kinetic operator with its actual Schwartz action

With Mathlib's Fourier normalization, minus one half of the Laplacian has
symbol `2 π² ‖p‖²`. The maximal real multiplication operator is self-adjoint;
unitary Fourier conjugation transports it into position space. We separately
verify agreement with the exact differential expression on Schwartz inputs.
`FreeKineticCore` proves the Schwartz core; `CoulombRealization` constructs
and uniquely identifies the self-adjoint Coulomb perturbation.

PLAIN: Fourier transformation changes coordinates so that free kinetic energy
acts by multiplication. Transforming back preserves self-adjointness; checking
the differential formula connects that construction to the intended physics.
PLG confidence: 94 — a change of representation does not by itself prove a core.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom LineDeriv FourierTransform
open scoped LineDeriv Laplacian InnerProductSpace

private instance : SMulCommClass ℂ ℝ ℂ := SMulCommClass.symm ℝ ℂ ℂ

/-- The real kinetic symbol for the Fourier convention used by Mathlib. -/
def kineticSymbol (p : Space) : ℂ := (2 * Real.pi ^ 2 * ‖p‖ ^ 2 : ℝ)

theorem kineticSymbol_measurable : Measurable kineticSymbol := by
  unfold kineticSymbol
  fun_prop

/-- The canonical self-adjoint free kinetic operator on the fixed Coulomb Hilbert space. -/
def freeKinetic : UnboundedOperator CoulombHilbert :=
  UnboundedOperator.conjugate (Lp.fourierTransformₗᵢ Space ℂ).symm
    (UnboundedOperator.unbdMulUO (μ := volume) kineticSymbol_measurable)

theorem freeKinetic_isSelfAdjoint : freeKinetic.IsSelfAdjoint := by
  apply UnboundedOperator.conjugate_isSelfAdjoint
  apply UnboundedOperator.unbdMulUO_isSelfAdjoint
  exact Filter.Eventually.of_forall (fun p => Complex.conj_ofReal _)

set_option backward.isDefEq.respectTransparency false in
/-- The coordinate expression agrees with the basis-independent Schwartz Laplacian. -/
theorem kineticTest_laplacian (f : SchwartzMap Space ℂ) :
    kineticTest f = -(1 / 2 : ℂ) • Δ f := by
  rw [SchwartzMap.laplacian_eq_sum (EuclideanSpace.basisFun (Fin 3) ℝ)]
  simp only [kineticTest, EuclideanSpace.basisFun_apply]

set_option backward.isDefEq.respectTransparency false in
/-- Fourier transformation of the concrete kinetic expression has the intended symbol. -/
theorem fourier_kineticTest (f : SchwartzMap Space ℂ) (p : Space) :
    (𝓕 (kineticTest f)) p = kineticSymbol p * (𝓕 f) p := by
  rw [kineticTest_laplacian, SchwartzMap.laplacian_eq_fourierMultiplierCLM,
    SchwartzMap.fourierMultiplierCLM_apply]
  simp only [fourier_smul, fourier_fourierInv_eq, SchwartzMap.smul_apply]
  rw [SchwartzMap.smulLeftCLM_apply_apply (by fun_prop)]
  simp only [kineticSymbol, Complex.real_smul, smul_eq_mul]
  push_cast
  ring

/-- The L² Fourier transform agrees with the Schwartz transform through the embedding. -/
theorem schwartzEmbedding_fourier (f : SchwartzMap Space ℂ) :
    (Lp.fourierTransformₗᵢ Space ℂ) (schwartzEmbedding f) =
      schwartzEmbedding (𝓕 f) :=
  SchwartzMap.toLp_fourier_eq f

/-- Every embedded Schwartz function belongs to the maximal kinetic domain. -/
theorem schwartz_mem_freeKinetic_domain (f : SchwartzMap Space ℂ) :
    schwartzEmbedding f ∈ freeKinetic.domain := by
  change MemLp (fun p => kineticSymbol p *
    (((Lp.fourierTransformₗᵢ Space ℂ) (schwartzEmbedding f)) : Space → ℂ) p) 2 volume
  rw [schwartzEmbedding_fourier]
  refine (memLp_congr_ae ?_).mpr ((𝓕 (kineticTest f)).memLp 2 volume)
  filter_upwards [(𝓕 f).coeFn_toLp 2 volume] with p hp
  change kineticSymbol p * ((𝓕 f).toLp 2 volume : Space → ℂ) p = (𝓕 (kineticTest f)) p
  rw [hp, fourier_kineticTest]

/-- The maximal self-adjoint operator acts as the exact kinetic differential expression on tests. -/
theorem freeKinetic_apply_schwartz (f : SchwartzMap Space ℂ) :
    freeKinetic.toFun ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩ =
      schwartzEmbedding (kineticTest f) := by
  apply (Lp.fourierTransformₗᵢ Space ℂ).injective
  change (Lp.fourierTransformₗᵢ Space ℂ)
    ((Lp.fourierTransformₗᵢ Space ℂ).symm
      ((UnboundedOperator.unbdMulOp kineticSymbol)
        ⟨(Lp.fourierTransformₗᵢ Space ℂ) (schwartzEmbedding f),
          schwartz_mem_freeKinetic_domain f⟩)) = _
  rw [LinearIsometryEquiv.apply_symm_apply]
  conv_rhs => rw [schwartzEmbedding_fourier]
  apply Lp.ext
  filter_upwards [UnboundedOperator.unbdMulOp_coeFn
    (⟨(Lp.fourierTransformₗᵢ Space ℂ) (schwartzEmbedding f),
      schwartz_mem_freeKinetic_domain f⟩),
    (𝓕 f).coeFn_toLp 2 volume, (𝓕 (kineticTest f)).coeFn_toLp 2 volume] with p hp hf hk
  rw [hp]
  simp only [schwartzEmbedding_fourier]
  change kineticSymbol p * ((𝓕 f).toLp 2 volume : Space → ℂ) p =
    ((𝓕 (kineticTest f)).toLp 2 volume : Space → ℂ) p
  rw [hf, hk, fourier_kineticTest]

/-- At zero charge the constructed free operator realizes the fixed Coulomb expression. -/
theorem freeKinetic_realizes_zero : RealizesCoulomb 0 freeKinetic := by
  intro f
  refine ⟨schwartz_mem_freeKinetic_domain f, ?_⟩
  change (freeKinetic.toFun
    ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩ : Space → ℂ) =ᵐ[volume] _
  rw [freeKinetic_apply_schwartz]
  filter_upwards [(kineticTest f).coeFn_toLp 2 volume] with x hx
  change ((kineticTest f).toLp 2 volume : Space → ℂ) x = coulombAction 0 f x
  rw [hx]
  simp only [coulombAction, kineticTest, second_lineDeriv_eq,
    SchwartzMap.smul_apply, SchwartzMap.sum_apply, smul_eq_mul,
    zero_div, Complex.real_smul, Complex.ofReal_zero, zero_mul, sub_zero]

#check freeKinetic
#check freeKinetic_apply_schwartz
example : freeKinetic.IsSelfAdjoint := freeKinetic_isSelfAdjoint
assert_pure_kernel kineticSymbol_measurable
assert_pure_kernel freeKinetic_isSelfAdjoint
assert_pure_kernel kineticTest_laplacian
assert_pure_kernel fourier_kineticTest
assert_pure_kernel schwartzEmbedding_fourier
assert_pure_kernel schwartz_mem_freeKinetic_domain
assert_pure_kernel freeKinetic_apply_schwartz
assert_pure_kernel freeKinetic_realizes_zero
end PhysProof.HydrogenForm
