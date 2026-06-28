/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof
-/

/- @dashboard
id: iterated_tensor
label: Iterated Tensor Power (IPS)
phase: 0
difficulty: medium
blocks: mathlib_debt, fock
blockedBy: ulift_inner_product
desc: n-fold iterated tensor product h^(⊗n) of an inner product space with itself, equipped with the induced InnerProductSpace structure via `Nat.rec` over a bundled TensorWithIPS carrier.
relevance: Plugs a concrete Mathlib gap. Mathlib has PiTensorProduct but no InnerProductSpace instance; TensorProduct.InnerProductSpace only bi-tensors at a time. This recursive construction is the upstream prerequisite for the Fock space symmetric/exterior powers.
ref: Reed & Simon Vol. II, Ch. X.7
links:
  - Attal Joye 2007: Approximation via toy Fock space - the vacuum-adapted viewpoint | https://arxiv.org/abs/math/0703632 | paper
integrity: 100
findings: 0
contagion: 0
---
# Iterated Tensor Power with Inner Product

Recursive n-fold tensor product h^(⊗n) built from `TensorProduct` with IPS
structure propagated by `Nat.rec` over a bundled carrier. The workaround
for Mathlib's missing `InnerProductSpace (⊗[𝕜]^n h)` instance.
-/

/- NARRATIVE
This file plugs one of the two concrete Mathlib gaps tracked in
`Axioms/MathLibDebt.lean`: the absence of an `InnerProductSpace` instance on
the iterated tensor power of a Hilbert space. Mathlib provides
`PiTensorProduct` but without an IPS instance, and the binary `TensorProduct`
has one but only at a time. The construction here builds the n-fold tensor
product via `Nat.rec` over a bundled `TensorWithIPS` carrier that packages
the underlying type, the normed additive commutative group, and the IPS
instance into a single structural object; recursion then propagates all
three levels simultaneously, sidestepping the typeclass-recursion issue that
arises when `IterTensor 𝕜 h n` is defined recursively but each step requires
`Module 𝕜` on the partially-constructed argument. The construction is less
symmetric than a symmetric `n`-fold tensor product (it's left-associated,
`h ⊗ (h ⊗ (h ⊗ ...))`), but it has a full Hilbert-space structure, which is
what Fock space needs. This module is the upstream prerequisite for
`PermanentPosSemidef` and the boson sector inner-product proofs in
`FockSpace.lean`.
-/

/- PLAIN
Think of an overlap-ruler that measures how much two objects coincide. This file stacks n copies of a space into one combined object and keeps that ruler working on the whole stack. Then it blends together every reordering of the stack — one even blend for particles that crowd together (bosons), an alternating-sign blend for particles that refuse to share (fermions) — and proves the blended object's overlap with itself is never negative, exactly like a real length squared. That guaranteed non-negativity is the positivity the multi-particle **Fock space** of quantum field theory needs.
confidence: 70
breaks: The comb/ruler picture omits that the positivity is actually carried by Gram permanent/determinant identities (and the n! factor), and the boson/fermion 'crowd vs refuse' labels are borrowed QFT intuition, not physics this file proves.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="9" width="15" height="7" stroke="var(--text2)"/>
  <rect x="6" y="18" width="15" height="7" stroke="var(--text2)"/>
  <rect x="6" y="27" width="15" height="7" stroke="var(--text2)"/>
  <path d="M5 11 C 0 16, 0 28, 5 33" stroke="var(--text2)"/>
  <polyline points="2 29 5 33 9 31" stroke="var(--text2)"/>
  <line x1="22" y1="20" x2="33" y2="20" stroke="var(--text2)"/>
  <polyline points="35 14 40 7 45 14 50 7 55 14 60 7 65 14" stroke="var(--green)" stroke-width="2"/>
  <polyline points="35 28 40 22 45 34 50 22 55 34 60 22 65 28" stroke="var(--green)" stroke-width="2"/>
  <line x1="12" y1="68" x2="70" y2="68" stroke="var(--text2)"/>
  <line x1="16" y1="64" x2="16" y2="72" stroke="var(--text2)"/>
  <rect x="16" y="52" width="15" height="16" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="16" cy="68" r="2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics II: Fourier Analysis, Self-Adjointness, Academic Press (1975)
  url: https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness
  "Ch. X.7: iterated tensor product inner product on Fock spaces"

TEXTBOOK: Folland, A Course in Abstract Harmonic Analysis, 2nd ed., CRC (2016)
  url: https://doi.org/10.1201/b19172
  doi: 10.1201/b19172
  cited_by: 1800
  "§7.3: Hilbert tensor products and their induced inner products"

