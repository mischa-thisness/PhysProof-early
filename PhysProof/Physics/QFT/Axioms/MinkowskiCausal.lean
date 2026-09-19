/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: minkowski_causal
label: Minkowski is a causal order
phase: 6
difficulty: medium
blocks: causal_structure
blockedBy: causal_structure
desc: The proof that flat spacetime's causal relation really is a HasCausalOrder — reflexive and transitive. Transitivity is the reverse triangle inequality for causal vectors, reduced here to the Lagrange identity and closed without square roots.
relevance: Session 792 built the HasCausalOrder interface and left the Minkowski instance explicitly unclaimed, naming transitivity as its own brick. This is that brick. Without it the interface is an empty vocabulary; with it, the Haag-Kastler locality axiom is not merely typeable but typeable at the spacetime the recovery theorem is actually about.
ref: PhysProof/Physics/QFT/Axioms/CausalStructure.lean, PhysProof/Foundations/Convention.lean
links:
  - Wikipedia: Causal structure | https://en.wikipedia.org/wiki/Causal_structure | wikipedia
  - Hawking & Ellis, The Large Scale Structure of Space-Time | https://doi.org/10.1017/CBO9780511524646 | textbook
integrity: 100
findings: 0
contagion: 0
---
# Minkowski is a causal order

Flat spacetime's causal relation satisfies the `HasCausalOrder` laws.
-/

/- NARRATIVE
Session 792 built `HasCausalOrder` as the interface the LCQFT layer was missing, and
deliberately left the Minkowski instance unclaimed: reflexivity is immediate, but
transitivity is the reverse triangle inequality for causal vectors, which is genuine
Lorentzian work rather than an unfolding. This module is that brick.

The mathematics is smaller than its reputation once the signature is written out.
`lorentzInner` is concrete — `⟪x,y⟫ = −x₀y₀ + x₁y₁ + x₂y₂ + x₃y₃` on `Fin 4 → ℝ` — so
"future-pointing causal" says exactly `0 ≤ u₀` and `u₁² + u₂² + u₃² ≤ u₀²`. Transitivity
needs `⟪u,v⟫ ≤ 0` for two such vectors, i.e. `u₁v₁ + u₂v₂ + u₃v₃ ≤ u₀v₀`, and squaring both
sides turns that into three-variable Cauchy–Schwarz:

  (Σ uᵢvᵢ)² ≤ (Σ uᵢ²)(Σ vᵢ²) ≤ u₀²v₀²

The first inequality is the Lagrange identity, whose defect is a sum of exactly three
squares — `(u₁v₂−u₂v₁)² + (u₁v₃−u₃v₁)² + (u₂v₃−u₃v₂)²` — so the whole argument goes through
`nlinarith` with those three hints and **no square roots anywhere**. That is worth recording:
the textbook proof reaches for `‖u⃗‖ ≤ u₀` and then Cauchy–Schwarz on norms, and the square
roots are exactly what makes it awkward to formalize. Squaring first avoids them.

The instance is on `Fin 4 → ℝ`, which is what `MinkowskiSpace` unfolds to. Nothing here
attaches a causal order to `GlobHypSpacetime` — that remains `prop-2026-08-05-005`.
-/

/- PLAIN
"One event can affect another" means a signal — at most light-speed — gets from the first to
the second. For that to be a sensible notion of *order*, two things must hold: every event
can affect itself, and if A can affect B and B can affect C, then A can affect C. The second
is the one with content: it says light-speed travel composes, that you cannot chain two
legal journeys into an illegal one.

