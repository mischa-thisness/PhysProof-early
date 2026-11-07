import FredenhagenFinal

/-!
Witness checks for the free-net instance.

* the vector state of the abstract theorem is the repo's `vacuumState` and the `HKTheory` vacuum of
  `theory m hm` (both by `rfl`);
* the PVM is the energy marginal of the repo's momentum PVM, and its group is the net's time
  translation (`expOp_eq_poincare`);
* `verbatim_nonvacuous`: ONE instance meeting every hypothesis of `fredenhagen_1985_verbatim`
  jointly (operator form, free Hamiltonian, its spectral measure) with nonzero covariance, at every
  `τ > 0`.
-/

noncomputable section
open Set

namespace PhysProof.SkepticWitness
open BoseFockSpace Fredenhagen FredenhagenFreeNet FredenhagenOperator FredenhagenFinal
open FreeScalarVacuumAlgebraNet

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

variable (m : ℝ) (hm : 0 < m)

example (X : globalAlgebra m hm) :
    vacuumState m hm X = inner ℂ (vacuum (OneParticleSpace m hm))
      ((X : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) (vacuum (OneParticleSpace m hm))) :=
  rfl

example (X : (theory m hm).net.globalAlgebra) : (theory m hm).vacuum X = vacuumState m hm X := rfl

example : energyPVM m hm = (FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0 := rfl

example : (freeSpectralMeasure m hm).pvm = energyPVM m hm := rfl

/-- Joint satisfiability of every hypothesis of `fredenhagen_1985_verbatim`, with nonzero
covariance, at every `τ > 0`, on the free Hamiltonian. -/
theorem verbatim_nonvacuous (τ : ℝ) (hτ : 0 < τ) :
    ∃ A B : BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm),
      (∀ r : ℝ, (r : ℂ) ∈ (freeHamiltonian m hm).spectrum → r = 0 ∨ 2 * Real.pi * m ≤ r) ∧
      ‖(vacuum (OneParticleSpace m hm) : BoseFockSpace (OneParticleSpace m hm))‖ = 1 ∧
      (∃ h : vacuum (OneParticleSpace m hm) ∈ (freeHamiltonian m hm).domain,
        (freeHamiltonian m hm).toFun ⟨_, h⟩ = 0) ∧
      (∀ v : (freeHamiltonian m hm).domain, (freeHamiltonian m hm).toFun v = 0 →
        ∃ c : ℂ, (v : BoseFockSpace (OneParticleSpace m hm)) = c • vacuum (OneParticleSpace m hm)) ∧
      (∀ t : ℝ, |t| ≤ τ →
        ((freeSpectralMeasure m hm).pvm.expOp t).comp
            (A.comp ((freeSpectralMeasure m hm).pvm.expOp (-t))) * B =
          B * ((freeSpectralMeasure m hm).pvm.expOp t).comp
            (A.comp ((freeSpectralMeasure m hm).pvm.expOp (-t)))) ∧
      0 < ‖inner ℂ (vacuum (OneParticleSpace m hm)) (A (B (vacuum (OneParticleSpace m hm)))) -
        inner ℂ (vacuum (OneParticleSpace m hm)) (A (vacuum (OneParticleSpace m hm))) *
          inner ℂ (vacuum (OneParticleSpace m hm)) (B (vacuum (OneParticleSpace m hm)))‖ ∧
      ‖inner ℂ (vacuum (OneParticleSpace m hm)) (A (B (vacuum (OneParticleSpace m hm)))) -
        inner ℂ (vacuum (OneParticleSpace m hm)) (A (vacuum (OneParticleSpace m hm))) *
          inner ℂ (vacuum (OneParticleSpace m hm)) (B (vacuum (OneParticleSpace m hm)))‖ ≤
        Real.exp (-(2 * Real.pi * m) * τ) *
          (‖A.adjoint (vacuum (OneParticleSpace m hm))‖ * ‖B (vacuum (OneParticleSpace m hm))‖ *
            ‖A (vacuum (OneParticleSpace m hm))‖ *
            ‖B.adjoint (vacuum (OneParticleSpace m hm))‖) ^ (1 / 2 : ℝ) := by
  obtain ⟨A, B, hcomm, hne⟩ := fredenhagen_1985_nonvacuous m hm τ hτ
  obtain ⟨hspec, hΩ, hker, huniq⟩ := freeHamiltonian_premises m hm
  refine ⟨A, B, hspec, hΩ, hker, huniq, hcomm, norm_pos_iff.mpr hne, ?_⟩
  exact fredenhagen_1985_verbatim (freeHamiltonian m hm) (freeHamiltonian_isSelfAdjoint m hm)
    (freeSpectralMeasure m hm) (by positivity) hτ hspec _ hΩ hker huniq A B hcomm

#print axioms verbatim_nonvacuous
#print axioms FreeScalarSeparatedCovarianceNonzero.local_observable_nonzero_control
#print axioms FreeScalarVacuumSpectralProjection.zero_energy_eq_rankOne
#print axioms FreeScalarVacuumSpectralProjection.above_threshold_eq_id_sub_rankOne
#print axioms FreeScalarTranslationSpectrum.coordinate_expOp_eq_poincare
#print axioms BoundedTransformLift.spectral_theoremB
#print axioms RealAxisGluing.analyticOnNhd_glue

end PhysProof.SkepticWitness
