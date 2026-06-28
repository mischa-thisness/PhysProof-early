/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof
-/

/- @dashboard
id: permanent_pos_semidef
label: Permanent of Positive-Semidefinite Matrix
phase: 0
difficulty: medium
blocks:
blockedBy:
desc: Mathlib gap: 0 <= Matrix.permanent A for RCLike PSD matrices. Backbone for the bosonic Fock space inner product non-negativity.
relevance: Marcus-Minc 1965 / Bapat Thm 2.6.4 classical result. Required by FockSpace boson sector (Gram-permanent formula). Mathlib has det PSD but not permanent PSD.
ref: Marcus-Minc 1965; Bapat, Nonnegative Matrices and Applications, Thm 2.6.4
links:
  - Berndt-Sra 2012: Positivity of matrices with generalized matrix functions | https://doi.org/10.1007/s10114-012-1210-0 | paper
  - Meckes 2016: Inequalities on generalized matrix functions | https://arxiv.org/abs/1605.06984 | paper
  - Anari-Gharan-Saberi-Vondrak 2023: Inapproximability of Positive Semidefinite Permanents | https://doi.org/10.1007/s00453-023-01169-1 | paper
integrity: 100
findings: 0
contagion: 0
---
# Permanent of Positive-Semidefinite Matrix

Mathlib-gap backport required by PhysProof downstream. See narrative for context.
-/

/- NARRATIVE
This file plugs a specific Mathlib gap: the non-negativity of the permanent of a positive-semidefinite matrix over an RCLike scalar field. The determinant analogue is the classical Schur lemma -- Mathlib has it -- and it underpins the fermionic Fock space inner product (antisymmetric tensors, Gram determinants). The permanent version is the bosonic analogue: the inner product on n-boson states is the permanent of the Gram matrix G_ij = <f_i, g_j>, and the permanent of a PSD matrix must be non-negative for the boson sector to carry a true inner product structure rather than just a bilinear form. The proof follows the "path C" strategy sketched in Bapat's textbook (Thm 2.6.4): express the permanent as a sum over permutations, factor each term through Cauchy-Schwarz on the Gram vectors, and bound the resulting polynomial. Without this file, the boson-sector FockSpace would have to use a weaker quadratic-form-only structure, losing the full inner product needed for n-particle wavefunction reasoning.
-/

/- PLAIN
Imagine a spreadsheet recording how much each of several fuzzy objects overlaps with the others. The **permanent** is what you get by, for every possible way of pairing each row to a distinct column (the connecting lines), multiplying the chosen overlaps and adding up all those products -- like the familiar determinant but with every minus sign flipped to plus. This file proves that whenever the spreadsheet is built from genuine overlaps (a positive-semidefinite matrix), that grand total can never dip below the zero line -- the guarantee a later 'many-particle' (bosonic) overlap count needs to behave like a real measurement.
confidence: 78
breaks: Over complex entries 'never below the zero line' is really 'real part >= 0 and imaginary part = 0' (a partial order, not a single number line), and the bosonic-Fock-space payoff is only hinted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="20" r="2.4" stroke="var(--text2)"/>
  <circle cx="16" cy="40" r="2.4" stroke="var(--text2)"/>
  <circle cx="16" cy="60" r="2.4" stroke="var(--text2)"/>
  <circle cx="40" cy="20" r="2.4" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="2.4" stroke="var(--text2)"/>
  <circle cx="40" cy="60" r="2.4" stroke="var(--text2)"/>
  <line x1="18.2" y1="21" x2="37.8" y2="39" stroke="var(--text2)"/>
  <line x1="18.2" y1="41" x2="37.8" y2="59" stroke="var(--text2)"/>
  <line x1="18.4" y1="58.6" x2="37.8" y2="21.4" stroke="var(--text2)"/>
  <line x1="24" y1="9" x2="32" y2="9" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="28" y1="5" x2="28" y2="13" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="52" y1="58" x2="74" y2="58" stroke="var(--text2)"/>
  <line x1="63" y1="58" x2="63" y2="30" stroke="var(--green)" stroke-width="2.6"/>
  <polyline points="59,34 63,29 67,34" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="59" y1="65" x2="67" y2="65" stroke="var(--red)"/>
