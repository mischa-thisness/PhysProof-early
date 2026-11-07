import WightmanTieFinal

/-!
# skeptic-round3 mutants: the nondegeneracy hypothesis, the rate, the cyclicity clause of the converse

Each theorem states a mutated headline and refutes it.
-/

noncomputable section
open Set Filter

namespace PhysProof.WightmanTie.SkepticMut2
open Fredenhagen Commutation FreeScalarLocalityBoundaryMatching FreeScalarVacuumAlgebraNet

/-! ## M-nd: drop `ZeroEnergyNondegenerate` -/

/-- **M-nd-1.** The transfer with the hypothesis deleted is false: the zero-momentum model is gapped, the
bounded-operator net is realized in it, and that net does not cluster. -/
theorem transfer_without_nd_false :
    ¬ ∀ (hk : HKTheory.{0, 0}) (qft : WightmanTheory Unit ZeroMomentumModel.HH)
        (_ : WightmanRealization hk qft) (Δ : ℝ), qft.hasMassGap Δ → HasCommutationClustering hk Δ := by
  intro h
  have hm := ZeroMomentumModel.cyclic_realization_without_clustering 1 one_pos
  exact hm.2.2 (h _ _ (scalarLocalRealization _) 1 hm.2.1)

/-- **M-nd-2.** Same, at the operator level (Fredenhagen's conclusion on the theory itself). -/
theorem fredenhagen_without_nd_false :
    ¬ ∀ (qft : WightmanTheory Unit ZeroMomentumModel.HH) (Δ : ℝ), qft.hasMassGap Δ →
        FredenhagenBoundAt qft Δ := fun h =>
  ZeroMomentumModel.theory_bound_false 1 one_pos (h _ 1 (ZeroMomentumModel.theory_hasMassGap 1 one_pos))

/-! ## M-rate: a faster rate than the gap -/

/-- **M-rate-1.** For every `ε > 0`, the transfer at rate `(1 + ε) Δ` is false, on the actual free
realization at its own gap. -/
theorem transfer_faster_rate_false {ε : ℝ} (hε : 0 < ε) :
    ¬ ∀ (hk : HKTheory.{0, 0}) (m : ℝ) (hm : 0 < m) (_ : WightmanRealization hk (freeWightman m hm))
        (Δ : ℝ), (freeWightman m hm).hasMassGap Δ → ZeroEnergyNondegenerate (freeWightman m hm) →
        HasCommutationClustering hk ((1 + ε) * Δ) := by
  intro h
  have hc := h _ 1 one_pos (freeRealization 1 one_pos) _ (freeWightman_hasMassGap 1 one_pos)
    (freeWightman_nondegenerate 1 one_pos)
  refine free_not_clustering_above 1 one_pos ?_ hc
  have hpi := Real.pi_pos
  nlinarith

/-- **M-rate-2.** The collar predicate at a faster rate is false too. -/
theorem collar_faster_rate_false {ε : ℝ} (hε : 0 < ε) :
    ¬ Lens3.HasCollarMassGap (theory 1 one_pos) ((1 + ε) * (2 * Real.pi * 1)) := by
  rw [Lens3.hasCollarMassGap_iff 1 one_pos]
  rintro ⟨-, hle⟩
  have hpi := Real.pi_pos
  nlinarith

/-- The rate the tie delivers is attained: at exactly `Δ = 2πm` the predicate holds. -/
theorem rate_attained : HasCommutationClustering (theory 1 one_pos) (2 * Real.pi * 1) :=
  (free_transfer 1 one_pos).1

/-! ## M-cyc: the cyclicity clause of the converse -/

/-- **M-cyc-1.** The converse with no cyclicity is false: the one-point net clusters trivially and is
realized in the degenerate model. -/
theorem converse_without_cyclicity_false :
    ¬ ∀ (hk : HKTheory.{0, 0}) (qft : WightmanTheory Unit ZeroMomentumModel.HH)
        (_ : WightmanRealization hk qft) (Δ : ℝ), Lens3.HasCollarMassGap hk Δ →
        ZeroEnergyNondegenerate qft := fun h =>
  ZeroMomentumModel.theory_not_nondegenerate 1 one_pos
    (h onePointHK _ (onePointRealization _) 1
      (hasCollarMassGap_of_hasCommutationClustering _ (onePoint_hasCommutationClustering one_pos)))

universe u

/-- The bounded-operator net has the collar predicate at every rate: its local algebras are scalars. -/
theorem scalarLocal_hasCollarMassGap {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H' : Type u} [NormedAddCommGroup H'] [InnerProductSpace ℂ H'] [CompleteSpace H']
    (qft : WightmanTheory FI H') {Δ : ℝ} (hΔ : 0 < Δ) :
    Lens3.HasCollarMassGap (scalarLocalHK qft) Δ := by
  have key : ∀ c : ℂ, (scalarLocalHK qft).vacuum (algebraMap ℂ (H' →L[ℂ] H') c) = c := by
    intro c
    refine ((scalarLocalRealization qft).state_eq (algebraMap ℂ (H' →L[ℂ] H') c)).trans ?_
    change inner ℂ qft.vacuum ((algebraMap ℂ (H' →L[ℂ] H') c) qft.vacuum) = c
    rw [Algebra.algebraMap_eq_smul_one]
    change inner ℂ qft.vacuum (c • qft.vacuum) = c
    rw [inner_smul_right, inner_vacuum_self, mul_one]
  refine ⟨hΔ, 1, one_pos, fun g O V a b r hr _ => ?_⟩
  have h0 : (scalarLocalHK qft).vacuum ((scalarLocalHK qft).net.embed _ a *
      (scalarLocalHK qft).net.embed _ b) - (scalarLocalHK qft).vacuum ((scalarLocalHK qft).net.embed _ a) *
      (scalarLocalHK qft).vacuum ((scalarLocalHK qft).net.embed _ b) = 0 := by
    change (scalarLocalHK qft).vacuum (algebraMap ℂ (H' →L[ℂ] H') (show ℂ from a) *
        algebraMap ℂ (H' →L[ℂ] H') (show ℂ from b)) -
      (scalarLocalHK qft).vacuum (algebraMap ℂ (H' →L[ℂ] H') (show ℂ from a)) *
      (scalarLocalHK qft).vacuum (algebraMap ℂ (H' →L[ℂ] H') (show ℂ from b)) = 0
    rw [← map_mul, key, key, key, sub_self]
  rw [h0, norm_zero]
  positivity

/-- **M-cyc-2.** The converse with global cyclicity (`IsCyclic`) in place of `IsBoundedCyclic` is false:
the bounded-operator realization of the degenerate model is cyclic and has the collar predicate. So the
bounded-region clause is load-bearing. -/
theorem converse_with_global_cyclicity_false :
    ¬ ∀ (hk : HKTheory.{0, 0}) (qft : WightmanTheory Unit ZeroMomentumModel.HH)
        (R : WightmanRealization hk qft), R.IsCyclic → ∀ Δ : ℝ, Lens3.HasCollarMassGap hk Δ →
        ZeroEnergyNondegenerate qft := fun h =>
  ZeroMomentumModel.theory_not_nondegenerate 1 one_pos
    (h _ _ (scalarLocalRealization _) (scalarLocal_isCyclic _) 1 (scalarLocal_hasCollarMassGap _ one_pos))

/-- With `IsBoundedCyclic` the same realization is excluded (consistency of M-cyc-2). -/
theorem scalarLocal_model_not_boundedCyclic :
    ¬ (scalarLocalRealization (ZeroMomentumModel.theory 1 one_pos)).IsBoundedCyclic :=
  scalarLocal_not_boundedCyclic _ (ZeroMomentumModel.theory_hasMassGap 1 one_pos)

/-! ## Each clause of `free_realization_all_clauses` fails somewhere -/

theorem clauses_each_refutable :
    ¬ (onePointRealization (freeWightman 1 one_pos)).IsCyclic ∧
    ¬ (onePointRealization (freeWightman 1 one_pos)).IsBoundedCyclic ∧
    ¬ (scalarLocalRealization (freeWightman 1 one_pos)).IsBoundedCyclic ∧
    (∀ Δ : ℝ, ¬ trivialTheory.hasMassGap Δ) ∧
    ¬ (freeWightman 1 one_pos).hasMassGap (2 * Real.pi * 1 + 1) ∧
    ¬ ZeroEnergyNondegenerate (ZeroMomentumModel.theory 1 one_pos) ∧
    ¬ (zeroFieldTheory (freeWightman 1 one_pos)).isNontrivial :=
  ⟨onePoint_not_cyclic _ (freeWightman_hasMassGap 1 one_pos),
    onePoint_not_boundedCyclic _ (freeWightman_hasMassGap 1 one_pos),
    scalarLocal_not_boundedCyclic _ (freeWightman_hasMassGap 1 one_pos),
    trivial_onePoint_cyclic.2.1,
    fun h => by
      have := ((freeWightman_hasMassGap_iff 1 one_pos).mp h).2
      linarith,
    ZeroMomentumModel.theory_not_nondegenerate 1 one_pos,
    zeroFieldTheory_not_isNontrivial _⟩

end PhysProof.WightmanTie.SkepticMut2

#print axioms PhysProof.WightmanTie.SkepticMut2.transfer_without_nd_false
#print axioms PhysProof.WightmanTie.SkepticMut2.fredenhagen_without_nd_false
#print axioms PhysProof.WightmanTie.SkepticMut2.transfer_faster_rate_false
#print axioms PhysProof.WightmanTie.SkepticMut2.collar_faster_rate_false
#print axioms PhysProof.WightmanTie.SkepticMut2.rate_attained
#print axioms PhysProof.WightmanTie.SkepticMut2.converse_without_cyclicity_false
#print axioms PhysProof.WightmanTie.SkepticMut2.scalarLocal_hasCollarMassGap
#print axioms PhysProof.WightmanTie.SkepticMut2.converse_with_global_cyclicity_false
#print axioms PhysProof.WightmanTie.SkepticMut2.scalarLocal_model_not_boundedCyclic
#print axioms PhysProof.WightmanTie.SkepticMut2.clauses_each_refutable
