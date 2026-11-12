import PhysProof.Physics.QFT.HKClustering.RealizedTransfer
import PhysProof.Physics.QFT.FreeField.TubeDensity.Density
/-!
# The realized free net fails `hasMassGap`, unconditionally

`WightmanTie.free_realization_not_hasMassGap_of_density` takes real-linear tube density as a
hypothesis; `TubeDensity.oneParticleTubeDensity` proves it. Composed, the actual free net, realized
bounded-cyclically in the actual free Wightman theory (gap `2πm`, nondegenerate vacuum), fails
`HKTheory.hasMassGap`. So the intended reading of `borchers_wightman_hk_gap_transfer` is false for
the free field. Review record: `META/claude-project/hasmassgap-vacuity-2026-11-01.md`.
-/

noncomputable section

namespace PhysProof.WightmanTie
open FreeScalarVacuumAlgebraNet

/-- **The free net realized in `freeWightman` (bounded-cyclic, gap `2πm`, nondegenerate) fails
`HKTheory.hasMassGap` at `2πm`.** No hypothesis beyond `0 < m`. -/
theorem free_realized_not_hasMassGap (m : ℝ) (hm : 0 < m) :
    (freeRealization m hm).IsBoundedCyclic ∧
      (freeWightman m hm).hasMassGap (2 * Real.pi * m) ∧
      ZeroEnergyNondegenerate (freeWightman m hm) ∧
      ¬ (theory m hm).hasMassGap (2 * Real.pi * m) :=
  free_realization_not_hasMassGap_of_density m hm (TubeDensity.oneParticleTubeDensity m hm)

/-- The same, with the collar predicate that the tie does transfer, and failure at every rate. -/
theorem free_realized_collar_but_not_hasMassGap (m : ℝ) (hm : 0 < m) :
    (freeRealization m hm).IsBoundedCyclic ∧
      (freeWightman m hm).hasMassGap (2 * Real.pi * m) ∧
      ZeroEnergyNondegenerate (freeWightman m hm) ∧
      HKCollarClustering.HasCollarClustering (theory m hm) (2 * Real.pi * m) ∧
      ∀ Δ : ℝ, ¬ (theory m hm).hasMassGap Δ :=
  ⟨freeRealization_isBoundedCyclic m hm, freeWightman_hasMassGap m hm,
    freeWightman_nondegenerate m hm,
    (freeRealization m hm).hasCollarClustering (freeWightman_hasMassGap m hm)
      (freeWightman_nondegenerate m hm),
    TubeDensityReduction.not_hasMassGap_of_oneParticleTubeDensity m hm (TubeDensity.oneParticleTubeDensity m hm)⟩

/-- Consequence for the shape of the repo's transfer axiom: a gap-transfer statement of the form
"`qft.hasMassGap Δ` and a bounded-cyclic nondegenerate realization give `hk.hasMassGap Δ`" is false. -/
theorem realized_gap_transfer_to_hasMassGap_false :
    ¬ ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), (freeWightman m hm).hasMassGap Δ →
        (freeRealization m hm).IsBoundedCyclic → ZeroEnergyNondegenerate (freeWightman m hm) →
        (theory m hm).hasMassGap Δ := by
  intro h
  have h1 := free_realized_not_hasMassGap 1 one_pos
  exact h1.2.2.2 (h 1 one_pos _ h1.2.1 h1.1 h1.2.2.1)

end PhysProof.WightmanTie

#print axioms PhysProof.WightmanTie.free_realized_not_hasMassGap
#print axioms PhysProof.WightmanTie.free_realized_collar_but_not_hasMassGap
#print axioms PhysProof.WightmanTie.realized_gap_transfer_to_hasMassGap_false
#print axioms PhysProof.TubeDensity.oneParticleTubeDensity

assert_pure_kernel PhysProof.WightmanTie.free_realized_not_hasMassGap
assert_pure_kernel PhysProof.WightmanTie.realized_transfer
assert_pure_kernel PhysProof.WightmanTie.wightman_fredenhagen
assert_pure_kernel PhysProof.WightmanTie.intended_gap_transfer_false
assert_pure_kernel PhysProof.WightmanTie.ZeroMomentumModel.vacuum_unique_does_not_give_nondegeneracy
assert_pure_kernel PhysProof.Commutation.hasCommutationClustering_iff
assert_pure_kernel PhysProof.HKCollarClustering.hasCollarClustering_iff
assert_pure_kernel PhysProof.Fredenhagen.fredenhagen_1985
assert_pure_kernel PhysProof.FredenhagenOperator.fredenhagen_1985_verbatim
