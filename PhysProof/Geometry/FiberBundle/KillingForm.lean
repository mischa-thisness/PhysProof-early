/- @dashboard
id: killing_form
label: su(3) Killing form (KillingForm)
phase: 2
difficulty: easy
blocks:
blockedBy: curvature
desc: Defines the Killing form K(X, Y) = trace(ad X ∘ ad Y) on the rescaled su(3) structure-constant algebra (gellMann) and pins three Cartan-plane values by kernel computation: K(T₃, T₃) = −3, K(e₇, e₇) = −9, K(T₃, e₇) = 0.
relevance: Session 468's normalization brick for the "Mercedes-star" Cartan geometry on the Yang–Mills gauge side. It separates two claims often conflated: T₃ and e₇ commute (a bracket fact) AND are Killing-orthogonal (a trace fact proved here) — yet have different Killing norms, the factor 3 being exactly the (√3)² rescaling of λ₈ that keeps gellMann rational. Packaged as killingForm_cartan_diagonal. Openly scoped: this file does not pin the non-Cartan diagonal or the V₃, U₃ values (the full 8×8 matrix on the e8 basis is killingForm_e8_matrix in SU3ColorFactors, session 1061), and the form is not yet lifted to Mathlib's BilinForm API.
ref: PhysProof/Geometry/FiberBundle/Curvature.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
  - Wikipedia: Gauge theory | https://en.wikipedia.org/wiki/Gauge_theory | wikipedia
---
# The Killing form on the su(3) Cartan plane

Kernel-checked trace computations on the structure-constant Lie algebra: the Cartan plane
spanned by T₃ and e₇ is Killing-orthogonal with diagonal entries −3 and −9 —
negative-definite as expected for a compact real form, but not uniformly normalised
(the √3 rescaling of the eighth generator). Sorry-free, no axioms; imported from
PhysProof.lean, and covering only the Cartan-plane entries.
-/
/- PLAIN
Inside the eight-dimensional space of strong-force charge rotations, this file uses the algebra's own built-in ruler to measure the two distinguished axes: they come out exactly **perpendicular**, but one measures sqrt 3 times longer than the other — a bookkeeping artifact of a rescaling chosen earlier to keep all the arithmetic in whole fractions.
confidence: 75
breaks: the built-in ruler assigns negative squared lengths on this compact algebra, so length really means the square root of minus the Killing value, and the axes are directions in an abstract algebra of symmetry generators, not in physical space.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="14" y="14" width="36" height="36" stroke="var(--text3)"/>
  <line x1="26" y1="14" x2="26" y2="50" stroke="var(--text3)" opacity="0.4"/>
  <line x1="38" y1="14" x2="38" y2="50" stroke="var(--text3)" opacity="0.4"/>
  <line x1="14" y1="26" x2="50" y2="26" stroke="var(--text3)" opacity="0.4"/>
  <line x1="14" y1="38" x2="50" y2="38" stroke="var(--text3)" opacity="0.4"/>
  <text x="17" y="23" font-size="7" fill="var(--green)" stroke="none">-3</text><text x="29" y="35" font-size="7" fill="var(--green)" stroke="none">-9</text><text x="42" y="47" font-size="7" fill="var(--green)" stroke="none">0</text>
  <text x="54" y="24" font-size="6" fill="var(--text2)" stroke="none">su(2)</text><text x="54" y="36" font-size="6" fill="var(--text2)" stroke="none">su(3)</text><text x="54" y="48" font-size="6" fill="var(--text2)" stroke="none">u(1)</text>
  <text x="8" y="64" font-size="7" fill="var(--text3)" stroke="none">negative values = compact symmetry,</text>
  <text x="8" y="73" font-size="7" fill="var(--text3)" stroke="none">the inner product gauge theory needs</text></svg>
-/


/-
# The Killing form on the su(3) Cartan plane