PAPER: Lean Mathlib, Analysis.InnerProductSpace.TensorProduct (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/TensorProduct.html
  "Binary TensorProduct IPS — the base case of this construction"
-/

import Mathlib.Analysis.InnerProductSpace.TensorProduct
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.LinearAlgebra.Multilinear.Curry
import Mathlib.LinearAlgebra.PiTensorProduct
import Mathlib.LinearAlgebra.ExteriorPower.Basic
import Mathlib.LinearAlgebra.ExteriorPower.Pairing
import PhysProof.Mathlib.ULiftInnerProduct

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

universe u_𝕜 u_h

/-- Bundle of a type with its `NormedAddCommGroup` and `InnerProductSpace`
    instances over `𝕜`. Used to thread typeclass instances through a
    recursive definition. Carrier lives at `max u_𝕜 u_h` so that both
    `ULift.{u_h} 𝕜` (base case) and `h ⊗[𝕜] prev` (inductive step)
    fit the same type slot. -/
private structure TensorWithIPS (𝕜 : Type u_𝕜) [RCLike 𝕜] :
    Type (max u_𝕜 u_h + 1) where
  carrier : Type (max u_𝕜 u_h)
  acg : NormedAddCommGroup carrier
  ips : letI := acg; InnerProductSpace 𝕜 carrier

/-- Recursive bundle: at level `n`, carries `IterTensor 𝕜 h n` and its
    `NormedAddCommGroup` + `InnerProductSpace` instances. -/
private noncomputable def iterTensorBundle (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ℕ → TensorWithIPS.{u_𝕜, u_h} 𝕜
  | 0 => ⟨ULift.{u_h} 𝕜, inferInstance, inferInstance⟩
  | n + 1 =>
    let prev := iterTensorBundle 𝕜 h n
    letI : NormedAddCommGroup prev.carrier := prev.acg
    letI : InnerProductSpace 𝕜 prev.carrier := prev.ips
    ⟨h ⊗[𝕜] prev.carrier, inferInstance, inferInstance⟩

/-- The iterated `n`-fold tensor product `h^{⊗n}`, right-associated:
    `h^{⊗0} := 𝕜`, `h^{⊗(n+1)} := h ⊗[𝕜] h^{⊗n}`.

    Carries `NormedAddCommGroup` and `InnerProductSpace 𝕜` instances. -/
noncomputable def IterTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) : Type (max u_𝕜 u_h) :=
  (iterTensorBundle 𝕜 h n).carrier

/-! ### Instances -/

noncomputable instance instNormedAddCommGroup (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] (n : ℕ) :
    NormedAddCommGroup (IterTensor 𝕜 h n) :=
  (iterTensorBundle 𝕜 h n).acg

noncomputable instance instInnerProductSpace (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] (n : ℕ) :
    InnerProductSpace 𝕜 (IterTensor 𝕜 h n) :=
  (iterTensorBundle 𝕜 h n).ips

/-! ### Sanity checks -/

section Examples
variable (𝕜 : Type u_𝕜) [RCLike 𝕜]
variable (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]

-- The 0-fold tensor is `ULift.{u_h} 𝕜` (scalar field lifted to max universe).
example : IterTensor 𝕜 h 0 = ULift.{u_h} 𝕜 := rfl

-- The 1-fold tensor is `h ⊗ ULift.{u_h} 𝕜`.
example : IterTensor 𝕜 h 1 = (h ⊗[𝕜] ULift.{u_h} 𝕜) := rfl

-- The 2-fold tensor is `h ⊗ (h ⊗ ULift 𝕜)` (right-associated).
example : IterTensor 𝕜 h 2 = (h ⊗[𝕜] (h ⊗[𝕜] ULift.{u_h} 𝕜)) := rfl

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
noncomputable def elemTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ∀ (n : ℕ), (Fin n → h) → IterTensor 𝕜 h n
  | 0, _ => (ULift.up (1 : 𝕜) : ULift.{u_h} 𝕜)
  | n + 1, f =>
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    show h ⊗[𝕜] IterTensor 𝕜 h n from
    f 0 ⊗ₜ[𝕜] elemTensor 𝕜 h n (Fin.tail f)

/-- Inner product of elementary tensors equals the product of pointwise
    inner products: `⟨elemTensor f, elemTensor g⟩ = ∏_i ⟨f i, g i⟩`.

    This is the foundational identity that underpins the Gram-PSD argument
    for the bosonic Fock space inner product. -/
theorem inner_elemTensor_elemTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ∀ (n : ℕ) (f g : Fin n → h),
      inner 𝕜 (elemTensor 𝕜 h n f) (elemTensor 𝕜 h n g) =
        ∏ i : Fin n, inner 𝕜 (f i) (g i)
  | 0, f, g => by
    simp only [elemTensor, Fin.prod_univ_zero]
    -- Goal: inner 𝕜 (ULift.up 1 : ULift.{u_h} 𝕜) (ULift.up 1 : ULift.{u_h} 𝕜) = 1.
    -- Via ULift.inner_def: = inner 𝕜 (1 : 𝕜) (1 : 𝕜) = 1.
    change inner 𝕜 (ULift.up (1 : 𝕜) : ULift.{u_h} 𝕜)
      (ULift.up (1 : 𝕜) : ULift.{u_h} 𝕜) = 1
    rw [ULift.inner_up]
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
noncomputable def symTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
theorem inner_symTensor_symTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
theorem bosonGramPerm_quadForm_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
    change inner 𝕜 (∑ i, (c i) • symTensor 𝕜 h n (f i))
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
theorem gramPerm_self_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
theorem gramPerm_quadForm_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
noncomputable def antiTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) : IterTensor 𝕜 h n :=
  ∑ σ : Equiv.Perm (Fin n),
    (((Equiv.Perm.sign σ : ℤ) : 𝕜)) • elemTensor 𝕜 h n (f ∘ σ)

/-- The antisymmetrized inner product equals `(n!)` times the determinant
    of the Gram matrix:

    `⟨antiTensor f, antiTensor g⟩ = (n!) · ∑_ρ sign(ρ) · ∏_k ⟨f k, g (ρ k)⟩`

    Note that `star (sign σ : 𝕜) = (sign σ : 𝕜)` since the sign is
    `±1 : ℤ` cast to `𝕜`. The reindexing `τ = ρ * σ` then gives
    `sign(σ) · sign(τ) = sign(σ)² · sign(ρ) = sign(ρ)`. -/
