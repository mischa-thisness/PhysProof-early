/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import QuantumInfo.Finite.Entanglement
import PhysProof.Util.AssertPureKernel

/-!
# Pure marginals and crossed reductions

A pure marginal of an actual pure bipartite state forces its density matrix
to factor. The conclusion is an equality of density matrices, so it does not
choose a global phase for the underlying ket.

Regrouping a product on `(a × b) × (c × d)` into `(a × c) × (b × d)` and
tracing out either side gives the corresponding product of actual partial
traces. This matrix identity applies to arbitrary mixed input factors.
These are finite density identities; no grid-coordinate regrouping or
multi-pair cut entropy formula is asserted here.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators
namespace PhysProof.PureMarginal

variable {a b c d : Type*}
  [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
  [Fintype c] [DecidableEq c] [Fintype d] [DecidableEq d]

/-- A pure right-hand marginal decouples from the rest of a pure bipartite state. -/
theorem pure_eq_prod_of_traceLeft_pure (ψ : Ket (a × b)) (φ : Ket b)
    (h : (MState.pure ψ).traceLeft = MState.pure φ) :
    MState.pure ψ = (MState.pure ψ).traceRight.prod (MState.pure φ) := by
  obtain ⟨ξ, η, hψη⟩ := (MState.pure_separable_iff_IsProd ψ).mp
    ((MState.pure_separable_iff_traceLeft_pure ψ).mpr ⟨φ, h.symm⟩)
  rw [hψη, MState.pure_prod_pure, MState.traceLeft_prod_eq] at h
  rw [hψη, MState.pure_prod_pure, MState.traceRight_prod_eq, h]

/-- The analogous factorization when the left-hand marginal is pure. -/
theorem pure_eq_prod_of_traceRight_pure (ψ : Ket (a × b)) (φ : Ket a)
    (h : (MState.pure ψ).traceRight = MState.pure φ) :
    MState.pure ψ = (MState.pure φ).prod (MState.pure ψ).traceLeft := by
  let χ : Ket (b × a) :=
    ⟨fun p => ψ (p.2, p.1), by
      exact ((Equiv.prodComm b a).sum_comp (fun p => ‖ψ p‖ ^ 2)).trans ψ.normalized'⟩
  have hs : MState.pure χ = (MState.pure ψ).SWAP := rfl
  have hχ : (MState.pure χ).traceLeft = MState.pure φ := by
    rw [hs, MState.traceLeft_SWAP, h]
  have hf := pure_eq_prod_of_traceLeft_pure χ φ hχ
  apply MState.ext_m
  ext i j
  have he := congrArg (fun ρ : MState (b × a) => ρ.m (i.2, i.1) (j.2, j.1)) hf
  change (MState.pure ψ).m i j =
    (MState.pure ψ).traceLeft.m i.2 j.2 * (MState.pure φ).m i.1 j.1 at he
  change (MState.pure ψ).m i j =
    (MState.pure φ).m i.1 j.1 * (MState.pure ψ).traceLeft.m i.2 j.2
  exact he.trans (mul_comm _ _)

/-- Keep the first factor of each input after crossing the two tensor decompositions. -/
theorem traceRight_crossed_prod (ρ : MState (a × b)) (σ : MState (c × d)) :
    ((ρ.prod σ).relabel (Equiv.prodProdProdComm a b c d).symm).traceRight =
      ρ.traceRight.prod σ.traceRight := by
  apply MState.ext_m
  ext i j
  change (∑ z : b × d, ρ.m (i.1, z.1) (j.1, z.1) *
    σ.m (i.2, z.2) (j.2, z.2)) =
    (∑ x : b, ρ.m (i.1, x) (j.1, x)) * (∑ y : d, σ.m (i.2, y) (j.2, y))
  simp only [Fintype.sum_prod_type, Finset.sum_mul, Finset.mul_sum]
  exact Finset.sum_comm

/-- Keep the second factor of each input after the same crossed regrouping. -/
theorem traceLeft_crossed_prod (ρ : MState (a × b)) (σ : MState (c × d)) :
    ((ρ.prod σ).relabel (Equiv.prodProdProdComm a b c d).symm).traceLeft =
      ρ.traceLeft.prod σ.traceLeft := by
  apply MState.ext_m
  ext i j
  change (∑ z : a × c, ρ.m (z.1, i.1) (z.1, j.1) *
    σ.m (z.2, i.2) (z.2, j.2)) =
    (∑ x : a, ρ.m (x, i.1) (x, j.1)) * (∑ y : c, σ.m (y, i.2) (y, j.2))
  simp only [Fintype.sum_prod_type, Finset.sum_mul, Finset.mul_sum]
  exact Finset.sum_comm

-- Actual normalized product kets inhabit both pure-marginal hypotheses.
example (ξ : Ket a) (η : Ket b) :
    MState.pure (ξ.prod η) =
      (MState.pure (ξ.prod η)).traceRight.prod (MState.pure η) := by
  apply pure_eq_prod_of_traceLeft_pure
  rw [MState.pure_prod_pure, MState.traceLeft_prod_eq]

example (ξ : Ket a) (η : Ket b) :
    MState.pure (ξ.prod η) =
      (MState.pure ξ).prod (MState.pure (ξ.prod η)).traceLeft := by
  apply pure_eq_prod_of_traceRight_pure
  rw [MState.pure_prod_pure, MState.traceRight_prod_eq]

-- Two genuine Bell pairs give two independent uniform qubits on the crossed cut.
example :
    (((MState.pure (Ket.MES (Fin 2))).prod (MState.pure (Ket.MES (Fin 2)))).relabel
      (Equiv.prodProdProdComm (Fin 2) (Fin 2) (Fin 2) (Fin 2)).symm).traceRight =
      (MState.uniform : MState (Fin 2)).prod (MState.uniform : MState (Fin 2)) := by
  rw [traceRight_crossed_prod, traceRight_pure_MES]

-- Different dimensions and basis labels distinguish the two crossed marginals.
example :
    let ρ := MState.pure ((Ket.basis (0 : Fin 2)).prod (Ket.basis (1 : Fin 3)))
    let σ := MState.pure ((Ket.basis (2 : Fin 4)).prod (Ket.basis (0 : Fin 2)))
    let τ := (ρ.prod σ).relabel
      (Equiv.prodProdProdComm (Fin 2) (Fin 3) (Fin 4) (Fin 2)).symm
    τ.traceRight = (MState.pure (Ket.basis (0 : Fin 2))).prod
      (MState.pure (Ket.basis (2 : Fin 4))) ∧
    τ.traceLeft = (MState.pure (Ket.basis (1 : Fin 3))).prod
      (MState.pure (Ket.basis (0 : Fin 2))) := by
  dsimp only
  constructor
  · rw [traceRight_crossed_prod, MState.pure_prod_pure, MState.pure_prod_pure,
      MState.traceRight_prod_eq, MState.traceRight_prod_eq]
  · rw [traceLeft_crossed_prod, MState.pure_prod_pure, MState.pure_prod_pure,
      MState.traceLeft_prod_eq, MState.traceLeft_prod_eq]

-- A Bell marginal is mixed: purity is a real restriction in the factorization theorem.
example : ¬ ∃ φ : Ket (Fin 2),
    (MState.pure (Ket.MES (Fin 2))).traceRight = MState.pure φ := by
  rintro ⟨φ, h⟩
  have he := congrArg Sᵥₙ h
  rw [traceRight_pure_MES, MState.uniform, Sᵥₙ_ofClassical,
    Hₛ_uniform, Sᵥₙ_of_pure_zero] at he
  norm_num at he

#check pure_eq_prod_of_traceLeft_pure
#check pure_eq_prod_of_traceRight_pure
#check traceRight_crossed_prod
#check traceLeft_crossed_prod
assert_pure_kernel pure_eq_prod_of_traceLeft_pure
assert_pure_kernel pure_eq_prod_of_traceRight_pure
assert_pure_kernel traceRight_crossed_prod
assert_pure_kernel traceLeft_crossed_prod
#print axioms pure_eq_prod_of_traceLeft_pure
#print axioms pure_eq_prod_of_traceRight_pure
#print axioms traceRight_crossed_prod
#print axioms traceLeft_crossed_prod
end PhysProof.PureMarginal