Session 468 iter B — the kernel-checked normalization brick for the
"Mercedes-star" Cartan story.

## What this file gives you

The structure-constant Lie algebra `gellMann` (rescaled `su(3)`,
`PhysProof.Geometry.FiberBundle.Curvature`) carries an adjoint action
`(ad X) Y = bracketSC gellMann X Y`. The **Killing form** is

```
K(X, Y) := trace(ad X ∘ ad Y).
```

In the standard basis `e₀, …, e₇` (with `e₇ = √3·λ₈` per the rescaling),
the trace is the sum-of-diagonal-components of the composed endomorphism.
This file defines `killingForm` on coordinate vectors `Fin 8 → ℝ` and pins
down its values on the Cartan-plane basis `{T₃, e₇} = {e₂, e₇}`.

## The three pinned values

| Pair          | K(X, Y) | Significance                                       |
|---------------|---------|----------------------------------------------------|
| K(T₃, T₃)     | -3      | T₃ self-norm (negative-definite on compact algebra) |
| K(e₇, e₇)     | -9      | e₇ self-norm — 3× T₃ because e₇ = √3·λ₈ rescaling   |
| K(T₃, e₇)     | 0       | Cartan generators are Killing-orthogonal           |

The factor-of-3 ratio `K(e₇, e₇) / K(T₃, T₃) = 3` is the price of
rationality: the rescaling that made `gm3raw` rational also made the
two Cartan-basis vectors have *different* Killing norms. The "Mercedes
star" — three Cartan directions at 2π/3 — is therefore a statement about
*normalised* directions, not the raw `(T₃, e₇)` basis. Specifically:
T₃ ⊥ e₇ in the Killing sense, but `|e₇|_K / |T₃|_K = √3`, so the
normalised pair is `(T₃, e₇/√3) = (T₃, λ₈)`.

## What this file does NOT yet do

* The non-Cartan diagonal (K(e_a, e_a) for a ∈ {0..6}) is not pinned in this
  file — the 64 entries are computable by the same simp + Fin.sum_univ_eight +
  norm_num pipeline but blow up its build cost. Since session 1061 the full
  8 × 8 matrix of this `killingForm` on the `e8` basis (−3 on e₀…e₆, −9 on e₇,
  0 off the diagonal) is proved as `killingForm_e8_matrix` in
  `PhysProof/Physics/QFT/SU3ColorFactors.lean`, which imports this file.
* V₃ and U₃ Killing values are not proved in this file. Hand-computation
  via bilinearity gives `K(V₃, V₃) = K(U₃, U₃) = -3` and
  `K(V₃, U₃) = -3/2`, so {V₃, U₃} are *not* Killing-orthogonal in the
  rescaled basis. The basis-coordinate orthogonality of `gellMann_v3_u3_commute`
  is a *bracket* statement (they commute as Cartan generators), not a
  Killing statement. The Mercedes-star geometry requires both pieces.
* The proper development would lift `killingForm` to a `BilinForm ℝ`
  and use Mathlib's `LinearMap.BilinForm` API. Kept linear-on-functions
  here for the minimal demo.

This file is imported from `PhysProof.lean`, so it is part of the root build.