Written out in coordinates it becomes a statement about three numbers being smaller than
another three, and the whole thing collapses to a classical algebraic identity: a certain
quantity equals a sum of three squares, and squares are never negative. No geometry, no
square roots — just the observation that something is a sum of squares and therefore cannot
be negative.
confidence: 88
breaks: The "signal" picture suggests something travelling, but the proof never mentions
paths or time evolution — it is a static inequality between two coordinate vectors. And
"at most light-speed" is the *conclusion* of the causal condition, not an input: what is
assumed is the sign of a quadratic form.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="70" x2="40" y2="44" stroke="var(--text2)"/>
  <line x1="66" y1="70" x2="40" y2="44" stroke="var(--text2)"/>
  <circle cx="40" cy="70" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="26" y1="44" x2="40" y2="30" stroke="var(--text2)"/>
  <line x1="54" y1="44" x2="40" y2="30" stroke="var(--text2)"/>
  <circle cx="40" cy="44" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="30" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <path d="M46 68 Q62 50 46 32" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M46 32 l0 5 m0 -5 l-5 1" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="8" y="8" width="14" height="14" rx="1.5" stroke="var(--green)"/>
  <rect x="26" y="8" width="14" height="14" rx="1.5" stroke="var(--green)"/>
  <rect x="44" y="8" width="14" height="14" rx="1.5" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Hawking, S. W. & Ellis, G. F. R., "The Large Scale Structure of Space-Time" (CUP, 1973)
  url: https://doi.org/10.1017/CBO9780511524646
  "Ch. 6 — causal structure; the transitivity of the causal relation on Minkowski space"

REFERENCE: PhysProof/Physics/QFT/Axioms/CausalStructure.lean
  "The HasCausalOrder interface this module supplies the flat-spacetime instance of"

REFERENCE: PhysProof/Foundations/Convention.lean
  "lorentzInner and minkowskiMetric — the (-,+,+,+) signature fixed project-wide"
-/

import PhysProof.Physics.QFT.Axioms.CausalStructure
import PhysProof.Foundations.Convention
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

namespace PhysProof


/-- `lorentzInner` written out in coordinates: `⟪x,y⟫ = −x₀y₀ + x₁y₁ + x₂y₂ + x₃y₃`.

The definition goes through `Matrix.diagonal` and `mulVec`, which is the right shape for
index gymnastics and the wrong shape for arithmetic. Everything below uses this form. -/
theorem lorentzInner_apply (x y : Fin 4 → ℝ) :
    lorentzInner x y = -(x 0 * y 0) + x 1 * y 1 + x 2 * y 2 + x 3 * y 3 := by
  have h1 : ((1 : Fin 4) = 0) = False := by decide
  have h2 : ((2 : Fin 4) = 0) = False := by decide
  have h3 : ((3 : Fin 4) = 0) = False := by decide
  simp only [lorentzInner, minkowskiMetric, Matrix.mulVec_diagonal, dotProduct,
    Fin.sum_univ_four, h1, h2, h3, if_false, if_true, eq_self_iff_true]
  ring

/-- **A vector is future-pointing causal** when its time component is nonnegative and its
Lorentz square is nonpositive — the coordinate form of "a signal can travel along it". -/
def FuturePointingCausal (u : Fin 4 → ℝ) : Prop :=
  0 ≤ u 0 ∧ lorentzInner u u ≤ 0

/-- **The key inequality: the Lorentz product of two future-pointing causal vectors is
nonpositive.**

This is where the physics lives — it is the statement that two legal signals cannot combine
into an illegal one, and it is the only nontrivial step in transitivity.

The proof squares before comparing, which is the trick worth keeping. Writing the causal
condition as `‖u⃗‖ ≤ u₀` and applying Cauchy–Schwarz to norms drags square roots through
every step; comparing `(Σ uᵢvᵢ)²` against `(Σ uᵢ²)(Σ vᵢ²)` instead is polynomial, and the
gap between them is the Lagrange identity — a sum of exactly three squares, supplied below
as the `nlinarith` hints. -/
theorem lorentzInner_nonpos_of_futureCausal {u v : Fin 4 → ℝ}
    (hu : FuturePointingCausal u) (hv : FuturePointingCausal v) :
    lorentzInner u v ≤ 0 := by
  obtain ⟨hu0, huc⟩ := hu
  obtain ⟨hv0, hvc⟩ := hv
  rw [lorentzInner_apply] at huc hvc ⊢
  nlinarith [sq_nonneg (u 1 * v 2 - u 2 * v 1), sq_nonneg (u 1 * v 3 - u 3 * v 1),
    sq_nonneg (u 2 * v 3 - u 3 * v 2), sq_nonneg (u 1 * v 1 + u 2 * v 2 + u 3 * v 3),
    mul_nonneg hu0 hv0, sq_nonneg (u 0 * v 0 - u 1 * v 1 - u 2 * v 2 - u 3 * v 3),
    sq_nonneg (u 0 * v 0 + u 1 * v 1 + u 2 * v 2 + u 3 * v 3)]