</svg>
-/

/- REFERENCES
PAPER: Marcus & Minc, "Permanents", Amer. Math. Monthly 72, 577 (1965)
  url: https://doi.org/10.2307/2313846
  doi: 10.2307/2313846
  "Classical exposition of permanent non-negativity for PSD matrices"

TEXTBOOK: Bapat, Nonnegative Matrices and Applications, Cambridge (1997)
  url: https://doi.org/10.1017/CBO9780511529979
  doi: 10.1017/CBO9780511529979
  "Thm 2.6.4: permanent-of-PSD theorem with a constructive proof"

PAPER: Minc, "Permanents", Encyclopedia of Mathematics and its Applications 6, Addison-Wesley (1978)
  url: https://doi.org/10.1017/CBO9781107340688
  doi: 10.1017/CBO9781107340688
  "Comprehensive monograph on permanents; the canonical reference"
-/

import Mathlib.LinearAlgebra.Matrix.Permanent
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.RCLike.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Star.BigOperators
import Mathlib.Algebra.Order.Star.Basic

/-!
# Non-negativity of the permanent of a positive semidefinite matrix

For a `RCLike`-valued positive semidefinite matrix `A : Matrix n n 𝕜`,
the **permanent** of `A` satisfies `0 ≤ Matrix.permanent A` in the
`ComplexOrder` partial order. This is a classical theorem; see for example
[Marcus-Minc 1965] or Bapat's *Nonnegative Matrices and Applications*
(Theorem 2.6.4).

The result is **not** in Mathlib at the time of writing. PhysProof needs it
to prove that the bosonic Fock space inner product (defined via the
permanent of the Gram matrix `G_{ij} = ⟨f_i, g_j⟩`) is non-negative. By
contrast, the determinant version (positive definiteness of the Gram
determinant for fermions) is the classical Schur lemma.

## Proof strategy ("path C")

We sidestep the lack of inner-product-space structure on `PiTensorProduct`
in the current Mathlib pin (Mathlib `v4.30.0-rc1`):

1. **Cholesky factorization** (already in Mathlib via the C⋆-algebra route):
   `A.PosSemidef → ∃ B, A = Bᴴ * B`.
2. Define `Z : (n → n) → 𝕜`, `Z φ := ∑_σ : Perm n, ∏ i, B (φ i) (σ i)`.
3. Show
   `(card (Perm n)) • per A = ∑_φ star (Z φ) * Z φ`
   by:
   * substituting `A i j = ∑_k star (B k i) * B k j`,
   * exchanging `∏_i ∑_k …` for `∑_φ ∏_i …` via `Fintype.prod_sum`,
   * factoring the product, swapping sums, pulling `star` out.
4. Each summand on the right is `‖Z φ‖²` lifted to `𝕜`, hence `≥ 0` in
   `ComplexOrder` (`star_mul_self_nonneg`).
5. Divide by `card (Perm n) = n! > 0`. The RCLike order under `ComplexOrder`
   is partial (not linear), so we explicitly unfold `0 ≤ z` via
   `RCLike.le_iff_re_im` and use that `(N : 𝕜).im = 0` and
   `(N : 𝕜).re = (N : ℝ) > 0`.

## Status

Sorry-free as of session 219. All four helper lemmas
(`inner_sum_eq_permanent`, `card_perm_smul_permanent_eq_double_sum`,
`PosSemidef.exists_conjTranspose_mul_self_eq`,
`doubleSum_conjTranspose_mul_self_eq_sum_norm_sq`) and the main theorem
`permanent_nonneg_of_posSemidef` typecheck cleanly against the
PhysProof Mathlib pin (`v4.30.0-rc1`).