REFERENCE:
- Humphreys, *Introduction to Lie Algebras and Representation Theory*,
  §5 (Killing form, Cartan's criterion).
- Fuchs & Schweigert, *Symmetries, Lie Algebras and Representations*,
  §6.4 (Killing form for compact real forms).
-/

import PhysProof.Geometry.FiberBundle.Curvature

namespace PhysProof.GaugeLieAlgebra

open PhysProof Finset

/-! ## The Cartan plane named vectors -/

/-- The third Gell-Mann generator (`T₃ = λ₃` in physics notation, `e₂` in
    the 0-indexed Lean basis). Cartan element of the isospin sub-`su(2)`. -/
noncomputable def T3 : Fin 8 → ℝ := e8 2

/-- The rescaled eighth Gell-Mann generator (`e₇ = √3 · λ₈` in physics
    notation; `e₇` in the 0-indexed Lean basis). The other Cartan element. -/
noncomputable def e7 : Fin 8 → ℝ := e8 7

/-! ## The Killing form

    `killingForm X Y := tr(ad X ∘ ad Y)`, where the trace is taken in the
    standard basis `e₀, …, e₇`. Concretely:

    ```
    killingForm X Y = ∑ k, [X, [Y, e_k]]_k
    ```

    For `X = e8 i` and `Y = e8 j` this recovers the `(i, j)` entry of the
    Killing matrix on the chosen basis. -/

/-- The Killing form on `gellMann`: `K(X, Y) := trace(ad X ∘ ad Y)` taken
    in the standard `e8`-basis of `Fin 8 → ℝ`. -/
noncomputable def killingForm (X Y : Fin 8 → ℝ) : ℝ :=
  ∑ k, (bracketSC gellMann X (bracketSC gellMann Y (e8 k))) k

/-! ## Pinned values on the Cartan plane -/

/-- **K(T₃, T₃) = -3.** The Killing norm-squared of `T₃` in the rescaled
    basis. Negative-definite as expected for a compact real form.

    The bare number `-3` is half the dual Coxeter number times the
    expected `2N = 6` of `su(3)`'s standard normalization, scaled by the
    `1/2` convention baked into `gm3raw` for sub-`su(2)` consistency. -/
theorem killingForm_T3_T3 : killingForm T3 T3 = -3 := by
  unfold killingForm T3
  rw [Fin.sum_univ_eight]
  simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
  norm_num

/-- **K(e₇, e₇) = -9.** Three times the magnitude of `K(T₃, T₃)`. The
    factor `3 = (√3)²` is precisely the rescaling `e₇ = √3 · λ₈` baked
    into `gm3raw`'s eighth-generator entries. The Cartan-basis pair
    `{T₃, e₇}` is therefore *not* uniformly normalised. -/
theorem killingForm_e7_e7 : killingForm e7 e7 = -9 := by
  unfold killingForm e7
  rw [Fin.sum_univ_eight]
  simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
  norm_num

/-- **K(T₃, e₇) = 0** — the **Cartan plane is Killing-orthogonal**.

    This is the kernel-checked version of the "Cartan basis is orthogonal"
    claim that previously lived as a basis-convention statement
    (`gellMann_cartan_commutes` gives `[T₃, e₇] = 0`, but commutativity
    and Killing-orthogonality are distinct: Cartan generators always
    commute among themselves; in general they need not be Killing-
    orthogonal in a non-orthonormal basis). For `gellMann`'s rescaled
    basis, the Cartan plane *is* Killing-orthogonal, even though the two
    basis vectors are not uniformly normalised. -/
theorem killingForm_T3_e7 : killingForm T3 e7 = 0 := by
  unfold killingForm T3 e7
  rw [Fin.sum_univ_eight]
  simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
  norm_num

/-! ## Structural consequence: the Cartan plane is Killing-orthogonal -/

/-- **The Cartan plane is Killing-orthogonal.** The three pinned values
    above package as a single statement: on the 2-dim Cartan plane
    spanned by `T₃` and `e₇`, the Killing matrix is *diagonal* with
    entries `-3` and `-9`.

    Together these three theorems certify that the `su(3)` Cartan plane
    is a Killing-orthogonal subspace, with the two basis vectors having
    distinct norms (the `√3` rescaling on `e₇`). -/
theorem killingForm_cartan_diagonal :
    killingForm T3 T3 = -3 ∧ killingForm e7 e7 = -9 ∧ killingForm T3 e7 = 0 :=
  ⟨killingForm_T3_T3, killingForm_e7_e7, killingForm_T3_e7⟩

#check @killingForm
#check @killingForm_cartan_diagonal

end PhysProof.GaugeLieAlgebra