/-- **The causal relation on Minkowski space**: `x` can send a signal to `y`. This is the
relation `DoubleCone` and `causalComplement` in `HaagKastler.lean` are built from, named
here so it can be shown to satisfy the `HasCausalOrder` laws. -/
def MinkowskiPrecedes (x y : Fin 4 → ℝ) : Prop :=
  x 0 ≤ y 0 ∧ lorentzInner (y - x) (y - x) ≤ 0

/-- Reflexivity: an event can signal itself. The difference vector is zero, so both clauses
are immediate. -/
theorem minkowskiPrecedes_refl (x : Fin 4 → ℝ) : MinkowskiPrecedes x x := by
  refine ⟨le_refl _, ?_⟩
  simp [lorentzInner_apply]

/-- A causal step is future-pointing causal as a difference vector — repackaging, but it is
the form the key inequality consumes. -/
theorem futurePointingCausal_sub {x y : Fin 4 → ℝ} (h : MinkowskiPrecedes x y) :
    FuturePointingCausal (y - x) := by
  refine ⟨?_, h.2⟩
  have := h.1
  simp only [Pi.sub_apply]
  linarith

/-- **Transitivity: causal influence composes.** If `x` can signal `y` and `y` can signal
`z`, then `x` can signal `z`.

The time components chain by `linarith`. The causal clause is where the work is:
`z - x = (z - y) + (y - x)`, so its Lorentz square expands to the two known-nonpositive
squares plus twice the cross term, and
`lorentzInner_nonpos_of_futureCausal` makes that cross term nonpositive too. -/
theorem minkowskiPrecedes_trans {x y z : Fin 4 → ℝ}
    (hxy : MinkowskiPrecedes x y) (hyz : MinkowskiPrecedes y z) :
    MinkowskiPrecedes x z := by
  refine ⟨le_trans hxy.1 hyz.1, ?_⟩
  have hcross := lorentzInner_nonpos_of_futureCausal
    (futurePointingCausal_sub hxy) (futurePointingCausal_sub hyz)
  have h1 := hxy.2
  have h2 := hyz.2
  rw [lorentzInner_apply] at hcross h1 h2 ⊢
  simp only [Pi.sub_apply] at hcross h1 h2 ⊢
  nlinarith [hcross, h1, h2]

/-- **Minkowski space is a causal order.** The instance that makes
`SpacelikeSeparatedRegions` — and therefore `localityIsTypeable` — bite on flat spacetime,
which is the spacetime the Haag–Kastler recovery theorem is actually about. -/
instance : HasCausalOrder (Fin 4 → ℝ) where
  causallyPrecedes := MinkowskiPrecedes
  refl := minkowskiPrecedes_refl
  trans := minkowskiPrecedes_trans

/-- Sanity check that the instance is not degenerate: the origin and a unit-time-separated
event really are causally related, so the order is inhabited by a nontrivial pair. -/
example : causallyPrecedes (0 : Fin 4 → ℝ) ![1, 0, 0, 0] := by
  refine ⟨by norm_num, ?_⟩
  rw [lorentzInner_apply]
  norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons]