theorem inner_antiTensor_antiTensor (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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

/-- **Alternating property of `antiTensor`.**

    If `f i = f j` for two distinct indices `i ≠ j`, then
    `antiTensor 𝕜 h n f = 0`.

    This is the fundamental alternating-multilinear property of the
    antisymmetrized tensor. It is the piece that is needed to upgrade
    `antiMap : ⨂[𝕜] Fin n, h →ₗ[𝕜] IterTensor 𝕜 h n` to an
    alternating-linear map on `⋀[𝕜]^n h` via the universal property of
    the exterior power (`exteriorPower.alternatingMapLinearEquiv`).

    **Proof idea (involution `σ ↦ swap i j * σ`).** Pair the permutation
    `σ` with `τ · σ` where `τ = Equiv.swap i j`. Then
    `sign(τ · σ) = -sign(σ)` (since `sign(τ) = -1`), while
    `f ∘ (τ · σ) = f ∘ σ` (because `f i = f j`, so applying the swap `τ`
    after `σ` does not change the composed function by
    `Equiv.apply_swap_eq_self`). Thus the two summands cancel. -/
theorem antiTensor_eq_zero_of_eq (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) {i j : Fin n} (hf : f i = f j) (hij : i ≠ j) :
    antiTensor 𝕜 h n f = 0 := by
  -- Unfold antiTensor to the sum.
  unfold antiTensor
  -- Apply Finset.sum_involution with g σ = swap i j * σ.
  refine Finset.sum_involution (fun σ (_ : σ ∈ Finset.univ) => Equiv.swap i j * σ)
    (fun σ _ => ?pair_sum)
    (fun σ _ _ => ?not_fixed)
    (fun σ _ => Finset.mem_univ _)
    (fun σ _ => ?involutive)
  case pair_sum =>
    -- Goal: (sign σ : 𝕜) • elemTensor(f ∘ σ)
    --     + (sign (swap i j * σ) : 𝕜) • elemTensor(f ∘ (swap i j * σ)) = 0.
    -- First: f ∘ (swap i j * σ) = f ∘ σ (pointwise, via apply_swap_eq_self).
    have hfunc : (f ∘ ((Equiv.swap i j * σ : Equiv.Perm (Fin n)) : Fin n → Fin n))
        = f ∘ (σ : Fin n → Fin n) := by
      funext k
      change f (Equiv.swap i j (σ k)) = f (σ k)
      exact Equiv.apply_swap_eq_self hf (σ k)
    -- sign (swap i j * σ) = -sign σ.
    have hsign : ((Equiv.Perm.sign ((Equiv.swap i j) * σ) : ℤ) : 𝕜) =
        -((Equiv.Perm.sign σ : ℤ) : 𝕜) := by
      rw [Equiv.Perm.sign_mul, Equiv.Perm.sign_swap hij]
      push_cast
      ring
    rw [hfunc, hsign]
    -- Goal: (sign σ) • v + (-sign σ) • v = 0 for v = elemTensor (f ∘ σ).
    rw [neg_smul]
    exact add_neg_cancel _
  case not_fixed =>
    -- Goal: swap i j * σ ≠ σ.  We use swap_mul_eq_iff: swap i j * σ = σ ↔ i = j,
    -- combined with hij : i ≠ j.
    intro heq
    exact hij (Equiv.swap_mul_eq_iff.mp heq)
  case involutive =>
    -- swap i j * (swap i j * σ) = σ.
    exact Equiv.swap_mul_involutive i j σ

/-- Fermion meta-Gram quadratic form has non-negative real part: for any
    finite collection `(f : Fin d → (Fin n → h))` and `(c : Fin d → 𝕜)`:

    `0 ≤ Re ((n!) · Σ_{i,j} (star c_i) c_j · Σ_ρ sign(ρ) · ∏_k ⟨(f i) k, (f j) (ρ k)⟩)`

    The quantity inside is `(n!)` times the fermion Gram quadratic form
    using `det(Gram(f_i, f_j))`. This is the fermionic analog of
    `bosonGramPerm_quadForm_re_nonneg`. -/
theorem fermionGramDet_quadForm_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
    change inner 𝕜 (∑ i, (c i) • antiTensor 𝕜 h n (f i))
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
theorem fermionGramDet_quadForm_re_nonneg' (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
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
theorem gramDet_self_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {n : ℕ} (f : Fin n → h) :
    0 ≤ RCLike.re (∑ ρ : Equiv.Perm (Fin n),
      ((Equiv.Perm.sign ρ : ℤ) : 𝕜) * ∏ k : Fin n, inner 𝕜 (f k) (f (ρ k))) := by
  have h_quad := fermionGramDet_quadForm_re_nonneg' 𝕜 h
    (d := 1) (n := n) (fun _ => f) (fun _ => (1 : 𝕜))
  simp only [Finset.univ_unique, Fin.default_eq_zero, Finset.sum_singleton,
    star_one, one_mul, mul_one] at h_quad
  exact h_quad

/-! ### Fintype-indexed version of the meta-Gram positivity (session 232)

The `d : ℕ`, `Fin d`-indexed versions above become unwieldy at call sites
where the index set is more natural as an arbitrary `Fintype`. The proof is
literally the same (replace `Fin d` by `α : Type*` with `Fintype α`). -/

/-- Fintype-generalized boson meta-Gram quadratic form positivity.
    Index set `α` is any `Fintype`. -/
theorem bosonGramPerm_quadForm_fintype_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {α : Type*} [Fintype α] {n : ℕ} (f : α → Fin n → h) (c : α → 𝕜) :
    0 ≤ RCLike.re
      ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : α, ∑ j : α, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
  set Y : IterTensor 𝕜 h n := ∑ i, (c i) • symTensor 𝕜 h n (f i) with hY_def
  have hYY : 0 ≤ RCLike.re (inner 𝕜 Y Y) := inner_self_nonneg
  have hYY_eq :
      inner 𝕜 Y Y =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : α, ∑ j : α, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
    change inner 𝕜 (∑ i, (c i) • symTensor 𝕜 h n (f i))
        (∑ j, (c j) • symTensor 𝕜 h n (f j)) = _
    rw [sum_inner]
    have step : ∀ i : α,
        inner 𝕜 ((c i) • symTensor 𝕜 h n (f i))
            (∑ j, (c j) • symTensor 𝕜 h n (f j)) =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ j : α, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
      intro i
      rw [inner_sum]
      have step2 : ∀ j : α,
          inner 𝕜 ((c i) • symTensor 𝕜 h n (f i)) ((c j) • symTensor 𝕜 h n (f j)) =
          (star (c i) * c j) *
            ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
              ∑ ρ : Equiv.Perm (Fin n), ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
        intro j
        rw [inner_smul_left, inner_smul_right, inner_symTensor_symTensor]
        simp only [starRingEnd_apply]; ring
      simp_rw [step2]
      have heq : ∀ j : α,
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
    rw [← Finset.mul_sum]
  rw [hYY_eq] at hYY
  exact hYY

/-- Fintype-generalized fermion meta-Gram quadratic form positivity. -/
theorem fermionGramDet_quadForm_fintype_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    {α : Type*} [Fintype α] {n : ℕ} (f : α → Fin n → h) (c : α → 𝕜) :
    0 ≤ RCLike.re
      ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : α, ∑ j : α, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
            ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
  set Y : IterTensor 𝕜 h n := ∑ i, (c i) • antiTensor 𝕜 h n (f i) with hY_def
  have hYY : 0 ≤ RCLike.re (inner 𝕜 Y Y) := inner_self_nonneg
  have hYY_eq :
      inner 𝕜 Y Y =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ i : α, ∑ j : α, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
            ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
    change inner 𝕜 (∑ i, (c i) • antiTensor 𝕜 h n (f i))
        (∑ j, (c j) • antiTensor 𝕜 h n (f j)) = _
    rw [sum_inner]
    have step : ∀ i : α,
        inner 𝕜 ((c i) • antiTensor 𝕜 h n (f i))
            (∑ j, (c j) • antiTensor 𝕜 h n (f j)) =
        (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ j : α, (star (c i) * c j) *
          ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
            ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k)) := by
      intro i
      rw [inner_sum]
      have step2 : ∀ j : α,
          inner 𝕜 ((c i) • antiTensor 𝕜 h n (f i)) ((c j) • antiTensor 𝕜 h n (f j)) =
          (star (c i) * c j) *
            ((Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
              ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
                ∏ k : Fin n, inner 𝕜 ((f i) k) ((f j) (ρ k))) := by
        intro j
        rw [inner_smul_left, inner_smul_right, inner_antiTensor_antiTensor]
        simp only [starRingEnd_apply]; ring
      simp_rw [step2]
      have heq : ∀ j : α,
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

/-! ### Status: bridge to PiTensorProduct (sessions 222–225)

The bridge to close `bosonSym_re_inner_nonneg` and
`fermionSectorCore.re_inner_nonneg` is built up across sessions 222–225:

✅ **Step 1** — `elemTensorMulti : MultilinearMap 𝕜 ... (IterTensor 𝕜 h n)`
   `elemTensor` packaged as a multilinear map (built via
   `LinearMap.uncurryLeft` and `MultilinearMap.constOfIsEmpty`).

✅ **Step 2** — `elemMap : (⨂[𝕜] Fin n, h) →ₗ[𝕜] IterTensor 𝕜 h n`
   defined as `PiTensorProduct.lift elemTensorMulti`. Computes
   `elemTensor f` on pure tensors (`elemMap_tprod`).

✅ **Step 3** — `symMap`, `antiMap` analogs with `_tprod` identities.

⏳ **Step 4** — Bilinear bridge: prove
   `conjGramOnPiTensor_left h (mk' a) b = (1/n!) · ⟨symMap_ℂ a, symMap_ℂ b⟩`
   for all `a, b ∈ ⨂[ℂ] Fin n, h`. This requires double induction
   on `(a, b)` using `PiTensorProduct.induction_on'`. On the generator
   pair `(tprodCoeff c f, tprodCoeff d g)`, both sides reduce to
   `star(c) * d * bosonGramPerm h f g`, so the base case is `rfl`-like.
   The bilinear extension uses the sesquilinear expansion lemmas
   from this session (`inner_symMap_self_add` etc.).

⏳ **Step 5** — `bosonSym_re_inner_nonneg` follows from step 4 + `inner_self_nonneg` + `n! > 0`.

The fermion analog uses `antiTensorMulti`, `antiMap`, the det formula
(`Σ_ρ sign(ρ) ∏_k ...`) — all infrastructure is in place.

**Remaining effort estimate:** ~80-150 lines for step 4 in a
FockSpace.lean change that imports `PhysProof.Mathlib.IteratedTensor`,
plus ~20 lines each for steps 5 (boson) and the fermion analog.
This is bounded engineering, not new mathematics.
-/

/-! ### Convenience corollaries (RCLike inner product properties) -/

/-- `‖symTensor f‖² ≥ 0` — trivial corollary, but useful as a unit-test
    that the IPS instance on `IterTensor` actually works. -/
theorem norm_sq_symTensor_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    0 ≤ ‖symTensor 𝕜 h n f‖ ^ 2 :=
  sq_nonneg _

/-- `‖antiTensor f‖² ≥ 0` — the fermion analog. -/
theorem norm_sq_antiTensor_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    0 ≤ ‖antiTensor 𝕜 h n f‖ ^ 2 :=
  sq_nonneg _

/-- The symmetric tensor inner product is sesquilinear (left-conjugate-linear,
    right-linear), inherited from the IPS structure on `IterTensor`. -/
theorem inner_symTensor_smul_left (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (c : 𝕜) (f g : Fin n → h) :
    inner 𝕜 (c • symTensor 𝕜 h n f) (symTensor 𝕜 h n g) =
      starRingEnd 𝕜 c * inner 𝕜 (symTensor 𝕜 h n f) (symTensor 𝕜 h n g) :=
  inner_smul_left _ _ _

theorem inner_symTensor_smul_right (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (c : 𝕜) (f g : Fin n → h) :
    inner 𝕜 (symTensor 𝕜 h n f) (c • symTensor 𝕜 h n g) =
      c * inner 𝕜 (symTensor 𝕜 h n f) (symTensor 𝕜 h n g) :=
  inner_smul_right _ _ _

/-- Re inner product of symTensor with itself is non-negative. -/
theorem inner_symTensor_self_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    0 ≤ RCLike.re (inner 𝕜 (symTensor 𝕜 h n f) (symTensor 𝕜 h n f)) :=
  inner_self_nonneg

/-- Re inner product of antiTensor with itself is non-negative. -/
theorem inner_antiTensor_self_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    0 ≤ RCLike.re (inner 𝕜 (antiTensor 𝕜 h n f) (antiTensor 𝕜 h n f)) :=
  inner_self_nonneg

/-! ### Multilinear lift of `elemTensor` (foundation for PiTensorProduct bridge)

Define `elemTensor` as a `MultilinearMap`. This is the prerequisite for
lifting to a `LinearMap` via `PiTensorProduct.lift`, which would close
`bosonSym_re_inner_nonneg` via the symmetrization bridge. -/

/-- `elemTensor` packaged as a `MultilinearMap`. Built recursively via
    `LinearMap.uncurryLeft`: the n-variable map is the uncurry of a
    linear map (in the first variable) into the (n-1)-variable map. -/
noncomputable def elemTensorMulti (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ∀ n : ℕ, MultilinearMap 𝕜 (fun _ : Fin n => h) (IterTensor 𝕜 h n)
  | 0 => MultilinearMap.constOfIsEmpty 𝕜 _ (ULift.up (1 : 𝕜) : ULift.{u_h} 𝕜)
  | n + 1 =>
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    LinearMap.uncurryLeft
      { toFun := fun (a : h) =>
          (TensorProduct.mk 𝕜 h (IterTensor 𝕜 h n) a).compMultilinearMap
            (elemTensorMulti 𝕜 h n)
        map_add' := fun a b => by
          ext g
          change (a + b) ⊗ₜ[𝕜] (elemTensorMulti 𝕜 h n) g =
            a ⊗ₜ[𝕜] (elemTensorMulti 𝕜 h n) g + b ⊗ₜ[𝕜] (elemTensorMulti 𝕜 h n) g
          rw [TensorProduct.add_tmul]
        map_smul' := fun c a => by
          ext g
          change (c • a) ⊗ₜ[𝕜] (elemTensorMulti 𝕜 h n) g =
            c • (a ⊗ₜ[𝕜] (elemTensorMulti 𝕜 h n) g)
          rw [TensorProduct.smul_tmul'] }

/-! ### Linear lift to `PiTensorProduct` -/

/-- The canonical linear map `⨂[𝕜] (Fin n), h →ₗ[𝕜] IterTensor 𝕜 h n`
    from the n-fold PiTensorProduct to the iterated binary tensor power.
    Defined as `PiTensorProduct.lift` applied to `elemTensorMulti`. -/
noncomputable def elemMap (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    (⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] IterTensor 𝕜 h n :=
  PiTensorProduct.lift (elemTensorMulti 𝕜 h n)

/-- Symmetric multilinear map: `(f) ↦ ∑_σ elemTensor (f ∘ σ)`. -/
noncomputable def symTensorMulti (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) : MultilinearMap 𝕜 (fun _ : Fin n => h) (IterTensor 𝕜 h n) :=
  ∑ σ : Equiv.Perm (Fin n), (elemTensorMulti 𝕜 h n).domDomCongr σ

/-- The symmetric linear map: `⨂[𝕜] (Fin n), h →ₗ[𝕜] IterTensor 𝕜 h n`
    obtained by lifting `symTensorMulti`. -/
noncomputable def symMap (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    (⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] IterTensor 𝕜 h n :=
  PiTensorProduct.lift (symTensorMulti 𝕜 h n)

/-- Antisymmetric multilinear map: `(f) ↦ ∑_σ sign(σ) • elemTensor (f ∘ σ)`. -/
noncomputable def antiTensorMulti (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) : MultilinearMap 𝕜 (fun _ : Fin n => h) (IterTensor 𝕜 h n) :=
  ∑ σ : Equiv.Perm (Fin n),
    ((Equiv.Perm.sign σ : ℤ) : 𝕜) • (elemTensorMulti 𝕜 h n).domDomCongr σ

/-- The antisymmetric linear map. -/
noncomputable def antiMap (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    (⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] IterTensor 𝕜 h n :=
  PiTensorProduct.lift (antiTensorMulti 𝕜 h n)

/-! ### Equality of `elemTensorMulti` and `elemTensor`

The MultilinearMap `elemTensorMulti` agrees with the direct
`elemTensor` function on all inputs. Proved by induction on n. -/

/-- `elemTensorMulti` equals `elemTensor` as a function. -/
theorem elemTensorMulti_apply (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h] :
    ∀ (n : ℕ) (f : Fin n → h),
      elemTensorMulti 𝕜 h n f = elemTensor 𝕜 h n f
  | 0, _ => by
    -- Both reduce to (1 : 𝕜)
    rfl
  | n + 1, f => by
    -- elemTensorMulti (n+1) f = LinearMap.uncurryLeft (...) f = (...) (f 0) (Fin.tail f)
    --     = (TensorProduct.mk 𝕜 h _ (f 0)).compMultilinearMap (elemTensorMulti n) (Fin.tail f)
    --     = (f 0) ⊗ₜ (elemTensorMulti n (Fin.tail f))
    --     = (f 0) ⊗ₜ (elemTensor n (Fin.tail f))   (by IH)
    --     = elemTensor (n+1) f                      (by definition)
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    have ih := elemTensorMulti_apply 𝕜 h n (Fin.tail f)
    change f 0 ⊗ₜ[𝕜] (elemTensorMulti 𝕜 h n) (Fin.tail f) =
        f 0 ⊗ₜ[𝕜] elemTensor 𝕜 h n (Fin.tail f)
    rw [ih]

/-- `elemMap` on a pure tensor `tprod f` gives `elemTensor f`. -/
@[simp]
theorem elemMap_tprod (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    elemMap 𝕜 h n (PiTensorProduct.tprod 𝕜 f) = elemTensor 𝕜 h n f := by
  unfold elemMap
  rw [PiTensorProduct.lift.tprod, elemTensorMulti_apply]

/-- `symMap` on a pure tensor `tprod f` gives `symTensor f`. -/
@[simp]
theorem symMap_tprod (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    symMap 𝕜 h n (PiTensorProduct.tprod 𝕜 f) = symTensor 𝕜 h n f := by
  unfold symMap
  rw [PiTensorProduct.lift.tprod]
  -- Goal: symTensorMulti f = symTensor f
  -- symTensorMulti = ∑_σ elemTensorMulti.domDomCongr σ
  -- (∑_σ ...) f = ∑_σ (... f) = ∑_σ elemTensorMulti (f ∘ σ) = ∑_σ elemTensor (f ∘ σ) = symTensor f
  unfold symTensorMulti symTensor
  -- LHS: (∑ σ, (elemTensorMulti).domDomCongr σ) f
  -- RHS: ∑ σ, elemTensor 𝕜 h n (f ∘ σ)
  rw [MultilinearMap.sum_apply]
  refine Finset.sum_congr rfl fun σ _ => ?_
  -- (elemTensorMulti).domDomCongr σ f = elemTensorMulti (f ∘ σ) = elemTensor (f ∘ σ)
  rw [MultilinearMap.domDomCongr_apply, elemTensorMulti_apply]
  rfl

/-- `antiMap` on a pure tensor `tprod f` gives `antiTensor f`. -/
@[simp]
theorem antiMap_tprod (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    antiMap 𝕜 h n (PiTensorProduct.tprod 𝕜 f) = antiTensor 𝕜 h n f := by
  unfold antiMap
  rw [PiTensorProduct.lift.tprod]
  unfold antiTensorMulti antiTensor
  rw [MultilinearMap.sum_apply]
  refine Finset.sum_congr rfl fun σ _ => ?_
  rw [MultilinearMap.smul_apply, MultilinearMap.domDomCongr_apply, elemTensorMulti_apply]
  rfl

/-! ### Inner products on the linear lifts -/

/-- `⟨symMap (tprod f), symMap (tprod g)⟩ = (n!) · Σ_ρ ∏_k ⟨f k, g (ρ k)⟩`.
    Combines `symMap_tprod` with `inner_symTensor_symTensor`. -/
theorem inner_symMap_tprod (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f g : Fin n → h) :
    inner 𝕜 (symMap 𝕜 h n (PiTensorProduct.tprod 𝕜 f))
        (symMap 𝕜 h n (PiTensorProduct.tprod 𝕜 g)) =
      (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ ρ : Equiv.Perm (Fin n), ∏ i : Fin n, inner 𝕜 (f i) (g (ρ i)) := by
  rw [symMap_tprod, symMap_tprod, inner_symTensor_symTensor]

/-- `⟨antiMap (tprod f), antiMap (tprod g)⟩ = (n!) · Σ_ρ sign(ρ) · ∏_k ⟨f k, g (ρ k)⟩`. -/
theorem inner_antiMap_tprod (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f g : Fin n → h) :
    inner 𝕜 (antiMap 𝕜 h n (PiTensorProduct.tprod 𝕜 f))
        (antiMap 𝕜 h n (PiTensorProduct.tprod 𝕜 g)) =
      (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        ∑ ρ : Equiv.Perm (Fin n), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
          ∏ i : Fin n, inner 𝕜 (f i) (g (ρ i)) := by
  rw [antiMap_tprod, antiMap_tprod, inner_antiTensor_antiTensor]

/-- `0 ≤ Re ⟨symMap a, symMap a⟩` for any `a` in the PiTensorProduct. -/
theorem inner_symMap_self_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (a : ⨂[𝕜] (_ : Fin n), h) :
    0 ≤ RCLike.re (inner 𝕜 (symMap 𝕜 h n a) (symMap 𝕜 h n a)) :=
  inner_self_nonneg

/-- `0 ≤ Re ⟨antiMap a, antiMap a⟩` for any `a` in the PiTensorProduct. -/
theorem inner_antiMap_self_re_nonneg (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (a : ⨂[𝕜] (_ : Fin n), h) :
    0 ≤ RCLike.re (inner 𝕜 (antiMap 𝕜 h n a) (antiMap 𝕜 h n a)) :=
  inner_self_nonneg

/-! ### Standard properties via LinearMap structure -/

/-- `symMap` of zero is zero (linearity). -/
@[simp]
theorem symMap_zero (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    symMap 𝕜 h n 0 = 0 :=
  map_zero _

/-- `symMap` is additive (linearity). -/
@[simp]
theorem symMap_add (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (a b : ⨂[𝕜] (_ : Fin n), h) :
    symMap 𝕜 h n (a + b) = symMap 𝕜 h n a + symMap 𝕜 h n b :=
  map_add _ _ _

/-- `symMap` commutes with scalar multiplication (linearity). -/
@[simp]
theorem symMap_smul (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (c : 𝕜) (a : ⨂[𝕜] (_ : Fin n), h) :
    symMap 𝕜 h n (c • a) = c • symMap 𝕜 h n a :=
  map_smul _ _ _

/-- `antiMap` of zero is zero. -/
@[simp]
theorem antiMap_zero (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    antiMap 𝕜 h n 0 = 0 :=
  map_zero _

/-- `antiMap` is additive. -/
@[simp]
theorem antiMap_add (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (a b : ⨂[𝕜] (_ : Fin n), h) :
    antiMap 𝕜 h n (a + b) = antiMap 𝕜 h n a + antiMap 𝕜 h n b :=
  map_add _ _ _

/-- `antiMap` commutes with scalar multiplication. -/
@[simp]
theorem antiMap_smul (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (c : 𝕜) (a : ⨂[𝕜] (_ : Fin n), h) :
    antiMap 𝕜 h n (c • a) = c • antiMap 𝕜 h n a :=
  map_smul _ _ _

/-! ### Sesquilinear inner product on the LinearMap images -/

/-- Sesquilinear expansion of `inner (symMap (a + b)) (symMap (a + b))`
    via `map_add` on `symMap` and the inner product sesquilinearity. -/
theorem inner_symMap_self_add (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (a b : ⨂[𝕜] (_ : Fin n), h) :
    inner 𝕜 (symMap 𝕜 h n (a + b)) (symMap 𝕜 h n (a + b)) =
      inner 𝕜 (symMap 𝕜 h n a) (symMap 𝕜 h n a) +
      inner 𝕜 (symMap 𝕜 h n a) (symMap 𝕜 h n b) +
      inner 𝕜 (symMap 𝕜 h n b) (symMap 𝕜 h n a) +
      inner 𝕜 (symMap 𝕜 h n b) (symMap 𝕜 h n b) := by
  rw [symMap_add, inner_add_left, inner_add_right, inner_add_right]
  ring

/-- Sesquilinear expansion of `inner (symMap (c • a)) (symMap (c • a))`. -/
theorem inner_symMap_self_smul (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (c : 𝕜) (a : ⨂[𝕜] (_ : Fin n), h) :
    inner 𝕜 (symMap 𝕜 h n (c • a)) (symMap 𝕜 h n (c • a)) =
      (star c * c) * inner 𝕜 (symMap 𝕜 h n a) (symMap 𝕜 h n a) := by
  rw [symMap_smul, inner_smul_left, inner_smul_right]
  simp only [starRingEnd_apply]
  ring

/-- Antisymmetric analog of `inner_symMap_self_add`. -/
theorem inner_antiMap_self_add (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (a b : ⨂[𝕜] (_ : Fin n), h) :
    inner 𝕜 (antiMap 𝕜 h n (a + b)) (antiMap 𝕜 h n (a + b)) =
      inner 𝕜 (antiMap 𝕜 h n a) (antiMap 𝕜 h n a) +
      inner 𝕜 (antiMap 𝕜 h n a) (antiMap 𝕜 h n b) +
      inner 𝕜 (antiMap 𝕜 h n b) (antiMap 𝕜 h n a) +
      inner 𝕜 (antiMap 𝕜 h n b) (antiMap 𝕜 h n b) := by
  rw [antiMap_add, inner_add_left, inner_add_right, inner_add_right]
  ring

/-- Antisymmetric analog of `inner_symMap_self_smul`. -/
theorem inner_antiMap_self_smul (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (c : 𝕜) (a : ⨂[𝕜] (_ : Fin n), h) :
    inner 𝕜 (antiMap 𝕜 h n (c • a)) (antiMap 𝕜 h n (c • a)) =
      (star c * c) * inner 𝕜 (antiMap 𝕜 h n a) (antiMap 𝕜 h n a) := by
  rw [antiMap_smul, inner_smul_left, inner_smul_right]
  simp only [starRingEnd_apply]
  ring

/-! ### Alternating-map structure on `antiTensor` and lift to `⋀[𝕜]^n h`
    (session 253)

This section upgrades `antiTensorMulti` to a full `AlternatingMap` (using the
alternating property `antiTensor_eq_zero_of_eq` proved above) and uses the
universal property of the exterior power
(`exteriorPower.alternatingMapLinearEquiv`) to lift it to a linear map
`antiExtLift : ⋀[𝕜]^n h →ₗ[𝕜] IterTensor 𝕜 h n`. This is the piece needed
to reduce the fermionic Gram-determinant definiteness axiom to the strictly
smaller axiom of injectivity of `antiExtLift`. -/

/-- `antiTensorMulti` agrees with `antiTensor` as a function. -/
theorem antiTensorMulti_apply (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    antiTensorMulti 𝕜 h n f = antiTensor 𝕜 h n f := by
  unfold antiTensorMulti antiTensor
  rw [MultilinearMap.sum_apply]
  refine Finset.sum_congr rfl fun σ _ => ?_
  rw [MultilinearMap.smul_apply, MultilinearMap.domDomCongr_apply, elemTensorMulti_apply]
  rfl

/-- `antiTensorMulti` is alternating (vanishes when two arguments are equal).
    This transfers `antiTensor_eq_zero_of_eq` through `antiTensorMulti_apply`. -/
theorem antiTensorMulti_eq_zero_of_eq (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) {i j : Fin n} (hf : f i = f j) (hij : i ≠ j) :
    antiTensorMulti 𝕜 h n f = 0 := by
  rw [antiTensorMulti_apply]
  exact antiTensor_eq_zero_of_eq 𝕜 h n f hf hij

/-- `antiTensor` packaged as an `AlternatingMap` via the proved alternating
    property. -/
noncomputable def antiAlt (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) : h [⋀^Fin n]→ₗ[𝕜] IterTensor 𝕜 h n :=
  { toMultilinearMap := antiTensorMulti 𝕜 h n
    map_eq_zero_of_eq' := fun v i j hij i_ne_j =>
      antiTensorMulti_eq_zero_of_eq 𝕜 h n v hij i_ne_j }

@[simp]
theorem antiAlt_apply (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    antiAlt 𝕜 h n f = antiTensor 𝕜 h n f := antiTensorMulti_apply 𝕜 h n f

/-- The antisymmetric lift to the exterior power,
    `antiExtLift : ⋀[𝕜]^n h →ₗ[𝕜] IterTensor 𝕜 h n`,
    built by applying `exteriorPower.alternatingMapLinearEquiv` to
    `antiAlt`. This is the canonical factoring of `antiTensor` through the
    exterior power, using the universal property of
    `exteriorPower.ιMulti`. -/
noncomputable def antiExtLift (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) : ⋀[𝕜]^n h →ₗ[𝕜] IterTensor 𝕜 h n :=
  exteriorPower.alternatingMapLinearEquiv (antiAlt 𝕜 h n)

/-- `antiExtLift` on `ιMulti f` equals `antiTensor f`. -/
@[simp]
theorem antiExtLift_ιMulti (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    antiExtLift 𝕜 h n (exteriorPower.ιMulti 𝕜 n f) = antiTensor 𝕜 h n f := by
  unfold antiExtLift
  rw [exteriorPower.alternatingMapLinearEquiv_apply_ιMulti]
  exact antiAlt_apply 𝕜 h n f

/-- Reformulation of `inner_antiTensor_antiTensor` using `Matrix.det`:

    `⟨antiTensor f, antiTensor g⟩ = (n!) · det(⟨f p, g q⟩_{p,q})`.

    This is the form used by the fermionic Gram-determinant definiteness
    shrinker (session 253) to reduce the definiteness axiom to the pure
    injectivity of `antiExtLift`. -/
theorem inner_antiTensor_antiTensor_eq_factorial_det (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f g : Fin n → h) :
    inner 𝕜 (antiTensor 𝕜 h n f) (antiTensor 𝕜 h n g) =
      (Fintype.card (Equiv.Perm (Fin n)) : 𝕜) *
        Matrix.det (Matrix.of (fun p q : Fin n => inner 𝕜 (f p) (g q))) := by
  rw [inner_antiTensor_antiTensor]
  -- Remaining: ∑_ρ sign(ρ) * ∏_k ⟨f k, g (ρ k)⟩ = det(M) where M(p,q) = ⟨f p, g q⟩.
  -- Use det_transpose: det(M) = det(M^T). Then det(M^T) = ∑_σ sign(σ) ∏_p M^T(σ p, p)
  -- = ∑_σ sign(σ) ∏_p M(p, σ p) = ∑_σ sign(σ) ∏_p ⟨f p, g (σ p)⟩.
  congr 1
  set M : Matrix (Fin n) (Fin n) 𝕜 :=
    Matrix.of (fun p q : Fin n => inner 𝕜 (f p) (g q)) with hM_def
  rw [← Matrix.det_transpose M, Matrix.det_apply]
  refine Finset.sum_congr rfl fun ρ _ => ?_
  rw [Units.smul_def, zsmul_eq_mul]
  -- Goal: (sign ρ : 𝕜) * ∏_k ⟨f k, g (ρ k)⟩ = (sign ρ : ℤ : 𝕜) * ∏_p M^T(ρ p, p).
  -- The product entries coincide: M^T(ρ p, p) = M(p, ρ p) = ⟨f p, g (ρ p)⟩.
  rfl

/-! ### End-to-end positivity examples

Demonstrate the full pipeline: from a tuple `(c, f)` of coefficients
and vector tuples, derive positivity via the meta-Gram quadratic form. -/

/-- Sanity check: the boson meta-Gram positivity applies to any
    finite collection of vector tuples in any RCLike inner product space. -/
example (𝕜 : Type) [RCLike 𝕜] (h : Type) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (f : Fin 3 → Fin 2 → h) (c : Fin 3 → 𝕜) :
    0 ≤ RCLike.re
      (∑ i : Fin 3, ∑ j : Fin 3, (star (c i) * c j) *
        ∑ ρ : Equiv.Perm (Fin 2), ∏ k : Fin 2, inner 𝕜 ((f i) k) ((f j) (ρ k))) :=
  gramPerm_quadForm_re_nonneg 𝕜 h f c

/-- Sanity check: the fermion meta-Gram positivity applies symmetrically. -/
example (𝕜 : Type) [RCLike 𝕜] (h : Type) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (f : Fin 3 → Fin 2 → h) (c : Fin 3 → 𝕜) :
    0 ≤ RCLike.re
      (∑ i : Fin 3, ∑ j : Fin 3, (star (c i) * c j) *
        ∑ ρ : Equiv.Perm (Fin 2), ((Equiv.Perm.sign ρ : ℤ) : 𝕜) *
          ∏ k : Fin 2, inner 𝕜 ((f i) k) ((f j) (ρ k))) :=
  fermionGramDet_quadForm_re_nonneg' 𝕜 h f c

/-! ### Section to the exterior power (session 333)

The `n!`-section of Mathlib's `exteriorPower.toTensorPower`. We construct
`tensorToExt : ⨂[𝕜]^n h →ₗ[𝕜] ⋀[𝕜]^n h` as the lift of
`(exteriorPower.ιMulti 𝕜 n).toMultilinearMap`. Composition with
`exteriorPower.toTensorPower` yields `(n!) • id`, which proves
`exteriorPower.toTensorPower` injective in characteristic 0.

This is the foundation for retiring the `antiExtLift_injective` axiom in
`PhysProof/Axioms/MathLibDebt.lean`. -/

/-- Linear map from the iterated PiTensorProduct to the exterior power,
    obtained by lifting the alternating map `exteriorPower.ιMulti` to the
    universal property of `PiTensorProduct`.

    On a pure tensor `tprod f`, this returns `ιMulti f`. -/
noncomputable def tensorToExt (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    (⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] ⋀[𝕜]^n h :=
  PiTensorProduct.lift (exteriorPower.ιMulti 𝕜 n).toMultilinearMap

/-- `tensorToExt` on a pure tensor returns the wedge product `ιMulti`. -/
@[simp]
theorem tensorToExt_tprod (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) (f : Fin n → h) :
    tensorToExt 𝕜 h n (PiTensorProduct.tprod 𝕜 f) =
      exteriorPower.ιMulti 𝕜 n f := by
  unfold tensorToExt
  rw [PiTensorProduct.lift.tprod]
  rfl

/-- **Section identity (session 333).** The composition
    `tensorToExt ∘ exteriorPower.toTensorPower` is `(n!) • id` on
    `⋀[𝕜]^n h`. Proof: both maps factor through `ιMulti` (the spanning
    set of the exterior power), and on `ιMulti f` the LHS expands as
    `∑_σ sign(σ) • ιMulti(f∘σ) = ∑_σ sign(σ)² • ιMulti f = (#Perm) • ιMulti f`
    by the alternating property `AlternatingMap.map_perm`. The number of
    permutations on `Fin n` equals `n!` by `Fintype.card_perm`. -/
theorem tensorToExt_comp_toTensorPower (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    (tensorToExt 𝕜 h n).comp (exteriorPower.toTensorPower 𝕜 h n) =
      (n.factorial : 𝕜) • (LinearMap.id : ⋀[𝕜]^n h →ₗ[𝕜] ⋀[𝕜]^n h) := by
  -- It suffices to check on the spanning set ιMulti R n.
  apply exteriorPower.linearMap_ext
  ext f
  simp only [LinearMap.compAlternatingMap_apply, LinearMap.coe_comp, Function.comp_apply]
  rw [exteriorPower.toTensorPower_apply_ιMulti]
  -- LHS: tensorToExt (∑_σ sign(σ) • tprod(f∘σ))
  rw [map_sum]
  -- LHS: ∑_σ tensorToExt(sign(σ) • tprod(f∘σ))
  --    = ∑_σ sign(σ) • tensorToExt(tprod(f∘σ))
  --    = ∑_σ sign(σ) • ιMulti(f∘σ)
  --    = ∑_σ sign(σ) • (sign(σ) • ιMulti f)   by AlternatingMap.map_perm
  --    = ∑_σ (sign(σ))² • ιMulti f
  --    = ∑_σ ιMulti f
  --    = (Fintype.card (Perm (Fin n))) • ιMulti f
  --    = n! • ιMulti f
  have key : ∀ σ : Equiv.Perm (Fin n),
      tensorToExt 𝕜 h n (Equiv.Perm.sign σ • PiTensorProduct.tprod 𝕜 (fun i => f (σ i))) =
        exteriorPower.ιMulti 𝕜 n f := by
    intro σ
    rw [Units.smul_def, map_zsmul, tensorToExt_tprod]
    -- Goal: ((sign σ : ℤ)) • ιMulti (fun i => f (σ i)) = ιMulti f
    have hperm : exteriorPower.ιMulti 𝕜 n (f ∘ σ) =
        Equiv.Perm.sign σ • exteriorPower.ιMulti 𝕜 n f :=
      AlternatingMap.map_perm (exteriorPower.ιMulti 𝕜 n) f σ
    -- (f ∘ σ) i = f (σ i)
    have hfun : (fun i => f (σ i)) = f ∘ σ := rfl
    rw [hfun, hperm, Units.smul_def, smul_smul]
    -- Goal: ((sign σ : ℤ) * (sign σ : ℤ)) • ιMulti f = ιMulti f
    have hsq : ((Equiv.Perm.sign σ : ℤ) * (Equiv.Perm.sign σ : ℤ)) = 1 := by
      rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with h | h
      · rw [h]; simp
      · rw [h]; simp
    rw [hsq, one_smul]
  simp_rw [key]
  -- Goal: ∑ σ : Perm (Fin n), ιMulti f = (n.factorial : 𝕜) • LinearMap.id (ιMulti f)
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_perm, Fintype.card_fin]
  -- Goal: n.factorial • ιMulti f = (n.factorial : 𝕜) • LinearMap.id (ιMulti f)
  rw [LinearMap.smul_apply, LinearMap.id_apply]
  -- Goal: n.factorial • ιMulti f = (n.factorial : 𝕜) • ιMulti f
  exact (Nat.cast_smul_eq_nsmul 𝕜 n.factorial _).symm

/-- **`exteriorPower.toTensorPower` is injective over ℂ.** Direct corollary
    of `tensorToExt_comp_toTensorPower`: if `toTensorPower x = 0`, then
    `(n!) • x = tensorToExt(toTensorPower x) = 0`, and since `n! ≠ 0` in ℂ
    we get `x = 0`. -/
theorem toTensorPower_injective (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    Function.Injective (exteriorPower.toTensorPower 𝕜 h n) := by
  rw [← LinearMap.ker_eq_bot]
  rw [Submodule.eq_bot_iff]
  intro x hx
  have hx' : exteriorPower.toTensorPower 𝕜 h n x = 0 := hx
  -- Apply tensorToExt to both sides.
  have hfact : (tensorToExt 𝕜 h n).comp (exteriorPower.toTensorPower 𝕜 h n) x =
      ((n.factorial : 𝕜) • (LinearMap.id : ⋀[𝕜]^n h →ₗ[𝕜] ⋀[𝕜]^n h)) x := by
    rw [tensorToExt_comp_toTensorPower]
  simp only [LinearMap.coe_comp, Function.comp_apply, LinearMap.smul_apply,
    LinearMap.id_coe, id_eq] at hfact
  rw [hx', map_zero] at hfact
  -- hfact : 0 = (n.factorial : 𝕜) • x, so (n.factorial : 𝕜) • x = 0.
  have hsmul : (n.factorial : 𝕜) • x = 0 := hfact.symm
  -- n.factorial > 0, hence (n.factorial : 𝕜) ≠ 0 in characteristic 0.
  have hne : (n.factorial : 𝕜) ≠ 0 := by
    have hpos : 0 < n.factorial := Nat.factorial_pos n
    exact_mod_cast hpos.ne'
  rcases smul_eq_zero.mp hsmul with h1 | h2
  · exact absurd h1 hne
  · exact h2

/-- **Factorization of `antiExtLift` (session 333).** The PhysProof
    antisymmetric-lift map factors as `antiExtLift = elemMap ∘ toTensorPower`.

    Proof: both sides are linear maps on `⋀[𝕜]^n h`. By `linearMap_ext`, it
    suffices to check on the spanning set `ιMulti R n`. On `ιMulti f`:
    * LHS: `antiExtLift (ιMulti f) = antiTensor f` (by `antiExtLift_ιMulti`)
    * RHS: `elemMap (toTensorPower (ιMulti f)) = elemMap (∑_σ sign(σ) • tprod(f∘σ))
            = ∑_σ sign(σ) • elemTensor(f∘σ) = antiTensor f`.

    This identifies the PhysProof construction with a composition of two
    Mathlib-direct maps, enabling axiom shrinking via injectivity of the
    factors. -/
theorem antiExtLift_eq_elemMap_comp_toTensorPower (𝕜 : Type u_𝕜) [RCLike 𝕜]
    (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]
    (n : ℕ) :
    antiExtLift 𝕜 h n = (elemMap 𝕜 h n).comp (exteriorPower.toTensorPower 𝕜 h n) := by
  apply exteriorPower.linearMap_ext
  ext f
  simp only [LinearMap.compAlternatingMap_apply, LinearMap.coe_comp, Function.comp_apply,
    antiExtLift_ιMulti]
  rw [exteriorPower.toTensorPower_apply_ιMulti]
  -- LHS: antiTensor f. RHS: elemMap (∑_σ sign(σ) • tprod(f∘σ)).
  rw [map_sum]
  -- RHS: ∑_σ elemMap(sign(σ) • tprod(f∘σ))
  unfold antiTensor
  refine Finset.sum_congr rfl fun σ _ => ?_
  rw [Units.smul_def, map_zsmul, elemMap_tprod]
  -- Goal: ((sign σ : ℤ) : 𝕜) • elemTensor (f ∘ σ) = (sign σ : ℤ) •ℤ elemTensor (f ∘ σ)
  rw [Int.cast_smul_eq_zsmul]
  rfl

end PhysProof
