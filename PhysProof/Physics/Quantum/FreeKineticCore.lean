import PhysProof.Physics.Quantum.KineticMultiplierCore

/-!
# Schwartz space is a core for the self-adjoint free kinetic operator

The graph-density result for the momentum multiplier transports through the
product Fourier homeomorphism. Agreement with the exact Schwartz differential
action identifies the transported test graph. This proves the existing
`UnboundedOperator.IsCore` predicate for the actual free kinetic operator.

PLAIN: Smooth test inputs approximate every allowed state together with its
kinetic output. Fourier transformation preserves both convergences, so the
momentum-space approximation is also a position-space core theorem.
PLG confidence: 94 — convergence concerns the graph norm, not pointwise values.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom FourierTransform

theorem kineticSymbolTest_fourier (f : SchwartzMap Space ℂ) :
    kineticSymbolTest (𝓕 f) = 𝓕 (kineticTest f) := by
  ext p
  rw [kineticSymbolTest_apply, fourier_kineticTest]

theorem schwartzEmbedding_fourierInv (f : SchwartzMap Space ℂ) :
    (Lp.fourierTransformₗᵢ Space ℂ).symm (schwartzEmbedding f) =
      schwartzEmbedding (𝓕⁻ f) := by
  apply (Lp.fourierTransformₗᵢ Space ℂ).injective
  rw [LinearIsometryEquiv.apply_symm_apply, schwartzEmbedding_fourier,
    fourier_fourierInv_eq]

theorem fourierInv_kineticSymbolTest (f : SchwartzMap Space ℂ) :
    𝓕⁻ (kineticSymbolTest f) = kineticTest (𝓕⁻ f) := by
  apply (fourierEquiv ℂ (SchwartzMap Space ℂ)).injective
  change 𝓕 (𝓕⁻ (kineticSymbolTest f)) = 𝓕 (kineticTest (𝓕⁻ f))
  rw [fourier_fourierInv_eq, ← kineticSymbolTest_fourier, fourier_fourierInv_eq]

def freeKineticTestGraph : Set (CoulombHilbert × CoulombHilbert) :=
  Set.range (fun f : SchwartzMap Space ℂ =>
    (schwartzEmbedding f, schwartzEmbedding (kineticTest f)))

/-- Fourier transport carries the closed multiplier test graph to the kinetic graph. -/
theorem freeKineticTestGraph_closure : closure freeKineticTestGraph =
    (freeKinetic.graph : Set (CoulombHilbert × CoulombHilbert)) := by
  let e := (Lp.fourierTransformₗᵢ Space ℂ).symm
  let P := e.toHomeomorph.prodCongr e.toHomeomorph
  have hi : P '' kineticTestGraph = freeKineticTestGraph := by
    ext p
    constructor
    · rintro ⟨_, ⟨f, rfl⟩, rfl⟩
      refine ⟨𝓕⁻ f, ?_⟩
      change (schwartzEmbedding (𝓕⁻ f), schwartzEmbedding (kineticTest (𝓕⁻ f))) =
        (e (schwartzEmbedding f), e (schwartzEmbedding (kineticSymbolTest f)))
      simp only [e, schwartzEmbedding_fourierInv, fourierInv_kineticSymbolTest]
    · rintro ⟨f, rfl⟩
      refine ⟨(schwartzEmbedding (𝓕 f), schwartzEmbedding (kineticSymbolTest (𝓕 f))),
        ⟨𝓕 f, rfl⟩, ?_⟩
      change (e (schwartzEmbedding (𝓕 f)),
        e (schwartzEmbedding (kineticSymbolTest (𝓕 f)))) = _
      simp only [e, schwartzEmbedding_fourierInv, kineticSymbolTest_fourier,
        fourierInv_fourier_eq]
  rw [← hi, ← P.image_closure, kineticTestGraph_closure]
  exact (UnboundedOperator.conjugate_graph e kineticMultiplier).symm

theorem schwartz_le_freeKinetic_domain : schwartzEmbedding.range ≤ freeKinetic.domain := by
  rintro x ⟨f, rfl⟩
  exact schwartz_mem_freeKinetic_domain f

/-- The exact embedded Schwartz domain is a core for the self-adjoint free kinetic operator. -/
theorem freeKinetic_schwartz_isCore :
    freeKinetic.IsCore schwartzEmbedding.range schwartz_le_freeKinetic_domain := by
  change closure {p : CoulombHilbert × CoulombHilbert | ∃ x : schwartzEmbedding.range,
    ((x : CoulombHilbert), freeKinetic.toFun
      ⟨x, schwartz_le_freeKinetic_domain x.property⟩) = p} = _
  have he : {p : CoulombHilbert × CoulombHilbert | ∃ x : schwartzEmbedding.range,
      ((x : CoulombHilbert), freeKinetic.toFun
        ⟨x, schwartz_le_freeKinetic_domain x.property⟩) = p} = freeKineticTestGraph := by
    ext p
    constructor
    · rintro ⟨x, rfl⟩
      obtain ⟨f, rfl⟩ := schwartzDomainEquiv.surjective x
      refine ⟨f, Prod.ext rfl ?_⟩
      exact (freeKinetic_apply_schwartz f).symm
    · rintro ⟨f, rfl⟩
      exact ⟨schwartzDomainEquiv f, Prod.ext rfl (freeKinetic_apply_schwartz f)⟩
  rw [he]
  exact freeKineticTestGraph_closure

#check freeKinetic_schwartz_isCore
assert_pure_kernel kineticSymbolTest_fourier
assert_pure_kernel schwartzEmbedding_fourierInv
assert_pure_kernel fourierInv_kineticSymbolTest
assert_pure_kernel freeKineticTestGraph_closure
assert_pure_kernel schwartz_le_freeKinetic_domain
assert_pure_kernel freeKinetic_schwartz_isCore
end PhysProof.HydrogenForm