/-- And that spacelike separation is genuinely achieved: two events at the same time,
displaced in space, are spacelike separated — neither precedes the other. This is the
witness that `SpacelikeSeparated` is not vacuous on Minkowski space. -/
theorem spacelikeSeparated_spatial_displacement :
    SpacelikeSeparated (0 : Fin 4 → ℝ) ![0, 1, 0, 0] := by
  constructor
  · rintro ⟨-, hc⟩
    rw [lorentzInner_apply] at hc
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
      Matrix.head_cons] at hc
  · rintro ⟨-, hc⟩
    rw [lorentzInner_apply] at hc
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
      Matrix.head_cons] at hc

/-! ### Poincaré covariance of the causal order — session 794

The third of the three properties session 791 found missing from the LCQFT layer. It does
**not** need the spin cover `PoincareCover` that `WightmanAxioms.lean` carries: covariance
of the *causal order* is a statement about a map preserving a quadratic form and a time
direction, and that is all the two theorems below use. -/

/-- **A Lorentz map**: additive on differences, and preserving the Lorentz form.

Stated over differences rather than as full linearity because that is exactly what the
causal order sees — `MinkowskiPrecedes` mentions `y - x` and nothing else — so demanding
linearity would be assuming more than the theorem uses. -/
structure IsLorentzMap (L : (Fin 4 → ℝ) → (Fin 4 → ℝ)) : Prop where
  /-- `L` carries differences to differences. -/
  map_sub : ∀ x y, L (x - y) = L x - L y
  /-- `L` preserves the Lorentz form — the defining property. -/
  map_inner : ∀ x y, lorentzInner (L x) (L y) = lorentzInner x y

/-- **Inhabitation guard (session 905).** The identity is a Lorentz map — the unit of the
Lorentz group, and the degenerate witness: both fields close by `rfl`, so this carries no
boost, rotation, or reflection content whatever. It is here so the witness census sees a
named producer of `IsLorentzMap` (until this session the structure had no witness anywhere
in the tree, named or anonymous). A `theorem` rather than a `def`, since the structure is
`Prop`-valued and a proof is the witness. The non-degenerate witnesses are `isLorentzMap_neg`
and `isLorentzMap_boostX` below. -/
theorem isLorentzMap_id : IsLorentzMap (id : (Fin 4 → ℝ) → (Fin 4 → ℝ)) where
  map_sub _ _ := rfl
  map_inner _ _ := rfl

/-- **Total inversion is a Lorentz map.** Lifted (session 905) from the first clause of
`timeReversal_preserves_form_but_reverses_order` below, which already proved `map_inner` for
negation without packaging it as an `IsLorentzMap`. This is the first non-identity witness,
and it is exactly the one that shows `IsLorentzMap` alone does not entail `IsOrthochronous`:
`x ↦ -x` preserves the form and reverses every causal relation. Still a discrete element of
the Lorentz group — no continuous (boost) content; see `isLorentzMap_boostX` for that. -/
theorem isLorentzMap_neg : IsLorentzMap (fun x : Fin 4 → ℝ => -x) where
  map_sub x y := by
    funext i; simp only [Pi.neg_apply, Pi.sub_apply]; ring
  map_inner x y := by
    simp only [lorentzInner_apply, Pi.neg_apply]; ring

/-- **A pure boost along the `x¹` axis with rapidity `η`**, written in the `(-,+,+,+)`
coordinates of `lorentzInner`: `(t, x) ↦ (cosh η · t + sinh η · x, sinh η · t + cosh η · x)`,
transverse coordinates untouched. Session 905, as the non-degenerate `IsLorentzMap` witness. -/
noncomputable def boostX (η : ℝ) (x : Fin 4 → ℝ) : Fin 4 → ℝ :=
  ![Real.cosh η * x 0 + Real.sinh η * x 1, Real.sinh η * x 0 + Real.cosh η * x 1, x 2, x 3]

