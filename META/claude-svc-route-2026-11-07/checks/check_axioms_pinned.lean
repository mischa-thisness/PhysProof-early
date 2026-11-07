import PhysProof.Foundations.ItFromBit.PinnedComputation
open PhysProof
#print axioms PhysProof.BFMirror.ofTree_toTree
#print axioms PhysProof.instCountableListBFInstruction
#print axioms PhysProof.bfRunOnInput_det
#print axioms PhysProof.PinnedOn
#print axioms PhysProof.pinned_family_not_all
#print axioms PhysProof.pinnedOn_not_universal
#print axioms PhysProof.gapDetector_pinned
#print axioms PhysProof.gap_verdict_nonconstant
#print axioms PhysProof.gap_domain_has_unpinned
#print axioms PhysProof.smuggle_injective
#print axioms PhysProof.bfEcho_prints_head
#print axioms PhysProof.pinned_with_smuggling_encoder
-- Mutant control (must fail): the gap verdict is NOT pinned under a constant
-- encoder, so `PinnedOn` really depends on the encoder. A constant encoder
-- forces a constant verdict (determinism), and the gap verdict is non-constant.
example : ¬ PinnedOn (fun _ : FiniteSpectrum => ([] : List UInt8))
    (fun spec => if hasGap spec then (1 : UInt8) else 0) := by
  rintro ⟨prog, h⟩
  obtain ⟨k₁, h₁⟩ := h [0, 2]
  obtain ⟨k₂, h₂⟩ := h []
  have := bfRunOnInput_det _ _ _ _ _ _ h₁ h₂
  exact gap_verdict_nonconstant (List.cons.inj this).1
-- The mutant itself: claiming it IS pinned must not be provable by the echo.
#check_failure (⟨[BFInstruction.input, BFInstruction.output], fun _ => ⟨10, rfl⟩⟩ :
  PinnedOn (fun _ : FiniteSpectrum => ([] : List UInt8))
    (fun spec => if hasGap spec then (1 : UInt8) else 0))
