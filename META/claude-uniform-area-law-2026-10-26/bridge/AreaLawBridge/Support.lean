/-
Support and norm conventions: PhysProof's `SupportedOn` / `opNorm` against
TNLean's `QuantumCircuit.supportedOperators` / Euclidean operator norm.
-/
import PhysProofMirror.GridState
import TNLean.Circuit.SiteEmbedding
import TNLean.Circuit.LocalCircuit

open scoped Matrix.Norms.L2Operator

namespace AreaLawBridge

open PhysProof.GridQuantumState

variable {L q : ℕ}

/-- PhysProof's local lift is TNLean's site embedding along the region inclusion. -/
theorem liftLocal_eq_embedOp (S : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q S) (RegionConfiguration q S) ℂ) :
    liftLocal S a = QuantumCircuit.embedOp (fun v : {v : Vertex L // v ∈ S} => v.val) a := by
  classical
  have hagree : ∀ x y : Configuration L q, (∀ v, v ∉ S → x v = y v) ↔
      QuantumCircuit.AgreeOff (fun v : {v : Vertex L // v ∈ S} => v.val) x y := by
    intro x y
    constructor
    · intro hxy i hi
      exact hxy i fun hiS => hi ⟨i, hiS⟩ rfl
    · intro hxy v hv
      exact hxy v fun j hj => hv (hj ▸ j.property)
  ext x y
  rw [QuantumCircuit.embedOp_apply]
  unfold liftLocal
  split_ifs with h1 h2 h2
  · rfl
  · exact absurd ((hagree x y).mp h1) h2
  · exact absurd ((hagree x y).mpr h2) h1
  · rfl

/-- An operator supported on `S` in PhysProof's sense lies in TNLean's algebra of
operators acting on `S`. -/
theorem supportedOperators_of_supportedOn {a : Operator L q} {S : Finset (Vertex L)}
    (h : SupportedOn a S) :
    a ∈ QuantumCircuit.supportedOperators q (S : Set (Vertex L)) := by
  obtain ⟨aS, rfl⟩ := h
  rw [liftLocal_eq_embedOp]
  have hmem := QuantumCircuit.embedOp_mem_supportedOperators (d := q)
    (e := fun v : {v : Vertex L // v ∈ S} => v.val) Subtype.val_injective aS
  have hrange : Set.range (fun v : {v : Vertex L // v ∈ S} => v.val) = (S : Set (Vertex L)) := by
    ext v
    simp
  rwa [hrange] at hmem

/-- PhysProof's `opNorm` is the Euclidean operator norm used by TNLean. -/
theorem opNorm_eq_norm (a : Operator L q) : opNorm a = ‖a‖ :=
  (Matrix.cstar_norm_def a).symm

end AreaLawBridge