## References

* Marcus, M.; Minc, H. "Permanents." *American Mathematical Monthly*,
  72:6 (1965), 577–591.
* Bapat, R. *Nonnegative Matrices and Applications*. CUP, 1997. Theorem 2.6.4.
-/

open scoped ComplexOrder MatrixOrder
open Equiv Finset Fintype

namespace Matrix

variable {n 𝕜 : Type*} [Fintype n] [DecidableEq n] [RCLike 𝕜]

/-! ### Combinatorial identity:
    `(card (Perm n)) • per A = ∑_σ ∑_τ ∏_i A (σ i) (τ i)` -/

/-- For each fixed `τ : Perm n`, the inner sum `∑_σ ∏_i A (σ i) (τ i)`
    equals `permanent A`. -/
theorem inner_sum_eq_permanent (A : Matrix n n 𝕜) (τ : Perm n) :
    (∑ σ : Perm n, ∏ i : n, A (σ i) (τ i)) = permanent A := by
  -- Substitute σ ↦ ρ * τ via Equiv.mulRight τ.
  rw [← Equiv.sum_comp (Equiv.mulRight τ)
        (g := fun σ : Perm n => ∏ i, A (σ i) (τ i))]
  -- After substitution: ∑ ρ, ∏ i, A ((ρ * τ) i) (τ i) = ∑ ρ, ∏ j, A (ρ j) j.
  refine Finset.sum_congr rfl fun ρ _ => ?_
  -- Reduce (Equiv.mulRight τ) ρ = ρ * τ then (ρ * τ) i = ρ (τ i).
  change (∏ i : n, A (((Equiv.mulRight τ) ρ) i) (τ i)) = ∏ i : n, A (ρ i) i
  simp only [Equiv.coe_mulRight, Perm.mul_apply]
  -- Goal: ∏ i, A (ρ (τ i)) (τ i) = ∏ i, A (ρ i) i.
  -- Reindex i ↦ τ i via Equiv.prod_comp.
  exact Equiv.prod_comp τ (fun j => A (ρ j) j)

/-- `(card (Perm n)) • per A = ∑_σ ∑_τ ∏_i A (σ i) (τ i)`. -/
theorem card_perm_smul_permanent_eq_double_sum (A : Matrix n n 𝕜) :
    (Fintype.card (Perm n)) • permanent A =
      ∑ σ : Perm n, ∑ τ : Perm n, ∏ i : n, A (σ i) (τ i) := by
  rw [Finset.sum_comm]
  rw [show (Fintype.card (Perm n)) • permanent A = ∑ _τ : Perm n, permanent A by
        rw [Finset.sum_const, Finset.card_univ]]
  exact Finset.sum_congr rfl fun τ _ => (inner_sum_eq_permanent A τ).symm

/-! ### Cholesky helper -/

set_option linter.unusedDecidableInType false in
/-- A PSD matrix over `RCLike` factors as `Bᴴ * B`. Convenience wrapper
    around `CStarAlgebra.nonneg_iff_eq_star_mul_self` (with the matrix order
    scope active). -/
theorem PosSemidef.exists_conjTranspose_mul_self_eq
    {A : Matrix n n 𝕜} (hA : A.PosSemidef) :
    ∃ B : Matrix n n 𝕜, A = Bᴴ * B := by
  obtain ⟨B, hB⟩ := CStarAlgebra.nonneg_iff_eq_star_mul_self.mp hA.nonneg
  exact ⟨B, by simpa [star_eq_conjTranspose] using hB⟩

/-! ### Doubly-summed product = sum of squares -/