/-- **Every `x¹`-boost is a Lorentz map** — the witness with physical content: a
one-parameter family of continuous, non-identity elements of the Lorentz group, so the
consumers `minkowskiPrecedes_lorentz_invariant` and `IsLorentzMap.isCausalSymmetry` are
quantifying over the frame changes they were written about. `map_sub` is linearity of the
matrix; `map_inner` is `cosh² η − sinh² η = 1`, applied through the `linear_combination`
coefficient `x¹y¹ − x⁰y⁰` — the boost rotates the `(t, x¹)` plane hyperbolically and the
form's `(−, +)` block is exactly what that rotation preserves. -/
theorem isLorentzMap_boostX (η : ℝ) : IsLorentzMap (boostX η) where
  map_sub x y := by
    funext i
    fin_cases i <;> simp [boostX] <;> ring
  map_inner x y := by
    simp only [lorentzInner_apply, boostX, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.head_cons, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons]
    linear_combination (x 1 * y 1 - x 0 * y 0) * Real.cosh_sq_sub_sinh_sq η

/-- **Orthochronous**: `L` preserves the future direction on causal vectors.

This is the clause that rules out time reversal. Preserving the Lorentz form alone is not
enough — `x ↦ -x` preserves it and reverses every causal relation — so covariance of an
*order* needs strictly more than invariance of the form. -/
def IsOrthochronous (L : (Fin 4 → ℝ) → (Fin 4 → ℝ)) : Prop :=
  ∀ u, FuturePointingCausal u → 0 ≤ (L u) 0

/-- The identity is orthochronous — with `isLorentzMap_id`, the pair of hypotheses
`(hL, hO)` that `minkowskiPrecedes_lorentz_invariant` takes is jointly instantiable, so that
theorem is not vacuous. Degenerate in the same sense as `isLorentzMap_id`. -/
theorem isOrthochronous_id : IsOrthochronous (id : (Fin 4 → ℝ) → (Fin 4 → ℝ)) :=
  fun _ hu => hu.1

/-- **Every `x¹`-boost is orthochronous** — the non-degenerate joint instantiation of
`(hL, hO)`. A future-pointing causal `u` has `|u¹| ≤ u⁰`, and `cosh η ≥ |sinh η|`, so
`cosh η · u⁰ + sinh η · u¹ ≥ 0`. The proof squares rather than takes absolute values, in the
spirit of `lorentzInner_nonpos_of_futureCausal`: if the image time component were negative,
its square would be bounded by `sinh² η · (u¹)² ≤ sinh² η · (u⁰)²`, forcing
`(cosh² η − sinh² η) · (u⁰)² < 0`, which `cosh² − sinh² = 1` forbids. -/
theorem isOrthochronous_boostX (η : ℝ) : IsOrthochronous (boostX η) := by
  intro u hu
  obtain ⟨hu0, huc⟩ := hu
  rw [lorentzInner_apply] at huc
  simp only [boostX, Matrix.cons_val_zero]
  have hcs := Real.cosh_sq_sub_sinh_sq η
  have hc := Real.cosh_pos η
  by_contra hneg
  push_neg at hneg
  nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3), sq_nonneg (Real.sinh η),
    mul_pos hc hc, sq_nonneg (Real.cosh η * u 0 + Real.sinh η * u 1),
    sq_nonneg (Real.sinh η * u 0 + Real.cosh η * u 1),
    mul_nonneg hc.le hu0, sq_nonneg (Real.cosh η * u 1 + Real.sinh η * u 0)]

/-- **The causal order is Lorentz covariant.** An orthochronous Lorentz map carries causal
pairs to causal pairs — observers related by a boost agree about what can influence what,
which is the content of "Einstein causality is frame-independent".

Both clauses transfer for different reasons, and it is worth separating them: the causal
clause because `L` preserves the form, the time clause because `L` is orthochronous. Drop
either hypothesis and the theorem fails — time reversal is the counterexample to dropping
the second. -/
theorem minkowskiPrecedes_lorentz_invariant {L : (Fin 4 → ℝ) → (Fin 4 → ℝ)}
    (hL : IsLorentzMap L) (hO : IsOrthochronous L) {x y : Fin 4 → ℝ}
    (h : MinkowskiPrecedes x y) : MinkowskiPrecedes (L x) (L y) := by
  have hfc : FuturePointingCausal (y - x) := futurePointingCausal_sub h
  constructor
  · have hpos := hO _ hfc
    rw [hL.map_sub] at hpos
    simp only [Pi.sub_apply] at hpos
    linarith
  · rw [← hL.map_sub, hL.map_inner]
    exact h.2

