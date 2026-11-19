import «META».«s1062-cpw-gap-nonconstant».CPWGapNonconstant

/-!
MUTANT M2 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Apply the in-tree `spectral_gap_undecidable` script verbatim, including its Boolean
negation `fun c => !(f (encode c))`, to CPW's published orientation
(`Dom ↔ hasSpectralGap`). The reduced predicate is then the COMPLEMENT of halting, so in
both Bool cases of the final case split `simp` reduces the goal to `False` and leaves it
unsolved (observed output in `receipt.json`). The twin `M2KeepNegationTwin.lean` runs the same script on the in-tree orientation
(`Dom ↔ ¬ hasSpectralGap`) and passes. So the two orientations differ by exactly this one
negation. The main file's `spectral_gap_undecidable_published_orientation` drops it.
-/

open PhysProof

example (encode : Nat.Partrec.Code → LatticeHamiltonianDesc) (h_comp : Computable encode)
    (h_halting : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ (encode c).hasSpectralGap) :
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
