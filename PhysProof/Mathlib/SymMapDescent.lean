/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof
-/

/- @dashboard
id: sym_map_descent
label: SymMap Descent (injective)
phase: 0
difficulty: medium
blocks: fock, mathlib_debt
blockedBy: iterated_tensor
desc: Linear inverse to elemMap : ⨂[ℂ] (Fin n), h →ₗ IterTensor ℂ h n; from this, descent of symMap to Sym[ℂ]^n h is injective without the session-233 Mathlib-debt axiom.
relevance: Retires symMap_descent_injective by constructing piTensorOfIter as the recursive left inverse to elemMap, then proving symMap = elemMap ∘ avg and mk'(avg a) = (n!) • mk' a.
diffRationale: Pure linear algebra. Replaces 1 axiom with 1 theorem + ~6 supporting lemmas.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Symmetric_tensor
links:
  - Symmetric tensor power (Wikipedia) | https://en.wikipedia.org/wiki/Symmetric_tensor | wiki
  - PiTensorProduct (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/PiTensorProduct.html | mathlib
  - Lewin 2011: Geometric methods for nonlinear many-body quantum systems (bosonic Fock construction) | https://arxiv.org/abs/1103.3456 | paper
  - Guichardet 1972 / Penneys: Symmetric Hilbert spaces arising from species of structures | https://arxiv.org/abs/math-ph/0007005 | paper
---
# SymMap Descent (injective)

Constructs a linear left-inverse `piTensorOfIter` to `elemMap`, then
deduces injectivity of the descent `Sym[ℂ]^n h →ₗ[ℂ] IterTensor ℂ h n`
of the symmetrization map. This retires the session-233 Mathlib-debt
axiom `symMap_descent_injective` to a theorem.
-/

/- NARRATIVE
Session 333 retirement of the session-233 `symMap_descent_injective`
Mathlib-debt axiom. The proof has three structural pieces:

1. `prepend v` : a linear map `(⨂[𝕜] (Fin n), h) →ₗ (⨂[𝕜] (Fin (n+1)), h)`
   sending `tprod g ↦ tprod (Fin.cons v g)`, packaged as a `h`-linear
   bundle via `MultilinearMap.curryLeft`.

2. `piTensorOfIter` : a recursive `(IterTensor 𝕜 h n) →ₗ (⨂[𝕜] (Fin n), h)`
   defined by induction on `n`. The base case at `n = 0` sends
   `c : ULift 𝕜 ↦ c.down • tprod Fin.elim0`. The inductive step uses
   `TensorProduct.lift` of the bilinear map `(v, w) ↦ prepend v
   (piTensorOfIter w)`.

3. The identity `piTensorOfIter (elemMap a) = a` follows by
   `PiTensorProduct.lift.unique`: it suffices to verify on pure tensors,
   where induction on `n` gives
   `piTensorOfIter (elemTensor f) = tprod f`.

   With this in hand, `elemMap` is injective. The retirement of
   `symMap_descent_injective` then follows by averaging:
   * `avg a := ∑_σ reindex σ.symm a` with `mk' (avg a) = (n!) • mk' a`
   * `symMap a = elemMap (avg a)` (from the `symMap_tprod` decomposition)

   Combining: `symMap a = 0 ⟹ elemMap (avg a) = 0 ⟹ avg a = 0 ⟹
   mk' (avg a) = 0 ⟹ (n!) • mk' a = 0 ⟹ mk' a = 0` (since `n! ≠ 0` in `ℂ`).
-/

/- PLAIN
Imagine spelling a word by laying letter-tiles in a row, then sweeping them into a bag where the order is forgotten — that jumbled bag is a **symmetric tensor**. This file writes down a precise "un-sweep" recipe (a left inverse) and, once it divides out every way the tiles could have been shuffled, proves the green return arrow: two genuinely different rows never collapse to the same bag. So forgetting the order loses nothing you couldn't reconstruct — exactly the bookkeeping that identical particles need.
confidence: 72
breaks: The bag image hides that the un-sweep is a *linear* map and that injectivity only holds after cancelling the nonzero n!-permutation-count scalar in ℂ; the bag's role as the home of identical bosons stays implicit.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="18" y="7" width="11" height="10" stroke="var(--text2)"/><rect x="33" y="7" width="11" height="10" stroke="var(--text2)"/><rect x="48" y="7" width="11" height="10" stroke="var(--text2)"/><line x1="42" y1="19" x2="42" y2="37" stroke="var(--text2)"/><polyline points="37,33 42,38 47,33" stroke="var(--text2)"/><path d="M 33 43 Q 42 49 51 43" stroke="var(--amber)"/><path d="M 33 47 Q 42 41 51 47" stroke="var(--amber)"/><path d="M 31 45 Q 25 60 32 70 Q 42 76 52 70 Q 59 60 53 45" stroke="var(--text2)"/><circle cx="39" cy="58" r="3" stroke="var(--text2)"/><circle cx="47" cy="62" r="3" stroke="var(--text2)"/><circle cx="43" cy="53" r="3" stroke="var(--text2)"/><path d="M 30 56 Q 10 48 13 22" stroke="var(--green)" stroke-width="2.4"/><polyline points="9,27 13,20 18,25" stroke="var(--green)" stroke-width="2.4"/></svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics II: Fourier Analysis, Self-Adjointness, Academic Press (1975)
  url: https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness
  "Ch. X.7: symmetric tensor algebra and its quotient construction over PiTensorProduct"

TEXTBOOK: Bourbaki, Algebra I, Springer (1989)
  url: https://doi.org/10.1007/978-3-662-07539-1
  doi: 10.1007/978-3-662-07539-1
  "Section III.6: universal property of the symmetric tensor power, descent from PiTensor"

PAPER: Lean Mathlib, LinearAlgebra.TensorPower.Symmetric (Kenny Lau, 2025)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/TensorPower/Symmetric.html
  "Defines Sym[R] ι M := (addConGen (Rel R ι M)).Quotient; universal property still in TODO"
-/

import PhysProof.Mathlib.IteratedTensor
import Mathlib.LinearAlgebra.TensorPower.Symmetric
import Mathlib.LinearAlgebra.Multilinear.Curry

noncomputable section

open scoped TensorProduct

namespace PhysProof

universe u_𝕜 u_h

variable (𝕜 : Type u_𝕜) [RCLike 𝕜]
variable (h : Type u_h) [NormedAddCommGroup h] [InnerProductSpace 𝕜 h]

/-! ## Step 1: `prepend` — prepending a vector to a PiTensor -/

/-- Multilinear map `g ↦ tprod (Fin.cons v g)` on `Fin n → h`,
    valued in `⨂[𝕜] (_ : Fin (n+1)), h`. Defined as the curry-left
    of `tprod : MultilinearMap 𝕜 (fun _ : Fin (n+1) => h) (⨂[𝕜] _, h)`
    at the slot-0 vector `v`. -/
noncomputable def prependMulti (n : ℕ) (v : h) :
    MultilinearMap 𝕜 (fun _ : Fin n => h) (⨂[𝕜] (_ : Fin (n + 1)), h) :=
  MultilinearMap.curryLeft
    (M := fun _ : Fin (n + 1) => h)
    (PiTensorProduct.tprod 𝕜) v

@[simp]
theorem prependMulti_apply (n : ℕ) (v : h) (g : Fin n → h) :
    prependMulti 𝕜 h n v g =
      PiTensorProduct.tprod 𝕜
        (s := fun _ : Fin (n + 1) => h) (Fin.cons v g) := by
  unfold prependMulti
  rfl

/-- Linear map `prepend v : (⨂[𝕜] (Fin n), h) →ₗ[𝕜] (⨂[𝕜] (Fin (n+1)), h)`
    satisfying `prepend v (tprod g) = tprod (Fin.cons v g)`. -/
noncomputable def prepend (n : ℕ) (v : h) :
    (⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] (⨂[𝕜] (_ : Fin (n + 1)), h) :=
  PiTensorProduct.lift (prependMulti 𝕜 h n v)

@[simp]
theorem prepend_tprod (n : ℕ) (v : h) (g : Fin n → h) :
    prepend 𝕜 h n v (PiTensorProduct.tprod 𝕜 g) =
      PiTensorProduct.tprod 𝕜
        (s := fun _ : Fin (n + 1) => h) (Fin.cons v g) := by
  unfold prepend
  rw [PiTensorProduct.lift.tprod, prependMulti_apply]

/-- `prepend` packaged as a linear map in `v` as well: a bilinear
    operation `h →ₗ ((⨂[𝕜] (Fin n), h) →ₗ (⨂[𝕜] (Fin (n+1)), h))`. -/
noncomputable def prependLinear (n : ℕ) :
    h →ₗ[𝕜]
      ((⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] (⨂[𝕜] (_ : Fin (n + 1)), h)) :=
  -- curryLeft of tprod is h →ₗ[𝕜] MultilinearMap, and PiTensorProduct.lift
  -- is a linear equivalence MultilinearMap ≃ₗ[𝕜] LinearMap. So composition
  -- gives the desired h-linear map into LinearMaps.
  (PiTensorProduct.lift.toLinearMap : _ →ₗ[𝕜] _).comp
    (MultilinearMap.curryLeft (PiTensorProduct.tprod 𝕜
      (s := fun _ : Fin (n + 1) => h)))

@[simp]
theorem prependLinear_apply (n : ℕ) (v : h) :
    prependLinear 𝕜 h n v = prepend 𝕜 h n v := by
  unfold prependLinear prepend prependMulti
  rfl

/-! ## Step 2: `piTensorOfIter` — left inverse to `elemMap` -/

/-- Recursive linear left inverse `piTensorOfIter n :
    IterTensor 𝕜 h n →ₗ[𝕜] ⨂[𝕜] (Fin n), h`. -/
noncomputable def piTensorOfIter :
    ∀ (n : ℕ), IterTensor 𝕜 h n →ₗ[𝕜] (⨂[𝕜] (_ : Fin n), h)
  | 0 =>
    -- IterTensor 𝕜 h 0 = ULift.{u_h} 𝕜 (definitional).
    -- Send ⟨c⟩ ↦ c • tprod Fin.elim0.
    { toFun := fun (c : ULift.{u_h} 𝕜) =>
        c.down • PiTensorProduct.tprod 𝕜 (Fin.elim0 : Fin 0 → h)
      map_add' := fun a b => by
        change (a.down + b.down) • _ = _
        rw [add_smul]
      map_smul' := fun r a => by
        change ((r • a).down) • _ = r • (a.down • _)
        rw [smul_smul]
        rfl }
  | n + 1 =>
    -- IterTensor 𝕜 h (n+1) = h ⊗[𝕜] IterTensor 𝕜 h n (definitional).
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    let prev := piTensorOfIter n
    -- Build h →ₗ[𝕜] ((IterTensor 𝕜 h n) →ₗ[𝕜] (⨂[𝕜] (Fin (n+1)), h))
    -- as the post-composition of `prependLinear` with `prev`.
    let blin : h →ₗ[𝕜] ((IterTensor 𝕜 h n) →ₗ[𝕜] (⨂[𝕜] (_ : Fin (n + 1)), h)) :=
      ((LinearMap.llcomp 𝕜 _ _ _).flip prev).comp (prependLinear 𝕜 h n)
    show (h ⊗[𝕜] IterTensor 𝕜 h n) →ₗ[𝕜] (⨂[𝕜] (_ : Fin (n + 1)), h) from
      TensorProduct.lift blin

/-- `piTensorOfIter 0 ⟨c⟩ = c • tprod Fin.elim0`. -/
@[simp]
theorem piTensorOfIter_zero (c : ULift.{u_h} 𝕜) :
    piTensorOfIter 𝕜 h 0 c =
      c.down • PiTensorProduct.tprod 𝕜 (Fin.elim0 : Fin 0 → h) :=
  rfl

/-- `piTensorOfIter (n+1) (v ⊗ₜ w) = prepend v (piTensorOfIter n w)`. -/
@[simp]
theorem piTensorOfIter_succ_tmul (n : ℕ) (v : h) (w : IterTensor 𝕜 h n) :
    piTensorOfIter 𝕜 h (n + 1)
        (show h ⊗[𝕜] IterTensor 𝕜 h n from v ⊗ₜ[𝕜] w) =
      prepend 𝕜 h n v (piTensorOfIter 𝕜 h n w) := by
  -- Reduce LHS: piTensorOfIter (n+1) is TensorProduct.lift of a bilinear blin.
  -- TensorProduct.lift bil (v ⊗ₜ w) = bil v w by TensorProduct.lift.tmul.
  -- bil v w = (((LinearMap.llcomp 𝕜 ..).flip prev).comp (prependLinear)) v w
  --        = ((LinearMap.llcomp 𝕜 ..).flip prev) (prependLinear v) w
  --        = (LinearMap.llcomp 𝕜 ..) (prependLinear v) prev w
  --        = (prependLinear v).comp prev w  -- llcomp definition
  --        = (prepend v) (prev w)
  show (TensorProduct.lift
          (((LinearMap.llcomp 𝕜 (IterTensor 𝕜 h n) _ _).flip
              (piTensorOfIter 𝕜 h n)).comp (prependLinear 𝕜 h n)))
        (v ⊗ₜ[𝕜] w) =
      prepend 𝕜 h n v (piTensorOfIter 𝕜 h n w)
  rw [TensorProduct.lift.tmul]
  simp only [LinearMap.coe_comp, Function.comp_apply, LinearMap.flip_apply,
             LinearMap.llcomp_apply, prependLinear_apply]

/-! ## Step 3: `piTensorOfIter` is a left inverse to `elemMap` -/

/-- Key lemma: `piTensorOfIter (elemTensor f) = tprod f`, by induction on `n`. -/
theorem piTensorOfIter_elemTensor :
    ∀ (n : ℕ) (f : Fin n → h),
      piTensorOfIter 𝕜 h n (elemTensor 𝕜 h n f) = PiTensorProduct.tprod 𝕜 f
  | 0, f => by
    -- elemTensor 0 f = ⟨1⟩ : ULift 𝕜
    -- piTensorOfIter 0 ⟨1⟩ = 1 • tprod Fin.elim0 = tprod Fin.elim0 = tprod f
    -- Since f : Fin 0 → h, f = Fin.elim0 (function ext on empty type).
    change piTensorOfIter 𝕜 h 0 (ULift.up (1 : 𝕜)) = _
    simp only [piTensorOfIter_zero, ULift.down_up, one_smul]
    -- Goal: tprod Fin.elim0 = tprod f, where f : Fin 0 → h.
    congr
    funext i
    exact Fin.elim0 i
  | n + 1, f => by
    letI : NormedAddCommGroup (IterTensor 𝕜 h n) := instNormedAddCommGroup 𝕜 h n
    letI : InnerProductSpace 𝕜 (IterTensor 𝕜 h n) := instInnerProductSpace 𝕜 h n
    -- elemTensor (n+1) f = f 0 ⊗ₜ elemTensor n (Fin.tail f)
    change piTensorOfIter 𝕜 h (n + 1)
        (show h ⊗[𝕜] IterTensor 𝕜 h n from
          f 0 ⊗ₜ[𝕜] elemTensor 𝕜 h n (Fin.tail f)) = _
    rw [piTensorOfIter_succ_tmul]
    rw [piTensorOfIter_elemTensor n (Fin.tail f)]
    rw [prepend_tprod]
    -- Goal: tprod (Fin.cons (f 0) (Fin.tail f)) = tprod f
    congr
    exact Fin.cons_self_tail f

/-- `piTensorOfIter` composed with `elemMap` is the identity on `⨂[𝕜] (Fin n), h`. -/
theorem piTensorOfIter_comp_elemMap (n : ℕ) :
    (piTensorOfIter 𝕜 h n).comp (elemMap 𝕜 h n) = LinearMap.id := by
  -- By PiTensorProduct.lift.unique', it suffices to check on pure tensors.
  -- (piTensorOfIter ∘ elemMap) (tprod f) = piTensorOfIter (elemTensor f) = tprod f.
  ext f
  simp only [LinearMap.compMultilinearMap_apply, LinearMap.coe_comp,
             Function.comp_apply, elemMap_tprod, piTensorOfIter_elemTensor,
             LinearMap.id_coe, id_eq]

/-- `piTensorOfIter` applied after `elemMap` gives back the input.
    Direct corollary of `piTensorOfIter_comp_elemMap`. -/
theorem piTensorOfIter_elemMap (n : ℕ) (a : ⨂[𝕜] (_ : Fin n), h) :
    piTensorOfIter 𝕜 h n (elemMap 𝕜 h n a) = a := by
  have h := piTensorOfIter_comp_elemMap 𝕜 h n
  exact LinearMap.congr_fun h a

/-- **`elemMap` is injective.** Direct from the existence of a left inverse. -/
theorem elemMap_injective (n : ℕ) :
    Function.Injective (elemMap 𝕜 h n) := by
  refine Function.LeftInverse.injective (g := piTensorOfIter 𝕜 h n) ?_
  intro a
  exact piTensorOfIter_elemMap 𝕜 h n a

/-! ## Step 4: average map and the `mk' (avg a) = (n!) • mk' a` identity -/

/-- The averaging map `avg = ∑_σ reindex σ.symm` on `⨂[𝕜] (Fin n), h`.
    On a pure tensor: `avg (tprod f) = ∑_σ tprod (f ∘ σ)`. -/
noncomputable def avgPiTensor (n : ℕ) :
    (⨂[𝕜] (_ : Fin n), h) →ₗ[𝕜] (⨂[𝕜] (_ : Fin n), h) :=
  ∑ σ : Equiv.Perm (Fin n),
    (PiTensorProduct.reindex 𝕜 (s := fun _ : Fin n => h) σ.symm).toLinearMap

/-- `avgPiTensor` on a pure tensor equals the sum of permuted pure tensors. -/
theorem avgPiTensor_tprod (n : ℕ) (f : Fin n → h) :
    avgPiTensor 𝕜 h n (PiTensorProduct.tprod 𝕜 f) =
      ∑ σ : Equiv.Perm (Fin n),
        PiTensorProduct.tprod 𝕜 (fun i => f (σ i)) := by
  unfold avgPiTensor
  simp only [LinearMap.coe_sum, Finset.sum_apply, LinearEquiv.coe_coe,
             PiTensorProduct.reindex_tprod, Equiv.symm_symm]

/-! ## Step 5: `symMap = elemMap ∘ avgPiTensor` -/

/-- `symMap` factors as `elemMap ∘ avgPiTensor`. -/
theorem symMap_eq_elemMap_comp_avg (n : ℕ) :
    symMap 𝕜 h n =
      (elemMap 𝕜 h n).comp (avgPiTensor 𝕜 h n) := by
  -- Both sides are linear `(⨂[𝕜] (Fin n), h) → IterTensor 𝕜 h n`.
  -- By `PiTensorProduct.ext`, equality on pure tensors suffices.
  ext f
  simp only [LinearMap.compMultilinearMap_apply, LinearMap.coe_comp,
             Function.comp_apply, avgPiTensor_tprod, map_sum]
  -- Goal: symMap (tprod f) = ∑_σ elemMap (tprod (f ∘ σ))
  unfold symMap
  rw [PiTensorProduct.lift.tprod]
  -- Goal: symTensorMulti 𝕜 h n f = ∑_σ elemMap (tprod (fun i => f (σ i)))
  unfold symTensorMulti
  rw [MultilinearMap.sum_apply]
  refine Finset.sum_congr rfl fun σ _ => ?_
  rw [MultilinearMap.domDomCongr_apply, elemTensorMulti_apply, elemMap_tprod]

/-- Direct evaluation: `symMap a = elemMap (avgPiTensor a)`. -/
theorem symMap_eq_elemMap_avg (n : ℕ) (a : ⨂[𝕜] (_ : Fin n), h) :
    symMap 𝕜 h n a = elemMap 𝕜 h n (avgPiTensor 𝕜 h n a) := by
  have h := symMap_eq_elemMap_comp_avg 𝕜 h n
  exact LinearMap.congr_fun h a

/-! ## Step 6 & 7: Specialise to ℂ (universe-restricted)

  `SymmetricPower.Rel` requires `R` and `ι` to share a universe. Since
  `Fin n : Type 0` and `ℂ : Type 0`, the constructions below are over `ℂ`
  with arbitrary `Hℂ : Type 0` (which works in practice; PhysProof's
  `BosonNParticleSpace` uses `Hℂ := L²(ℝ³, dΩ_m) : Type 0`).

  Using `Type 0` here matches the universe constraint imposed by
  `SymmetricPower 𝕜 ι M` (need `𝕜` and `ι` in the same universe). -/

/-- `mk (avgPiTensor a) = (Card Perm) • mk a` in `Sym[ℂ]^n Hℂ`.

    Universe-polymorphic: `Hℂ : Type u_h` with constraints providing
    `NormedAddCommGroup` and `InnerProductSpace ℂ`. -/
theorem mk_avg_complex (Hℂ : Type u_h) [NormedAddCommGroup Hℂ]
    [InnerProductSpace ℂ Hℂ] (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), Hℂ) :
    SymmetricPower.mk ℂ (Fin n) Hℂ (avgPiTensor ℂ Hℂ n a) =
      (Fintype.card (Equiv.Perm (Fin n)) : ℂ) •
        SymmetricPower.mk ℂ (Fin n) Hℂ a := by
  refine a.induction_on' ?_ ?_
  · intro c f
    rw [PiTensorProduct.tprodCoeff_eq_smul_tprod]
    -- Goal: mk (avgPiTensor (c • tprod f)) = (Card Perm) • mk (c • tprod f)
    -- Use linearity: avgPiTensor is linear, mk is linear.
    rw [map_smul, avgPiTensor_tprod, map_smul]
    -- Goal: c • mk (∑ σ, tprod (f ∘ σ)) = (Card Perm) • c • mk (tprod f)
    rw [map_sum]
    -- Goal: c • ∑ σ, mk (tprod (f ∘ σ)) = (Card Perm) • c • mk (tprod f)
    have key : ∀ σ : Equiv.Perm (Fin n),
        SymmetricPower.mk ℂ (Fin n) Hℂ
          (PiTensorProduct.tprod ℂ (fun i => f (σ i))) =
        SymmetricPower.mk ℂ (Fin n) Hℂ
          (PiTensorProduct.tprod ℂ f) := by
      intro σ
      exact SymmetricPower.tprod_equiv σ f
    rw [Finset.sum_congr rfl (fun σ _ => key σ)]
    rw [Finset.sum_const, Finset.card_univ]
    -- Goal: c • (Fintype.card ... : ℕ) • mk(tprod f) = (Card : ℂ) • mk(c • tprod f)
    -- Push c • through mk on RHS (linearity).
    rw [map_smul]
    -- Goal: c • Card • mk(tprod f) = ↑Card • c • mk(tprod f)
    -- Convert nsmul to ℂ-scalar.
    rw [show ((Fintype.card (Equiv.Perm (Fin n)) : ℕ) •
          SymmetricPower.mk ℂ (Fin n) Hℂ (PiTensorProduct.tprod ℂ f)) =
        ((Fintype.card (Equiv.Perm (Fin n)) : ℂ) •
          SymmetricPower.mk ℂ (Fin n) Hℂ (PiTensorProduct.tprod ℂ f))
        from (Nat.cast_smul_eq_nsmul ℂ _ _).symm]
    rw [smul_comm c]
  · intro x y ihx ihy
    rw [map_add, map_add, ihx, ihy, map_add, smul_add]

