import «META».«s1062-cpw-gap-nonconstant».CPWGapNonconstant

/-!
TWIN of M2 -- EXPECTED TO PASS (positive control). The same script on the in-tree
orientation `Dom ↔ ¬ hasSpectralGap`, which is the in-tree `spectral_gap_undecidable` proof.
-/

open PhysProof

example (encode : Nat.Partrec.Code → LatticeHamiltonianDesc) (h_comp : Computable encode)
    (h_halting : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) := by
  intro hgap
  obtain ⟨f, hf, hp⟩ := ComputablePred.computable_iff.mp hgap
  apply ComputablePred.halting_problem 0
  refine ComputablePred.computable_iff.mpr ⟨fun c => !(f (encode c)), ?_, ?_⟩
  · exact Primrec.not.to_comp.comp (hf.comp h_comp)
  · funext c
    have hpc := congrFun hp (encode c)
    apply propext
    rw [h_halting c, hpc]
    rcases hfe : f (encode c) with _ | _ <;> simp [hfe]
