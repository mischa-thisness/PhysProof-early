import PhysProof.Physics.GUT.Spin10Model
set_option autoImplicit false

/-! s919 axiom-sweep, adversarial verification of the scout verdict
    DEGENERATE_TRUE for `PhysProof.inclSU5_Spin10` (Physics/GUT/Spin10Model.lean:214).

    Independent of the scout probe:
    (a) the axiom's elaborated type, printed fully explicit;
    (b) a verbatim copy of the source statement `SU5 →* Spin10`, checked against the axiom;
    (c) an inhabitant of the verbatim statement built without the axiom (`1`);
    (d) type identity at REDUCIBLE transparency (instances must agree up to reducible unfolding);
    (e) the degeneracy made formal: the axiom's exact type admits a NON-injective inhabitant,
        so the type does not say "embedding" (the docstring's `↪`). -/

noncomputable section

namespace PhysProof.S919LieGutVerify
open PhysProof

-- (a)
set_option pp.explicit true in
#check @inclSU5_Spin10

-- (b) verbatim source statement, checked against the original axiom
example : SU5 →* Spin10 := @PhysProof.inclSU5_Spin10

-- (c) the verbatim statement inhabited without the axiom under test
def trivialInclSU5 : SU5 →* Spin10 := 1

-- (d) exact elaborated type, reducible transparency
example : type_of% @PhysProof.inclSU5_Spin10 = type_of% @trivialInclSU5 := by with_reducible rfl
example : type_of% @PhysProof.inclSU5_Spin10 := trivialInclSU5

theorem trivialInclSU5_apply (g : SU5) : trivialInclSU5 g = 1 := rfl

-- (e) a non-identity element of SU(5): diag(-1,-1,1,1,1)
def negPairSU5 : SU5 :=
  ⟨Matrix.diagonal ![-1, -1, 1, 1, 1], by
    refine Matrix.mem_specialUnitaryGroup_iff.mpr ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
        Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal, ← Matrix.diagonal_one]
      congr 1
      funext i
      fin_cases i <;> simp
    · rw [Matrix.det_diagonal, Fin.prod_univ_five]
      change (-1 : ℂ) * -1 * 1 * 1 * 1 = 1
      norm_num⟩

theorem negPairSU5_ne_one : negPairSU5 ≠ 1 := by
  intro h
  have h00 := congrArg (fun A : SU5 => (A : Matrix (Fin 5) (Fin 5) ℂ) 0 0) h
  simp [negPairSU5] at h00
  norm_num at h00

theorem trivialInclSU5_not_injective : ¬ Function.Injective trivialInclSU5 := by
  intro hinj
  exact negPairSU5_ne_one (hinj (by rw [trivialInclSU5_apply, trivialInclSU5_apply]))

/-- The axiom's exact type admits a non-injective inhabitant: the statement does not
    encode "embedding". -/
theorem inclSU5_type_admits_non_embedding :
    ∃ f : type_of% @PhysProof.inclSU5_Spin10, ¬ Function.Injective f :=
  ⟨trivialInclSU5, trivialInclSU5_not_injective⟩

/-- Propositional form of the axiom's content, proved without it. -/
theorem inclSU5_type_nonempty : Nonempty (type_of% @PhysProof.inclSU5_Spin10) :=
  ⟨trivialInclSU5⟩

end PhysProof.S919LieGutVerify

end

#print axioms PhysProof.S919LieGutVerify.trivialInclSU5
#print axioms PhysProof.S919LieGutVerify.negPairSU5
#print axioms PhysProof.S919LieGutVerify.negPairSU5_ne_one
#print axioms PhysProof.S919LieGutVerify.trivialInclSU5_not_injective
#print axioms PhysProof.S919LieGutVerify.inclSU5_type_admits_non_embedding
#print axioms PhysProof.S919LieGutVerify.inclSU5_type_nonempty
