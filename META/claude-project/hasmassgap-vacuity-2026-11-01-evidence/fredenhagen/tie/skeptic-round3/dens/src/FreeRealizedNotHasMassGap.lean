import WightmanTieFinalDR
import DensitySkeleton

/-!
# skeptic-round3: the realized free net fails `hasMassGap`, unconditionally

The tie's `free_realization_not_hasMassGap_of_density` takes `DensityProbe.OneParticleTubeDensity m hm`
as a hypothesis. The density chain proves it as `DensityRoute.oneParticleTubeDensity`. Both files are
compiled against the single module `DensityReduction` (byte-identical to the tie's `deps/Density.lean`),
so the hypothesis type and the supplied proof name the same constant.
-/

noncomputable section

namespace PhysProof.WightmanTie.SkepticRound3
open FreeScalarVacuumAlgebraNet

/-- **The free net realized in `freeWightman` (bounded-cyclic, gap `2πm`, nondegenerate) fails
`HKTheory.hasMassGap` at `2πm`.** No hypothesis beyond `0 < m`. -/
theorem free_realized_not_hasMassGap (m : ℝ) (hm : 0 < m) :
    (freeRealization m hm).IsBoundedCyclic ∧
      (freeWightman m hm).hasMassGap (2 * Real.pi * m) ∧
      ZeroEnergyNondegenerate (freeWightman m hm) ∧
      ¬ (theory m hm).hasMassGap (2 * Real.pi * m) :=
  free_realization_not_hasMassGap_of_density m hm (DensityRoute.oneParticleTubeDensity m hm)

/-- The same, with the collar predicate that the tie does transfer, and failure at every rate. -/
theorem free_realized_collar_but_not_hasMassGap (m : ℝ) (hm : 0 < m) :
    (freeRealization m hm).IsBoundedCyclic ∧
      (freeWightman m hm).hasMassGap (2 * Real.pi * m) ∧
      ZeroEnergyNondegenerate (freeWightman m hm) ∧
      Lens3.HasCollarMassGap (theory m hm) (2 * Real.pi * m) ∧
      ∀ Δ : ℝ, ¬ (theory m hm).hasMassGap Δ :=
  ⟨freeRealization_isBoundedCyclic m hm, freeWightman_hasMassGap m hm,
    freeWightman_nondegenerate m hm,
    (freeRealization m hm).hasCollarMassGap (freeWightman_hasMassGap m hm)
      (freeWightman_nondegenerate m hm),
    DensityProbe.not_hasMassGap_of_oneParticleTubeDensity m hm (DensityRoute.oneParticleTubeDensity m hm)⟩

/-- Consequence for the shape of the repo's transfer axiom: a gap-transfer statement of the form
"`qft.hasMassGap Δ` and a bounded-cyclic nondegenerate realization give `hk.hasMassGap Δ`" is false. -/
theorem realized_gap_transfer_to_hasMassGap_false :
    ¬ ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), (freeWightman m hm).hasMassGap Δ →
        (freeRealization m hm).IsBoundedCyclic → ZeroEnergyNondegenerate (freeWightman m hm) →
        (theory m hm).hasMassGap Δ := by
  intro h
  have h1 := free_realized_not_hasMassGap 1 one_pos
  exact h1.2.2.2 (h 1 one_pos _ h1.2.1 h1.1 h1.2.2.1)

end PhysProof.WightmanTie.SkepticRound3

#print axioms PhysProof.WightmanTie.SkepticRound3.free_realized_not_hasMassGap
#print axioms PhysProof.WightmanTie.SkepticRound3.free_realized_collar_but_not_hasMassGap
#print axioms PhysProof.WightmanTie.SkepticRound3.realized_gap_transfer_to_hasMassGap_false
#print axioms PhysProof.DensityRoute.oneParticleTubeDensity
