import L3Rate
import PhysProof.Physics.QFT.Axioms.HaagKastler

/-! Does the sharp gap-set theorem, proved against a local verbatim copy of the collar predicate,
transfer to the candidate's `HKTheory.hasCollarMassGap`? Compiled against the candidate olean. -/

open PhysProof FreeScalarVacuumAlgebraNet

theorem local_eq_candidate (hk : HKTheory) (Δ : ℝ) :
    PhysProof.Lens3.HasCollarMassGap hk Δ ↔ hk.hasCollarMassGap Δ := Iff.rfl

theorem candidate_gap_set (m : ℝ) (hm : 0 < m) (Δ : ℝ) :
    (theory m hm).hasCollarMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m :=
  PhysProof.Lens3.hasCollarMassGap_iff m hm

theorem hasMassGap_cap (m : ℝ) (hm : 0 < m) (Δ : ℝ) (h : (theory m hm).hasMassGap Δ) :
    Δ ≤ 2 * Real.pi * m :=
  ((candidate_gap_set m hm Δ).mp ((theory m hm).hasCollarMassGap_of_hasMassGap h)).2

#print axioms local_eq_candidate
#print axioms candidate_gap_set
#print axioms hasMassGap_cap
