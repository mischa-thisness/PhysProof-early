import PhysProof.Foundations.QuantumDarwinism.DensityOperator
set_option autoImplicit false
open Lean Meta

partial def binders : Expr → List Name
  | .forallE n _ b _ => n :: binders b
  | _ => []

#eval show MetaM Unit from do
  let ci ← getConstInfo `PhysProof.QuantumDarwinism.strongSubadditivity_axiom
  IO.println s!"REAL-MODULE kind axiom? {ci matches .axiomInfo _}"
  IO.println s!"REAL-MODULE binders: {binders ci.type}"

#print axioms PhysProof.QuantumDarwinism.strongSubadditivity

-- the patched statement text (identical to the original), closed by the ORIGINAL axiom
namespace PhysProof.QuantumDarwinism
example
    {H_A H_B H_C : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]
    (t : TripartiteEntropy H_A H_B H_C) :
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC :=
  strongSubadditivity_axiom t
end PhysProof.QuantumDarwinism