/-- **The causal order is translation invariant.** Shifting the origin changes no causal
relation — immediate, because `MinkowskiPrecedes` sees only differences, which is the same
structural fact that let `IsLorentzMap` be stated over differences above. -/
theorem minkowskiPrecedes_translation_invariant (a : Fin 4 → ℝ) {x y : Fin 4 → ℝ}
    (h : MinkowskiPrecedes x y) : MinkowskiPrecedes (x + a) (y + a) := by
  constructor
  · simp only [Pi.add_apply]
    linarith [h.1]
  · have hdiff : (y + a) - (x + a) = y - x := by
      funext i; simp only [Pi.add_apply, Pi.sub_apply]; ring
    rw [hdiff]
    exact h.2

/-- **Time reversal is the sharp counterexample**, and it is why `IsOrthochronous` is not
decoration: negation preserves the Lorentz form exactly, yet reverses every nontrivial
causal relation. Exhibited on a concrete pair so the necessity of the hypothesis is a
theorem rather than a remark. -/
theorem timeReversal_preserves_form_but_reverses_order :
    (∀ x y : Fin 4 → ℝ, lorentzInner (-x) (-y) = lorentzInner x y) ∧
    ¬ MinkowskiPrecedes (-(0 : Fin 4 → ℝ)) (-(![1, 0, 0, 0] : Fin 4 → ℝ)) := by
  constructor
  · intro x y
    simp only [lorentzInner_apply, Pi.neg_apply]
    ring
  · rintro ⟨ht, -⟩
    simp only [Pi.neg_apply, Pi.zero_apply, neg_zero] at ht
    norm_num [Matrix.cons_val_zero] at ht

-- ============================================================
-- Mechanical-honesty guards (session 793)
--
-- The whole point of this module is that flat spacetime's causal order is PROVED, not
-- postulated: every result below rests on classical logic alone, so the instance carries
-- no project axiom into anything that consumes it.
assert_no_sorry MinkowskiPrecedes
assert_no_sorry FuturePointingCausal
assert_pure_kernel lorentzInner_apply
assert_pure_kernel lorentzInner_nonpos_of_futureCausal
assert_pure_kernel minkowskiPrecedes_refl
assert_pure_kernel minkowskiPrecedes_trans
assert_pure_kernel spacelikeSeparated_spatial_displacement
-- s794: Poincaré covariance of the causal order — the third of the three properties
-- s791 found missing. Note the counterexample theorem is guarded too: it is what makes
-- IsOrthochronous load-bearing rather than decorative.
assert_pure_kernel minkowskiPrecedes_lorentz_invariant
assert_pure_kernel minkowskiPrecedes_translation_invariant
assert_pure_kernel timeReversal_preserves_form_but_reverses_order
-- s905: inhabitation guards for IsLorentzMap (witness census) — the identity, total
-- inversion, and the x¹-boost family, plus the orthochronous companions that make the
-- (hL, hO) hypothesis pair of the covariance theorem jointly instantiable.
assert_no_sorry isLorentzMap_id
assert_pure_kernel isLorentzMap_id
assert_no_sorry isLorentzMap_neg
assert_pure_kernel isLorentzMap_neg
assert_no_sorry isLorentzMap_boostX
assert_pure_kernel isLorentzMap_boostX
assert_no_sorry isOrthochronous_id
assert_pure_kernel isOrthochronous_id
assert_no_sorry isOrthochronous_boostX
assert_pure_kernel isOrthochronous_boostX
-- ============================================================

end PhysProof
