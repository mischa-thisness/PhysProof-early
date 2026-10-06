import PhysProof.Physics.QFT.FreeField.FockSpace

set_option autoImplicit false

/-!
s919 axiom sweep, group fock-boson-laplace.

Target: `PhysProof.bosonGramPerm_cons_laplace` (private axiom,
PhysProof/Physics/QFT/FreeField/FockSpace.lean:784). We prove the exact
statement without the axiom, via a generic first-row Laplace expansion of the
unsigned permutation sum, adapted from Mathlib's `Matrix.det_succ_column_zero`
(decomposeFin + cycleRange), with the sign removed.
-/

open Equiv

universe u

namespace S919FockBosonLaplace

/-- First-row Laplace expansion of the unsigned permutation sum
`∑ σ, ∏ i, A i (σ i)` (the permanent of `Aᵀ`, i.e. of `A`). -/
theorem permSum_laplace_row_zero {R : Type*} [CommSemiring R] {n : ℕ}
    (A : Fin (n + 1) → Fin (n + 1) → R) :
    ∑ σ : Perm (Fin (n + 1)), ∏ i, A i (σ i) =
      ∑ j : Fin (n + 1), A 0 j *
        ∑ τ : Perm (Fin n), ∏ i : Fin n, A i.succ (j.succAbove (τ i)) := by
  rw [Finset.univ_perm_fin_succ, Finset.sum_map, ← Finset.univ_product_univ,
    Finset.sum_product]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [Equiv.toEmbedding_apply, Fin.prod_univ_succ,
    Equiv.Perm.decomposeFin_symm_apply_zero, Equiv.Perm.decomposeFin_symm_apply_succ,
    Finset.mul_sum]
  rcases Fin.eq_zero_or_eq_succ j with rfl | ⟨j', rfl⟩
  · simp
  · simp only [← Fin.succAbove_cycleRange]
    exact Equiv.sum_comp (Equiv.mulLeft (Fin.cycleRange j'))
      (fun τ : Perm (Fin n) => A 0 j'.succ * ∏ i : Fin n, A i.succ (j'.succ.succAbove (τ i)))

#print axioms permSum_laplace_row_zero

end S919FockBosonLaplace

namespace PhysProof

open private bosonGramPerm bosonGramPerm_cons_laplace from PhysProof.Physics.QFT.FreeField.FockSpace

/-- The exact statement of the private axiom `bosonGramPerm_cons_laplace`, proved. -/
theorem bosonGramPerm_cons_laplace_s919 (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h) :
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k (j.succAbove i)) := by
  unfold bosonGramPerm
  rw [S919FockBosonLaplace.permSum_laplace_row_zero
    (fun i j => @inner ℂ h _ ((Fin.cons f g : Fin (n + 1) → h) i) (k j))]
  simp only [Fin.cons_zero, Fin.cons_succ]

#print axioms bosonGramPerm_cons_laplace_s919

#check @bosonGramPerm_cons_laplace
#check @bosonGramPerm_cons_laplace_s919

/-- Exact-statement check: our theorem inhabits the axiom's elaborated type. -/
example : type_of% @bosonGramPerm_cons_laplace := @bosonGramPerm_cons_laplace_s919

/-- And conversely: the axiom inhabits our theorem's type (the two types agree). -/
example : type_of% @bosonGramPerm_cons_laplace_s919 := @bosonGramPerm_cons_laplace

end PhysProof