/-- The doubly-summed expression `∑_σ ∑_τ ∏_i (Bᴴ * B) (σ i) (τ i)` factors
    as `∑_φ star (Z φ) * Z φ`, where `Z φ := ∑_σ ∏_i B (φ i) (σ i)`.

    The proof is a Fubini-style manipulation:
    `(Bᴴ * B) i j = ∑_k star (B k i) * B k j`, then
    `∏_i ∑_k …` becomes `∑_φ ∏_i …` (Fintype.prod_sum), the product factors
    into a `σ`-part and a `τ`-part, and `star` pulls through the `σ`-product.
    Each summand on the right is `‖Z φ‖²` lifted to `𝕜`. -/
theorem doubleSum_conjTranspose_mul_self_eq_sum_norm_sq
    (B : Matrix n n 𝕜) :
    (∑ σ : Perm n, ∑ τ : Perm n, ∏ i : n, (Bᴴ * B) (σ i) (τ i))
      = ∑ φ : n → n,
          star (∑ σ : Perm n, ∏ i : n, B (φ i) (σ i))
            * (∑ σ : Perm n, ∏ i : n, B (φ i) (σ i)) := by
  classical
  -- Step 1: expand (Bᴴ * B) i j = ∑_k star (B k i) * B k j.
  have hentry : ∀ i j, (Bᴴ * B) i j = ∑ k : n, star (B k i) * B k j := by
    intro i j
    simp [Matrix.mul_apply, Matrix.conjTranspose_apply, mul_comm]
  simp_rw [hentry]
  -- Step 2: ∏_i ∑_k = ∑_φ ∏_i  via Fintype.prod_sum.
  have hps :
      ∀ σ τ : Perm n,
        (∏ i : n, ∑ k : n, star (B k (σ i)) * B k (τ i))
          = ∑ φ : n → n, ∏ i : n, star (B (φ i) (σ i)) * B (φ i) (τ i) := by
    intro σ τ
    simpa using
      (Fintype.prod_sum (κ := fun _ : n => n)
        (fun i k => star (B k (σ i)) * B k (τ i)))
  simp_rw [hps]
  -- Step 3: distribute ∏_i (a * b) = (∏_i a) * (∏_i b).
  have hpd :
      ∀ (σ τ : Perm n) (φ : n → n),
        (∏ i : n, star (B (φ i) (σ i)) * B (φ i) (τ i))
          = (∏ i : n, star (B (φ i) (σ i))) * (∏ i : n, B (φ i) (τ i)) :=
    fun σ τ φ => Finset.prod_mul_distrib
  simp_rw [hpd]
  -- Step 4: pull `star` out of the inner product over i (∏ star = star ∏).
  have hsp :
      ∀ (σ : Perm n) (φ : n → n),
        (∏ i : n, star (B (φ i) (σ i))) = star (∏ i : n, B (φ i) (σ i)) :=
    fun σ φ => (star_prod _ _).symm
  simp_rw [hsp]
  -- Now LHS: ∑ σ ∑ τ ∑ φ, star (∏ i, B (φ i) (σ i)) * (∏ i, B (φ i) (τ i)).
  -- Step 5a: swap τ and φ inside the σ sum.
  conv_lhs => rw [Finset.sum_congr rfl (fun σ _ => Finset.sum_comm)]
  -- Now LHS: ∑ σ ∑ φ ∑ τ, …
  -- Step 5b: swap σ and φ.
  rw [Finset.sum_comm]
  -- Now LHS: ∑ φ ∑ σ ∑ τ, …
  refine Finset.sum_congr rfl fun φ _ => ?_
  -- Set short name for the per-σ product.
  set f : Perm n → 𝕜 := fun σ => ∏ i : n, B (φ i) (σ i) with hfdef
  -- Goal now (definitionally):
  --   ∑ σ ∑ τ, star (f σ) * f τ  =  star (∑ σ, f σ) * (∑ σ, f σ)
  -- Step A: factor the σ and τ sums.
  have hAB : (∑ σ : Perm n, ∑ τ : Perm n, star (f σ) * f τ)
      = (∑ σ : Perm n, star (f σ)) * (∑ τ : Perm n, f τ) := by
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun σ _ => ?_
    rw [Finset.mul_sum]
  rw [hAB]
  -- Step B: pull star out of the σ-sum.
  rw [show (∑ σ : Perm n, star (f σ)) = star (∑ σ : Perm n, f σ) from
        (star_sum (Finset.univ) f).symm]

