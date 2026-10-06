import PhysProof.Physics.QFT.FreeField.FockSpace

set_option autoImplicit false

/-!
Drop-in-shaped replacement for `private axiom bosonGramPerm_cons_laplace`
(PhysProof/Physics/QFT/FreeField/FockSpace.lean:784): same namespace (`PhysProof`),
same `universe u`, no extra `open`, only `open TensorProduct` as in the host file.
-/

open TensorProduct

universe u

namespace PhysProof

open private bosonGramPerm bosonGramPerm_cons_laplace from PhysProof.Physics.QFT.FreeField.FockSpace

/-- First-row Laplace expansion of the unsigned permutation sum `∑ σ, ∏ i, A i (σ i)`
    (Mathlib's `Matrix.det_succ_column_zero` route, without the sign). -/
private theorem permSum_cons_laplace_s919 {R : Type*} [CommSemiring R] {n : ℕ}
    (A : Fin (n + 1) → Fin (n + 1) → R) :
    ∑ σ : Equiv.Perm (Fin (n + 1)), ∏ i, A i (σ i) =
      ∑ j : Fin (n + 1), A 0 j *
        ∑ τ : Equiv.Perm (Fin n), ∏ i : Fin n, A i.succ (j.succAbove (τ i)) := by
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
      (fun τ : Equiv.Perm (Fin n) =>
        A 0 j'.succ * ∏ i : Fin n, A i.succ (j'.succ.succAbove (τ i)))

/-- Laplace (first-row) expansion of the bosonic Gram permanent: proved. -/
private theorem bosonGramPerm_cons_laplace_dropin (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h) :
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k (j.succAbove i)) := by
  unfold bosonGramPerm
  rw [permSum_cons_laplace_s919
    (fun i j => @inner ℂ h _ ((Fin.cons f g : Fin (n + 1) → h) i) (k j))]
  simp only [Fin.cons_zero, Fin.cons_succ]

#print axioms bosonGramPerm_cons_laplace_dropin

example : type_of% @bosonGramPerm_cons_laplace := @bosonGramPerm_cons_laplace_dropin
example : type_of% @bosonGramPerm_cons_laplace_dropin := @bosonGramPerm_cons_laplace

-- Sanity instances: n = 0 and n = 2 specialisations elaborate.
example (f : ℂ) (k : Fin 1 → ℂ) :
    bosonGramPerm ℂ (Fin.cons f Fin.elim0) k =
      ∑ j : Fin 1, @inner ℂ ℂ _ f (k j) * bosonGramPerm ℂ Fin.elim0 (fun i => k (j.succAbove i)) :=
  bosonGramPerm_cons_laplace_dropin ℂ f Fin.elim0 k
example (f : ℂ) (g : Fin 2 → ℂ) (k : Fin 3 → ℂ) :
    bosonGramPerm ℂ (Fin.cons f g) k =
      ∑ j : Fin 3, @inner ℂ ℂ _ f (k j) * bosonGramPerm ℂ g (fun i => k (j.succAbove i)) :=
  bosonGramPerm_cons_laplace_dropin ℂ f g k

end PhysProof
