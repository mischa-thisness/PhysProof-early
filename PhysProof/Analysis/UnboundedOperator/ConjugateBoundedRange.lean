import PhysProof.Analysis.UnboundedOperator.UnitaryConjugation
import PhysProof.Util.AssertPureKernel

/-!
# Transporting bounded maps into unbounded operator domains

A bounded map whose values belong to an unbounded operator's domain keeps
this property after unitary conjugation. The domain and action proofs are
performed for an abstract unitary map, avoiding expansion of a concrete
Fourier extension while checking these transport identities.
-/
noncomputable section
namespace PhysProof.UnboundedOperator
variable {H K : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
  [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

def conjugateBoundedMap (e : H ≃ₗᵢ[ℂ] K) (B : K →L[ℂ] K) : H →L[ℂ] H :=
  e.symm.toContinuousLinearEquiv.toContinuousLinearMap.comp
    (B.comp e.toContinuousLinearEquiv.toContinuousLinearMap)

theorem conjugateBoundedMap_mem_domain (e : H ≃ₗᵢ[ℂ] K) (T : UnboundedOperator K)
    (B : K →L[ℂ] K) (hB : ∀ g, B g ∈ T.domain) (g : H) :
    conjugateBoundedMap e B g ∈ (conjugate e.symm T).domain := by
  change e (e.symm (B (e g))) ∈ T.domain
  rw [e.apply_symm_apply]
  exact hB _

theorem conjugateBoundedMap_action (e : H ≃ₗᵢ[ℂ] K) (T : UnboundedOperator K)
    (B : K →L[ℂ] K) (hB : ∀ g, B g ∈ T.domain) (a : ℂ)
    (hact : ∀ g, T.toFun ⟨B g, hB g⟩ = g - a • B g) (g : H) :
    (conjugate e.symm T).toFun
      ⟨conjugateBoundedMap e B g, conjugateBoundedMap_mem_domain e T B hB g⟩ =
        g - a • conjugateBoundedMap e B g := by
  have he : (⟨conjugateBoundedMap e B g,
      conjugateBoundedMap_mem_domain e T B hB g⟩ : (conjugate e.symm T).domain) =
      conjugateMk e.symm T ⟨B (e g), hB (e g)⟩ := rfl
  rw [he, conjugate_apply_mk, hact, map_sub, map_smul, e.symm_apply_apply]
  rfl

#check conjugateBoundedMap_mem_domain
#check conjugateBoundedMap_action
assert_pure_kernel conjugateBoundedMap_mem_domain
assert_pure_kernel conjugateBoundedMap_action
end PhysProof.UnboundedOperator
