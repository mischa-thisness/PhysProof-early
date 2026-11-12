import PhysProof.Physics.QFT.HKClustering.FredenhagenCore
import PhysProof.Physics.QFT.HKClustering.Fredenhagen
import PhysProof.Physics.QFT.HKClustering.FredenhagenOperator
import PhysProof.Physics.QFT.HKClustering.FredenhagenBounded
import PhysProof.Physics.QFT.HKClustering.FredenhagenControls
import PhysProof.Physics.QFT.HKClustering.FredenhagenFreeNet
import PhysProof.Physics.QFT.HKClustering.FredenhagenSharp
import PhysProof.Physics.QFT.HKClustering.FredenhagenNet
/-!
# Summary file: the free Hamiltonian in Fredenhagen's own wording, the comparison with the older repo
bound, and one axiom print per headline.
-/

noncomputable section
open Set

namespace PhysProof.FredenhagenFinal
open BoseFockSpace Fredenhagen FredenhagenFreeNet FredenhagenOperator
open FreeScalarVacuumAlgebraNet FreeScalarLocalityBoundaryMatching
open FreeScalarAnalyticGluing

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

variable (m : ℝ) (hm : 0 < m)

/-- The free Hamiltonian: `∫ λ dE` for the energy PVM of the public time translations. -/
abbrev freeHamiltonian : UnboundedOperator (BoseFockSpace (OneParticleSpace m hm)) :=
  BorelPVM.unbOperatorB (energyPVM m hm) idℂ idℂ_measurable

theorem freeHamiltonian_isSelfAdjoint : (freeHamiltonian m hm).IsSelfAdjoint :=
  BorelPVM.unbOperatorB_isSelfAdjoint _ _ _ BorelPVM.idℂ_real

/-- The free Hamiltonian with its spectral measure. -/
def freeSpectralMeasure : SpectralMeasureB (freeHamiltonian m hm)
    (freeHamiltonian_isSelfAdjoint m hm) :=
  ⟨energyPVM m hm, BorelPVM.representsBW_unbOperatorB _⟩

/-- **Fredenhagen's wording holds on the free Hamiltonian, with nondegeneracy.** Real spectrum in
`{0} ∪ [2 π m, ∞)`, vacuum the unique normalized zero eigenvector. -/
theorem freeHamiltonian_premises :
    (∀ r : ℝ, (r : ℂ) ∈ (freeHamiltonian m hm).spectrum → r = 0 ∨ 2 * Real.pi * m ≤ r) ∧
      ‖(vacuum (OneParticleSpace m hm) : BoseFockSpace (OneParticleSpace m hm))‖ = 1 ∧
      (∃ h : vacuum (OneParticleSpace m hm) ∈ (freeHamiltonian m hm).domain,
        (freeHamiltonian m hm).toFun ⟨_, h⟩ = 0) ∧
      ∀ v : (freeHamiltonian m hm).domain, (freeHamiltonian m hm).toFun v = 0 →
        ∃ c : ℂ, (v : BoseFockSpace (OneParticleSpace m hm)) =
          c • vacuum (OneParticleSpace m hm) := by
  obtain ⟨_, h2, h3, h4, h5⟩ :=
    (gappedVacuum_iff (freeSpectralMeasure m hm).represents).mp (free_gappedVacuum m hm)
  exact ⟨h2, h3, h4, h5⟩

/-- **Non-vacuity in the exact closed-interval form.** For every `τ > 0` there are bounded operators
meeting every hypothesis of `fredenhagen_1985` on the free net, with nonzero covariance. -/
theorem fredenhagen_1985_nonvacuous (τ : ℝ) (hτ : 0 < τ) :
    ∃ A B : BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm),
      (∀ t : ℝ, |t| ≤ τ →
        ((energyPVM m hm).expOp t).comp (A.comp ((energyPVM m hm).expOp (-t))) * B =
          B * ((energyPVM m hm).expOp t).comp (A.comp ((energyPVM m hm).expOp (-t)))) ∧
      inner ℂ (vacuum (OneParticleSpace m hm)) (A (B (vacuum (OneParticleSpace m hm)))) -
        inner ℂ (vacuum (OneParticleSpace m hm)) (A (vacuum (OneParticleSpace m hm))) *
          inner ℂ (vacuum (OneParticleSpace m hm)) (B (vacuum (OneParticleSpace m hm))) ≠ 0 := by
  obtain ⟨A, B, _, hc, hne, _⟩ := free_net_nonvacuous m hm (τ + 1) (by linarith)
  exact ⟨A, B, fun t ht => (hc t (by linarith)).eq, hne⟩

