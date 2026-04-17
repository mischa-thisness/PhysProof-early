/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof
-/

import Mathlib.Analysis.InnerProductSpace.TensorProduct
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# Iterated tensor power with inner product structure

This file defines the iterated tensor product `h^{⊗n}` of an inner product
space `h` over `𝕜` with itself, equipped with the inner product structure
induced from `Mathlib.Analysis.InnerProductSpace.TensorProduct`.

The construction is by `Nat.rec` over a bundled `TensorWithIPS` structure
(type + NACG + IPS instances) to sidestep the typeclass-recursion issue
that arises when `IterTensor 𝕜 h n` is defined recursively but the
`TensorProduct h _` requires `Module 𝕜 _` on the recursive argument.

* `IterTensor 𝕜 h 0 := 𝕜` (the scalar field, inner product space over itself)
* `IterTensor 𝕜 h (n+1) := h ⊗[𝕜] IterTensor 𝕜 h n`

This complements `Mathlib.LinearAlgebra.PiTensorProduct` (which lacks IPS)
by providing a concrete `n`-fold tensor product with full Hilbert space
structure. The trade-off: less symmetric (left-associated) but more
algebraically tractable.

## Connection to Bosonic / Fermionic Fock spaces

The PhysProof FockSpace module needs `InnerProductSpace` on
`SymmetricPower` and `ExteriorPower`, which Mathlib v4.30 lacks. The
plan: build the symmetrization map `S : (Fin n → h) → IterTensor 𝕜 h n`
and show that `M_{ij} := bosonGramPerm h f_i f_j = (n!) ⟨S(f_i), S(f_j)⟩`,
giving PSD-ness of the meta-Gram matrix as a Gram matrix in
`IterTensor 𝕜 h n`. This unblocks `bosonSym_re_inner_nonneg` and
related theorems.

## References

* Reed & Simon Vol. II, Ch. X.7 (Fock space construction)
* Mathlib `Analysis.InnerProductSpace.TensorProduct` (binary case)
-/

namespace PhysProof

open scoped TensorProduct

universe u

/-- Bundle of a type with its `NormedAddCommGroup` and `InnerProductSpace`
    instances over `𝕜`. Used to thread typeclass instances through a
    recursive definition. -/
private structure TensorWithIPS (𝕜 : Type u) [RCLike 𝕜] : Type (u + 1) where
  carrier : Type u
  acg : NormedAddCommGroup carrier
  ips : letI := acg; InnerProductSpace 𝕜 carrier

/-- Recursive bundle: at level `n`, carries `IterTensor 𝕜 h n` and its
    `NormedAddCommGroup` + `InnerProductSpace` instances. -/
private noncomputable def iterTensorBundle (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ℕ → TensorWithIPS 𝕜
  | 0 => ⟨𝕜, inferInstance, inferInstance⟩
  | n + 1 =>
    let prev := iterTensorBundle 𝕜 h n
    letI : NormedAddCommGroup prev.carrier := prev.acg
    letI : InnerProductSpace 𝕜 prev.carrier := prev.ips
    ⟨h ⊗[𝕜] prev.carrier, inferInstance, inferInstance⟩

/-- The iterated `n`-fold tensor product `h^{⊗n}`, right-associated:
    `h^{⊗0} := 𝕜`, `h^{⊗(n+1)} := h ⊗[𝕜] h^{⊗n}`.

    Carries `NormedAddCommGroup` and `InnerProductSpace 𝕜` instances. -/
noncomputable def IterTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) : Type u :=
  (iterTensorBundle 𝕜 h n).carrier

/-! ### Instances -/

noncomputable instance instNormedAddCommGroup (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] (n : ℕ) :
    NormedAddCommGroup (IterTensor 𝕜 h n) :=
  (iterTensorBundle 𝕜 h n).acg

noncomputable instance instInnerProductSpace (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] (n : ℕ) :
    InnerProductSpace 𝕜 (IterTensor 𝕜 h n) :=
  (iterTensorBundle 𝕜 h n).ips

