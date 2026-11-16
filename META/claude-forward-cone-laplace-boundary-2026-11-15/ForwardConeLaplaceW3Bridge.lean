import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.MinkowskiCausal
import PhysProof.Util.AssertPureKernel

/-!
# The forward-cone Laplace transform under the W3 spectral condition (proposed bridge)

**Status: proposal, not in the build.** This file lives in the task's META directory. It was
checked with the loop's single-file `lean-check.sh` against main's build plus the olean of
`PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace`. It belongs on the Physics side of the
tree (a suggested path is `PhysProof/Physics/QFT/Axioms/ForwardConeLaplaceW3.lean`): it imports
`WightmanAxioms` (layer 3) for `forwardLightCone`, which the layer-1 Analysis module cannot.
Landing it needs a claim on that path.

It proves the two identifications the Analysis module leaves out:

* `forwardLightCone_eq_closedForwardCone`: the W3 spectral set `forwardLightCone` is the
  coordinate cone `ForwardConeLaplace.closedForwardCone`;
* `forwardTube_eq_lorentz`: the coordinate tube `ForwardConeLaplace.forwardTube` is the literal
  tube of `CPTTheorem.WightmanForwardTubeProperty`,

plus the Lorentz form of the reflected phase, and restates the headline theorems under the
W3 hypothesis `∀ᵐ q ∂μ, q ∈ forwardLightCone`. The coordinate lemma it reuses is
`PhysProof.lorentzInner_apply` from `MinkowskiCausal`; it declares no duplicate of it.

Nothing here retires `wightman_forward_tube_analyticity_axiom`: no `WightmanTheory`'s
two-point function is identified with the transform of a spectral measure.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.ForwardConeLaplaceW3

theorem lorentzInner_self_eq_minkowskiSq (y : Fin 4 → ℝ) :
    lorentzInner y y = ForwardConeLaplace.minkowskiSq y := by
  rw [lorentzInner_apply, ForwardConeLaplace.minkowskiSq]
  ring

theorem lorentzInner_eq_minkowskiPair (q x : Fin 4 → ℝ) :
    lorentzInner q x = ForwardConeLaplace.minkowskiPair q x := by
  rw [lorentzInner_apply, ForwardConeLaplace.minkowskiPair]

/-- The W3 spectral set is the coordinate closed cone of the Analysis module. -/
theorem forwardLightCone_eq_closedForwardCone :
    forwardLightCone = ForwardConeLaplace.closedForwardCone := by
  ext q
  simp only [forwardLightCone, ForwardConeLaplace.closedForwardCone, mem_ofPred_eq,
    lorentzInner_self_eq_minkowskiSq]

/-- The coordinate open tube is the literal tube of `WightmanForwardTubeProperty`. -/
theorem forwardTube_eq_lorentz : ForwardConeLaplace.forwardTube =
    {ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
      lorentzInner (fun i => (ζ i).im) (fun i => (ζ i).im) < 0} := by
  ext z
  simp only [ForwardConeLaplace.forwardTube, mem_ofPred_eq, lorentzInner_self_eq_minkowskiSq]
  rfl

/-- The coordinate closed tube is `{z | Im z ∈ forwardLightCone}`. -/
theorem closedForwardTube_eq_lorentz : ForwardConeLaplace.closedForwardTube =
    {ζ : Fin 4 → ℂ | (fun i => (ζ i).im) ∈ forwardLightCone} := by
  rw [forwardLightCone_eq_closedForwardCone]
  rfl

/-- At real points the reflected phase is the Lorentz plane wave `exp (-i lorentzInner q x)`. -/
theorem phase_spatialReflect_realPoint_lorentz (q x : Fin 4 → ℝ) :
    ForwardConeLaplace.phase (ForwardConeLaplace.spatialReflect q)
        (ForwardConeLaplace.realPoint x) =
      Complex.exp (-(Complex.I * (lorentzInner q x : ℂ))) := by
  rw [lorentzInner_eq_minkowskiPair]
  exact ForwardConeLaplace.phase_spatialReflect_realPoint q x

theorem ae_closedForwardCone_of_W3 (μ : Measure (Fin 4 → ℝ))
    (hμ : ∀ᵐ q ∂μ, q ∈ forwardLightCone) :
    ∀ᵐ q ∂μ, q ∈ ForwardConeLaplace.closedForwardCone := by
  rwa [← forwardLightCone_eq_closedForwardCone]

section W3

variable (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]

/-- Holomorphy on the literal CPT tube under the W3 spectral condition. -/
theorem coneLaplace_hasFDerivAt_W3 (hμ : ∀ᵐ q ∂μ, q ∈ forwardLightCone) {z : Fin 4 → ℂ}
    (hz : 0 < (z 0).im ∧ lorentzInner (fun i => (z i).im) (fun i => (z i).im) < 0) :
    HasFDerivAt (ForwardConeLaplace.coneLaplace μ) (ForwardConeLaplace.coneLaplaceDeriv μ z) z :=
  ForwardConeLaplace.coneLaplace_hasFDerivAt μ (ae_closedForwardCone_of_W3 μ hμ)
    (by rw [forwardTube_eq_lorentz]; exact hz)

