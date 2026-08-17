/- @dashboard
id: matrix_horizontal_lift
label: Matrix Horizontal Lift
phase: 2
difficulty: medium
blockedBy: connection
desc: The s840 item-2 falsifier, RUN — does Mathlib's existing ODE API solve the matrix-group lift equation g' = -A(t)g at a fraction of the Layer-7 estimate? Measured answer — YES at the Banach-algebra grade — existence on a full Icc from one IsPicardLindelof instance (locality is only the L*T <= a arithmetic), Gronwall uniqueness, and (s848) the unitary-stay conservation law: for anti-Hermitian A a solution starting in unitary 𝔸 stays there (star g·g by pointwise-zero derivative, g·star g by Gronwall against the constant solution), and (s849) interval CHAINING — full-interval existence for arbitrary T with no step-bound premise, by finite induction over ⌈2CT⌉₊+1 Picard-Lindelöf slabs glued at their seams. Both named matrix-grade bricks are landed; what remains is the type gap to the bundle-grade twins.
relevance: Three sessions carried the claim that the horizontalLift twins' only road is a ~900-LOC manifold-valued Picard-Lindelof build. This probe converts that third-hand claim into first-hand measurement — for MATRIX gauge groups, the linear lift ODE needs no manifold PL at all — the field is a mulLeft continuous linear map, Mathlib's IsPicardLindelof applies verbatim, and uniqueness is Gronwall. The bundle-grade twins are untouched (different types; the probe does not close them) but the Layer-7 pricing conversation now has a measured floor.
diffRationale: Medium. The mathematics is textbook linear-ODE theory; the work is instantiating Mathlib's IsPicardLindelof fields (nnnorm coercions, subtype time, interval arithmetic) honestly.
ref: Kobayashi & Nomizu I §II.3, Hartman (Ordinary Differential Equations) Ch. IV, Mathlib Analysis.ODE
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html
links:
  - Mathlib PicardLindelof | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html | docs
  - Mathlib Gronwall | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/Gronwall.html | docs
  - Kobayashi & Nomizu I | https://doi.org/10.1002/9781118165584 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-16
---
# The Matrix Lift Probe: the s840 re-pricing falsifier, run

The claim under test (made s840, carried s841-846 unrun): the honest
road to the `horizontalLift` twins is charter Layer 7 — manifold-valued
Picard-Lindelöf + flow extension + equivariant patching, ~900 LOC —
because "Mathlib Picard-Lindelöf requires NormedSpace + HasDerivAt and
the bundle total space carries only TopologicalSpace."

The probe: for MATRIX gauge groups the lift equation in a trivialisation
is the linear ODE g'(t) = -A(t)·g(t) in the ambient Banach algebra, and
that setting HAS the NormedSpace structure. Measured here:

* Existence — Mathlib's `IsPicardLindelof` applies verbatim; one
  instance yields a solution on the ENTIRE requested `Icc` (locality is
  only the `L·T ≤ a` arithmetic between the field bound and the ball).
* Uniqueness — Gronwall (`ODE_solution_unique_of_mem_Icc_right`),
  global-in-the-ball, same grade.

## What this does and does not re-price (honest scope)

1. The bundle-grade twins are NOT closed by this file — their statements
   quantify over a bare TopologicalSpace total space with a
  `Classical.choose` velocity; this probe lives at the matrix grade.
2. Both named matrix-grade bricks are LANDED. Unitary-stay (s848): for
   anti-Hermitian A both unitarity equations are conserved (star g · g by
   pointwise-zero derivative + mean-value constancy; g · star g by the
   Gronwall uniqueness route against the constant solution 1). Interval
   CHAINING (s849): `matrixLift_chained_exists` gives existence on all
   of `[0, T]` for arbitrary `T` from continuity + a norm bound alone —
   the `a`, `L`, `hstep` premises of `matrixLift_exists` are gone — by
   finite induction over `⌈2CT⌉₊ + 1` Picard-Lindelöf slabs
   (`matrixLift_exists_short`) glued at their seams
   (`hasDerivWithinAt_glueAt`, `HasDerivWithinAt.union` at the junction,
   vacuous on the far side). Nothing in either brick is manifold PL.
3. Verdict for the Layer-7 pricing: the ~900-LOC estimate conflates the
   manifold-general case with the matrix case; the matrix case rides
   existing Mathlib API at two orders of magnitude less code. Recorded
   in the s847 journal + attempt-log.
-/