/-! ## Step 7: The `symMap_descent_injective` theorem (retires the axiom) -/

/-- **Retirement of the session-233 Mathlib-debt axiom `symMap_descent_injective`.**

    If `symMap a = 0` in `IterTensor ℂ Hℂ n`, then the image of `a` under
    the canonical map to `Sym[ℂ]^n Hℂ` (i.e., `mk' a`) is zero.

    Stated using the `SymmetricPower.mk` formulation for typeclass clarity.
    See `symMap_descent_injective_addCon` for the `addCon.mk'` formulation
    that exactly matches the original axiom signature. -/
theorem symMap_descent_injective_thm (Hℂ : Type u_h) [NormedAddCommGroup Hℂ]
    [InnerProductSpace ℂ Hℂ] (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), Hℂ) :
    PhysProof.symMap ℂ Hℂ n a = 0 →
    SymmetricPower.mk ℂ (Fin n) Hℂ a = 0 := by
  intro hsymMap
  -- Step 1: symMap a = elemMap (avgPiTensor a).
  rw [symMap_eq_elemMap_avg] at hsymMap
  -- Step 2: elemMap injective ⟹ avgPiTensor a = 0.
  have hAvgEq : avgPiTensor ℂ Hℂ n a = 0 := by
    have hinj := elemMap_injective ℂ Hℂ n
    have h0 : elemMap ℂ Hℂ n (0 : ⨂[ℂ] (_ : Fin n), Hℂ) = 0 := map_zero _
    exact hinj (by rw [hsymMap, h0])
  -- Step 3: apply mk to both sides of hAvgEq.
  have hmkAvg : SymmetricPower.mk ℂ (Fin n) Hℂ (avgPiTensor ℂ Hℂ n a) = 0 := by
    rw [hAvgEq]
    exact map_zero _
  -- Step 4: use mk_avg_complex to convert LHS to (n!) • mk' a.
  rw [mk_avg_complex] at hmkAvg
  -- Step 5: (n!) ≠ 0 in ℂ; cancel.
  have hN_ne : (Fintype.card (Equiv.Perm (Fin n)) : ℂ) ≠ 0 := by
    exact_mod_cast Nat.pos_iff_ne_zero.mp Fintype.card_pos
  exact (smul_eq_zero.mp hmkAvg).resolve_left hN_ne

/-- The `addCon.mk'`-form of `symMap_descent_injective_thm`, matching the
    exact signature of the original `symMap_descent_injective` axiom. -/
theorem symMap_descent_injective_addCon (Hℂ : Type u_h) [NormedAddCommGroup Hℂ]
    [InnerProductSpace ℂ Hℂ] (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), Hℂ) :
    PhysProof.symMap ℂ Hℂ n a = 0 →
    ((addConGen (SymmetricPower.Rel ℂ (Fin n) Hℂ)).mk' a :
        Sym[ℂ] (Fin n) Hℂ) = 0 :=
  symMap_descent_injective_thm Hℂ n a

end PhysProof
