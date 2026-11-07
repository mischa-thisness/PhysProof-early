import DCFreeNet

/-! Against the candidate patch overlay: the probe's `Lens3.HasCollarMassGap` is the patch's predicate, and
`classGap_of_collarGap` applies to the patch's `HKTheory.hasCollarMassGap`. -/
open PhysProof PhysProof.DCCollar

theorem local_eq_candidate' (hk : HKTheory) (Δ : ℝ) :
    PhysProof.Lens3.HasCollarMassGap hk Δ ↔ hk.hasCollarMassGap Δ := Iff.rfl

theorem candidate_classGap {hk : HKTheory} {Δ : ℝ} (h : hk.hasCollarMassGap Δ) :
    HasClassGap parallelClass hk Δ ∧
    (∀ ρ₀ : ℝ, HasClassGap (hullClass ρ₀) hk Δ) ∧
    (∀ K : ℝ, HasClassGap (ratioClass K) hk (ratioFactor K * Δ)) := classGap_of_collarGap h

#print axioms local_eq_candidate'
#print axioms candidate_classGap