/-! ### Sanity checks -/

section Examples
variable (𝕜 : Type u) [RCLike 𝕜]
variable (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]

-- The 0-fold tensor is the scalar field itself.
example : IterTensor 𝕜 h 0 = 𝕜 := rfl

-- The 1-fold tensor is `h ⊗ 𝕜`.
example : IterTensor 𝕜 h 1 = (h ⊗[𝕜] 𝕜) := rfl

-- The 2-fold tensor is `h ⊗ (h ⊗ 𝕜)` (right-associated).
example : IterTensor 𝕜 h 2 = (h ⊗[𝕜] (h ⊗[𝕜] 𝕜)) := rfl

-- Inner product structure is available (noncomputable since IPS is noncomputable).
noncomputable example (n : ℕ) (x y : IterTensor 𝕜 h n) : 𝕜 := inner 𝕜 x y

end Examples

/-! ### Elementary tensor map

The map `elemTensor : (Fin n → h) → IterTensor 𝕜 h n` sending
`(f 0, f 1, ..., f (n-1))` to the elementary tensor
`f 0 ⊗ f 1 ⊗ ... ⊗ f (n-1) ⊗ 1`. Used to construct the symmetrization
map needed for the bosonic Fock space inner product positivity bridge. -/

/-- Elementary tensor: `elemTensor f = f 0 ⊗ f 1 ⊗ ... ⊗ f (n-1) ⊗ 1`.
    Recursively defined via the bundled `iterTensorBundle` to thread
    typeclass instances through the recursion. -/
noncomputable def elemTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ∀ (n : ℕ), (Fin n → h) → IterTensor 𝕜 h n
  | 0, _ => (1 : 𝕜)
  | n + 1, f =>
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    show h ⊗[𝕜] IterTensor 𝕜 h n from
    f 0 ⊗ₜ[𝕜] elemTensor 𝕜 h n (Fin.tail f)

/-- Inner product of elementary tensors equals the product of pointwise
    inner products: `⟨elemTensor f, elemTensor g⟩ = ∏_i ⟨f i, g i⟩`.

    This is the foundational identity that underpins the Gram-PSD argument
    for the bosonic Fock space inner product. -/
theorem inner_elemTensor_elemTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ∀ (n : ℕ) (f g : Fin n → h),
      inner 𝕜 (elemTensor 𝕜 h n f) (elemTensor 𝕜 h n g) =
        ∏ i : Fin n, inner 𝕜 (f i) (g i)
  | 0, f, g => by
    simp only [elemTensor, Fin.prod_univ_zero]
    -- Goal: inner 𝕜 (1 : 𝕜) (1 : 𝕜) = 1
    -- For RCLike with the standard inner product, inner 1 1 = star 1 * 1 = 1
    change inner 𝕜 (1 : 𝕜) (1 : 𝕜) = 1
    simp
  | n + 1, f, g => by
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    -- elemTensor (n+1) f = f 0 ⊗ₜ elemTensor n (Fin.tail f), and
    -- ⟨a ⊗ b, c ⊗ d⟩_{tensor} = ⟨a,c⟩ * ⟨b,d⟩.
    change inner 𝕜 (f 0 ⊗ₜ[𝕜] elemTensor 𝕜 h n (Fin.tail f))
        (g 0 ⊗ₜ[𝕜] elemTensor 𝕜 h n (Fin.tail g)) =
      ∏ i : Fin (n + 1), inner 𝕜 (f i) (g i)
    rw [TensorProduct.inner_tmul]
    rw [inner_elemTensor_elemTensor 𝕜 h n (Fin.tail f) (Fin.tail g)]
    -- Goal: ⟨f 0, g 0⟩ * ∏_{i : Fin n} ⟨(Fin.tail f) i, (Fin.tail g) i⟩
    --     = ∏_{i : Fin (n+1)} ⟨f i, g i⟩
    rw [Fin.prod_univ_succ]
    rfl

/-! ### Symmetrized tensor

