import PhysProof.Algebra.LieGroup.SOConnectivity
import PhysProof.Algebra.LieGroup.SU2Irreps
set_option autoImplicit false

/-! s919 axiom-sweep, group lie-gut: statement verification for
    * `psu_simple_axiom`            (Algebra/LieGroup/SOConnectivity.lean:2776)
    * `son_simple_axiom`            (Algebra/LieGroup/SOConnectivity.lean:3164)
    * `su_n_simply_connected_axiom` (Algebra/LieGroup/MatrixLieGroup.lean:1245)
    * `clebschGordan_equivariant_iso_inhabited_axiom` (Algebra/LieGroup/SU2Irreps.lean:366, namespace PhysProof.SU2Irreps)

    (a) pin each exact elaborated type to a hand-written copy (`rfl`);
    (b) non-degeneracy: the carriers are the genuine matrix groups (subtype of
        `Matrix (Fin n) (Fin n) 𝕜` with the subspace-of-product topology), the
        quotient PSU(n) is nontrivial (so `M = ⊥ ∨ M = ⊤` is not collapsed), and the
        "simple" notion is the correct one (quotient by the centre for PSU; closed +
        connected normal for SO(n), which excludes the disconnected centre {±1});
    (c) the Clebsch-Gordan axiom asserts `Nonempty` of an `opaque` type: print the
        opaque's implementation value -- the model that makes the axiom true -- and
        note that the statement mentions no SU(2) structure at all. -/

noncomputable section

namespace PhysProof.S919LieGut
open PhysProof PhysProof.SU2Irreps

open private psu_simple_axiom son_simple_axiom from PhysProof.Algebra.LieGroup.SOConnectivity
open private su_n_simply_connected_axiom from PhysProof.Algebra.LieGroup.MatrixLieGroup

/-! ### (a) exact types -/
example : type_of% @psu_simple_axiom =
    (∀ (n : ℕ) (_hn : 2 ≤ n),
      ∀ (M : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center (SpecialUnitaryGroup n))),
        M.Normal → M = ⊥ ∨ M = ⊤) := rfl

example : type_of% @son_simple_axiom =
    (∀ (n : ℕ) (_hn : 5 ≤ n),
      ∀ (N : Subgroup (SpecialOrthogonalGroup n)), N.Normal →
        IsClosed (N : Set (SpecialOrthogonalGroup n)) →
        ConnectedSpace N → N = ⊥ ∨ N = ⊤) := rfl

example : type_of% @su_n_simply_connected_axiom =
    (∀ (n : ℕ) (_hn : 2 ≤ n), SimplyConnectedSpace (SpecialUnitaryGroup n)) := rfl

example : type_of% @clebschGordan_equivariant_iso_inhabited_axiom =
    (∀ (j1 j2 : SpinLabel), Nonempty (ClebschGordanEquivariantIso j1 j2)) := rfl

/-! ### (b) the carriers are the genuine groups -/
example (n : ℕ) : SpecialUnitaryGroup n =
    { A : Matrix (Fin n) (Fin n) ℂ // A * Matrix.conjTranspose A = 1 ∧ A.det = 1 } := rfl
example (n : ℕ) : SpecialOrthogonalGroup n =
    { A : Matrix (Fin n) (Fin n) ℝ // A * Matrix.transpose A = 1 ∧ A.det = 1 } := rfl

/-- PSU(n) is a nontrivial group for n ≥ 2 (the centre is proper because SU(n) is
    non-abelian), so `psu_simple_axiom`'s conclusion is not collapsed by `⊥ = ⊤`. -/
theorem psu_nontrivial (n : ℕ) (hn : 2 ≤ n) :
    (⊥ : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center (SpecialUnitaryGroup n))) ≠ ⊤ := by
  intro h
  apply su_non_abelian n hn
  intro g k
  have hg : (QuotientGroup.mk g : SpecialUnitaryGroup n ⧸ Subgroup.center _) ∈
      (⊥ : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center (SpecialUnitaryGroup n))) := by
    rw [h]; exact Subgroup.mem_top _
  rw [Subgroup.mem_bot, QuotientGroup.eq_one_iff] at hg
  exact (Subgroup.mem_center_iff.mp hg k).symm

/-! ### (c) the Clebsch-Gordan opaque: its implementation value -/
open Lean Meta in
#eval show MetaM Unit from do
  let env ← getEnv
  match env.find? ``PhysProof.SU2Irreps.ClebschGordanEquivariantIso with
  | some (.opaqueInfo v) => logInfo m!"opaque ClebschGordanEquivariantIso := {v.value}"
  | some _ => logInfo "ClebschGordanEquivariantIso is not an opaque"
  | none => logInfo "not found"

/-- The axiom's statement is an instance of a content-free schema: ANY inhabited
    family of types satisfies it, e.g. the opaque's own implementation `PUnit`. -/
theorem cg_schema_has_model :
    ∃ T : SpinLabel → SpinLabel → Type, ∀ j1 j2 : SpinLabel, Nonempty (T j1 j2) :=
  ⟨fun _ _ => PUnit, fun _ _ => ⟨PUnit.unit⟩⟩

end PhysProof.S919LieGut

end

#print axioms PhysProof.S919LieGut.psu_nontrivial
#print axioms PhysProof.S919LieGut.cg_schema_has_model