/-! ### Main theorem -/

/-- **Non-negativity of the permanent of a PSD matrix.**

    For any positive semidefinite matrix `A` over `𝕜 = ℝ` or `ℂ`, the
    permanent `Matrix.permanent A` is non-negative in the `ComplexOrder`
    partial order.

    Used by PhysProof to prove that the bosonic Fock-space inner product
    (defined via the permanent of the Gram matrix) is non-negative. -/
theorem permanent_nonneg_of_posSemidef
    {A : Matrix n n 𝕜} (hA : A.PosSemidef) :
    0 ≤ Matrix.permanent A := by
  classical
  -- Cholesky: A = Bᴴ * B.
  obtain ⟨B, hB⟩ := hA.exists_conjTranspose_mul_self_eq
  -- Combinatorial identity + Fubini reduction yield:
  --     (N : ℕ) • per A = ∑_φ star (Z φ) * Z φ.
  set N : ℕ := Fintype.card (Perm n) with hNdef
  have hNpos : 0 < N := Fintype.card_pos
  have hNne : N ≠ 0 := hNpos.ne'
  have hkey : N • permanent A
      = ∑ φ : n → n,
          star (∑ σ : Perm n, ∏ i : n, B (φ i) (σ i))
            * (∑ σ : Perm n, ∏ i : n, B (φ i) (σ i)) := by
    rw [card_perm_smul_permanent_eq_double_sum]
    rw [hB]
    exact doubleSum_conjTranspose_mul_self_eq_sum_norm_sq B
  -- Each summand on the RHS is non-negative (star_mul_self_nonneg).
  have hRHS : (0 : 𝕜) ≤
      ∑ φ : n → n,
        star (∑ σ : Perm n, ∏ i : n, B (φ i) (σ i))
          * (∑ σ : Perm n, ∏ i : n, B (φ i) (σ i)) :=
    Finset.sum_nonneg fun _ _ => star_mul_self_nonneg _
  have hsmul_nn : (0 : 𝕜) ≤ N • permanent A := hkey ▸ hRHS
  -- Convert nsmul to multiplication: N • x = (N : 𝕜) * x.
  rw [nsmul_eq_mul] at hsmul_nn
  -- The RCLike order is partial, so we unfold via RCLike.le_iff_re_im
  -- and use that (N : 𝕜).re = N > 0 and (N : 𝕜).im = 0.
  have hNcastpos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hNpos
  rw [RCLike.le_iff_re_im] at hsmul_nn ⊢
  obtain ⟨hre, him⟩ := hsmul_nn
  refine ⟨?_, ?_⟩
  · -- 0 ≤ re (perm A)  from  0 ≤ re ((N : 𝕜) * perm A) = N * re (perm A)
    have hN_re : RCLike.re ((N : 𝕜) * permanent A) = (N : ℝ) * RCLike.re (permanent A) := by
      simp [RCLike.mul_re, RCLike.natCast_im]
    rw [RCLike.zero_re, hN_re] at hre
    rw [RCLike.zero_re]
    exact nonneg_of_mul_nonneg_right hre hNcastpos
  · -- im (perm A) = 0 from im ((N : 𝕜) * perm A) = N * im (perm A) = 0
    have hN_im : RCLike.im ((N : 𝕜) * permanent A) = (N : ℝ) * RCLike.im (permanent A) := by
      simp [RCLike.mul_im, RCLike.natCast_im]
    rw [RCLike.zero_im, hN_im] at him
    rw [RCLike.zero_im]
    exact ((mul_eq_zero.mp him.symm).resolve_left hNcastpos.ne').symm

end Matrix