The symmetrization map `S(f) := ∑_{σ ∈ Equiv.Perm (Fin n)} elemTensor (f ∘ σ)`
maps a tuple of vectors to its full symmetrization in `IterTensor`.

The key identity (`inner_symTensor_symTensor`) shows
  `⟨S(f), S(g)⟩_{IterTensor} = (n!) · ∑_{σ ∈ Equiv.Perm (Fin n)} ∏_i ⟨f i, g (σ i)⟩`

This is the bridge from the abstract `bosonGramPerm` (defined in
`FockSpace.lean` over ℂ) to a Gram matrix in the inner product
space `IterTensor`, giving PSD-ness of the meta-Gram matrix and
ultimately closing `bosonSym_re_inner_nonneg`. -/

/-- Symmetrized tensor: `symTensor f := ∑_{σ ∈ Equiv.Perm (Fin n)} elemTensor (f ∘ σ)`.
    Sums over all permutations of the input tuple. -/
noncomputable def symTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) : IterTensor 𝕜 h n :=
  ∑ σ : Equiv.Perm (Fin n), elemTensor 𝕜 h n (f ∘ σ)

/-- The symmetrized inner product equals `n!` times the Gram permanent:

    `⟨symTensor f, symTensor g⟩ = (n!) · ∑_{ρ ∈ Equiv.Perm (Fin n)} ∏_i ⟨f i, g (ρ i)⟩`

    This is the central identity: it shows that the abstract
    `bosonGramPerm` form is `(1/n!)` times a Gram-matrix entry in
    `IterTensor 𝕜 h n`, hence the meta-Gram matrix
    `M_{ij} := bosonGramPerm h f_i f_j` is positive semidefinite
    (it's a positive scalar multiple of a true Gram matrix in a
    Hilbert space). -/
