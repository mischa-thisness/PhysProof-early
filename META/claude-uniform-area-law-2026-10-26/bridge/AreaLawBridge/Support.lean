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
  sorry

/-- An operator supported on `S` in PhysProof's sense lies in TNLean's algebra of
operators acting on `S`. -/
theorem supportedOperators_of_supportedOn {a : Operator L q} {S : Finset (Vertex L)}
    (h : SupportedOn a S) :
    a ∈ QuantumCircuit.supportedOperators q (S : Set (Vertex L)) := by
  sorry

/-- PhysProof's `opNorm` is the Euclidean operator norm used by TNLean. -/
theorem opNorm_eq_norm (a : Operator L q) : opNorm a = ‖a‖ := by
  sorry

end AreaLawBridge
