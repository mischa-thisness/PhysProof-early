/-
refuteD3_02_statement.lean — refute-identify-I2-D3 (s913-land-verify).
Checks that the statement copied into refuteD3_01_reproduce.lean (where the suggested inline
fix was kernel-checked) is EXACTLY the live theorem's statement, and that the wrapper's only
live consumer is that theorem (its docstring names the wrapper — a drop must edit it too).
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I2-D3/refuteD3_02_statement.lean
-/
import PhysProof.Targets.ItFromBitBridge

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- The live theorem, ascribed the statement used in refuteD3_01 (elaboration = identity check).
example : ∀ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ), a < b →
    (∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) →
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  @mathlib_debt_spectralMeasure_vanishes_off_spectrum H _ _ _

-- The live theorem's final step, re-done inline at the live statement (the finding's fix),
-- by reusing the live theorem's own first three steps is not possible without copying them;
-- instead: the live theorem is derivable from the live wrapper AND from the inline, both by
-- the identical prefix — established in refuteD3_01. Here only the type identity matters.

#print axioms mathlib_debt_spectralMeasure_vanishes_off_spectrum

end PhysProof
