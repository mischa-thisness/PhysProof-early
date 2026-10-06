import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! retire lens, probe 01: R1 kernel identity + R2 axiom closure. -/

namespace RetireLens
open PhysProof

universe u

/-- The pre-landing axiom's type, transcribed verbatim from 4ca183f9f:StonesTheorem.lean:2987-2990
and universe-pinned to `Type u`. -/
abbrev OldAxiomType : Prop :=
  ∀ {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_hH : ¬ Subsingleton H), StonesBijectionNontrivialProperty H _hH

/-- The theorem inhabits the old axiom's type (defeq after universe pinning). -/
theorem old_from_new : OldAxiomType.{u} := fun _hH => stones_theorem_bijection_nontrivial_axiom _hH

/-- Conversely, from a term of the old axiom's type one recovers the theorem's statement. -/
theorem new_from_old (h : OldAxiomType.{u})
    {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H _hH := h _hH

/-- Strict definitional identity: `@stones_theorem_bijection_nontrivial_axiom.{u}` checks against
`OldAxiomType.{u}` with no eta/conversion beyond `Type*`-instantiation. -/
example : OldAxiomType.{u} := @stones_theorem_bijection_nontrivial_axiom.{u}

#print axioms RetireLens.old_from_new
#print axioms RetireLens.new_from_old

-- R2: closure of the headline declarations
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.stonesEquivB
#print axioms PhysProof.stonesEquivB_generator
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_symm_isSelfAdjoint
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_generator
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_bijective
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_injective
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_surjective
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_symm_generator_round_trip
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_apply_map_zero
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_apply_norm_preserving
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_apply_injective
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_apply_strong_continuity
#print axioms PhysProof.StonesBijectionNontrivialProperty.equiv_apply_map_add
#print axioms PhysProof.BorelPVM.stoneGroupB
#print axioms PhysProof.BorelPVM.generator_stoneGroupB
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms PhysProof.StronglyContUnitaryGroup.generator_injective
#print axioms PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB
#print axioms PhysProof.spectralUnitaryOp_eq_offDiagOpB
#print axioms PhysProof.stones_theorem_reverse
#print axioms PhysProof.stoneSpectralPVMB

-- Is the retired name still an axiom anywhere in this environment?
open Lean in
run_cmd do
  let env ← getEnv
  match env.find? `PhysProof.stones_theorem_bijection_nontrivial_axiom with
  | some (.thmInfo _) => logInfo "KIND: thmInfo"
  | some (.axiomInfo _) => logInfo "KIND: axiomInfo"
  | some _ => logInfo "KIND: other"
  | none => logInfo "KIND: missing"

end RetireLens