theorem inner_symTensor_symTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f g : Fin n → h) :
    inner 𝕜 (symTensor 𝕜 h n f) (symTensor 𝕜 h n g) =
      (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ ρ : Equiv.Perm (Fin n), ∏ i : Fin n, inner 𝕜 (f i) (g (ρ i)) := by
  -- Unfold symTensor and distribute the inner product over the sums.
  unfold symTensor
  rw [sum_inner]
  -- LHS = ∑ σ, ⟨elemTensor (f ∘ σ), ∑ τ, elemTensor (g ∘ τ)⟩
  -- Distribute inner product over sum on the right:
  simp_rw [inner_sum, inner_elemTensor_elemTensor]
  -- LHS = ∑ σ, ∑ τ, ∏ i, ⟨(f ∘ σ) i, (g ∘ τ) i⟩
  --     = ∑ σ, ∑ τ, ∏ i, ⟨f (σ i), g (τ i)⟩
  -- Reindex: let ρ := τ * σ⁻¹ (so τ = ρ * σ).
  -- Then ∏ i, ⟨f (σ i), g (τ i)⟩ = ∏ i, ⟨f (σ i), g ((ρ * σ) i)⟩
  --                              = ∏ i, ⟨f (σ i), g (ρ (σ i))⟩
  -- Reindex j := σ i: ∏ j, ⟨f j, g (ρ j)⟩.
  have key : ∀ σ : Equiv.Perm (Fin n),
      (∑ τ : Equiv.Perm (Fin n), ∏ i : Fin n,
          inner 𝕜 (f ((σ : Fin n → Fin n) i)) (g ((τ : Fin n → Fin n) i))) =
      ∑ ρ : Equiv.Perm (Fin n), ∏ j : Fin n, inner 𝕜 (f j) (g (ρ j)) := by
    intro σ
    -- Substitute τ ↦ ρ * σ via Equiv.mulRight σ.
    rw [← Equiv.sum_comp (Equiv.mulRight σ)
          (g := fun τ => ∏ i, inner 𝕜 (f (σ i)) (g (τ i)))]
    refine Finset.sum_congr rfl fun ρ _ => ?_
    -- Goal after substitution: ∏ i, ⟨f(σ i), g((ρ*σ) i)⟩ = ∏ j, ⟨f j, g (ρ j)⟩
    -- (ρ * σ) i = ρ (σ i)
    change (∏ i, inner 𝕜 (f (σ i)) (g (((Equiv.mulRight σ) ρ : Fin n → Fin n) i))) =
      ∏ j : Fin n, inner 𝕜 (f j) (g (ρ j))
    simp only [Equiv.coe_mulRight, Equiv.Perm.mul_apply]
    -- ∏ i, ⟨f(σ i), g(ρ(σ i))⟩ — reindex via σ.
    exact Equiv.prod_comp σ (fun j => inner 𝕜 (f j) (g (ρ j)))
  -- Apply the key identity.
  simp_rw [Function.comp_apply, key]
  -- Now: LHS = ∑ σ, (∑ ρ, ∏ j, ⟨f j, g (ρ j)⟩) = card * (∑ ρ, ∏ j, ⟨f j, g (ρ j)⟩)
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

/-! ### Quadratic-form positivity (meta-Gram PSD)

The central consequence of `inner_symTensor_symTensor`: for any
finite collection `(f : Fin d → (Fin n → h))` and any coefficient
vector `c : Fin d → 𝕜`, the quadratic form

  `Q(c) := ∑_{i,j} (star c_i) c_j · (∑_ρ ∏_k ⟨(f i) k, (f j) (ρ k)⟩)`

has non-negative real part. The proof goes via
`Y := ∑ i, c i • symTensor (f i)`:
  `⟨Y, Y⟩ = (n!) · Q(c)` by `inner_symTensor_symTensor` plus
  sesquilinear expansion. Then `Re(⟨Y, Y⟩) ≥ 0` and `n! > 0` give
  `Re(Q(c)) ≥ 0`. -/

/-- The "meta-Gram permanent" quadratic form has non-negative real part,
    because it equals `(1/n!) · ‖∑_i c_i · symTensor (f i)‖²` (a true
    norm-squared in the inner product space `IterTensor`). -/
theorem bosonGramPerm_quadForm_re_nonneg (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {d n : ℕ} (f : Fin d → Fin n → h) (c : Fin d → 𝕜) :
    0 ≤ RCLike.re
      ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
  -- Set Y := ∑ i, c i • symTensor (f i). Then ⟨Y, Y⟩ ≥ 0 in Re.
  set Y : IterTensor 𝕜 h n := ∑ i, (c i) • symTensor 𝕜 h n (f i) with hY_def
  have hYY : 0 ≤ RCLike.re (inner 𝕜 Y Y) := inner_self_nonneg
  -- Show: ⟨Y, Y⟩ equals the target expression. Then result follows.
  have hYY_eq :
      inner 𝕜 Y Y =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
    -- Expand via sum_inner / inner_sum + sesquilinearity.
    show inner 𝕜 (∑ i, (c i) • symTensor 𝕜 h n (f i))
        (∑ j, (c j) • symTensor 𝕜 h n (f j)) = _
    rw [sum_inner]
    -- LHS: ∑ i, ⟨c i • symT (f i), ∑ j, c j • symT (f j)⟩
    have step : ∀ i : Fin d,
        inner 𝕜 ((c i) • symTensor 𝕜 h n (f i))
            (∑ j, (c j) • symTensor 𝕜 h n (f j)) =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ j : Fin d, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
      intro i
      rw [inner_sum]
      have step2 : ∀ j : Fin d,
          inner 𝕜 ((c i) • symTensor 𝕜 h n (f i)) ((c j) • symTensor 𝕜 h n (f j)) =
          (star (c i) * c j) *
            ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
              ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n,
                inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
        intro j
        rw [inner_smul_left, inner_smul_right]
        rw [inner_symTensor_symTensor]
        -- (starRingEnd 𝕜) (c i) = star (c i)
        simp only [starRingEnd_apply]
        ring
      simp_rw [step2]
      -- Goal: ∑ j, (star (c i) * c j) * (N * Σ_ρ ...) = N * ∑ j, (star (c i) * c j) * Σ_ρ ...
      -- Rewrite each summand as N * ((star (c i) * c j) * Σ_ρ ...) so Finset.mul_sum applies.
      have heq : ∀ j : Fin d,
          (star (c i) * c j) *
            ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
              ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) =
          (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
            ((star (c i) * c j) *
              ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) :=
        fun j => by ring
      simp_rw [heq]
      rw [← Finset.mul_sum]
    simp_rw [step]
    -- ∑ i, N * (∑ j, ...) = N * ∑ i, ∑ j, ...
    rw [← Finset.mul_sum]
  -- Now use 0 ≤ Re(⟨Y, Y⟩) = Re(target_inner) since they're equal.
  rw [hYY_eq] at hYY
  exact hYY

/-- Specialization to a single tuple `f : Fin n → h`: the real part of
    `∑_ρ ∏_k ⟨f k, f (ρ k)⟩` is non-negative. This is the generic
    version of `bosonGramPerm_self_re_nonneg` (which lives in
    `FockSpace.lean` over `ℂ` specifically). -/
theorem gramPerm_self_re_nonneg (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {n : ℕ} (f : Fin n → h) :
    0 ≤ RCLike.re (∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 (f k) (f (ρ k))) := by
  -- Apply bosonGramPerm_quadForm_re_nonneg with d = 1, c = (fun _ => 1), f' = (fun _ => f)
  have h_quad := bosonGramPerm_quadForm_re_nonneg 𝕜 h
    (d := 1) (n := n) (fun _ => f) (fun _ => (1 : 𝕜))
  -- The sum collapses: d = 1 means the Fin 1 sums are single terms.
  -- star 1 * 1 = 1, so the meta-sum reduces to just the single permanent.
  simp only [Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton,
    star_one, one_mul, mul_one] at h_quad
  -- Now h_quad : 0 ≤ Re((card) * Σ_ρ ∏_k inner (f k) (f (ρ k)))
  -- Need: 0 ≤ Re(Σ_ρ ∏_k inner (f k) (f (ρ k)))
  -- Use that (card) > 0 and Re(card * z) = card * Re(z).
  set N : ℕ := Fintype.card (Equiv.Perm (Fin n))
  set S : 𝕜 := ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 (f k) (f (ρ k))
  have hN_pos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast Fintype.card_pos
  have hN_re : RCLike.re ((N : 𝕜) * S) = (N : ℝ) * RCLike.re S := by
    simp [RCLike.mul_re, RCLike.natCast_im]
  rw [hN_re] at h_quad
  exact nonneg_of_mul_nonneg_right h_quad hN_pos

/-- Meta-Gram quadratic form positivity WITHOUT the `(n!)` factor.
    For any finite collection `(f : Fin d → (Fin n → h))` and coefficients
    `(c : Fin d → 𝕜)`, the quadratic form `Σ_{i,j} (star c_i) c_j ·
    (Σ_ρ ∏_k ⟨(f i) k, (f j) (ρ k)⟩)` has non-negative real part.

    This is `bosonGramPerm_quadForm_re_nonneg` with the `(n!)` factor
    divided out. It's the form directly applicable to closing
    `bosonSym_re_inner_nonneg`. -/
theorem gramPerm_quadForm_re_nonneg (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {d n : ℕ} (f : Fin d → Fin n → h) (c : Fin d → 𝕜) :
    0 ≤ RCLike.re
      (∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
        ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
  have h_quad := bosonGramPerm_quadForm_re_nonneg 𝕜 h f c
  set N : ℕ := Fintype.card (Equiv.Perm (Fin n))
  set S : 𝕜 := ∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
    ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))
  have hN_pos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast Fintype.card_pos
  have hN_re : RCLike.re ((N : 𝕜) * S) = (N : ℝ) * RCLike.re S := by
    simp [RCLike.mul_re, RCLike.natCast_im]
  rw [hN_re] at h_quad
  exact nonneg_of_mul_nonneg_right h_quad hN_pos

/-! ### Antisymmetrized tensor (fermion sector)

The antisymmetrization map `antiTensor f := ∑_σ (Equiv.Perm.sign σ) • elemTensor (f ∘ σ)`
maps a tuple to its antisymmetrization in `IterTensor`. Used for the
fermionic Fock space PSD argument: the determinant of the Gram matrix
arises as the inner product of antisymmetrized vectors. -/

/-- Antisymmetrized tensor: `antiTensor f := ∑_σ Perm.sign σ • elemTensor (f ∘ σ)`.
    Sums over all permutations of the input tuple, weighted by sign in `𝕜`. -/
noncomputable def antiTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) : IterTensor 𝕜 h n :=
  ∑ σ : Equiv.Perm (Fin n),
    (((Equiv.Perm.sign σ : ℤ) : 𝕜)) • elemTensor 𝕜 h n (f ∘ σ)

/-- The antisymmetrized inner product equals `(n!)` times the determinant
    of the Gram matrix:

    `⟨antiTensor f, antiTensor g⟩ = (n!) · ∑_ρ sign(ρ) · ∏_k ⟨f k, g (ρ k)⟩`

    Note that `star (sign σ : 𝕜) = (sign σ : 𝕜)` since the sign is
    `±1 : ℤ` cast to `𝕜`. The reindexing `τ = ρ * σ` then gives
    `sign(σ) · sign(τ) = sign(σ)² · sign(ρ) = sign(ρ)`. -/
theorem inner_antiTensor_antiTensor (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f g : Fin n → h) :
    inner 𝕜 (antiTensor 𝕜 h n f) (antiTensor 𝕜 h n g) =
      (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
          ∏ i : Fin n, inner 𝕜 (f i) (g (ρ i)) := by
  unfold antiTensor
  rw [sum_inner]
  simp_rw [inner_sum, inner_smul_left, inner_smul_right, inner_elemTensor_elemTensor]
  -- LHS: ∑ σ, ∑ τ, star(sign σ : 𝕜) * (sign τ : 𝕜) * ∏_i ⟨f (σ i), g (τ i)⟩
  -- star((sign σ : ℤ) : 𝕜) = ((sign σ : ℤ) : 𝕜) since sign is ±1 (real-valued via Int).
  -- So: LHS = ∑ σ, ∑ τ, (sign σ : 𝕜) * (sign τ : 𝕜) * ∏_i ⟨f (σ i), g (τ i)⟩
  have hstar : ∀ σ : Equiv.Perm (Fin n),
      (starRingEnd 𝕜) (((Equiv.Perm.sign σ : ℤ) : 𝕜)) = ((Equiv.Perm.sign σ : ℤ) : 𝕜) := by
    intro σ
    rw [starRingEnd_apply]
    rw [show ((Equiv.Perm.sign σ : ℤ) : 𝕜) = ((Equiv.Perm.sign σ : ℤ) : ℝ) • (1 : 𝕜) from by
      simp [Int.cast_smul_eq_zsmul, zsmul_eq_mul, mul_one]]
    rw [star_smul]
    simp [star_one]
  simp_rw [hstar]
  -- Reindex: let ρ := τ * σ⁻¹ (so τ = ρ * σ).
  -- (sign σ) * (sign (ρ * σ)) * ∏_i ⟨f (σ i), g ((ρ * σ) i)⟩
  -- = (sign σ) * (sign ρ * sign σ) * ∏_i ⟨f (σ i), g (ρ (σ i))⟩
  -- = (sign σ)² * (sign ρ) * ∏_j ⟨f j, g (ρ j)⟩  (sign² = 1)
  -- = (sign ρ) * ∏_j ⟨f j, g (ρ j)⟩
  have key : ∀ σ : Equiv.Perm (Fin n),
      (∑ τ : Equiv.Perm (Fin n), ((Equiv.Perm.sign σ : ℤ) : 𝕜) *
          (((Equiv.Perm.sign τ : ℤ) : 𝕜) * ∏ i,
            inner 𝕜 (f ((σ : Fin n → Fin n) i)) (g ((τ : Fin n → Fin n) i)))) =
      ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
        ∏ j, inner 𝕜 (f j) (g (ρ j)) := by
    intro σ
    rw [← Equiv.sum_comp (Equiv.mulRight σ)
          (g := fun τ => ((Equiv.Perm.sign σ : ℤ) : 𝕜) *
            (((Equiv.Perm.sign τ : ℤ) : 𝕜) * ∏ i,
              inner 𝕜 (f (σ i)) (g (τ i))))]
    refine Finset.sum_congr rfl fun ρ _ => ?_
    -- Goal: (sign σ) * (sign (mulRight σ ρ) * ∏_i ⟨f(σ i), g((mulRight σ ρ) i)⟩)
    --     = (sign ρ) * ∏_j ⟨f j, g (ρ j)⟩
    change ((Equiv.Perm.sign σ : ℤ) : 𝕜) *
        (((Equiv.Perm.sign (((Equiv.mulRight σ) ρ) : Equiv.Perm (Fin n)) : ℤ) : 𝕜) *
          ∏ i, inner 𝕜 (f (σ i)) (g (((Equiv.mulRight σ) ρ : Fin n → Fin n) i))) =
      ((Equiv.Perm.sign ρ : ℤ) : 𝕜) * ∏ j, inner 𝕜 (f j) (g (ρ j))
    simp only [Equiv.coe_mulRight, Equiv.Perm.mul_apply, Equiv.Perm.sign_mul]
    -- (sign σ) * ((sign ρ * sign σ) * ∏_i ⟨f(σ i), g(ρ(σ i))⟩) = (sign ρ) * ∏_j ⟨f j, g(ρ j)⟩
    -- Reindex the product on LHS: ∏_i ⟨f(σ i), g(ρ(σ i))⟩ = ∏_j ⟨f j, g(ρ j)⟩
    rw [show (∏ i, inner 𝕜 (f (σ i)) (g (ρ (σ i)))) =
        ∏ j, inner 𝕜 (f j) (g (ρ j)) from
        Equiv.prod_comp σ (fun j => inner 𝕜 (f j) (g (ρ j)))]
    -- Goal: (sign σ : 𝕜) * ((sign ρ * sign σ : ℤ) : 𝕜) * P = (sign ρ : 𝕜) * P
    -- where P = ∏ j, inner ...
    -- (sign σ : ℤ) * (sign ρ * sign σ : ℤ) = sign ρ * sign σ² = sign ρ (since sign² = 1)
    set P : 𝕜 := ∏ j, inner 𝕜 (f j) (g (ρ j))
    have hsq : ∀ s : ℤˣ, ((s : ℤ) : 𝕜) * ((s : ℤ) : 𝕜) = 1 := by
      intro s
      rcases Int.units_eq_one_or s with h1 | hm1
      · rw [h1]; simp
      · rw [hm1]; simp
    push_cast
    have := hsq (Equiv.Perm.sign σ)
    push_cast at this
    ring_nf
    linear_combination ((Equiv.Perm.sign ρ : ℤ) : 𝕜) * P * this
  simp_rw [Function.comp_apply, key]
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

/-- Fermion meta-Gram quadratic form has non-negative real part: for any
    finite collection `(f : Fin d → (Fin n → h))` and `(c : Fin d → 𝕜)`:

    `0 ≤ Re ((n!) · Σ_{i,j} (star c_i) c_j · Σ_ρ sign(ρ) · ∏_k ⟨(f i) k, (f j) (ρ k)⟩)`

    The quantity inside is `(n!)` times the fermion Gram quadratic form
    using `det(Gram(f_i, f_j))`. This is the fermionic analog of
    `bosonGramPerm_quadForm_re_nonneg`. -/
theorem fermionGramDet_quadForm_re_nonneg (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {d n : ℕ} (f : Fin d → Fin n → h) (c : Fin d → 𝕜) :
    0 ≤ RCLike.re
      ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
            ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
  -- Set Y := ∑ i, c i • antiTensor (f i). Then ⟨Y, Y⟩ ≥ 0 in Re.
  set Y : IterTensor 𝕜 h n := ∑ i, (c i) • antiTensor 𝕜 h n (f i) with hY_def
  have hYY : 0 ≤ RCLike.re (inner 𝕜 Y Y) := inner_self_nonneg
  -- Show: ⟨Y, Y⟩ equals the target expression.
  have hYY_eq :
      inner 𝕜 Y Y =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
            ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
    show inner 𝕜 (∑ i, (c i) • antiTensor 𝕜 h n (f i))
        (∑ j, (c j) • antiTensor 𝕜 h n (f j)) = _
    rw [sum_inner]
    have step : ∀ i : Fin d,
        inner 𝕜 ((c i) • antiTensor 𝕜 h n (f i))
            (∑ j, (c j) • antiTensor 𝕜 h n (f j)) =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ j : Fin d, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
            ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
      intro i
      rw [inner_sum]
      have step2 : ∀ j : Fin d,
          inner 𝕜 ((c i) • antiTensor 𝕜 h n (f i)) ((c j) • antiTensor 𝕜 h n (f j)) =
          (star (c i) * c j) *
            ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
              ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
                ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
        intro j
        rw [inner_smul_left, inner_smul_right]
        rw [inner_antiTensor_antiTensor]
        simp only [starRingEnd_apply]
        ring
      simp_rw [step2]
      have heq : ∀ j : Fin d,
          (star (c i) * c j) *
            ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
              ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
                ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) =
          (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
            ((star (c i) * c j) *
              ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
                ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) :=
        fun j => by ring
      simp_rw [heq]
      rw [← Finset.mul_sum]
    simp_rw [step]
    rw [← Finset.mul_sum]
  rw [hYY_eq] at hYY
  exact hYY

/-- Fermion meta-Gram quadratic form WITHOUT the `(n!)` factor.
    For any finite collection `(f : Fin d → (Fin n → h))` and coefficients
    `(c : Fin d → 𝕜)`:

    `0 ≤ Re (Σ_{i,j} (star c_i) c_j · Σ_ρ sign(ρ) · ∏_k ⟨(f i) k, (f j) (ρ k)⟩)` -/
theorem fermionGramDet_quadForm_re_nonneg' (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {d n : ℕ} (f : Fin d → Fin n → h) (c : Fin d → 𝕜) :
    0 ≤ RCLike.re
      (∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
        ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
          ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
  have h_quad := fermionGramDet_quadForm_re_nonneg 𝕜 h f c
  set N : ℕ := Fintype.card (Equiv.Perm (Fin n))
  set S : 𝕜 := ∑ i : Fin d, ∑ j : Fin d, (star (c i) * c j) *
    ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
      ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))
  have hN_pos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast Fintype.card_pos
  have hN_re : RCLike.re ((N : 𝕜) * S) = (N : ℝ) * RCLike.re S := by
    simp [RCLike.mul_re, RCLike.natCast_im]
  rw [hN_re] at h_quad
  exact nonneg_of_mul_nonneg_right h_quad hN_pos

/-- Fermion single-tuple positivity (generic 𝕜): the determinant-form
    `Σ_ρ sign(ρ) · ∏_k ⟨f k, f (ρ k)⟩` has non-negative real part.
    Equivalent to `det(Gram(f, f)) ≥ 0` for the Gram matrix of `f`. -/
theorem gramDet_self_re_nonneg (𝕜 : Type u) [RCLike 𝕜]
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {n : ℕ} (f : Fin n → h) :
    0 ≤ RCLike.re (∑ ρ : Equiv.Perm (Fin n),
      ((Equiv.Perm.sign ρ : ℤ) : 𝕜) * ∏ k : Fin n, inner 𝕜 (f k) (f (ρ k))) := by
  have h_quad := fermionGramDet_quadForm_re_nonneg' 𝕜 h
    (d := 1) (n := n) (fun _ => f) (fun _ => (1 : 𝕜))
  simp only [Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton,
    star_one, one_mul, mul_one] at h_quad
  exact h_quad

end PhysProof