/-- Analyticity in all four variables on the literal CPT tube. -/
theorem analyticOn_coneLaplace_W3 (hμ : ∀ᵐ q ∂μ, q ∈ forwardLightCone) :
    AnalyticOn ℂ (ForwardConeLaplace.coneLaplace μ)
      {ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
        lorentzInner (fun i => (ζ i).im) (fun i => (ζ i).im) < 0} := by
  rw [← forwardTube_eq_lorentz]
  exact ForwardConeLaplace.analyticOn_coneLaplace μ (ae_closedForwardCone_of_W3 μ hμ)

theorem continuousOn_coneLaplace_W3 (hμ : ∀ᵐ q ∂μ, q ∈ forwardLightCone) :
    ContinuousOn (ForwardConeLaplace.coneLaplace μ)
      {ζ : Fin 4 → ℂ | (fun i => (ζ i).im) ∈ forwardLightCone} := by
  rw [← closedForwardTube_eq_lorentz]
  exact ForwardConeLaplace.continuousOn_coneLaplace_closedTube μ (ae_closedForwardCone_of_W3 μ hμ)

theorem norm_coneLaplace_le_W3 (hμ : ∀ᵐ q ∂μ, q ∈ forwardLightCone) {z : Fin 4 → ℂ}
    (hz : (fun i => (z i).im) ∈ forwardLightCone) :
    ‖ForwardConeLaplace.coneLaplace μ z‖ ≤ μ.real univ :=
  ForwardConeLaplace.norm_coneLaplace_le μ (ae_closedForwardCone_of_W3 μ hμ)
    (by rw [closedForwardTube_eq_lorentz]; exact hz)

theorem tendsto_coneLaplace_smeared_W3 (hμ : ∀ᵐ q ∂μ, q ∈ forwardLightCone)
    {η : Fin 4 → ℝ} (hη : η ∈ forwardLightCone) {ν : Measure (Fin 4 → ℝ)}
    {g : (Fin 4 → ℝ) → ℂ} (hg : Integrable g ν) :
    Tendsto (fun ε => ∫ x, ForwardConeLaplace.coneLaplace μ
        (ForwardConeLaplace.approach η ε x) * g x ∂ν) (𝓝[>] 0)
      (𝓝 (∫ x, ForwardConeLaplace.coneLaplace μ (ForwardConeLaplace.realPoint x) * g x ∂ν)) :=
  ForwardConeLaplace.tendsto_coneLaplace_smeared μ (ae_closedForwardCone_of_W3 μ hμ)
    (by rw [← forwardLightCone_eq_closedForwardCone]; exact hη) hg

end W3

/-- The analytic shape of `WightmanForwardTubeProperty`'s second conjunct, on its literal tube,
for a unit null mass. This is an analytic function on that tube, not the Wightman function of
any `WightmanTheory`. -/
example : AnalyticOn ℂ (ForwardConeLaplace.coneLaplace
      (Measure.dirac ForwardConeLaplace.nullMomentum))
    {ζ : Fin 4 → ℂ | 0 < (ζ 0).im ∧
      lorentzInner (fun μ => (ζ μ).im) (fun μ => (ζ μ).im) < 0} :=
  analyticOn_coneLaplace_W3 _ (by
    rw [ae_dirac_eq, forwardLightCone_eq_closedForwardCone]
    exact Filter.eventually_pure.2 ForwardConeLaplace.nullMomentum_mem.1)

assert_pure_kernel lorentzInner_self_eq_minkowskiSq
assert_pure_kernel lorentzInner_eq_minkowskiPair
assert_pure_kernel forwardLightCone_eq_closedForwardCone
assert_pure_kernel forwardTube_eq_lorentz
assert_pure_kernel closedForwardTube_eq_lorentz
assert_pure_kernel phase_spatialReflect_realPoint_lorentz
assert_pure_kernel ae_closedForwardCone_of_W3
assert_pure_kernel coneLaplace_hasFDerivAt_W3
assert_pure_kernel analyticOn_coneLaplace_W3
assert_pure_kernel continuousOn_coneLaplace_W3
assert_pure_kernel norm_coneLaplace_le_W3
assert_pure_kernel tendsto_coneLaplace_smeared_W3

#print axioms forwardLightCone_eq_closedForwardCone
#print axioms forwardTube_eq_lorentz
#print axioms coneLaplace_hasFDerivAt_W3
#print axioms analyticOn_coneLaplace_W3
#print axioms tendsto_coneLaplace_smeared_W3

end PhysProof.ForwardConeLaplaceW3
