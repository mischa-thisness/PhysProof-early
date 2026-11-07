import WightmanRealization
import PhysProof.Physics.QFT.Axioms.HaagKastler

/-! Compiled with the candidate patch's overlay first on `LEAN_PATH`. The local copy of the collar
predicate is the candidate's `HKTheory.hasCollarMassGap`, so the transfer reaches the candidate's name. -/

open PhysProof PhysProof.WightmanTie

theorem local_eq_candidate (hk : HKTheory) (Δ : ℝ) :
    PhysProof.Lens3.HasCollarMassGap hk Δ ↔ hk.hasCollarMassGap Δ := Iff.rfl

theorem candidate_transfer {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    {hk : HKTheory} {qft : WightmanTheory FI H} (R : WightmanRealization hk qft) {Δ : ℝ}
    (hgap : qft.hasMassGap Δ) (hnd : ZeroEnergyNondegenerate qft) : hk.hasCollarMassGap Δ :=
  R.hasCollarMassGap hgap hnd

#print axioms local_eq_candidate
#print axioms candidate_transfer
