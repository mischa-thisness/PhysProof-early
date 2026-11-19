import PhysProof.Targets.SpectralGapUndecidability
-- s1062 port (Lean 4.36-rc2): `open private` is Batteries syntax, no longer reached
-- transitively through the import above.
import Batteries.Tactic.OpenPrivate

set_option autoImplicit false

/-!
s919 targets-meta: the Cubitt–Perez-Garcia–Wolf axiom triple and the
finite-lattice decidability axiom (SpectralGapUndecidability.lean).

* `cubitt_perez_wolf_encoding` is a data axiom whose type is inhabited.
* The pair (encoding, computability) has a model: any constant encoding.
* The halting axiom's content is a many-one reduction from NON-halting into
  `hasSpectralGap`. That is the mirror image of CPW Theorem 1 (halting ⇒ gapped).
  It is checked here only for exact statement shape; its truth is undetermined.
* The private `finite_lattice_gap_decidable_axiom` is opened and checked against
  its statement.
-/

namespace S919.TargetsMeta

open PhysProof

/-- A concrete lattice description: local dimension 2, zero interaction. -/
def zeroDesc : LatticeHamiltonianDesc where
  localDim := 2
  localDim_ge := le_refl 2
  interactionData := List.replicate 16 (0, 0)
  interactionData_length := by simp

/-- The data axiom's type is inhabited (a constant function). -/
noncomputable def cpwEncodingModel : type_of% @cubitt_perez_wolf_encoding :=
  fun _ => zeroDesc

/-- The (encoding, computability) pair is jointly satisfiable: a constant
    function is computable. So `cubitt_perez_wolf_encoding_computable` is
    consistent with the data axiom alone; all of the triple's risk sits in the
    halting axiom. -/
theorem cpw_pair_model :
    ∃ f : Nat.Partrec.Code → LatticeHamiltonianDesc, Computable f :=
  ⟨fun _ => zeroDesc, Computable.const zeroDesc⟩

/-- Copy check for the halting axiom (statement shape). -/
example : type_of% @cubitt_perez_wolf_encoding_halting =
    ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap :=
  rfl

/-- What the halting axiom actually asserts: NON-halting reduces (many-one,
    computably) to `hasSpectralGap`. This is the mirror of CPW Theorem 1, which
    reduces HALTING to gappedness. -/
theorem cpw_axiom_is_coHalting_reduction :
    ∃ f : Nat.Partrec.Code → LatticeHamiltonianDesc, Computable f ∧
      ∀ c, ¬ (Nat.Partrec.Code.eval c 0).Dom ↔ (f c).hasSpectralGap :=
  ⟨cubitt_perez_wolf_encoding, cubitt_perez_wolf_encoding_computable, fun c => by
    rw [cubitt_perez_wolf_encoding_halting c, not_not]⟩

end S919.TargetsMeta

namespace PhysProof

open private finite_lattice_gap_decidable_axiom from PhysProof.Targets.SpectralGapUndecidability

/-- Copy check against the private axiom. -/
example (L : ℕ) (hL : 0 < L) :
    ComputablePred (fun desc : LatticeHamiltonianDesc => desc.finiteVolumeHasGap L) :=
  finite_lattice_gap_decidable_axiom L hL

#check @finite_lattice_gap_decidable_axiom

end PhysProof

/-- The public wrapper has the private axiom's statement. -/
example : type_of% @PhysProof.finite_lattice_gap_decidable =
    ∀ (L : ℕ), 0 < L → ComputablePred
      (fun desc : PhysProof.LatticeHamiltonianDesc => desc.finiteVolumeHasGap L) := rfl
#print axioms PhysProof.finite_lattice_gap_decidable

#print axioms S919.TargetsMeta.cpwEncodingModel
#print axioms S919.TargetsMeta.cpw_pair_model
#print axioms S919.TargetsMeta.cpw_axiom_is_coHalting_reduction