/- NARRATIVE
This module runs a falsifier that had been carried, named but unrun, for three
sessions: the claim that the horizontal-lift ODE behind the parallel-transport
sorrys can only be reached through a ~900-line in-house manifold-valued
Picard-Lindelöf build. For matrix gauge groups the lift equation is linear —
g'(t) = -A(t)·g(t) in the ambient Banach algebra — and this file measures that
Mathlib's existing ODE toolkit handles exactly that: the field is Lipschitz
via the mulLeft continuous linear map, IsPicardLindelof assembles from four
explicit bounds, existence lands on the whole requested interval, and
Gronwall's inequality gives uniqueness. The honest boundary is stated in the
module docstring: the topological-grade bundle sorrys are untouched (their
types carry no norm); the unitary-conservation brick landed in s848 —
anti-Hermitian coefficients keep the solution in the unitary group, one
equation by pointwise cancellation, the other by Gronwall — and the interval-
chaining brick landed in s849: existence on any interval, with no step-bound
premise, by gluing finitely many short Picard-Lindelöf slabs, the seam
handled by a one-sided-derivative union. The probe's value is the corrected price:
what was quoted at the manifold rate is, for matrices, an application of
library theorems.
-/

/- PLAIN
A renovation was quoted at the price of rebuilding the whole staircase,
because "the building code requires custom carpentry." This file walks the
inspector through the specific staircase in question and finds it is a
standard size: the parts are on the shelf (Mathlib's existence and uniqueness
theorems fit it directly). Both remaining fittings are now installed
— the handrail that keeps every climber on the staircase (solutions that
start unitary stay unitary), and the joining of staircase segments end to
end (short flights, each guaranteed by the shelf theorem, bolted flush at
every landing so the whole climb from 0 to T is one continuous stair). The quote was for a different, genuinely custom
staircase elsewhere in the building — that one still costs what it costs.
confidence: 76
breaks: the "parts on the shelf" image understates that assembling the four
IsPicardLindelof bounds is real work shown in this file; the "handrail" image
compresses a conservation law into a safety feature (what is proved is that
two products stay equal to 1, one by exact cancellation, one by a uniqueness
theorem); "bolted flush at every landing" hides that the seam is a
statement about one-sided derivatives (the far side is vacuous, not
bolted); and the "different staircase" (the topological-grade bundle
statements) is not merely elsewhere — its types cannot host these parts at
all.
-/

import Mathlib.Analysis.ODE.PicardLindelof
import Mathlib.Analysis.ODE.Gronwall
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Star
import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.Star.Unitary
import Mathlib.Topology.Algebra.Star
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace MatrixHorizontalLift

open Set ODE
open scoped NNReal

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]

/-- The lift field g ↦ -A·g is Lipschitz with constant ‖A‖₊ — it is left
multiplication, a continuous linear map. This is the whole reason the
matrix grade is cheap: the "vector field" of the lift ODE is linear in
the group variable. -/
theorem lipschitzWith_neg_mulLeft (Amat : 𝔸) :
    LipschitzWith ‖Amat‖₊ (fun g : 𝔸 => -(Amat * g)) := by
  refine LipschitzWith.of_dist_le_mul fun x y => ?_
  rw [dist_eq_norm, dist_eq_norm]
  have h : -(Amat * x) - -(Amat * y) = Amat * (y - x) := by noncomm_ring
  rw [h]
  calc ‖Amat * (y - x)‖ ≤ ‖Amat‖ * ‖y - x‖ := norm_mul_le _ _
    _ = ‖Amat‖ * ‖x - y‖ := by rw [norm_sub_rev]
    _ = ↑‖Amat‖₊ * ‖x - y‖ := by rw [coe_nnnorm]

/-- **The lift ODE satisfies Mathlib's Picard-Lindelöf hypotheses** on
`[0, T]`, assembled from four explicit, physically-named bounds: a
Lipschitz/field ceiling `C` on the connection coefficient, a field bound
`L` on the ball, and the step arithmetic `L·T ≤ a`. Every field of the
structure is discharged from these — no manifold structure appears. -/
theorem isPicardLindelof_neg_mulLeft
    (A : ℝ → 𝔸) (T : ℝ) (hT0 : 0 ≤ T) (g₀ : 𝔸)
    (C a L : ℝ≥0)
    -- The connection coefficient is continuous in time.
    (hA : ∀ g ∈ Metric.closedBall g₀ (a : ℝ), ContinuousOn (fun t => -(A t * g)) (Icc 0 T))
    -- Lipschitz ceiling: ‖A t‖ ≤ C on the interval.
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    -- Field bound on the ball: ‖A t · g‖ ≤ L there.
    (hL : ∀ t ∈ Icc (0 : ℝ) T, ∀ g ∈ Metric.closedBall g₀ (a : ℝ), ‖-(A t * g)‖ ≤ L)
    -- Step arithmetic: the flow cannot leave the ball before time T.
    (hstep : (L : ℝ) * T ≤ a) :
    IsPicardLindelof (fun t g => -(A t * g))
      (tmin := 0) (tmax := T) ⟨0, le_refl 0, hT0⟩ g₀ a 0 L C where
  lipschitzOnWith t ht :=
    ((lipschitzWith_neg_mulLeft (A t)).lipschitzOnWith).weaken (hC t ht)
  continuousOn g hg := hA g hg
  norm_le t ht g hg := hL t ht g hg
  mul_max_le := by
    simpa [max_eq_left hT0] using hstep