/-- **Comparison with the older repo bound.** Same exponent, with the geometric mean in place of the
maximum of the two leg products, and the geometric mean is at most the maximum. -/
theorem free_net_sharpens_legs (O V : Set MinkowskiSpace) {r : ℝ} (hr : 0 < r)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ‖vacuumState m hm (embed m hm O A * embed m hm V B) -
        vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)‖ ≤
      Real.exp (-(2 * Real.pi * m) * r) *
        Real.sqrt (legBound m hm (embed m hm O A) (embed m hm V B) *
          legBound m hm (embed m hm V B) (embed m hm O A)) ∧
    Real.sqrt (legBound m hm (embed m hm O A) (embed m hm V B) *
        legBound m hm (embed m hm V B) (embed m hm O A)) ≤
      max (legBound m hm (embed m hm O A) (embed m hm V B))
        (legBound m hm (embed m hm V B) (embed m hm O A)) :=
  ⟨fredenhagen_centered (free_gappedVacuum m hm) hr (commutesOnCollar m hm O V r hcollar A B),
    sqrt_mul_le_max (legBound_nonneg m hm _ _) (legBound_nonneg m hm _ _)⟩

/-- The geometric-mean core recovers the older `collar_decay`, which it generalizes. -/
theorem collar_decay_recovered {F : ℂ → ℂ} {r μ C : ℝ}
    (hr : 0 < r) (hμ : 0 ≤ μ) (hC : 0 ≤ C)
    (hF : AnalyticOnNhd ℂ F (RealAxisGluing.collarDomain r))
    (hbound : ∀ z ∈ RealAxisGluing.collarDomain r, ‖F z‖ ≤ C * Real.exp (-μ * |z.im|)) :
    ‖F 0‖ ≤ C * Real.exp (-μ * r) := by
  have h := FredenhagenCore.collar_decay_geom (Cp := C) (Cm := C) hr hμ hC hC hF
    (fun z hz h0 => by simpa [abs_of_nonneg h0] using hbound z hz)
    (fun z hz h0 => by
      have := hbound z hz
      rwa [abs_of_neg h0, show -μ * -z.im = μ * z.im by ring] at this)
  rw [Real.sqrt_mul_self hC] at h
  linarith

#print axioms FredenhagenCore.collar_decay_geom
#print axioms FredenhagenCore.collar_decay_geom_attained
#print axioms FredenhagenCore.collar_decay_geom_needs_analyticity
#print axioms Fredenhagen.vector_form
#print axioms Fredenhagen.fredenhagen_centered
#print axioms Fredenhagen.fredenhagen_open
#print axioms Fredenhagen.fredenhagen_1985
#print axioms Fredenhagen.fredenhagen_1985_selfAdjoint
#print axioms Fredenhagen.fredenhagen_norms
#print axioms Fredenhagen.covariance_eq_zero_of_forall_commute
#print axioms FredenhagenOperator.mem_ker_iff
#print axioms FredenhagenOperator.gappedVacuum_iff
#print axioms FredenhagenOperator.group_generator_eq
#print axioms FredenhagenOperator.fredenhagen_1985_verbatim
#print axioms FredenhagenBounded.bounded_generator_forces_zero
#print axioms FredenhagenControls.twoLevel_gappedVacuum
#print axioms FredenhagenControls.not_gappedVacuum_mass_two
#print axioms FredenhagenControls.not_gappedVacuum_wrong_vector
#print axioms FredenhagenControls.commutation_load_bearing
#print axioms FredenhagenControls.nondegeneracy_load_bearing
#print axioms FredenhagenControls.twoLevel_premises_force_zero
#print axioms FredenhagenControls.number_commutes
#print axioms FredenhagenControls.number_nonscalar
#print axioms FredenhagenFreeNet.free_gappedVacuum
#print axioms FredenhagenFreeNet.commutesOnCollar
#print axioms FredenhagenFreeNet.free_net_fredenhagen
#print axioms FredenhagenFreeNet.free_net_nonvacuous
#print axioms FredenhagenSharp.free_not_gappedVacuum_above
#print axioms FredenhagenSharp.support_load_bearing
#print axioms FredenhagenSharp.free_gappedVacuum_iff
#print axioms FredenhagenNet.GappedRepresentation.commutes
#print axioms FredenhagenNet.GappedRepresentation.covariance_le
#print axioms FredenhagenNet.freeRepresentation
#print axioms FredenhagenNet.two_no_gappedRepresentation
#print axioms FredenhagenNet.free_energy_unbounded
#print axioms FredenhagenNet.twoLevel_energy_bounded
#print axioms freeHamiltonian_premises
#print axioms fredenhagen_1985_nonvacuous
#print axioms free_net_sharpens_legs
#print axioms collar_decay_recovered

assert_pure_kernel fredenhagen_1985_nonvacuous

end PhysProof.FredenhagenFinal
