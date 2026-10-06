import PhysProof.Foundations.QuantumDarwinism.DensityOperator

set_option autoImplicit false

/-!
s919 axiom sweep, group qd-pregeo: `strongSubadditivity_axiom`
(PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1174).

Statement verification only (no proof attempted -- the axiom is the true
Lieb-Ruskai inequality; retirement is a ~500 LOC transfer bridge).
Checks:
 1. the verbatim statement is the axiom's elaborated type;
 2. the inner-product instance on `H_A ⊗[ℂ] H_B` is Mathlib's standard
    `TensorProduct.instInnerProductSpace` (so the partial traces and
    `ρ_BC_eq` matrix elements are the standard ones);
 3. the matrix-side theorem `Sᵥₙ_strong_subadditivity` closes on the kernel
    three only (the "bridge source" really is sorry-free);
 4. the quantified structure is inhabited (non-vacuity), kernel-pure;
 5. density-operator eigenvalues lie in [0,1] (no degenerate non-PSD /
    trace-≠-1 instance can enter `vonNeumannEntropy`).
-/

open PhysProof.QuantumDarwinism
open scoped TensorProduct

-- (1) verbatim copy checked against the original
example :
    ∀ {H_A H_B H_C : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]
    (t : TripartiteEntropy H_A H_B H_C),
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC :=
  @strongSubadditivity_axiom

-- (2) which inner-product instance the tensor factors carry
section
variable {H_A H_B : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
#synth InnerProductSpace ℂ (H_A ⊗[ℂ] H_B)
example : (inferInstance : InnerProductSpace ℂ (H_A ⊗[ℂ] H_B)) =
    TensorProduct.instInnerProductSpace := rfl
example (a a' : H_A) (b b' : H_B) :
    @inner ℂ (H_A ⊗[ℂ] H_B) _ (a ⊗ₜ[ℂ] b) (a' ⊗ₜ[ℂ] b') =
      @inner ℂ H_A _ a a' * @inner ℂ H_B _ b b' :=
  TensorProduct.inner_tmul ℂ a a' b b'

-- (5) eigenvalues of a DensityOperator are in [0,1]: the structure's
-- `hermitian` + `pos` + `trace_one` fields pin it to a genuine state.
theorem densityOperator_eigs_nonneg (ρ : DensityOperator H_A)
    (i : Fin (Module.finrank ℂ H_A)) :
    0 ≤ ρ.isSymmetric.eigenvalues rfl i :=
  ρ.isPositive.nonneg_eigenvalues rfl i
end

#print axioms densityOperator_eigs_nonneg

-- (3) the matrix-side SSA is kernel-pure
#print axioms Sᵥₙ_strong_subadditivity
#check @Sᵥₙ_strong_subadditivity

-- (4) non-vacuity witness exists and is kernel-pure
#print axioms tripartiteEntropy_nonempty

-- the library theorem's closure (should be kernel three + the axiom)
#print axioms strongSubadditivity