/-- **EXISTENCE at the matrix grade — the falsifier's positive half.**
The lift ODE g' = -A(t)·g, g(0) = g₀ has a solution on the WHOLE of
`[0, T]` by one application of Mathlib's Picard-Lindelöf theorem. The
"local existence only" folklore enters solely through `hstep`: the
interval a single instance covers is bounded by the ball arithmetic
`L·T ≤ a`, and extending past it is finite chaining, not new analysis —
done below in `matrixLift_chained_exists` (s849), which drops the `a`,
`L`, `hstep` premises entirely. -/
theorem matrixLift_exists
    (A : ℝ → 𝔸) (T : ℝ) (hT0 : 0 ≤ T) (g₀ : 𝔸)
    (C a L : ℝ≥0)
    (hA : ∀ g ∈ Metric.closedBall g₀ (a : ℝ), ContinuousOn (fun t => -(A t * g)) (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hL : ∀ t ∈ Icc (0 : ℝ) T, ∀ g ∈ Metric.closedBall g₀ (a : ℝ), ‖-(A t * g)‖ ≤ L)
    (hstep : (L : ℝ) * T ≤ a) :
    ∃ g : ℝ → 𝔸, g 0 = g₀ ∧
      ∀ t ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t := by
  obtain ⟨α, hα0, hα⟩ := (isPicardLindelof_neg_mulLeft A T hT0 g₀ C a L
    hA hC hL hstep).exists_eq_forall_mem_Icc_hasDerivWithinAt₀
  exact ⟨α, hα0, hα⟩

/-- **UNIQUENESS at the matrix grade — the twin's statement shape,
proved from Gronwall.** Two solutions of the lift ODE agreeing at time 0
agree on all of `[0, T]`. This is `horizontalLift_unique`'s content for
matrix groups: no manifold Picard-Lindelöf, only the Lipschitz field +
Gronwall's inequality. -/
theorem matrixLift_unique
    (A : ℝ → 𝔸) (T : ℝ) (g₁ g₂ : ℝ → 𝔸)
    (C : ℝ≥0)
    (hC : ∀ t ∈ Ico (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hg₁ : ContinuousOn g₁ (Icc 0 T))
    (hg₁' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g₁ (-(A t * g₁ t)) (Ici t) t)
    (hg₂ : ContinuousOn g₂ (Icc 0 T))
    (hg₂' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g₂ (-(A t * g₂ t)) (Ici t) t)
    (h0 : g₁ 0 = g₂ 0) :
    EqOn g₁ g₂ (Icc 0 T) := by
  refine ODE_solution_unique_of_mem_Icc_right
    (v := fun t g => -(A t * g)) (s := fun _ => univ) (K := C)
    (fun t ht => ?_) hg₁ hg₁' (fun t _ => mem_univ _)
    hg₂ hg₂' (fun t _ => mem_univ _) h0
  exact ((lipschitzWith_neg_mulLeft (A t)).lipschitzOnWith).weaken (hC t ht)

-- Type-check verification (Core Principle 6)
#check @lipschitzWith_neg_mulLeft
#check @isPicardLindelof_neg_mulLeft
#check @matrixLift_exists
#check @matrixLift_unique

/-! ## The unitary-stay conservation law (session 848)

The second of the two named matrix-grade bricks (header item 2): for an
anti-Hermitian connection coefficient — `star (A t) = -(A t)`, the
Lie-algebra condition for `u(n)` — a solution of the lift ODE that
starts unitary STAYS unitary. The two unitarity equations propagate by
different mechanisms, and the difference is worth recording:

* `star g · g = 1` propagates because its derivative cancels POINTWISE
  (`star g' · g + star g · g' = star g · A · g − star g · A · g = 0`) —
  no uniqueness theorem is consumed, only mean-value constancy.
* `g · star g = 1` does NOT cancel pointwise: with `u := g · star g` the
  derivative is `-(A·u) + u·A`, zero only where `u` commutes with `A`.
  It propagates by the Gronwall uniqueness mechanism landed above, run
  against the constant solution `1` of the same linear ODE — exactly
  the tool the s847 header named for this brick.

Together these give conservation of membership in `unitary 𝔸`
(`matrixLift_mem_unitary`) — U(n) staying-in-the-group as a theorem of
the ambient Banach algebra, no manifold structure anywhere. The SU(n)
refinement (unit determinant) is a separate, not-yet-built brick; no
claim about it is made here. -/

section Unitary

variable [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- The conjugation field `X ↦ -(A·X) + X·A` governing `g · g†` is
Lipschitz with constant `2‖A‖₊` — it is the difference of left and
right multiplication, each a continuous linear map. Same mechanism as
`lipschitzWith_neg_mulLeft`, doubled. -/
theorem lipschitzWith_conjugationField (Amat : 𝔸) :
    LipschitzWith (2 * ‖Amat‖₊) (fun X : 𝔸 => -(Amat * X) + X * Amat) := by
  refine LipschitzWith.of_dist_le_mul fun x y => ?_
  rw [dist_eq_norm, dist_eq_norm]
  have h : (-(Amat * x) + x * Amat) - (-(Amat * y) + y * Amat)
      = -(Amat * (x - y)) + (x - y) * Amat := by noncomm_ring
  rw [h]
  calc ‖-(Amat * (x - y)) + (x - y) * Amat‖
      ≤ ‖-(Amat * (x - y))‖ + ‖(x - y) * Amat‖ := norm_add_le _ _
    _ = ‖Amat * (x - y)‖ + ‖(x - y) * Amat‖ := by rw [norm_neg]
    _ ≤ ‖Amat‖ * ‖x - y‖ + ‖x - y‖ * ‖Amat‖ :=
        add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
    _ = (2 * ‖Amat‖) * ‖x - y‖ := by ring
    _ = ↑(2 * ‖Amat‖₊) * ‖x - y‖ := by
        rw [NNReal.coe_mul, coe_nnnorm]
        norm_num

/-- **The `g† · g` conservation — pointwise-zero derivative.** For an
anti-Hermitian coefficient the derivative of `star (g t) * g t` is
`star g · A · g − star g · A · g = 0` at every time, so the product is
constant on `[0, T]` by mean-value constancy
(`constant_of_has_deriv_right_zero`) — a solution starting with
`star (g 0) * g 0 = 1` keeps it. No uniqueness theorem is consumed:
this is the cheap half of unitarity. -/
theorem matrixLift_star_mul_conserved
    (A : ℝ → 𝔸) (T : ℝ) (g : ℝ → 𝔸)
    (hanti : ∀ t ∈ Ico (0 : ℝ) T, star (A t) = -(A t))
    (hg : ContinuousOn g (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t)
    (h0 : star (g 0) * g 0 = 1) :
    ∀ t ∈ Icc (0 : ℝ) T, star (g t) * g t = 1 := by
  have key : ∀ t ∈ Icc (0 : ℝ) T,
      star (g t) * g t = star (g 0) * g 0 := by
    refine constant_of_has_deriv_right_zero (hg.star.mul hg) ?_
    intro t ht
    have h := ((hg' t ht).star).mul (hg' t ht)
    have hzero : star (-(A t * g t)) * g t + star (g t) * -(A t * g t)
        = 0 := by
      rw [star_neg, star_mul, hanti t ht]
      noncomm_ring
    show HasDerivWithinAt (fun τ => star (g τ) * g τ) 0 (Ici t) t
    rw [← hzero]
    exact h
  intro t ht
  rw [key t ht, h0]

/-- **The `g · g†` conservation — the Gronwall route the s847 header
named.** `u := g · g†` solves the linear ODE `u' = -(A·u) + u·A` for
anti-Hermitian `A`; the constant function `1` solves the same ODE; the
conjugation field is Lipschitz (`lipschitzWith_conjugationField`), so
`ODE_solution_unique_of_mem_Icc_right` — the mechanism of
`matrixLift_unique` — forces `u ≡ 1` from `u 0 = 1`. Unlike the
`g† · g` side the derivative does not cancel pointwise (it is zero only
where `u` commutes with `A`), which is exactly why this side costs a
uniqueness theorem. -/
theorem matrixLift_mul_star_conserved
    (A : ℝ → 𝔸) (T : ℝ) (g : ℝ → 𝔸)
    (C : ℝ≥0)
    (hC : ∀ t ∈ Ico (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Ico (0 : ℝ) T, star (A t) = -(A t))
    (hg : ContinuousOn g (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t)
    (h0 : g 0 * star (g 0) = 1) :
    ∀ t ∈ Icc (0 : ℝ) T, g t * star (g t) = 1 := by
  have key : EqOn (fun t => g t * star (g t)) (fun _ => (1 : 𝔸))
      (Icc 0 T) := by
    refine ODE_solution_unique_of_mem_Icc_right
      (v := fun t X => -(A t * X) + X * A t) (s := fun _ => univ)
      (K := 2 * C) (fun t ht => ?_) (hg.mul hg.star) (fun t ht => ?_)
      (fun t _ => mem_univ _) continuousOn_const (fun t ht => ?_)
      (fun t _ => mem_univ _) (by simpa using h0)
    · -- Lipschitz bound for the conjugation field
      exact (lipschitzWith_conjugationField (A t)).lipschitzOnWith.weaken
        (mul_le_mul_left' (hC t ht) 2)
    · -- u' = -(A·u) + u·A from the product rule + anti-Hermiticity
      have h := (hg' t ht).mul ((hg' t ht).star)
      show HasDerivWithinAt (fun τ => g τ * star (g τ))
        (-(A t * (g t * star (g t))) + (g t * star (g t)) * A t)
        (Ici t) t
      have heq : -(A t * (g t * star (g t))) + (g t * star (g t)) * A t
          = -(A t * g t) * star (g t) + g t * star (-(A t * g t)) := by
        rw [star_neg, star_mul, hanti t ht]
        noncomm_ring
      rw [heq]
      exact h
    · -- the constant 1 solves the same ODE
      show HasDerivWithinAt (fun _ : ℝ => (1 : 𝔸))
        (-(A t * (1 : 𝔸)) + (1 : 𝔸) * A t) (Ici t) t
      have hval : -(A t * (1 : 𝔸)) + (1 : 𝔸) * A t = 0 := by simp
      rw [hval]
      exact hasDerivWithinAt_const t (Ici t) 1
  intro t ht
  simpa using key ht

/-- **UNITARY-STAY at the matrix grade — the s847 item-2 brick,
landed.** For an anti-Hermitian connection coefficient (the `u(n)`
Lie-algebra condition), a solution of the lift ODE that starts in the
unitary group stays in it on all of `[0, T]`: both `star u · u = 1`
(pointwise-zero derivative) and `u · star u = 1` (Gronwall against the
constant solution) are conserved. No manifold structure appears —
staying in U(n) is a theorem of the ambient Banach algebra. The SU(n)
determinant refinement is deliberately out of scope. -/
theorem matrixLift_mem_unitary
    (A : ℝ → 𝔸) (T : ℝ) (g : ℝ → 𝔸)
    (C : ℝ≥0)
    (hC : ∀ t ∈ Ico (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Ico (0 : ℝ) T, star (A t) = -(A t))
    (hg : ContinuousOn g (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t)
    (h0 : g 0 ∈ unitary 𝔸) :
    ∀ t ∈ Icc (0 : ℝ) T, g t ∈ unitary 𝔸 := by
  obtain ⟨h0l, h0r⟩ := unitary.mem_iff.mp h0
  intro t ht
  exact unitary.mem_iff.mpr
    ⟨matrixLift_star_mul_conserved A T g hanti hg hg' h0l t ht,
     matrixLift_mul_star_conserved A T g C hC hanti hg hg' h0r t ht⟩

-- Type-check verification (Core Principle 6)
#check @lipschitzWith_conjugationField
#check @matrixLift_star_mul_conserved
#check @matrixLift_mul_star_conserved
#check @matrixLift_mem_unitary

-- The anti-Hermitian premise has nondegenerate instances (ℂ: i† = −i).
example : star Complex.I = -Complex.I := by simp

-- Inline probe (Core Principle 6): the hypothesis set is jointly
-- satisfiable — the zero coefficient (star 0 = -0) with the constant
-- identity solution inhabits every premise over 𝔸 = ℂ. This is the
-- degenerate member of the family: it checks satisfiability of the
-- premise set, not depth.
example : ∀ t ∈ Icc (0 : ℝ) 1, (fun _ : ℝ => (1 : ℂ)) t ∈ unitary ℂ := by
  refine matrixLift_mem_unitary (fun _ => 0) 1 (fun _ => (1 : ℂ)) 0
    ?_ ?_ ?_ ?_ ?_
  · intro t _; simp
  · intro t _; simp
  · exact continuousOn_const
  · intro t _
    simpa using hasDerivWithinAt_const t (Ici t) (1 : ℂ)
  · exact (unitary ℂ).one_mem

end Unitary

/-! ## Interval chaining (session 849)

The last named matrix-grade brick (header item 2): existence on `[0, T]`
for ARBITRARY `T`, with no step-bound premise. Mathlib has no
"concatenation of ODE solutions is a solution" combinator (checked s849:
`Analysis/ODE/*` and `Geometry/Manifold/IntegralCurve/*` — the latter's
`piecewise` gluing is for autonomous manifold curves on `Ioo`), so the
mechanism is built here in three elementary pieces:

* `hasDerivWithinAt_glueAt` — two solutions of `g' = v t (g t)` on
  `[a, b]` and `[b, c]` that agree at the junction glue to a solution on
  `[a, c]`. At the junction the derivative is `HasDerivWithinAt.union`
  of the two one-sided ones; away from it the far side is vacuous
  (`t ∉ closure` of the far interval), so no ε-δ appears anywhere.
* `matrixLift_exists_short` — one Picard-Lindelöf instance covers any
  interval with `C · length ≤ 1/2`, from any initial value: the ball
  radius `‖g₀‖ + 1` and the field bound `C(2‖g₀‖ + 1)` make the step
  arithmetic `L · h ≤ a` automatic. This is what retires the `L`, `a`,
  `hstep` premises of `matrixLift_exists`.
* `matrixLift_chained_exists` — finite induction over
  `N = ⌈2CT⌉₊ + 1` uniform steps of length `T/N`.

Nothing here is manifold Picard-Lindelöf; the whole cost is the seam
bookkeeping the s848 header predicted. -/

section Chaining

/-- The glued curve: `g₁` up to and including the junction `b`, `g₂` after. -/
noncomputable def glueAt (b : ℝ) (g₁ g₂ : ℝ → 𝔸) : ℝ → 𝔸 :=
  fun t => if t ≤ b then g₁ t else g₂ t

theorem glueAt_of_le {b : ℝ} {g₁ g₂ : ℝ → 𝔸} {t : ℝ} (ht : t ≤ b) :
    glueAt b g₁ g₂ t = g₁ t := by
  simp [glueAt, ht]

theorem glueAt_of_ge {b : ℝ} {g₁ g₂ : ℝ → 𝔸} (hjoin : g₁ b = g₂ b) {t : ℝ}
    (ht : b ≤ t) : glueAt b g₁ g₂ t = g₂ t := by
  rcases ht.lt_or_eq with hlt | heq
  · simp [glueAt, not_le.mpr hlt]
  · subst heq; simp [glueAt, hjoin]

/-- **Gluing ODE solutions at a junction.** For any time-dependent field
`v`, solutions on `[a, b]` and `[b, c]` agreeing at `b` glue to a
solution on `[a, c]`. The seam is `HasDerivWithinAt.union`; away from the
seam the far interval is not in the closure, so its one-sided derivative
is vacuous. -/
theorem hasDerivWithinAt_glueAt
    (v : ℝ → 𝔸 → 𝔸) (g₁ g₂ : ℝ → 𝔸) {a b c : ℝ} (hab : a ≤ b) (hbc : b ≤ c)
    (h₁ : ∀ t ∈ Icc a b, HasDerivWithinAt g₁ (v t (g₁ t)) (Icc a b) t)
    (h₂ : ∀ t ∈ Icc b c, HasDerivWithinAt g₂ (v t (g₂ t)) (Icc b c) t)
    (hjoin : g₁ b = g₂ b) :
    ∀ t ∈ Icc a c,
      HasDerivWithinAt (glueAt b g₁ g₂) (v t (glueAt b g₁ g₂ t)) (Icc a c) t := by
  intro t ht
  rw [← Icc_union_Icc_eq_Icc hab hbc]
  have hL : HasDerivWithinAt (glueAt b g₁ g₂) (v t (glueAt b g₁ g₂ t)) (Icc a b) t := by
    by_cases htb : t ≤ b
    · have hmem : t ∈ Icc a b := ⟨ht.1, htb⟩
      rw [glueAt_of_le htb]
      exact (h₁ t hmem).congr_of_mem (fun x hx => glueAt_of_le hx.2) hmem
    · rw [hasDerivWithinAt_iff_hasFDerivWithinAt]
      apply HasFDerivWithinAt.of_notMem_closure
      rw [closure_Icc]
      exact fun h => htb h.2
  have hR : HasDerivWithinAt (glueAt b g₁ g₂) (v t (glueAt b g₁ g₂ t)) (Icc b c) t := by
    by_cases hbt : b ≤ t
    · have hmem : t ∈ Icc b c := ⟨hbt, ht.2⟩
      rw [glueAt_of_ge hjoin hbt]
      exact (h₂ t hmem).congr_of_mem (fun x hx => glueAt_of_ge hjoin hx.1) hmem
    · rw [hasDerivWithinAt_iff_hasFDerivWithinAt]
      apply HasFDerivWithinAt.of_notMem_closure
      rw [closure_Icc]
      exact fun h => hbt h.1
  exact hL.union hR

/-- **Short-interval existence with NO step-bound premise.** On any
interval `[s₀, s₁]` with `C · (s₁ - s₀) ≤ 1/2`, the lift ODE has a
solution from ANY initial value: take the ball radius `‖g₀‖ + 1` and
field bound `C(2‖g₀‖ + 1)`; then `L · (s₁ - s₀) ≤ (2‖g₀‖+1)/2 ≤ ‖g₀‖ + 1`
is the step arithmetic, automatically. This is what retires the
`a`, `L`, `hstep` premises of `matrixLift_exists`. -/
theorem matrixLift_exists_short
    (A : ℝ → 𝔸) (s₀ s₁ : ℝ) (hs : s₀ ≤ s₁) (g₀ : 𝔸) (C : ℝ≥0)
    (hAc : ContinuousOn A (Icc s₀ s₁))
    (hC : ∀ t ∈ Icc s₀ s₁, ‖A t‖₊ ≤ C)
    (hshort : (C : ℝ) * (s₁ - s₀) ≤ 1 / 2) :
    ∃ g : ℝ → 𝔸, g s₀ = g₀ ∧
      ∀ t ∈ Icc s₀ s₁, HasDerivWithinAt g (-(A t * g t)) (Icc s₀ s₁) t := by
  have hPL : IsPicardLindelof (fun t g => -(A t * g))
      (tmin := s₀) (tmax := s₁) ⟨s₀, le_refl s₀, hs⟩ g₀
      (‖g₀‖₊ + 1) 0 (C * (2 * ‖g₀‖₊ + 1)) C := by
    refine ⟨fun t ht => ?_, fun g _ => ?_, fun t ht g hg => ?_, ?_⟩
    · exact ((lipschitzWith_neg_mulLeft (A t)).lipschitzOnWith).weaken (hC t ht)
    · exact (hAc.mul continuousOn_const).neg
    · have hg' : ‖g‖ ≤ 2 * ‖g₀‖ + 1 := by
        rw [Metric.mem_closedBall, dist_eq_norm] at hg
        push_cast at hg
        calc ‖g‖ = ‖g₀ + (g - g₀)‖ := by simp
          _ ≤ ‖g₀‖ + ‖g - g₀‖ := norm_add_le _ _
          _ ≤ ‖g₀‖ + (‖g₀‖ + 1) := by linarith
          _ = 2 * ‖g₀‖ + 1 := by ring
      have hA' : ‖A t‖ ≤ C := by exact_mod_cast hC t ht
      rw [norm_neg]
      push_cast
      calc ‖A t * g‖ ≤ ‖A t‖ * ‖g‖ := norm_mul_le _ _
        _ ≤ C * (2 * ‖g₀‖ + 1) :=
          mul_le_mul hA' hg' (norm_nonneg _) (NNReal.coe_nonneg _)
    · dsimp only
      rw [sub_self, max_eq_left (sub_nonneg.mpr hs), NNReal.coe_zero, sub_zero]
      push_cast
      nlinarith [norm_nonneg g₀, hshort]
  obtain ⟨α, hα0, hα⟩ := hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀
  exact ⟨α, hα0, hα⟩

/-- **FULL-INTERVAL EXISTENCE at the matrix grade — the last named
brick, landed.** For a continuous coefficient with `‖A t‖ ≤ C` on
`[0, T]`, the lift ODE `g' = -A(t)·g, g(0) = g₀` has a solution on ALL
of `[0, T]`, for arbitrary `T ≥ 0` — no ball, no field bound, no step
premise. Proof: `N = ⌈2CT⌉₊ + 1` uniform steps of length `T/N`, each
covered by `matrixLift_exists_short`, glued by `hasDerivWithinAt_glueAt`.
Together with `matrixLift_unique` (Gronwall) this is the complete
matrix-grade horizontal lift: existence + uniqueness on any interval,
from Mathlib's ODE API plus ~100 lines of seam bookkeeping. -/
theorem matrixLift_chained_exists
    (A : ℝ → 𝔸) (T : ℝ) (hT0 : 0 ≤ T) (g₀ : 𝔸) (C : ℝ≥0)
    (hAc : ContinuousOn A (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C) :
    ∃ g : ℝ → 𝔸, g 0 = g₀ ∧
      ∀ t ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t := by
  -- Step size: N = ⌈2CT⌉₊ + 1 steps of length h = T / N, so C·h ≤ 1/2.
  set M : ℕ := ⌈2 * (C : ℝ) * T⌉₊ with hM
  set h : ℝ := T / ((M : ℝ) + 1) with hh
  have hMpos : (0 : ℝ) < (M : ℝ) + 1 := by positivity
  have hh0 : 0 ≤ h := div_nonneg hT0 hMpos.le
  have hstep : (C : ℝ) * h ≤ 1 / 2 := by
    have hle : 2 * (C : ℝ) * T ≤ (M : ℝ) + 1 := by
      have := Nat.le_ceil (2 * (C : ℝ) * T)
      linarith
    rw [hh, mul_div_assoc']
    rw [div_le_iff₀ hMpos]
    linarith
  have hMT : ((M : ℝ) + 1) * h = T := by
    rw [hh]; field_simp
  -- Induction: a solution on [0, (k+1)h] for every k with (k+1) ≤ M+1.
  have key : ∀ k : ℕ, (k : ℝ) + 1 ≤ (M : ℝ) + 1 →
      ∃ g : ℝ → 𝔸, g 0 = g₀ ∧
        ∀ t ∈ Icc (0 : ℝ) (((k : ℝ) + 1) * h),
          HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) (((k : ℝ) + 1) * h)) t := by
    intro k
    induction k with
    | zero =>
      intro _
      simp only [Nat.cast_zero, zero_add, one_mul]
      have hsub : Icc (0 : ℝ) h ⊆ Icc 0 T := by
        apply Icc_subset_Icc le_rfl
        rw [← hMT]
        have : (1 : ℝ) ≤ (M : ℝ) + 1 := by simp
        nlinarith
      exact matrixLift_exists_short A 0 h hh0 g₀ C (hAc.mono hsub)
        (fun t ht => hC t (hsub ht)) (by simpa using hstep)
    | succ k ih =>
      intro hk
      have hk' : (k : ℝ) + 1 ≤ (M : ℝ) + 1 := by
        push_cast at hk; linarith
      obtain ⟨g₁, hg₁0, hg₁⟩ := ih hk'
      -- the next slab [ (k+1)h, (k+2)h ]
      have hb : (0 : ℝ) ≤ ((k : ℝ) + 1) * h := by positivity
      have hbc : ((k : ℝ) + 1) * h ≤ (((k + 1 : ℕ) : ℝ) + 1) * h := by
        push_cast
        exact mul_le_mul_of_nonneg_right (by linarith) hh0
      have hcT : (((k + 1 : ℕ) : ℝ) + 1) * h ≤ T := by
        rw [← hMT]
        exact mul_le_mul_of_nonneg_right hk hh0
      have hsub : Icc (((k : ℝ) + 1) * h) ((((k + 1 : ℕ) : ℝ) + 1) * h) ⊆ Icc 0 T :=
        Icc_subset_Icc hb hcT
      have hshort : (C : ℝ) * ((((k + 1 : ℕ) : ℝ) + 1) * h - ((k : ℝ) + 1) * h) ≤ 1 / 2 := by
        push_cast
        have : (((k : ℝ) + 1 + 1) * h - ((k : ℝ) + 1) * h) = h := by ring
        rw [this]; exact hstep
      obtain ⟨g₂, hg₂0, hg₂⟩ := matrixLift_exists_short A
        (((k : ℝ) + 1) * h) ((((k + 1 : ℕ) : ℝ) + 1) * h) hbc
        (g₁ (((k : ℝ) + 1) * h)) C (hAc.mono hsub) (fun t ht => hC t (hsub ht)) hshort
      refine ⟨glueAt (((k : ℝ) + 1) * h) g₁ g₂, ?_, ?_⟩
      · rw [glueAt_of_le hb, hg₁0]
      · exact hasDerivWithinAt_glueAt (fun t g => -(A t * g)) g₁ g₂ hb hbc hg₁ hg₂ hg₂0.symm
  obtain ⟨g, hg0, hg⟩ := key M le_rfl
  rw [hMT] at hg
  exact ⟨g, hg0, hg⟩

-- Type-check verification (Core Principle 6)
#check @glueAt
#check @hasDerivWithinAt_glueAt
#check @matrixLift_exists_short
#check @matrixLift_chained_exists

-- Inline probe (Core Principle 6): the premise set is inhabited — the
-- zero coefficient on [0, 100] (far past any single-instance step bound)
-- yields a solution; nothing here depends on the answer being the
-- constant curve, only that the hypotheses are jointly satisfiable.
example : ∃ g : ℝ → ℂ, g 0 = 1 ∧ ∀ t ∈ Icc (0 : ℝ) 100,
    HasDerivWithinAt g (-((fun _ : ℝ => (0 : ℂ)) t * g t)) (Icc (0 : ℝ) 100) t :=
  matrixLift_chained_exists (fun _ => 0) 100 (by norm_num) 1 0
    continuousOn_const (fun t _ => by simp)

end Chaining

end MatrixHorizontalLift

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry MatrixHorizontalLift.lipschitzWith_neg_mulLeft
assert_no_sorry MatrixHorizontalLift.isPicardLindelof_neg_mulLeft
assert_no_sorry MatrixHorizontalLift.matrixLift_exists
assert_no_sorry MatrixHorizontalLift.matrixLift_unique
assert_no_sorry MatrixHorizontalLift.lipschitzWith_conjugationField
assert_no_sorry MatrixHorizontalLift.matrixLift_star_mul_conserved
assert_no_sorry MatrixHorizontalLift.matrixLift_mul_star_conserved
assert_no_sorry MatrixHorizontalLift.matrixLift_mem_unitary
assert_no_sorry MatrixHorizontalLift.hasDerivWithinAt_glueAt
assert_no_sorry MatrixHorizontalLift.matrixLift_exists_short
assert_no_sorry MatrixHorizontalLift.matrixLift_chained_exists
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 847, extended s849). The probe rides only Mathlib's ODE
-- API — no project axiom, no sorry, no native_decide.
namespace PhysProof.MatrixHorizontalLift
assert_pure_kernel lipschitzWith_neg_mulLeft
assert_pure_kernel isPicardLindelof_neg_mulLeft
assert_pure_kernel matrixLift_exists
assert_pure_kernel matrixLift_unique
assert_pure_kernel lipschitzWith_conjugationField
assert_pure_kernel matrixLift_star_mul_conserved
assert_pure_kernel matrixLift_mul_star_conserved
assert_pure_kernel matrixLift_mem_unitary
assert_pure_kernel hasDerivWithinAt_glueAt
assert_pure_kernel matrixLift_exists_short
assert_pure_kernel matrixLift_chained_exists
end PhysProof.MatrixHorizontalLift
-- ============================================================
