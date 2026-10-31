/- @dashboard
id: matrix_horizontal_lift
label: Matrix Horizontal Lift
phase: 2
difficulty: medium
blockedBy: connection
desc: The s840 item-2 falsifier, RUN — does Mathlib's existing ODE API solve the matrix-group lift equation g' = -A(t)g at a fraction of the Layer-7 estimate? Measured answer — YES at the Banach-algebra grade — existence on a full Icc from one IsPicardLindelof instance (locality is only the L*T <= a arithmetic), Gronwall uniqueness, and (s848) the unitary-stay conservation law: for anti-Hermitian A a solution starting in unitary 𝔸 stays there (star g·g by pointwise-zero derivative, g·star g by Gronwall against the constant solution), and (s849, corrected s850) interval CHAINING — full-interval existence for arbitrary T with no step-bound premise; s849 built it by hand, s850 found the project already carried it (HorizontalLiftPicard.lean's general-linear exists_horizontalLift_Icc_of_linear, s786) and re-proved it as that corollary, retiring the duplicate seam lemmas. Both named matrix-grade bricks are landed (one as an in-house corollary); what remains is the type gap to the bundle-grade twins.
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
auditDate: 2026-08-17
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
   CHAINING (s849, provenance corrected s850): `matrixLift_chained_exists`
   gives existence on all of `[0, T]` for arbitrary `T` from continuity +
   a norm bound alone — the `a`, `L`, `hstep` premises of
   `matrixLift_exists` are gone. s849 proved it by a bespoke
   `⌈2CT⌉₊ + 1`-slab induction with its own seam lemma; s850 measured
   that `HorizontalLiftPicard.lean` had carried the general-linear
   version (`exists_horizontalLift_Icc_of_linear`, s786–787, same
   construction) all along, re-proved the matrix theorem as that
   corollary, and deleted the duplicates. Nothing in either brick is
   manifold PL — and, since s850, general-linear UNIQUENESS
   (`horizontalLift_Icc_unique_of_linear`, Gronwall) sits beside the
   general-linear existence in `HorizontalLiftPicard.lean`.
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
premise — first by gluing finitely many short Picard-Lindelöf slabs, then
(s850) recognised as a special case of the project's own general-linear
existence theorem in HorizontalLiftPicard.lean and re-proved as that
corollary. The probe's value is the corrected price:
what was quoted at the manifold rate is, for matrices, an application of
library theorems — Mathlib's, and, it turned out, this repository's own.
-/

/- PLAIN
A renovation was quoted at the price of rebuilding the whole staircase,
because "the building code requires custom carpentry." This file walks the
inspector through the specific staircase in question and finds it is a
standard size: the parts are on the shelf (Mathlib's existence and uniqueness
theorems fit it directly). Both remaining fittings are now installed
— the handrail that keeps every climber on the staircase (solutions that
start unitary stay unitary), and the joining of staircase segments end to
end (short flights bolted flush at every landing so the whole climb from 0
to T is one continuous stair). The joining was first machined by hand;
then someone opened the building's own store-room and found the same
joint already made, in a more general size, two shelves over — so the
hand-made copy was scrapped and the store-room part is used. The quote
was for a different, genuinely custom staircase elsewhere in the building
— that one still costs what it costs.
confidence: 74
breaks: the "parts on the shelf" image understates that assembling the four
IsPicardLindelof bounds is real work shown in this file; the "handrail" image
compresses a conservation law into a safety feature (what is proved is that
two products stay equal to 1, one by exact cancellation, one by a uniqueness
theorem); "the same joint in a more general size" is a theorem about any
Banach space specialised to a Banach algebra, not a physical part; and
the "different staircase" (the topological-grade bundle statements) is
not merely elsewhere — its types cannot host these parts at all.
-/

import Mathlib.Analysis.ODE.PicardLindelof
import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Analysis.ODE.Gronwall
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Star
import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.Star.Unitary
import Mathlib.Topology.Algebra.Star
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Analysis.Matrix.DeterminantDerivative
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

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
        (mul_le_mul_right (hC t ht) 2)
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
  obtain ⟨h0l, h0r⟩ := Unitary.mem_iff.mp h0
  intro t ht
  exact Unitary.mem_iff.mpr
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

/-! ## Interval chaining (session 849 → corrected session 850)

The last named matrix-grade brick (header item 2): existence on `[0, T]`
for ARBITRARY `T`, with no step-bound premise.

**Correction of the record (s850).** The s849 landing grepped Mathlib
for a "concatenation of ODE solutions" combinator (correctly: none in
`Analysis/ODE/*`; `Geometry/Manifold/IntegralCurve/*`'s `piecewise` is
for autonomous manifold curves on `Ioo`) and then built the mechanism
here from scratch — a glued curve `glueAt`, a seam lemma
`hasDerivWithinAt_glueAt`, a short-window existence
`matrixLift_exists_short`, and a `⌈2CT⌉₊ + 1`-step induction. What that
grep did not cover was THIS project's own tree:
`Geometry/FiberBundle/HorizontalLiftPicard.lean` has carried the seam
lemma (`hasDerivWithinAt_Icc_glue`, s784), the window induction
(`exists_hasDerivWithinAt_Icc_of_windows`, s786) and the full-interval
GENERAL-linear existence `exists_horizontalLift_Icc_of_linear` — any
Banach `E`, any `[a, b]`, the identical `⌈2M(b−a)⌉₊ + 1` construction —
since s786–787, sixty sessions earlier. The matrix case is its
specialisation along `A t ↦ ContinuousLinearMap.mul ℝ 𝔸 (A t)`
(operator norm `≤ ‖A t‖` by `opNorm_mul_apply_le`).

So `matrixLift_chained_exists` below keeps its s849 STATEMENT verbatim
and is now PROVED as that corollary (~15 lines); the s849 duplicates
(`glueAt`, `glueAt_of_le/ge`, `hasDerivWithinAt_glueAt`,
`matrixLift_exists_short`) were deleted after measuring zero consumers
outside their own file. The theorem is unchanged for every downstream
reader; only its provenance is corrected. The reusable seam lemma the
s849 journal advertised is `hasDerivWithinAt_Icc_glue` /
`hasDerivWithinAt_Icc_glue_gen` in `HorizontalLiftPicard.lean` — use
those. Nothing here is manifold Picard-Lindelöf. -/

section Chaining

/-- **FULL-INTERVAL EXISTENCE at the matrix grade.** For a continuous
coefficient with `‖A t‖ ≤ C` on `[0, T]`, the lift ODE
`g' = -A(t)·g, g(0) = g₀` has a solution on ALL of `[0, T]`, for
arbitrary `T ≥ 0` — no ball, no field bound, no step premise.

Proof (s850): the general-linear existence theorem
`exists_horizontalLift_Icc_of_linear` (`HorizontalLiftPicard.lean`,
s786–787) instantiated at `E := 𝔸`, `A t := ContinuousLinearMap.mul ℝ 𝔸 (A t)`.
Together with `matrixLift_unique` (Gronwall) — and, at the general-linear
grade, `horizontalLift_Icc_unique_of_linear` (s850) — this is the
complete matrix-grade horizontal lift: existence + uniqueness on any
interval, from Mathlib's ODE API plus the project's own window
induction. (Statement unchanged from s849; the s849 bespoke proof was
a re-derivation of the s786 result and was retired.) -/
theorem matrixLift_chained_exists
    (A : ℝ → 𝔸) (T : ℝ) (hT0 : 0 ≤ T) (g₀ : 𝔸) (C : ℝ≥0)
    (hAc : ContinuousOn A (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C) :
    ∃ g : ℝ → 𝔸, g 0 = g₀ ∧
      ∀ t ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t := by
  -- operator-norm bound for left multiplication: ‖mul ℝ 𝔸 (A t)‖ ≤ ‖A t‖ ≤ C
  have hA' : ∀ t ∈ Icc (0 : ℝ) T,
      ‖ContinuousLinearMap.mul ℝ 𝔸 (A t)‖ ≤ (C : ℝ) := by
    intro t ht
    exact (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 (A t)).trans
      (by exact_mod_cast hC t ht)
  -- t ↦ -(A t * x) is continuous on [0, T] for each fixed x
  have hcont : ∀ x : 𝔸,
      ContinuousOn (fun t => -(ContinuousLinearMap.mul ℝ 𝔸 (A t) x)) (Icc 0 T) := by
    intro x
    simp only [ContinuousLinearMap.mul_apply']
    exact (hAc.mul continuousOn_const).neg
  obtain ⟨g, hg0, hg⟩ := exists_horizontalLift_Icc_of_linear (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (A t)) hT0 C hA' hcont g₀
  refine ⟨g, hg0, fun t ht => ?_⟩
  simpa [ContinuousLinearMap.mul_apply'] using hg t ht

-- Type-check verification (Core Principle 6)
#check @matrixLift_chained_exists

-- Inline probe (Core Principle 6): the premise set is inhabited — the
-- zero coefficient on [0, 100] (far past any single-instance step bound)
-- yields a solution; nothing here depends on the answer being the
-- constant curve, only that the hypotheses are jointly satisfiable.
example : ∃ g : ℝ → ℂ, g 0 = 1 ∧ ∀ t ∈ Icc (0 : ℝ) 100,
    HasDerivWithinAt g (-((fun _ : ℝ => (0 : ℂ)) t * g t)) (Icc (0 : ℝ) 100) t :=
  matrixLift_chained_exists (fun _ => 0) 100 (by norm_num) 1 0
    continuousOn_const (fun t _ => by simp)

-- Inline probe (s850): existence + uniqueness compose at the matrix grade
-- via the general-linear uniqueness — any two chained lifts from `g₀`
-- agree on `[0, T]`.
example (A : ℝ → ℂ) (T : ℝ) (hT0 : 0 ≤ T) (g₀ : ℂ) (C : ℝ≥0)
    (hAc : ContinuousOn A (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (g' : ℝ → ℂ) (hg'0 : g' 0 = g₀)
    (hg' : ∀ t ∈ Icc (0 : ℝ) T, HasDerivWithinAt g' (-(A t * g' t)) (Icc (0 : ℝ) T) t) :
    ∃ g : ℝ → ℂ, g 0 = g₀ ∧ EqOn g' g (Icc 0 T) := by
  obtain ⟨g, hg0, hg⟩ := matrixLift_chained_exists A T hT0 g₀ C hAc hC
  refine ⟨g, hg0, ?_⟩
  have hA' : ∀ t ∈ Ico (0 : ℝ) T, ‖ContinuousLinearMap.mul ℝ ℂ (A t)‖ ≤ (C : ℝ) :=
    fun t ht => (ContinuousLinearMap.opNorm_mul_apply_le ℝ ℂ (A t)).trans
      (by exact_mod_cast hC t (Ico_subset_Icc_self ht))
  refine horizontalLift_Icc_unique_of_linear
    (A := fun t => ContinuousLinearMap.mul ℝ ℂ (A t)) C hA'
    (fun t ht => ?_) (fun t ht => ?_) (by rw [hg'0, hg0])
  · simpa [ContinuousLinearMap.mul_apply'] using hg' t ht
  · simpa [ContinuousLinearMap.mul_apply'] using hg t ht

end Chaining

/-! ## Right-equivariance — what makes it a PRINCIPAL connection (session 853)

The s838 `parallelTransportAlong` brick is scoped to an ABELIAN structure
group (`Multiplicative E`, a `CommGroup`) and the s840 directive is explicit
that it "does **not** claim to cover `SU(N)`". This section supplies the
missing property at the matrix grade, and it is the property that makes a
horizontal lift *parallel transport* rather than merely a solved ODE:

**the lift is equivariant under right translation by the structure group.**

Concretely: translate a solution on the right by a fixed `a` and you get the
solution through `g₀ · a`. The lift ODE `g' = -A(t)·g` acts on the LEFT, so
right multiplication commutes past it — one line of `HasDerivWithinAt.mul_const`
— and Gronwall uniqueness then forces every solution to be
`(fundamental solution) · (its own initial value)`.

Three consequences, and they are the reason this is worth stating:

* **Transport is right multiplication by ONE group element.** Not a family of
  unrelated maps indexed by the starting point: the same `Φ t` moves every
  fibre element, which is precisely `P × G → P` equivariance.
* **Transport is a bijection of the fibre** — proved below as
  `mul_left_bijective_of_mem_unitary`, with the explicit inverse `star u`;
  the s848 unitary-stay brick supplies the hypothesis for anti-Hermitian `A`.
* **Composition is `mul_assoc`** — proved below as `transport_comp`. Both of
  these were prose in the first version of this section, and nothing in the
  build checks a docstring, so they are theorems now.

Combined with §SpecialUnitary above: for a traceless anti-Hermitian
coefficient the fundamental solution lies in `SU(n)`, so transport is right
multiplication by an `SU(n)` element and the whole fibre orbit stays in the
gauge group. -/

section Equivariance

/-- **Right-translating a solution gives a solution.** The lift field acts by
LEFT multiplication, so `g ↦ g · a` commutes past it: if `g` solves
`g' = -A(t)·g` then so does `fun t => g t * a`, with initial value `g 0 * a`.

This is the infinitesimal form of the principal-bundle equivariance condition
`R_a ∘ (horizontal lift) = (horizontal lift) ∘ R_a`, at the matrix grade. -/
theorem matrixLift_mul_const
    (A : ℝ → 𝔸) (T : ℝ) (g : ℝ → 𝔸) (a : 𝔸)
    (hg' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t) :
    ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt (fun τ => g τ * a) (-(A t * (g t * a))) (Ici t) t := by
  intro t ht
  have h := (hg' t ht).mul_const a
  have heq : -(A t * g t) * a = -(A t * (g t * a)) := by noncomm_ring
  rwa [heq] at h

/-- **Every solution is the fundamental solution times its initial value.**

Let `Φ` solve the lift ODE with `Φ 0 = 1`. Then any solution `g` of the same
ODE satisfies `g t = Φ t * g 0` on `[0, T]`. Proof: `fun t => Φ t * g 0` is a
solution (`matrixLift_mul_const`) agreeing with `g` at `0`, and Gronwall
uniqueness (`matrixLift_unique`) does the rest.

This is the equivariance statement in usable form — transport from ANY
starting point is right multiplication by the SAME element `Φ t`, so the
lift is a group action on the fibre rather than a family of unrelated maps. -/
theorem matrixLift_eq_fundamental_mul
    (A : ℝ → 𝔸) (T : ℝ) (Φ g : ℝ → 𝔸) (C : ℝ≥0)
    (hC : ∀ t ∈ Ico (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hΦ : ContinuousOn Φ (Icc 0 T))
    (hΦ' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt Φ (-(A t * Φ t)) (Ici t) t)
    (hΦ0 : Φ 0 = 1)
    (hg : ContinuousOn g (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t) :
    EqOn g (fun t => Φ t * g 0) (Icc 0 T) := by
  refine matrixLift_unique A T g (fun t => Φ t * g 0) C hC hg hg'
    (hΦ.mul continuousOn_const) ?_ ?_
  · exact matrixLift_mul_const A T Φ (g 0) hΦ'
  · show g 0 = Φ 0 * g 0
    rw [hΦ0, one_mul]

/-- **Transport is a bijection of the fibre, with an explicit inverse.**

The §Equivariance docstring above claims transport is reversible; nothing in
the build checks a docstring, so here it is as a theorem. For `u` in the
unitary group, right multiplication by `u` is a bijection with inverse right
multiplication by `star u` — and `matrixLift_mem_unitary` (s848) supplies the
hypothesis for any lift with anti-Hermitian coefficient.

Together with `matrixLift_eq_fundamental_mul` this is the statement that
parallel transport along a path is an isomorphism of fibres rather than an
arbitrary map, which is the second half of what "principal connection" buys
(the first half being that it is the SAME map for every point). -/
theorem mul_left_bijective_of_mem_unitary [StarRing 𝔸] (u : 𝔸) (hu : u ∈ unitary 𝔸) :
    Function.Bijective (fun a : 𝔸 => u * a) := by
  obtain ⟨hl, hr⟩ := Unitary.mem_iff.mp hu
  refine Function.bijective_iff_has_inverse.mpr ⟨fun b => star u * b, ?_, ?_⟩
  · intro a
    show star u * (u * a) = a
    rw [← mul_assoc, hl, one_mul]
  · intro b
    show u * (star u * b) = b
    rw [← mul_assoc, hr, one_mul]

/-- **Composition is `mul_assoc`.** The other §Equivariance docstring claim,
proved rather than asserted: transporting by `u` and then by `v` is
transporting by the single element `v * u`. There is no separate groupoid
argument to make — associativity of the algebra IS the composition law, which
is the point of transport being right multiplication by one element. -/
theorem transport_comp (u v : 𝔸) :
    ((fun a : 𝔸 => v * a) ∘ (fun a : 𝔸 => u * a)) = fun a : 𝔸 => (v * u) * a := by
  funext a
  simp [Function.comp, mul_assoc]

-- Type-check verification (Core Principle 6)
#check @mul_left_bijective_of_mem_unitary
#check @transport_comp
#check @matrixLift_mul_const
#check @matrixLift_eq_fundamental_mul

-- Inline probe (Core Principle 6): equivariance is nondegenerate — the
-- translate really is a different curve. Over 𝔸 = ℂ with A = 0 the
-- fundamental solution is constant 1, so transport from a is a itself,
-- and the two curves g ≡ 1 and g · a differ whenever a ≠ 1.
example (a : ℂ) (ha : a ≠ 1) :
    (fun _ : ℝ => (1 : ℂ)) ≠ (fun τ : ℝ => (1 : ℂ) * a) := by
  intro h
  exact ha (by simpa using (congrFun h 0).symm)

end Equivariance

/-! ## Determinant conservation — the SU(n) refinement (session 852)

The s848 unitary-stay brick puts the lift in `U(n)`. The structure group
Yang-Mills is actually about is `SU(n)`, and the whole difference is one
number: the determinant. Liouville's formula supplies it. Along
`g' = -A(t)·g` the determinant satisfies a SCALAR linear ODE,

    (det g)' = trace (-A t) · det g = -(trace (A t)) · det g,

so a TRACELESS coefficient — the `su(n)` condition sitting on top of
`u(n)`'s anti-Hermiticity — leaves `det g` exactly constant. No new
analysis: the same mean-value constancy that closed the cheap half of
unitarity closes this, once the derivative of `det` along a curve exists.

**Where the derivative came from.** Nowhere upstream. Mathlib carries no
Jacobi formula and no differentiability instance for `Matrix.det`, and
lists the companion identity `det (exp A) = exp (trace A)` as an open TODO
at the head of `Analysis/Normed/Algebra/MatrixExponential.lean`; PhysProof
carried nothing (its only adjugate uses are 3×3 Cramer expansions in
`SpecialOrthogonalGroup.lean`). Both were measured before any Lean was
written. The formula is built in-house in
`PhysProof/Analysis/Matrix/DeterminantDerivative.lean` — charter Layer 1
adjacency — and imported here.

**Grade note.** The theorems in THIS section take the velocity hypothesis
ENTRYWISE (`HasDerivWithinAt (fun τ => g τ i j) …`), not as one derivative in
a matrix norm. That is the honest hypothesis for a determinant statement —
`det` is a polynomial in the entries and knows nothing about which of
Mathlib's several matrix norms a caller picked — so these three theorems are
independent of any norm instance, and `matrixLift_mem_specialUnitaryGroup`
correspondingly takes the unitary half as a HYPOTHESIS rather than deriving
it from `matrixLift_mem_unitary`.

The joint between the two grades is built in the `SUBridge` section below
(`hasDerivWithinAt_entry`), and
`matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt` is the composed
theorem that takes only the matrix-valued hypothesis. Both grades are kept:
a caller who has entrywise derivatives and no matrix norm can still use this
section. -/

section SpecialUnitary

variable {m : Type*} [Fintype m] [DecidableEq m]

/-- **Determinant conservation along the lift ODE — Liouville.** For a
traceless coefficient the determinant of a solution of `g' = -A(t)·g` is
constant on `[0, T]`.

The derivative of `det (g t)` is `trace (-(A t)) · det (g t)` by the
in-house Liouville formula
(`MatrixDeterminantDerivative.hasDerivWithinAt_det_of_mulLeft`), and the
trace hypothesis makes that zero at every interior time; mean-value
constancy (`constant_of_has_deriv_right_zero`) does the rest — the same
mechanism as the `g† · g` half of the unitary-stay brick, and for the same
reason: the derivative cancels pointwise rather than needing a uniqueness
theorem. -/
theorem matrixLift_det_conserved
    (A : ℝ → Matrix m m ℂ) (T : ℝ) (g : ℝ → Matrix m m ℂ)
    (htrace : ∀ t ∈ Ico (0 : ℝ) T, Matrix.trace (A t) = 0)
    (hcont : ContinuousOn (fun t => (g t).det) (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T, ∀ i j,
      HasDerivWithinAt (fun τ => g τ i j) ((-(A t * g t)) i j) (Ici t) t) :
    ∀ t ∈ Icc (0 : ℝ) T, (g t).det = (g 0).det := by
  refine constant_of_has_deriv_right_zero hcont ?_
  intro t ht
  have hentry : ∀ i j, HasDerivWithinAt (fun τ => g τ i j)
      (((-(A t)) * g t) i j) (Ici t) t := by
    intro i j
    rw [neg_mul]
    exact hg' t ht i j
  have h := MatrixDeterminantDerivative.hasDerivWithinAt_det_of_mulLeft
    (𝕜 := ℝ) g (-(A t)) (Ici t) t hentry
  rwa [Matrix.trace_neg, htrace t ht, neg_zero, zero_mul] at h

/-- **Unit determinant propagates — the `SU(n)` half of staying in the
group.** A solution of the lift ODE with a traceless coefficient that
starts with `det = 1` keeps it on all of `[0, T]`. -/
theorem matrixLift_det_one
    (A : ℝ → Matrix m m ℂ) (T : ℝ) (g : ℝ → Matrix m m ℂ)
    (htrace : ∀ t ∈ Ico (0 : ℝ) T, Matrix.trace (A t) = 0)
    (hcont : ContinuousOn (fun t => (g t).det) (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T, ∀ i j,
      HasDerivWithinAt (fun τ => g τ i j) ((-(A t * g t)) i j) (Ici t) t)
    (h0 : (g 0).det = 1) :
    ∀ t ∈ Icc (0 : ℝ) T, (g t).det = 1 := by
  intro t ht
  rw [matrixLift_det_conserved A T g htrace hcont hg' t ht, h0]

/-- **SU(n)-stay.** Mathlib's `specialUnitaryGroup` is exactly
`unitaryGroup ⊓ ker det`, so the two conservation laws compose: whatever
keeps the lift unitary, together with the traceless coefficient keeping its
determinant at 1, keeps it in `SU(n)` on all of `[0, T]`.

The unitary premise is taken as a hypothesis by design — see the grade note
above; `matrixLift_mem_unitary` supplies it once a caller fixes a matrix
norm, and that bridge is the named next brick. -/
theorem matrixLift_mem_specialUnitaryGroup
    (A : ℝ → Matrix m m ℂ) (T : ℝ) (g : ℝ → Matrix m m ℂ)
    (htrace : ∀ t ∈ Ico (0 : ℝ) T, Matrix.trace (A t) = 0)
    (hcont : ContinuousOn (fun t => (g t).det) (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T, ∀ i j,
      HasDerivWithinAt (fun τ => g τ i j) ((-(A t * g t)) i j) (Ici t) t)
    (hunitary : ∀ t ∈ Icc (0 : ℝ) T, g t ∈ Matrix.unitaryGroup m ℂ)
    (h0 : (g 0).det = 1) :
    ∀ t ∈ Icc (0 : ℝ) T, g t ∈ Matrix.specialUnitaryGroup m ℂ := fun t ht =>
  Matrix.mem_specialUnitaryGroup_iff.mpr
    ⟨hunitary t ht, matrixLift_det_one A T g htrace hcont hg' h0 t ht⟩

-- Type-check verification (Core Principle 6)
#check @matrixLift_det_conserved
#check @matrixLift_det_one
#check @matrixLift_mem_specialUnitaryGroup

-- Inline probe (Core Principle 6): the premise set is jointly satisfiable —
-- the zero coefficient (traceless) with the constant identity solution
-- inhabits every premise. Degenerate by design: it checks satisfiability,
-- not depth.
example : ∀ t ∈ Icc (0 : ℝ) 1,
    ((fun _ : ℝ => (1 : Matrix (Fin 2) (Fin 2) ℂ)) t).det = 1 := by
  refine matrixLift_det_one (fun _ => 0) 1 (fun _ => 1) ?_ ?_ ?_ ?_
  · intro t _; simp
  · exact continuousOn_const
  · intro t _ i j
    simpa using hasDerivWithinAt_const t (Ici t) ((1 : Matrix (Fin 2) (Fin 2) ℂ) i j)
  · simp

-- Inline probe: the hypothesis class is NOT just the zero coefficient — the
-- `su(2)` generator `diag(i, -i)` is nonzero, anti-Hermitian (the `u(n)`
-- condition the s848 brick needs) AND traceless (the `su(n)` condition this
-- section needs), so the two premises are jointly nondegenerate.
example :
    (!![Complex.I, 0; 0, -Complex.I] : Matrix (Fin 2) (Fin 2) ℂ) ≠ 0 ∧
    star (!![Complex.I, 0; 0, -Complex.I] : Matrix (Fin 2) (Fin 2) ℂ)
      = -(!![Complex.I, 0; 0, -Complex.I] : Matrix (Fin 2) (Fin 2) ℂ) ∧
    Matrix.trace (!![Complex.I, 0; 0, -Complex.I] : Matrix (Fin 2) (Fin 2) ℂ) = 0 := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    have := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
    simp at this
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [Matrix.star_apply, Matrix.conjTranspose_apply, Complex.ext_iff]
  · simp [Matrix.trace_fin_two_of]

end SpecialUnitary

/-! ## The entry bridge, and the composed SU(n)-stay theorem (session 852)

The grade note above named one missing joint: the two bricks meet only if a
matrix-valued `HasDerivWithinAt` implies the entrywise ones. It does, under a
NAMED norm — Mathlib's row-sum operator norm
(`Matrix.linftyOpNormedRing`, `open scoped Matrix.Norms.Operator`), which is
the instance that makes `Matrix m m ℂ` a `NormedRing` in the first place and
therefore the one a caller of `matrixLift_exists` is already using.

The bridge uses the following facts about this norm:

* **The entry bound is not in Mathlib** but is five lines from
  `linfty_opNNNorm_def`: `‖M i j‖₊ ≤ ∑_j' ‖M i j'‖₊ ≤ sup_i ∑_j' ‖M i j'‖₊`.
  (`linfty_opNNNorm_def` states the norm as a `Finset.sup`, not a `ciSup` —
  `Finset.le_sup`, not `le_ciSup`.)
* **`StarModule ℝ` and `NormedAlgebra ℝ` resolve** at this norm. Lean 4.36
  needs the `ContinuousStar` proof registered with the topology projected from
  `Matrix.linftyOpNormedRing`; the local instance below makes that topology
  explicit while keeping the existing operator norm.
* **`CompleteSpace` does NOT resolve, and neither does `FiniteDimensional ℝ`** —
  because `Matrix m m ℂ` is a `def` over `m → m → ℂ` and instance search does
  not cross that barrier. `inferInstanceAs` crosses it in one line, and
  `FiniteDimensional.complete` then supplies completeness. Both are declared
  `local instance` here so nothing leaks into other files' instance search. -/

section SUBridge

open scoped Matrix.Norms.Operator

variable {m : Type*} [Fintype m] [DecidableEq m]

/-- `Matrix m m ℂ` is finite-dimensional over `ℝ`. Instance search does not
see this because `Matrix` is a `def` over the Pi type; `inferInstanceAs`
crosses the barrier. Local — this file needs it to reach `CompleteSpace`,
and a global instance would change instance search elsewhere. -/
local instance instFiniteDimensionalRealMatrix :
    FiniteDimensional ℝ (Matrix m m ℂ) :=
  inferInstanceAs (Module.Finite ℝ (m → m → ℂ))

local instance : @ContinuousStar (Matrix m m ℂ)
    ((Matrix.linftyOpNormedRing (n := m) (α := ℂ)).toMetricSpace.toPseudoMetricSpace.toUniformSpace
    ).toTopologicalSpace _ := by
  constructor
  exact continuous_id.matrix_conjTranspose

/-- **The entry bound for the row-sum operator norm.** Every entry of a
matrix is bounded by its `linfty_op` norm: the entry is one summand of its
own row sum, and the norm is the supremum of the row sums. Not in Mathlib. -/
theorem linftyOp_nnnorm_entry_le (M : Matrix m m ℂ) (i j : m) :
    ‖M i j‖₊ ≤ ‖M‖₊ := by
  rw [Matrix.linfty_opNNNorm_def]
  refine le_trans ?_ (Finset.le_sup (f := fun i => ∑ j, ‖M i j‖₊) (Finset.mem_univ i))
  exact Finset.single_le_sum (f := fun j => ‖M i j‖₊) (fun _ _ => zero_le)
    (Finset.mem_univ j)

/-- Entry extraction as a continuous `ℝ`-linear map, with operator norm at
most 1 by `linftyOp_nnnorm_entry_le`. This is what carries a derivative
through: composing a curve with a continuous linear map differentiates
termwise. -/
noncomputable def entryL (i j : m) : Matrix m m ℂ →L[ℝ] ℂ :=
  LinearMap.mkContinuous (Matrix.entryLinearMap ℝ ℂ i j) 1 (fun M => by
    rw [one_mul]
    convert NNReal.coe_le_coe.mpr (linftyOp_nnnorm_entry_le M i j) using 1 <;> rfl)

@[simp] theorem entryL_apply (i j : m) (M : Matrix m m ℂ) : entryL i j M = M i j := rfl

/-- **The bridge.** A matrix-valued derivative-within is entrywise. This is
the joint the s852 grade note named as missing; it composes `entryL` (a
continuous linear map) with the curve. -/
theorem hasDerivWithinAt_entry {g : ℝ → Matrix m m ℂ} {G : Matrix m m ℂ}
    {s : Set ℝ} {t : ℝ} (hg : HasDerivWithinAt g G s t) (i j : m) :
    HasDerivWithinAt (fun τ => g τ i j) (G i j) s t :=
  (entryL i j).hasFDerivAt.comp_hasDerivWithinAt t hg

/-- **SU(n)-STAY, composed.** For a coefficient that is bounded,
anti-Hermitian AND traceless on `[0, T]` — the `su(n)` Lie-algebra
conditions — a solution of the lift ODE that starts in `SU(n)` stays in
`SU(n)` for all of `[0, T]`.

This is the full matrix-grade statement the s848 unitary brick reached only
half of. Both halves ride the same matrix-valued hypothesis: the unitary half
directly (`matrixLift_mem_unitary`), the determinant half through
`hasDerivWithinAt_entry`. Nothing manifold appears; staying in the actual
Yang-Mills structure group is a theorem of the ambient Banach algebra plus
one in-house determinant derivative. -/
theorem matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt
    (A : ℝ → Matrix m m ℂ) (T : ℝ) (g : ℝ → Matrix m m ℂ) (C : ℝ≥0)
    (hC : ∀ t ∈ Ico (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Ico (0 : ℝ) T, star (A t) = -(A t))
    (htrace : ∀ t ∈ Ico (0 : ℝ) T, Matrix.trace (A t) = 0)
    (hg : ContinuousOn g (Icc 0 T))
    (hg' : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t)
    (h0 : g 0 ∈ Matrix.specialUnitaryGroup m ℂ) :
    ∀ t ∈ Icc (0 : ℝ) T, g t ∈ Matrix.specialUnitaryGroup m ℂ := by
  obtain ⟨hu0, hd0⟩ := Matrix.mem_specialUnitaryGroup_iff.mp h0
  refine matrixLift_mem_specialUnitaryGroup A T g htrace ?_ ?_ ?_ hd0
  · -- the determinant is continuous because every entry is
    exact MatrixDeterminantDerivative.continuousOn_det g (Icc 0 T)
      (fun i j => (entryL i j).continuous.comp_continuousOn hg)
  · -- the entrywise velocity, via the bridge
    exact fun t ht i j => hasDerivWithinAt_entry (hg' t ht) i j
  · -- the unitary half, at the matrix grade, from the s848 brick
    exact matrixLift_mem_unitary A T g C hC hanti hg hg' hu0

/-- **The whole fibre orbit stays in the gauge group.** Combining the two
sections: transport is right multiplication by the fundamental solution
(`matrixLift_eq_fundamental_mul`), and for a traceless anti-Hermitian
coefficient that element lies in `SU(n)`
(`matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt`), so every point of
the fibre is carried to a point of the fibre — `SU(n)` is a submonoid and the
product of two of its elements is one of its elements.

Stated as the one-line corollary it is, because the content is entirely in
the two theorems it composes: what makes this parallel transport in a
principal `SU(n)`-bundle rather than an ODE that happens to preserve a
determinant is that the SAME element moves every fibre point. -/
theorem transport_mem_specialUnitaryGroup {Φt a : Matrix m m ℂ}
    (hΦ : Φt ∈ Matrix.specialUnitaryGroup m ℂ)
    (ha : a ∈ Matrix.specialUnitaryGroup m ℂ) :
    Φt * a ∈ Matrix.specialUnitaryGroup m ℂ :=
  Submonoid.mul_mem _ hΦ ha

/-- **EXISTENCE of an SU(n)-valued lift — the headline of this road.**

For a coefficient that is continuous, norm-bounded, anti-Hermitian AND
traceless on `[0, T]` — exactly the conditions saying `A t` takes values in
the Lie algebra `su(n)` — the lift ODE `g' = -A(t)·g` has a solution on the
WHOLE of `[0, T]` starting from any `g₀ ∈ SU(n)`, and that solution stays in
`SU(n)` at every time.

This is an assembly, and every piece was built separately on this road:

* `matrixLift_chained_exists` (s849, re-proved s850 as a corollary of the
  project's own general-linear existence) supplies the solution on an
  arbitrary interval with no step-bound premise;
* `matrixLift_mem_unitary` (s848) keeps it unitary — `star g · g` by
  pointwise cancellation, `g · star g` by Gronwall against the constant
  solution `1`;
* `matrixLift_det_one` (s852) keeps the determinant at 1, via the in-house
  Jacobi/Liouville formula, which is what upgrades `U(n)` to `SU(n)`;
* `hasDerivWithinAt_entry` (s852) is the joint between the matrix-valued
  hypothesis the first two consume and the entrywise one the third needs.

Nothing manifold appears anywhere. Existence, uniqueness, staying in the
gauge group, and right-equivariance are all theorems of the ambient Banach
algebra plus Mathlib's ODE API plus one determinant derivative we had to
build ourselves. The bundle-grade twins in `Connection.lean` remain open and
untouched — their types carry no norm, and that gap is a TYPE, not a
difficulty. -/
theorem exists_matrixLift_mem_specialUnitaryGroup
    (A : ℝ → Matrix m m ℂ) (T : ℝ) (hT0 : 0 ≤ T) (g₀ : Matrix m m ℂ) (C : ℝ≥0)
    (hAc : ContinuousOn A (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Icc (0 : ℝ) T, star (A t) = -(A t))
    (htrace : ∀ t ∈ Icc (0 : ℝ) T, Matrix.trace (A t) = 0)
    (h0 : g₀ ∈ Matrix.specialUnitaryGroup m ℂ) :
    ∃ g : ℝ → Matrix m m ℂ, g 0 = g₀ ∧
      (∀ t ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) ∧
      ∀ t ∈ Icc (0 : ℝ) T, g t ∈ Matrix.specialUnitaryGroup m ℂ := by
  obtain ⟨hu0, hd0⟩ := Matrix.mem_specialUnitaryGroup_iff.mp h0
  obtain ⟨g, hg0, hgd⟩ := matrixLift_chained_exists A T hT0 g₀ C hAc hC
  refine ⟨g, hg0, hgd, ?_⟩
  -- continuity comes free from differentiability on the interval
  have hcont : ContinuousOn g (Icc 0 T) := HasDerivWithinAt.continuousOn hgd
  -- the conservation laws want a right-derivative at interior times; the
  -- `Icc`-within derivative restricts to `Ici` because `Icc 0 T` is a
  -- neighbourhood of `t` within `Ici t` for `t ∈ Ico 0 T` (the s851 idiom).
  have hIci : ∀ t ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Ici t) t := fun t ht =>
    (hgd t (Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin
      (Icc_mem_nhdsGE_of_mem ht)
  intro t ht
  refine Matrix.mem_specialUnitaryGroup_iff.mpr ⟨?_, ?_⟩
  · exact matrixLift_mem_unitary A T g C
      (fun s hs => hC s (Ico_subset_Icc_self hs))
      (fun s hs => hanti s (Ico_subset_Icc_self hs))
      hcont hIci (hg0 ▸ hu0) t ht
  · refine matrixLift_det_one A T g
      (fun s hs => htrace s (Ico_subset_Icc_self hs))
      (MatrixDeterminantDerivative.continuousOn_det g (Icc 0 T)
        (fun i j => (entryL i j).continuous.comp_continuousOn hcont))
      (fun s hs i j => hasDerivWithinAt_entry (hIci s hs) i j)
      (hg0 ▸ hd0) t ht

-- Type-check verification (Core Principle 6)
#check @exists_matrixLift_mem_specialUnitaryGroup
#check @transport_mem_specialUnitaryGroup
#check @linftyOp_nnnorm_entry_le
#check @entryL
#check @hasDerivWithinAt_entry
#check @matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt

-- Inline probe (Core Principle 6): the composed premise set is inhabited —
-- the zero coefficient (bounded, anti-Hermitian, traceless) with the
-- constant identity solution, which starts in SU(2). Degenerate by design:
-- it checks joint satisfiability of all seven premises at once, which is
-- what a composed theorem can most easily get wrong.
example : ∀ t ∈ Icc (0 : ℝ) 1,
    ((fun _ : ℝ => (1 : Matrix (Fin 2) (Fin 2) ℂ)) t)
      ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  refine matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt
    (fun _ => 0) 1 (fun _ => 1) 0 ?_ ?_ ?_ ?_ ?_ ?_
  · intro t _; simp
  · intro t _; simp
  · intro t _; simp
  · exact continuousOn_const
  · intro t _
    convert hasDerivWithinAt_const t (Ici t) (1 : Matrix (Fin 2) (Fin 2) ℂ) using 1 <;>
      first | rfl | simp
  · exact Matrix.mem_specialUnitaryGroup_iff.mpr ⟨(unitary _).one_mem, by simp⟩

end SUBridge

/-! ## Time reversal — the inverse transport is itself a transport (session 855)

s853 proved transport is right multiplication by ONE group element and s854
proved that element acts bijectively (`mul_left_bijective_of_mem_unitary`).
Both statements are about the map. Neither says the *inverse map is again a
transport* — that the element `star (g T)` is realised by running some
connection of the same kind, rather than merely existing in the group.

That is what this section proves, and the mechanism is time reversal.

**Why the grade matters.** The §Equivariance and §SpecialUnitary theorems
take the velocity within `Ici t` — a RIGHT derivative, which is the natural
grade for a forward-marching ODE and is exactly the wrong grade here:
reflecting `Ici t` gives `Iic (T - t)`, and the hypothesis no longer has the
shape the conclusion needs. The `Icc 0 T` grade used by
`matrixLift_chained_exists` is symmetric under `σ ↦ T - σ`, so the reflection
maps the hypothesis set onto itself and `HasDerivWithinAt.scomp` applies with
no side conditions. The whole section is stated at that grade for that
reason.

**Honest scope — this is not yet a holonomy group.** Classically the
holonomy group is the set of transports around CLOSED LOOPS in a base
manifold, and its being a subgroup is the standing room for Ambrose–Singer.
Here the base is an interval, not a manifold with loops, so what is proved
below is the closure property itself — inverses — and not the group. Two
further pieces are needed before the word "holonomy" is earned: a base with
loops, and concatenation (which is `matrixLift_chained_exists` plus a
seam, `hasDerivWithinAt_Icc_glue` in `HorizontalLiftPicard.lean`). Neither
is claimed here. -/

section Reversal

omit [CompleteSpace 𝔸] in
/-- **Reflecting a solution solves the reversed equation.** If `g` is a lift
for the coefficient `A` on `[0, T]`, then `σ ↦ g (T - σ)` is a lift on the
same interval for the reversed coefficient `Ã σ = -A (T - σ)`.

The proof is one application of `HasDerivWithinAt.scomp` along the affine
reflection `σ ↦ T - σ`, whose derivative is `-1`; the sign it contributes is
precisely the sign that turns `A` into `-A`. `Icc 0 T` is mapped to itself by
the reflection, which is the only side condition. -/
theorem matrixLift_reverse
    (A : ℝ → 𝔸) (T : ℝ) (g : ℝ → 𝔸)
    (hg : ∀ t ∈ Icc (0 : ℝ) T, HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ∀ s ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt (fun σ => g (T - σ))
        (-((-(A (T - s))) * g (T - s))) (Icc (0 : ℝ) T) s := by
  intro s hs
  obtain ⟨hs0, hsT⟩ := hs
  have hmem : T - s ∈ Icc (0 : ℝ) T := ⟨by linarith, by linarith⟩
  have hmaps : MapsTo (fun σ : ℝ => T - σ) (Icc (0 : ℝ) T) (Icc (0 : ℝ) T) := by
    rintro σ ⟨h0, h1⟩
    exact ⟨by linarith, by linarith⟩
  have haff : HasDerivWithinAt (fun σ : ℝ => T - σ) (-1) (Icc (0 : ℝ) T) s := by
    simpa using (hasDerivWithinAt_id s (Icc (0 : ℝ) T)).const_sub T
  have h := (hg (T - s) hmem).scomp s haff hmaps
  convert h using 1 <;> simp [Function.comp_def, neg_mul]

omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **Reversal is an involution.** Reflecting twice is the identity — the way
back of the way back is the way there. Stated on the curve; the same
`sub_sub_cancel` gives it for the coefficient. -/
theorem reverse_involutive (T : ℝ) (g : ℝ → 𝔸) :
    (fun σ : ℝ => (fun τ : ℝ => g (T - τ)) (T - σ)) = g := by
  funext σ
  simp

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The reversed coefficient is still anti-Hermitian.** `u(n)` is closed
under the reversal, so the reversed connection is a connection of the same
kind — this is what makes the inverse transport an admissible transport
rather than merely an element of the group. -/
theorem reverse_star_eq_neg [StarAddMonoid 𝔸]
    (A : ℝ → 𝔸) (T : ℝ)
    (hA : ∀ t ∈ Icc (0 : ℝ) T, star (A t) = -A t) :
    ∀ s ∈ Icc (0 : ℝ) T, star (-(A (T - s))) = -(-(A (T - s))) := by
  intro s hs
  obtain ⟨hs0, hsT⟩ := hs
  have hmem : T - s ∈ Icc (0 : ℝ) T := ⟨by linarith, by linarith⟩
  rw [star_neg, hA (T - s) hmem]

omit [CompleteSpace 𝔸] in
/-- **The inverse of a transport is itself a transport.**

Let `g` be a lift for `A` on `[0, T]` starting at `1`, with unitary endpoint.
Then there is a lift `h` for the REVERSED coefficient, also starting at `1`,
whose endpoint is `star (g T)` — the inverse of the original transport.

`h` is the reflected curve right-translated by `star (g T)`; right
translation preserves solutions (the §Equivariance mechanism, here at the
`Icc` grade) and the two endpoint values are the two unitarity equations.

This is the closure-under-inverses half of "the transports form a group".
The other two halves are the identity (take `A = 0`, `g = 1`) and products
(concatenation — see the section header for why that is not claimed here). -/
theorem matrixLift_reverse_star_transport [StarRing 𝔸]
    (A : ℝ → 𝔸) (T : ℝ) (g : ℝ → 𝔸)
    (hg : ∀ t ∈ Icc (0 : ℝ) T, HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t)
    (hg0 : g 0 = 1) (hu : g T ∈ unitary 𝔸) :
    ∃ h : ℝ → 𝔸, h 0 = 1 ∧ h T = star (g T) ∧
      ∀ s ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt h (-((-(A (T - s))) * h s)) (Icc (0 : ℝ) T) s := by
  refine ⟨fun σ => g (T - σ) * star (g T), ?_, ?_, ?_⟩
  · show g (T - 0) * star (g T) = 1
    rw [sub_zero]
    exact (Unitary.mem_iff.mp hu).2
  · show g (T - T) * star (g T) = star (g T)
    rw [sub_self, hg0, one_mul]
  · intro s hs
    have h := (matrixLift_reverse A T g hg s hs).mul_const (star (g T))
    have heq : -((-(A (T - s))) * g (T - s)) * star (g T)
        = -((-(A (T - s))) * (g (T - s) * star (g T))) := by
      noncomm_ring
    rwa [heq] at h

-- Type-check verification (Core Principle 6)
#check @matrixLift_reverse
#check @reverse_involutive
#check @reverse_star_eq_neg
#check @matrixLift_reverse_star_transport

-- Inline probe (Core Principle 6): the reversal theorem applied to a
-- NON-CONSTANT solution, so the probe checks the mechanism and not just
-- satisfiability. For a square-zero `N` the affine curve `g t = 1 - t • N`
-- solves `g' = -(N · g)` exactly, because `N · (t • N) = t • N² = 0` kills
-- the only term that would spoil it.
example (N : 𝔸) (hN : N * N = 0) (T : ℝ) :
    ∀ s ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt (fun σ : ℝ => (1 : 𝔸) - (T - σ) • N)
        (-((-N) * ((1 : 𝔸) - (T - s) • N))) (Icc (0 : ℝ) T) s := by
  refine matrixLift_reverse (fun _ => N) T (fun t => (1 : 𝔸) - t • N) ?_
  intro t _
  have h : HasDerivWithinAt (fun t : ℝ => (1 : 𝔸) - t • N) (-N) (Icc (0 : ℝ) T) t := by
    convert (hasDerivWithinAt_const t (Icc (0 : ℝ) T) (1 : 𝔸)).sub
      ((hasDerivWithinAt_id t (Icc (0 : ℝ) T)).smul_const N) using 1 <;> first | rfl | simp
  have heq : -(N * ((1 : 𝔸) - t • N)) = -N := by
    rw [mul_sub, mul_one, mul_smul_comm, hN, smul_zero, sub_zero]
  rwa [heq]

-- Inline probe: the square-zero class is inhabited by a NONZERO element, so
-- the probe above is not vacuous.
example : (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) ℂ) ≠ 0 ∧
    (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) ℂ) * (!![0, 1; 0, 0]) = 0 := by
  constructor
  · intro h
    have := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h
    simp at this
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [Matrix.mul_apply, Fin.sum_univ_succ]

end Reversal

/-! ## Concatenation — the third closure law, at the grade that admits it (session 856)

s855 proved inverses at the symmetric `Icc 0 T` grade and, in the same
session, proved why products cannot join them there:
`no_hasDerivWithinAt_of_seam_velocity_mismatch` (`HorizontalLiftPicard.lean`)
shows that a splice whose one-sided velocities disagree has **no** two-sided
derivative at the seam, for any value. Concatenating two connections that do
not happen to agree at the handover is exactly that situation.

The forward grade has no such obstruction. `HasDerivWithinAt … (Ici t) t` is a
right derivative, and a concatenation only ever needs the right-hand
derivative at the seam — the left branch is not consulted there at all. So the
splice glues with **no compatibility premise**: `A₁ T₁` and `A₂ 0` may differ
freely.

That is the whole content of the grade observation from s855, now with both
halves proved: the symmetric grade is closed under reversal and not under
concatenation; the forward grade is closed under concatenation and not under
reversal. Neither is deficient — they answer different questions — and the
classical repair that makes both available at once (reparametrise so the
connection comes to rest near the endpoints) is a further condition, not a
better grade.

**Honest scope.** With identity (`A = 0`), inverses (s855, `Icc` grade) and
products (here, `Ici` grade) the three closure laws are all proved, but they
are NOT yet proved at one common grade, so this does not assemble into "the
transports form a group" without the endpoint-rest condition. That statement
is not made here. -/

section Concatenation

/-- The concatenated coefficient: run `A₁` on `[0, T₁)`, then `A₂` shifted to
start at `T₁`. At the seam the value is `A₂ 0`, which is the one the forward
derivative consults. -/
noncomputable def concatCoeff (A₁ A₂ : ℝ → 𝔸) (T₁ : ℝ) : ℝ → 𝔸 :=
  fun t => if t < T₁ then A₁ t else A₂ (t - T₁)

/-- The concatenated lift: follow `g₁`, then follow `g₂` **right-translated by
the state reached at the seam**. The translation is what makes the two pieces
compose — it is the §Equivariance mechanism (`matrixLift_mul_const`) doing the
joining work, not a new construction. -/
noncomputable def concatLift (g₁ g₂ : ℝ → 𝔸) (T₁ : ℝ) : ℝ → 𝔸 :=
  fun t => if t ≤ T₁ then g₁ t else g₂ (t - T₁) * g₁ T₁

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- The splice starts where `g₁` starts. -/
theorem concatLift_zero (g₁ g₂ : ℝ → 𝔸) (T₁ : ℝ) (hT₁ : 0 ≤ T₁) :
    concatLift g₁ g₂ T₁ 0 = g₁ 0 := by
  simp [concatLift, hT₁]

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The endpoint is the product, in the order the transports compose.**
`g₂ T₂ * g₁ T₁` — first `g₁`, then `g₂` — matching `transport_comp` (s854),
where transporting by `u` then `v` is transporting by `v * u`.

No normalisation premise: `g₂ 0 = 1` is what makes the two branches AGREE at
the seam (needed by `matrixLift_concat`), but the endpoint is strictly inside
the second branch, so it does not enter here. The hypothesis was written and
then removed when the linter showed it unused — a premise nothing consumes
misreports what the theorem depends on. -/
theorem concatLift_end (g₁ g₂ : ℝ → 𝔸) (T₁ T₂ : ℝ) (hT₂ : 0 < T₂) :
    concatLift g₁ g₂ T₁ (T₁ + T₂) = g₂ T₂ * g₁ T₁ := by
  have h : ¬ (T₁ + T₂ ≤ T₁) := by linarith
  simp only [concatLift, if_neg h]
  congr 1
  ring_nf

omit [CompleteSpace 𝔸] in
/-- **Products glue at the forward grade, with no seam premise.**

If `g₁` lifts `A₁` on `[0, T₁)` and `g₂` lifts `A₂` on `[0, T₂)`, both in the
right-derivative sense, then the splice lifts the concatenated coefficient on
all of `[0, T₁ + T₂)`.

Nothing relates `A₁ T₁` to `A₂ 0`. At the seam the goal is a derivative within
`Ici T₁`, which never looks left, so the left branch's velocity is simply not
part of the question — which is the precise sense in which the s855
obstruction does not apply here.

Three cases. Below the seam the splice agrees with `g₁` on a right
neighbourhood (`Iio T₁` is open), so `congr_of_eventuallyEq` transports the
hypothesis. At and above it the splice agrees with the translated `g₂` on the
whole of `Ici t` — at the seam itself only because `g₂ 0 = 1` makes both
branches give `g₁ T₁` — and the derivative is the shift (`scomp` along
`τ ↦ τ - T₁`, derivative `1`) followed by right translation. -/
theorem matrixLift_concat
    (A₁ A₂ : ℝ → 𝔸) (T₁ T₂ : ℝ) (g₁ g₂ : ℝ → 𝔸)
    (hg₂0 : g₂ 0 = 1)
    (h₁ : ∀ t ∈ Ico (0 : ℝ) T₁, HasDerivWithinAt g₁ (-(A₁ t * g₁ t)) (Ici t) t)
    (h₂ : ∀ t ∈ Ico (0 : ℝ) T₂, HasDerivWithinAt g₂ (-(A₂ t * g₂ t)) (Ici t) t) :
    ∀ t ∈ Ico (0 : ℝ) (T₁ + T₂),
      HasDerivWithinAt (concatLift g₁ g₂ T₁)
        (-(concatCoeff A₁ A₂ T₁ t * concatLift g₁ g₂ T₁ t)) (Ici t) t := by
  intro t ht
  obtain ⟨ht0, htT⟩ := ht
  by_cases hlt : t < T₁
  · -- BELOW THE SEAM: the splice is `g₁` on a right neighbourhood of `t`.
    have hmem : t ∈ Ico (0 : ℝ) T₁ := ⟨ht0, hlt⟩
    have hval : concatLift g₁ g₂ T₁ t = g₁ t := by
      simp [concatLift, le_of_lt hlt]
    have heq : concatLift g₁ g₂ T₁ =ᶠ[nhdsWithin t (Ici t)] g₁ := by
      refine Filter.eventually_of_mem
        (mem_nhdsWithin_of_mem_nhds (isOpen_Iio.mem_nhds hlt)) ?_
      intro τ hτ
      simp [concatLift, le_of_lt (Set.mem_Iio.mp hτ)]
    have hcoeff : concatCoeff A₁ A₂ T₁ t = A₁ t := by simp [concatCoeff, hlt]
    rw [hval, hcoeff]
    exact (h₁ t hmem).congr_of_eventuallyEq heq hval
  · -- AT OR ABOVE THE SEAM: the splice is the translated `g₂` on all of `Ici t`.
    replace hlt : T₁ ≤ t := not_lt.mp hlt
    have hs0 : 0 ≤ t - T₁ := by linarith
    have hsT : t - T₁ < T₂ := by linarith
    have hmem : t - T₁ ∈ Ico (0 : ℝ) T₂ := ⟨hs0, hsT⟩
    have hEq : Set.EqOn (concatLift g₁ g₂ T₁) (fun τ => g₂ (τ - T₁) * g₁ T₁) (Ici t) := by
      intro τ hτ
      have hτT : T₁ ≤ τ := le_trans hlt hτ
      by_cases hle : τ ≤ T₁
      · have hτeq : τ = T₁ := le_antisymm hle hτT
        simp [concatLift, hτeq, hg₂0]
      · simp [concatLift, hle]
    -- shift: `τ ↦ τ - T₁` maps `Ici t` into `Ici (t - T₁)` with derivative 1
    have hmaps : Set.MapsTo (fun τ : ℝ => τ - T₁) (Ici t) (Ici (t - T₁)) := by
      intro τ hτ
      exact sub_le_sub_right hτ T₁
    have hshift : HasDerivWithinAt (fun τ : ℝ => τ - T₁) 1 (Ici t) t := by
      simpa using (hasDerivWithinAt_id t (Ici t)).sub_const T₁
    have hcomp : HasDerivWithinAt (fun τ => g₂ (τ - T₁))
        (-(A₂ (t - T₁) * g₂ (t - T₁))) (Ici t) t := by
      have := (h₂ (t - T₁) hmem).scomp t hshift hmaps
      convert this using 1 <;> simp [Function.comp_def]
    have hmul := hcomp.mul_const (g₁ T₁)
    have hval : concatLift g₁ g₂ T₁ t = g₂ (t - T₁) * g₁ T₁ := hEq Set.self_mem_Ici
    have hcoeff : concatCoeff A₁ A₂ T₁ t = A₂ (t - T₁) := by
      simp [concatCoeff, not_lt.mpr hlt]
    rw [hval, hcoeff]
    have hring : -(A₂ (t - T₁) * g₂ (t - T₁)) * g₁ T₁
        = -(A₂ (t - T₁) * (g₂ (t - T₁) * g₁ T₁)) := by noncomm_ring
    rw [hring] at hmul
    exact hmul.congr (fun s hs => hEq hs) hval

-- Type-check verification (Core Principle 6)
#check @concatCoeff
#check @concatLift
#check @concatLift_zero
#check @concatLift_end
#check @matrixLift_concat

-- Inline probe (Core Principle 6): the seam is genuinely UNCONSTRAINED — the
-- theorem is applied with two coefficients that disagree at the handover
-- (`A₁ ≡ N`, `A₂ ≡ 0`), which is exactly the configuration the s855 seam
-- theorem shows has no two-sided derivative. At the forward grade it glues.
example (N : 𝔸) (hN : N * N = 0) (T₁ T₂ : ℝ) :
    ∀ t ∈ Ico (0 : ℝ) (T₁ + T₂),
      HasDerivWithinAt (concatLift (fun t => (1 : 𝔸) - t • N) (fun _ => (1 : 𝔸)) T₁)
        (-(concatCoeff (fun _ => N) (fun _ => 0) T₁ t *
            concatLift (fun t => (1 : 𝔸) - t • N) (fun _ => (1 : 𝔸)) T₁ t)) (Ici t) t := by
  refine matrixLift_concat (fun _ => N) (fun _ => 0) T₁ T₂ _ _ rfl ?_ ?_
  · intro t _
    have h : HasDerivWithinAt (fun t : ℝ => (1 : 𝔸) - t • N) (-N) (Ici t) t := by
      convert (hasDerivWithinAt_const t (Ici t) (1 : 𝔸)).sub
        ((hasDerivWithinAt_id t (Ici t)).smul_const N) using 1 <;> first | rfl | simp
    have heq : -(N * ((1 : 𝔸) - t • N)) = -N := by
      rw [mul_sub, mul_one, mul_smul_comm, hN, smul_zero, sub_zero]
    rwa [heq]
  · intro t _
    simpa using hasDerivWithinAt_const t (Ici t) (1 : 𝔸)

end Concatenation

/-! ## The endpoint-rest condition — where the two grades meet (session 856)

Three facts are now proved and they fit together exactly:

* **s855** — at the symmetric `Icc` grade a splice whose one-sided velocities
  disagree has NO derivative at the seam, for any value
  (`no_hasDerivWithinAt_of_seam_velocity_mismatch`).
* **§Concatenation above** — at the forward `Ici` grade the seam is never
  asked about the left branch, so products glue with no premise at all.
* **Here** — at the `Icc` grade products glue exactly when the two
  coefficients AGREE at the handover, and the classical endpoint-rest
  condition is the standard way to arrange that: if both vanish there, they
  agree there trivially.

So the grade split is not a defect to be worked around; it is a statement
about what each question can see, and the rest condition is the price of
asking both at once. That price is one hypothesis, `A₁ T₁ = A₂ 0`, and the
proof below shows it is the ONLY thing the `Icc`-grade concatenation needs
beyond what the forward grade already had.

Reversal preserves the rest condition (`restsAtEnds_reverse`), so the
unified grade is closed under both closure laws — which is the missing
ingredient for a holonomy *group*. That statement still is not made here:
it needs the transports to be collected into a set, and this section supplies
the analysis, not the algebra. -/

section EndpointRest

/-- **At rest near the ends.** `A` vanishes on `[0, ε)` and on `(T - ε, T]`.
The classical condition on a loop reparametrised to start and stop at rest;
here it is stated on the connection, which is where it does its work. -/
def RestsAtEnds (A : ℝ → 𝔸) (T ε : ℝ) : Prop :=
  (∀ t, 0 ≤ t → t < ε → A t = 0) ∧ (∀ t, T - ε < t → t ≤ T → A t = 0)

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **Rest survives reversal.** The reversed coefficient `σ ↦ -A (T - σ)` is
at rest near the ends of `[0, T]` whenever `A` is — the two ends simply swap
roles. This is what makes the rest condition usable: the grade it unlocks is
closed under BOTH closure laws, not just the one it was introduced for. -/
theorem restsAtEnds_reverse (A : ℝ → 𝔸) (T ε : ℝ) (h : RestsAtEnds A T ε) :
    RestsAtEnds (fun σ => -A (T - σ)) T ε := by
  obtain ⟨hlo, hhi⟩ := h
  constructor
  · intro t ht0 htε
    have : T - ε < T - t := by linarith
    simp [hhi (T - t) this (by linarith)]
  · intro t htε htT
    have h0 : (0 : ℝ) ≤ T - t := by linarith
    simp [hlo (T - t) h0 (by linarith)]

omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **On the first window the concatenated coefficient IS the first one** —
provided they agree at the handover.

Below the seam this is definitional. AT the seam the concatenation takes the
SECOND branch (`A₂ 0`), because the forward derivative there consults the
second branch; the first window's hypothesis offers `A₁ T₁`. Those are
different terms, and `hseam` is exactly the assumption that they are the same
vector. Everything the `Icc`-grade concatenation needs beyond the forward
grade is this one line. -/
theorem concatCoeff_eqOn_left
    (A₁ A₂ : ℝ → 𝔸) (T₁ : ℝ) (hseam : A₁ T₁ = A₂ 0) :
    Set.EqOn (concatCoeff A₁ A₂ T₁) A₁ (Set.Icc 0 T₁) := by
  intro t ht
  by_cases hlt : t < T₁
  · simp [concatCoeff, hlt]
  · have htT : t = T₁ := le_antisymm ht.2 (not_lt.mp hlt)
    simp [concatCoeff, htT, hseam]

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **Endpoint rest supplies the seam agreement.** If `A₁` is at rest near the
ends of `[0, T₁]` and `A₂` near the ends of `[0, T₂]`, then both vanish at the
handover, so they agree there for free. -/
theorem seam_agree_of_restsAtEnds
    (A₁ A₂ : ℝ → 𝔸) (T₁ T₂ ε : ℝ) (hε : 0 < ε)
    (h₁ : RestsAtEnds A₁ T₁ ε) (h₂ : RestsAtEnds A₂ T₂ ε) :
    A₁ T₁ = A₂ 0 := by
  rw [h₁.2 T₁ (by linarith) le_rfl, h₂.1 0 le_rfl hε]

omit [CompleteSpace 𝔸] in
/-- **Products glue at the SYMMETRIC grade too, given seam agreement.**

The same splice as `matrixLift_concat`, now with two-sided derivatives within
`[0, T₁ + T₂]` — the grade at which `matrixLift_reverse` lives. The proof is
the project's own seam lemma (`hasDerivWithinAt_Icc_glue_gen`,
`HorizontalLiftPicard.lean`) applied to the single field
`f t x = -(concatCoeff A₁ A₂ T₁ t * x)`; the glue lemma needs the two pieces
to solve THE SAME field and to agree in state at the seam, and `hseam` is what
makes the first window's hypothesis a statement about that field.

With `seam_agree_of_restsAtEnds` supplying `hseam`, inverses (s855) and
products (here) are finally available at one grade. -/
theorem matrixLift_concat_Icc
    (A₁ A₂ : ℝ → 𝔸) (T₁ T₂ : ℝ) (hT₁ : 0 ≤ T₁) (hT₂ : 0 ≤ T₂)
    (g₁ g₂ : ℝ → 𝔸) (hg₂0 : g₂ 0 = 1) (hseam : A₁ T₁ = A₂ 0)
    (h₁ : ∀ t ∈ Set.Icc (0 : ℝ) T₁,
      HasDerivWithinAt g₁ (-(A₁ t * g₁ t)) (Set.Icc (0 : ℝ) T₁) t)
    (h₂ : ∀ t ∈ Set.Icc (0 : ℝ) T₂,
      HasDerivWithinAt g₂ (-(A₂ t * g₂ t)) (Set.Icc (0 : ℝ) T₂) t) :
    ∀ t ∈ Set.Icc (0 : ℝ) (T₁ + T₂),
      HasDerivWithinAt (concatLift g₁ g₂ T₁)
        (-(concatCoeff A₁ A₂ T₁ t * concatLift g₁ g₂ T₁ t))
        (Set.Icc (0 : ℝ) (T₁ + T₂)) t := by
  have hcoeff := concatCoeff_eqOn_left A₁ A₂ T₁ hseam
  -- FIRST WINDOW: g₁ already solves the concatenated field, via `hcoeff`.
  have hL : ∀ t ∈ Set.Icc (0 : ℝ) T₁,
      HasDerivWithinAt g₁ (-(concatCoeff A₁ A₂ T₁ t * g₁ t))
        (Set.Icc (0 : ℝ) T₁) t := by
    intro t ht
    rw [hcoeff ht]
    exact h₁ t ht
  -- SECOND WINDOW: the shifted, right-translated g₂.
  have hR : ∀ t ∈ Set.Icc T₁ (T₁ + T₂),
      HasDerivWithinAt (fun u => g₂ (u - T₁) * g₁ T₁)
        (-(concatCoeff A₁ A₂ T₁ t * (g₂ (t - T₁) * g₁ T₁)))
        (Set.Icc T₁ (T₁ + T₂)) t := by
    intro t ht
    obtain ⟨htlo, hthi⟩ := ht
    have hmem : t - T₁ ∈ Set.Icc (0 : ℝ) T₂ := ⟨by linarith, by linarith⟩
    have hmaps : Set.MapsTo (fun u : ℝ => u - T₁) (Set.Icc T₁ (T₁ + T₂))
        (Set.Icc (0 : ℝ) T₂) := by
      rintro u ⟨u0, u1⟩
      exact ⟨by linarith, by linarith⟩
    have hshift : HasDerivWithinAt (fun u : ℝ => u - T₁) 1
        (Set.Icc T₁ (T₁ + T₂)) t := by
      simpa using (hasDerivWithinAt_id t (Set.Icc T₁ (T₁ + T₂))).sub_const T₁
    have hcomp : HasDerivWithinAt (fun u => g₂ (u - T₁))
        (-(A₂ (t - T₁) * g₂ (t - T₁))) (Set.Icc T₁ (T₁ + T₂)) t := by
      convert (h₂ (t - T₁) hmem).scomp t hshift hmaps using 1 <;>
        simp [Function.comp_def]
    have hmul := hcomp.mul_const (g₁ T₁)
    have hc : concatCoeff A₁ A₂ T₁ t = A₂ (t - T₁) := by
      simp [concatCoeff, not_lt.mpr htlo]
    rw [hc]
    have hring : -(A₂ (t - T₁) * g₂ (t - T₁)) * g₁ T₁
        = -(A₂ (t - T₁) * (g₂ (t - T₁) * g₁ T₁)) := by noncomm_ring
    rwa [hring] at hmul
  -- STATE AGREEMENT at the seam, which is where `g₂ 0 = 1` is used.
  have hstate : g₁ T₁ = (fun u => g₂ (u - T₁) * g₁ T₁) T₁ := by
    simp [hg₂0]
  have hglue := PhysProof.hasDerivWithinAt_Icc_glue_gen
    (f := fun t x => -(concatCoeff A₁ A₂ T₁ t * x))
    hT₁ (by linarith : T₁ ≤ T₁ + T₂) hL hR hstate
  intro t ht
  exact hglue t ht

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **Rest survives concatenation.** If `A₁` is at rest near the ends of
`[0, T₁]` and `A₂` near the ends of `[0, T₂]`, the concatenated coefficient is
at rest near the ends of `[0, T₁ + T₂]`.

Together with `restsAtEnds_reverse` this closes the rest-at-ends class under
**both** closure laws — the missing ingredient s856 named for a holonomy
*group*, since `matrixLift_concat_Icc` and `matrixLift_reverse` now land inside
the same hypothesis class rather than merely at the same derivative grade.

The two interesting cases are the ones where a rest window is wider than the
piece it belongs to. When `T₁ < ε` a point near the START of the concatenation
can already sit past the seam, so it is `A₂`'s *lower* window that has to
answer for it; symmetrically when `T₂ < ε` a point near the END can still sit
before the seam and `A₁`'s *upper* window answers. Both go through because the
windows are stated with `<` against a shifted argument, and `0 ≤ T₁`, `0 ≤ T₂`
are exactly what carries the shift. -/
theorem restsAtEnds_concat (A₁ A₂ : ℝ → 𝔸) (T₁ T₂ ε : ℝ)
    (hT₁ : 0 ≤ T₁) (hT₂ : 0 ≤ T₂)
    (h₁ : RestsAtEnds A₁ T₁ ε) (h₂ : RestsAtEnds A₂ T₂ ε) :
    RestsAtEnds (concatCoeff A₁ A₂ T₁) (T₁ + T₂) ε := by
  obtain ⟨h₁lo, h₁hi⟩ := h₁
  obtain ⟨h₂lo, h₂hi⟩ := h₂
  constructor
  · intro t ht0 htε
    by_cases hlt : t < T₁
    · simpa [concatCoeff, hlt] using h₁lo t ht0 htε
    · -- past the seam already: T₁ < ε, so `A₂`'s lower window answers
      have hge : T₁ ≤ t := not_lt.mp hlt
      simpa [concatCoeff, hlt] using
        h₂lo (t - T₁) (by linarith) (by linarith)
  · intro t htε htT
    by_cases hlt : t < T₁
    · -- still before the seam: T₂ < ε, so `A₁`'s upper window answers
      simpa [concatCoeff, hlt] using
        h₁hi t (by linarith) (le_of_lt hlt)
    · have hge : T₁ ≤ t := not_lt.mp hlt
      simpa [concatCoeff, hlt] using
        h₂hi (t - T₁) (by linarith) (by linarith)

/-! ### The class, not the coefficient

`restsAtEnds_reverse` and `restsAtEnds_concat` are statements about a
coefficient. What s856 actually needs for a holonomy *group* is a statement
about the **operation**: that reversal maps the rest-at-ends class into
itself, so the hypothesis does not degrade as transports are composed.

That is the s799/s857 promotion idiom — name the object and the quantifier
becomes sayable. `Set.MapsTo` over `RestingCoeffs` says "reversal is an
operation ON the class", which neither lemma above can express, and it is the
shape `restTransportSubgroup` (s858) consumed on the algebra side. -/

/-- The coefficients at rest near the ends of `[0, T]`, as a set. -/
def RestingCoeffs (T ε : ℝ) : Set (ℝ → 𝔸) := {A | RestsAtEnds A T ε}

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
@[simp] theorem mem_restingCoeffs {A : ℝ → 𝔸} {T ε : ℝ} :
    A ∈ RestingCoeffs T ε ↔ RestsAtEnds A T ε := Iff.rfl

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **Reversal is an operation on the class.** Not "the reverse of this
coefficient rests" but "reversal maps the class into itself" — the form a
group construction can quantify over. -/
theorem mapsTo_reverse_restingCoeffs (T ε : ℝ) :
    Set.MapsTo (fun (A : ℝ → 𝔸) σ => -A (T - σ))
      (RestingCoeffs T ε) (RestingCoeffs T ε) :=
  fun _ hA => restsAtEnds_reverse _ T ε hA

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **Concatenation is a binary operation on the class**, stated over the two
windows it joins: `RestingCoeffs T₁ ε × RestingCoeffs T₂ ε → RestingCoeffs
(T₁ + T₂) ε`. With `mapsTo_reverse_restingCoeffs` this is the closure s856
named — the price of asking both derivative grades at once is paid once, not
per product.

What this is not: closure of the hypothesis class, not the group law.
Collecting the transports themselves into a `Subgroup` is the algebra step
(`restTransportSubgroup`, s858); connecting curvature to holonomy is
Ambrose–Singer, still unbuilt. -/
theorem concat_mem_restingCoeffs {A₁ A₂ : ℝ → 𝔸} {T₁ T₂ ε : ℝ}
    (hT₁ : 0 ≤ T₁) (hT₂ : 0 ≤ T₂)
    (h₁ : A₁ ∈ RestingCoeffs T₁ ε) (h₂ : A₂ ∈ RestingCoeffs T₂ ε) :
    concatCoeff A₁ A₂ T₁ ∈ RestingCoeffs (T₁ + T₂) ε :=
  restsAtEnds_concat A₁ A₂ T₁ T₂ ε hT₁ hT₂ h₁ h₂

/-! ### Reparametrisation — the other half of the s856 item

`restsAtEnds_concat` and `mapsTo_reverse_restingCoeffs` say the rest class is
*stable*. They do not say it is *reachable*: an arbitrary connection
coefficient need not rest at the ends of its own interval, and nothing so far
gets it there.

The classical route is to reparametrise — slow the traversal to a stop near
each end. Under `t ↦ φ t` the lift becomes `g ∘ φ` and the coefficient becomes
`dφ • (A ∘ φ)`, which vanishes wherever `dφ` does **regardless of `A`**. So the
rest condition is bought by the reparametrisation alone, and the two theorems
below are the price and the receipt:

* `matrixLift_reparam` — `g ∘ φ` solves the ODE for `dφ • (A ∘ φ)`;
* `reparam_mem_restingCoeffs` — that coefficient rests whenever `dφ` does;
* `reparam_endpoints` — and the transport is unchanged, since `φ 0 = 0` and
  `φ T = T` make the composite agree with `g` at both ends.

**What is still missing, named:** the *existence* of such a `φ` — monotone,
fixing `0` and `T`, with `dφ` vanishing on `[0, ε)` and `(T - ε, T]`. The
construction is `φ t = T · (∫₀ᵗ ψ) / (∫₀ᵀ ψ)` for a bump `ψ ≥ 0` supported away
from the ends, which needs interval integrals and FTC rather than the ODE
machinery here. That is the remaining brick, and it is deliberately not
smuggled in as a hypothesis-free claim. -/

section Reparametrisation

/-- **Reparametrisation transports the ODE, across windows.** If `g` solves
`g' = -(A t) g` on `[0, T]` and `φ` maps `[0, S]` into `[0, T]` with derivative
`dφ`, then `g ∘ φ` solves the same equation on `[0, S]` with coefficient
`dφ • (A ∘ φ)`.

The chain rule gives the `dφ s •` factor on the derivative; `smul_mul_assoc`
moves it onto the coefficient, which is what makes the result an ODE of the
same *shape* rather than merely a differentiated composite.

The two windows are why this is stated separately from the same-window
`matrixLift_reparam` below: re-timing within `[0, T]` (the rest class) and
re-timing `[0, S]` onto `[0, T]` (duration change) are the same chain rule,
and nothing in the argument ever compared the two endpoints. -/
theorem matrixLift_reparam_cross (A g : ℝ → 𝔸) (φ dφ : ℝ → ℝ) (S T : ℝ)
    (hmaps : Set.MapsTo φ (Set.Icc 0 S) (Set.Icc 0 T))
    (hφ : ∀ s ∈ Set.Icc (0 : ℝ) S, HasDerivWithinAt φ (dφ s) (Set.Icc 0 S) s)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Set.Icc 0 T) t) :
    ∀ s ∈ Set.Icc (0 : ℝ) S,
      HasDerivWithinAt (g ∘ φ) (-((dφ s • A (φ s)) * (g ∘ φ) s))
        (Set.Icc 0 S) s := by
  intro s hs
  have hchain := (hg (φ s) (hmaps hs)).scomp s (hφ s hs) hmaps
  have hre : dφ s • -(A (φ s) * g (φ s)) = -((dφ s • A (φ s)) * g (φ s)) := by
    rw [smul_neg, smul_mul_assoc]
  rwa [hre] at hchain

/-- **The same-window case**, which is what the rest-class construction uses:
`φ` re-times `[0, T]` without leaving it. Kept as its own name because every
caller in the rest-class section works on one window and would otherwise have
to say `T` twice. -/
theorem matrixLift_reparam (A g : ℝ → 𝔸) (φ dφ : ℝ → ℝ) (T : ℝ)
    (hmaps : Set.MapsTo φ (Set.Icc 0 T) (Set.Icc 0 T))
    (hφ : ∀ t ∈ Set.Icc (0 : ℝ) T, HasDerivWithinAt φ (dφ t) (Set.Icc 0 T) t)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Set.Icc 0 T) t) :
    ∀ t ∈ Set.Icc (0 : ℝ) T,
      HasDerivWithinAt (g ∘ φ) (-((dφ t • A (φ t)) * (g ∘ φ) t))
        (Set.Icc 0 T) t :=
  matrixLift_reparam_cross A g φ dφ T T hmaps hφ hg

-- `NormedAlgebra ℝ 𝔸` is NOT omittable here: the statement's `dφ t • A (φ t)`
-- is the ℝ-action on 𝔸, so it is referenced by the type, not just the proof.
omit [CompleteSpace 𝔸] in
/-- **The reparametrised coefficient rests wherever `dφ` does — whatever `A`
is.** This is the whole point of reparametrising: the rest condition is a
property of the *traversal*, not of the connection, so it can be arranged
without touching the physics. -/
theorem reparam_mem_restingCoeffs (A : ℝ → 𝔸) (φ dφ : ℝ → ℝ) (T ε : ℝ)
    (hdφ : RestsAtEnds dφ T ε) :
    (fun t => dφ t • A (φ t)) ∈ RestingCoeffs T ε := by
  obtain ⟨hlo, hhi⟩ := hdφ
  exact ⟨fun t h0 hε => by simp [hlo t h0 hε],
         fun t hε hT => by simp [hhi t hε hT]⟩

/-- **The transport is unchanged.** A reparametrisation that fixes the two
endpoints leaves the lift's endpoint values alone, so it changes how the path
is traversed and not where it ends up — which is what makes the rest condition
free rather than a weakening. -/
theorem reparam_endpoints (g : ℝ → 𝔸) (φ : ℝ → ℝ) (T : ℝ)
    (h0 : φ 0 = 0) (hT : φ T = T) :
    (g ∘ φ) 0 = g 0 ∧ (g ∘ φ) T = g T := by
  constructor <;> simp [Function.comp, h0, hT]

/-- **Reparametrisation into the rest class, assembled.**

Given a traversal `φ` that fixes both endpoints, maps `[0, T]` into itself and
comes to rest near each end, the reparametrised problem has all three
properties at once: its coefficient lies in `RestingCoeffs T ε`, the composite
still solves the ODE, and the endpoint transport is untouched.

With `restsAtEnds_concat` and `mapsTo_reverse_restingCoeffs` this is everything
the holonomy-group construction needs from the analysis side **except** the
existence of `φ`, which is named in this section's header and not assumed
here — the hypotheses below are exactly what a construction would have to
supply. -/
theorem reparam_into_restingCoeffs (A g : ℝ → 𝔸) (φ dφ : ℝ → ℝ) (T ε : ℝ)
    (h0 : φ 0 = 0) (hT : φ T = T)
    (hmaps : Set.MapsTo φ (Set.Icc 0 T) (Set.Icc 0 T))
    (hφ : ∀ t ∈ Set.Icc (0 : ℝ) T, HasDerivWithinAt φ (dφ t) (Set.Icc 0 T) t)
    (hdφ : RestsAtEnds dφ T ε)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Set.Icc 0 T) t) :
    (fun t => dφ t • A (φ t)) ∈ RestingCoeffs T ε ∧
    (∀ t ∈ Set.Icc (0 : ℝ) T,
      HasDerivWithinAt (g ∘ φ) (-((dφ t • A (φ t)) * (g ∘ φ) t))
        (Set.Icc 0 T) t) ∧
    (g ∘ φ) T = g T :=
  ⟨reparam_mem_restingCoeffs A φ dφ T ε hdφ,
   matrixLift_reparam A g φ dφ T hmaps hφ hg,
   (reparam_endpoints g φ T h0 hT).2⟩

/-! #### Is any of this inhabited?

`reparam_into_restingCoeffs` is a conditional over four hypotheses on `φ`, and
this tree exhibits **no** `φ` satisfying them at a non-degenerate `T`. That is
the same shape s859 spent the day flagging elsewhere, so it is stated here
rather than left for a later audit to find.

What *is* exhibited below is the floor: at `T = 0` the constant map satisfies
every hypothesis, so the set is consistent and the theorem is not vacuous in
the "contradictory premises" sense. It is equally clear that this witness
carries nothing — the interval is a point and no traversal happens.

The gap between the two is exactly the missing construction, and the theorem
after next records the shape a real witness must have: `dφ` cannot vanish
identically, so the rest windows cannot cover `[0, T]`, so any usable `φ`
needs `2ε ≤ T` and a genuine climb in between. -/

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The floor witness — degenerate, and labelled.**

At `T = 0` the constant map `φ ≡ 0` with `dφ ≡ 0` satisfies every hypothesis of
`reparam_into_restingCoeffs`. This proves the hypothesis set is *consistent*;
it proves nothing else. The interval is a single point, `φ` traverses nothing,
and the rest condition holds because there is nowhere for the coefficient to be
nonzero.

The sharpest tell is in the statement itself: at `T = 0` the two endpoint
conditions `φ 0 = 0` and `φ T = T` are **the same condition**, written twice.
A hypothesis set whose distinct requirements collapse into one at the witness
is a hypothesis set the witness is not exercising.

A non-degenerate witness — `T > 0`, `φ` climbing from `0` to `T`, `dφ` vanishing
only near the ends — is the construction named in this section's header and is
not built here. -/
theorem reparam_floor_witness (ε : ℝ) :
    (fun _ : ℝ => (0 : ℝ)) 0 = 0 ∧
    (fun _ : ℝ => (0 : ℝ)) 0 = (0 : ℝ) ∧
    Set.MapsTo (fun _ : ℝ => (0 : ℝ)) (Set.Icc 0 0) (Set.Icc 0 0) ∧
    (∀ t ∈ Set.Icc (0 : ℝ) 0,
      HasDerivWithinAt (fun _ : ℝ => (0 : ℝ)) ((fun _ : ℝ => (0 : ℝ)) t)
        (Set.Icc 0 0) t) ∧
    RestsAtEnds (fun _ : ℝ => (0 : ℝ)) 0 ε :=
  ⟨rfl, rfl,
   fun _ hx => by simpa using hx,
   fun _ _ => by simpa using (hasDerivWithinAt_const _ _ (0 : ℝ)),
   ⟨fun _ _ _ => rfl, fun _ _ _ => rfl⟩⟩

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **What a non-degenerate witness must satisfy.**

If the rest windows cover `[0, T]` — which happens exactly when `T < 2ε`, since
then `T - ε < ε` — the coefficient `dφ` vanishes on all of `[0, T]`. So any `φ`
that actually climbs needs `2ε ≤ T`, and this is the constraint the missing
construction has to respect: the flat stretches at the two ends cannot overlap.

Stated on the coefficient rather than on `φ`, so it needs no calculus: it is a
fact about whether two half-open windows can cover a closed interval. -/
theorem restsAtEnds_covers_of_lt (dφ : ℝ → 𝔸) (T ε : ℝ) (hlt : T < 2 * ε)
    (h : RestsAtEnds dφ T ε) : ∀ t ∈ Set.Icc (0 : ℝ) T, dφ t = 0 := by
  obtain ⟨hlo, hhi⟩ := h
  intro t ht
  by_cases hcase : t < ε
  · exact hlo t ht.1 hcase
  · exact hhi t (by linarith [not_lt.mp hcase]) ht.2

/-! #### The witness, built (session 863)

s862 left the existence of `φ` as the one named brick, with two candidate
constructions. The bump-integral route needs interval integrals and FTC; the
piecewise flat–smoothstep–flat route needs two corners where one-sided
derivatives must agree, which is exactly the derivative-grade friction this
road keeps paying.

Mathlib's `Real.smoothTransition` removes both problems. It is globally
`C^∞`, exactly `0` for `x ≤ 0` and exactly `1` for `1 ≤ x`, so

    φ t = T · smoothTransition ((t - ε) / (T - 2ε))

is a **single smooth expression with no case split at all**. The flat stretches
are not glued on; they are where the transition already is constant.

The `2ε < T` hypothesis — proved necessary in s862 by
`restsAtEnds_covers_of_lt` — is what makes both rest windows land *strictly*
outside `[0, 1]`: for `t < ε` the argument is negative, for `t > T - ε` it
exceeds `1`, and strictness is what gives a neighbourhood on which
`smoothTransition` is locally constant, hence a vanishing derivative rather
than merely a vanishing value. -/

/-- The **rest schedule**: traverse `[0, T]` at a speed that is zero on the
first and last `ε`, built from Mathlib's smooth transition rather than glued
from pieces. -/
noncomputable def restSchedule (T ε : ℝ) : ℝ → ℝ :=
  fun t => T * Real.smoothTransition ((t - ε) / (T - 2 * ε))

/-- The schedule's speed. -/
noncomputable def restScheduleDeriv (T ε : ℝ) : ℝ → ℝ :=
  fun t => T * (deriv Real.smoothTransition ((t - ε) / (T - 2 * ε))
                  * (1 / (T - 2 * ε)))

theorem restSchedule_zero {T ε : ℝ} (hε : 0 < ε) (hT : 2 * ε < T) :
    restSchedule T ε 0 = 0 := by
  have hD : 0 < T - 2 * ε := by linarith
  have h : (0 - ε) / (T - 2 * ε) ≤ 0 :=
    div_nonpos_of_nonpos_of_nonneg (by linarith) hD.le
  show T * Real.smoothTransition ((0 - ε) / (T - 2 * ε)) = 0
  rw [Real.smoothTransition.zero_of_nonpos h, mul_zero]

theorem restSchedule_end {T ε : ℝ} (hε : 0 < ε) (hT : 2 * ε < T) :
    restSchedule T ε T = T := by
  have hD : 0 < T - 2 * ε := by linarith
  have h : (1 : ℝ) ≤ (T - ε) / (T - 2 * ε) := by
    rw [le_div_iff₀ hD]; linarith
  show T * Real.smoothTransition ((T - ε) / (T - 2 * ε)) = T
  rw [Real.smoothTransition.one_of_one_le h, mul_one]

theorem restSchedule_mapsTo {T ε : ℝ} (hε : 0 < ε) (hT : 2 * ε < T) :
    Set.MapsTo (restSchedule T ε) (Set.Icc 0 T) (Set.Icc 0 T) := by
  have hT0 : (0 : ℝ) < T := by linarith
  intro t _
  refine ⟨?_, ?_⟩
  · exact mul_nonneg hT0.le (Real.smoothTransition.nonneg _)
  · calc restSchedule T ε t ≤ T * 1 :=
          mul_le_mul_of_nonneg_left (Real.smoothTransition.le_one _) hT0.le
      _ = T := mul_one T

/-- The schedule is differentiable everywhere, with the stated speed. The
chain rule over a single smooth expression — no seam, no one-sided cases. -/
theorem restSchedule_hasDerivAt {T ε : ℝ} (hε : 0 < ε) (hT : 2 * ε < T) (t : ℝ) :
    HasDerivAt (restSchedule T ε) (restScheduleDeriv T ε t) t := by
  have hD : T - 2 * ε ≠ 0 := by intro h; linarith [sub_eq_zero.mp h]
  have hinner : HasDerivAt (fun x : ℝ => (x - ε) / (T - 2 * ε))
      (1 / (T - 2 * ε)) t := by
    simpa using ((hasDerivAt_id t).sub_const ε).div_const (T - 2 * ε)
  have houter : HasDerivAt Real.smoothTransition
      (deriv Real.smoothTransition ((t - ε) / (T - 2 * ε)))
      ((t - ε) / (T - 2 * ε)) :=
    ((Real.smoothTransition.contDiff (n := 1)).differentiable
      (by norm_num)).differentiableAt.hasDerivAt
  exact (houter.comp t hinner).const_mul T

omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The schedule comes to rest at both ends.**

`2ε < T` puts the argument strictly below `0` on `[0, ε)` and strictly above
`1` on `(T - ε, T]`. Strictly matters: `smoothTransition` takes the *value* `0`
at `x = 0` too, but only on the open ray is it locally constant, and local
constancy is what makes the *derivative* vanish. -/
theorem restScheduleDeriv_restsAtEnds {T ε : ℝ} (_hε : 0 < ε) (hT : 2 * ε < T) :
    RestsAtEnds (restScheduleDeriv T ε) T ε := by
  have hD : 0 < T - 2 * ε := by linarith
  have key : ∀ u : ℝ, (u < 0 ∨ 1 < u) → deriv Real.smoothTransition u = 0 := by
    rintro u (hu | hu)
    · have : Real.smoothTransition =ᶠ[nhds u] fun _ => (0 : ℝ) := by
        filter_upwards [Iio_mem_nhds hu] with x hx
        exact Real.smoothTransition.zero_of_nonpos hx.le
      rw [this.deriv_eq, deriv_const]
    · have : Real.smoothTransition =ᶠ[nhds u] fun _ => (1 : ℝ) := by
        filter_upwards [Ioi_mem_nhds hu] with x hx
        exact Real.smoothTransition.one_of_one_le hx.le
      rw [this.deriv_eq, deriv_const]
  constructor
  · intro t _ htε
    have : (t - ε) / (T - 2 * ε) < 0 := div_neg_of_neg_of_pos (by linarith) hD
    simp [restScheduleDeriv, key _ (Or.inl this)]
  · intro t htε _
    have : (1 : ℝ) < (t - ε) / (T - 2 * ε) := by
      rw [lt_div_iff₀ hD]; linarith
    simp [restScheduleDeriv, key _ (Or.inr this)]

/-- **The witness exists.** For every `0 < ε` with `2ε < T` there is a
reparametrisation satisfying every hypothesis of
`reparam_into_restingCoeffs` — fixing both endpoints, mapping `[0, T]` into
itself, differentiable, and at rest near both ends.

This retires `reparam_floor_witness` from being the only inhabitant: the
conditional now has a non-degenerate instance at every admissible `(T, ε)`, and
the `2ε < T` side condition is exactly the one s862 proved necessary. -/
theorem exists_restSchedule {T ε : ℝ} (hε : 0 < ε) (hT : 2 * ε < T) :
    ∃ φ dφ : ℝ → ℝ,
      φ 0 = 0 ∧ φ T = T ∧
      Set.MapsTo φ (Set.Icc 0 T) (Set.Icc 0 T) ∧
      (∀ t ∈ Set.Icc (0 : ℝ) T, HasDerivWithinAt φ (dφ t) (Set.Icc 0 T) t) ∧
      RestsAtEnds dφ T ε :=
  ⟨restSchedule T ε, restScheduleDeriv T ε,
   restSchedule_zero hε hT, restSchedule_end hε hT,
   restSchedule_mapsTo hε hT,
   fun t _ => (restSchedule_hasDerivAt hε hT t).hasDerivWithinAt,
   restScheduleDeriv_restsAtEnds hε hT⟩

/-- **Every connection can be put at rest without changing its transport.**

The unconditional form of `reparam_into_restingCoeffs`: given only `0 < ε`,
`2ε < T` and a lift `g` of `A`, there is a reparametrisation whose coefficient
lies in `RestingCoeffs T ε`, whose composite still solves the ODE, and whose
endpoint transport equals `g`'s.

This closes the s856 item. With `restsAtEnds_concat` and
`mapsTo_reverse_restingCoeffs` (s861) the rest class is closed under both
transport laws, and with this it is *reachable* from an arbitrary connection —
which is the analysis side of what a holonomy group needs. Ambrose–Singer, and
the algebra that collects the transports, remain unbuilt. -/
theorem exists_reparam_into_restingCoeffs (A g : ℝ → 𝔸) {T ε : ℝ}
    (hε : 0 < ε) (hT : 2 * ε < T)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Set.Icc 0 T) t) :
    ∃ φ dφ : ℝ → ℝ,
      (fun t => dφ t • A (φ t)) ∈ RestingCoeffs T ε ∧
      (∀ t ∈ Set.Icc (0 : ℝ) T,
        HasDerivWithinAt (g ∘ φ) (-((dφ t • A (φ t)) * (g ∘ φ) t))
          (Set.Icc 0 T) t) ∧
      (g ∘ φ) T = g T := by
  obtain ⟨φ, dφ, h0, hTT, hmaps, hφ, hdφ⟩ := exists_restSchedule hε hT
  exact ⟨φ, dφ, reparam_into_restingCoeffs A g φ dφ T ε h0 hTT hmaps hφ hdφ hg⟩

omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The schedule genuinely climbs.** At `T = 3`, `ε = 1` it starts at `0`,
ends at `3`, and sits strictly between at the midpoint — so `exists_restSchedule`
is not satisfied by a constant map, and `reparam_floor_witness` (s862) is no
longer the only inhabitant of the hypothesis set.

This is the concrete answer to the open question s862 recorded: the conditional
`reparam_into_restingCoeffs` now has a non-degenerate instance, and the
`T = 0` floor is a footnote rather than the frontier. -/
theorem restSchedule_climbs :
    restSchedule 3 1 0 = 0 ∧ restSchedule 3 1 3 = 3 ∧
    0 < restSchedule 3 1 (3 / 2) ∧ restSchedule 3 1 (3 / 2) < 3 := by
  have hε : (0 : ℝ) < 1 := one_pos
  have hT : 2 * (1 : ℝ) < 3 := by norm_num
  refine ⟨restSchedule_zero hε hT, restSchedule_end hε hT, ?_, ?_⟩
  · show 0 < 3 * Real.smoothTransition ((3 / 2 - 1) / (3 - 2 * 1))
    have : (0 : ℝ) < (3 / 2 - 1) / (3 - 2 * 1) := by norm_num
    exact mul_pos (by norm_num) (Real.smoothTransition.pos_of_pos this)
  · show 3 * Real.smoothTransition ((3 / 2 - 1) / (3 - 2 * 1)) < 3
    have hlt : Real.smoothTransition ((3 / 2 - 1) / (3 - 2 * 1)) < 1 :=
      Real.smoothTransition.lt_one_of_lt_one (by norm_num)
    calc 3 * Real.smoothTransition ((3 / 2 - 1) / (3 - 2 * 1)) < 3 * 1 :=
          mul_lt_mul_of_pos_left hlt (by norm_num)
      _ = 3 := mul_one 3

/-! ### The speed is bounded (session 864)

`IsRestTransport` (`UnitaryBundleLift.lean`, s857) demands a *norm bound* on
the coefficient, not merely anti-Hermitian-ness. So a reparametrisation whose
output is to be fed back into that predicate has to produce a bounded
coefficient, and `dφ • (A ∘ φ)` inherits only half of that for free: the
`A`-factor is bounded because `φ` maps `[0, T]` into itself, but the
`dφ`-factor needs a bound of its own.

The bound below is not computed. `restScheduleDeriv` is continuous, `[0, T]`
is compact, and the extreme-value theorem supplies a bound without naming it.
That is the honest form: the downstream theorem needs *some* bound, and
claiming a sharp constant would be arithmetic this file has not done. -/

omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The schedule's speed is continuous.** `deriv Real.smoothTransition` is
continuous because `smoothTransition` is `C^∞` (`ContDiff.continuous_deriv`);
the rest of `restScheduleDeriv` is an affine reparametrisation and two scalar
factors. No hypothesis on `T`, `ε` is needed — where `T = 2ε` the inner
division is by zero, which Lean makes `0`, and a constant is continuous. -/
theorem restScheduleDeriv_continuous (T ε : ℝ) :
    Continuous (restScheduleDeriv T ε) := by
  have hd : Continuous (deriv Real.smoothTransition) :=
    (Real.smoothTransition.contDiff (n := 1)).continuous_deriv (by norm_num)
  have hinner : Continuous fun t : ℝ => (t - ε) / (T - 2 * ε) :=
    (continuous_id.sub continuous_const).div_const _
  exact continuous_const.mul ((hd.comp hinner).mul continuous_const)

omit [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] in
/-- **The speed is bounded on the traversal window**, in `ℝ≥0` — the grade the
rest-transport predicate asks for. Continuity plus compactness of `[0, T]`;
the `Real.toNNReal` is where the sign bookkeeping is paid, once, so that no
caller has to. -/
theorem exists_restScheduleDeriv_nnbound (T ε : ℝ) :
    ∃ D : ℝ≥0, ∀ t ∈ Set.Icc (0 : ℝ) T, ‖restScheduleDeriv T ε t‖₊ ≤ D := by
  obtain ⟨D, hD⟩ := isCompact_Icc.exists_bound_of_continuousOn
    (restScheduleDeriv_continuous T ε).continuousOn
  refine ⟨Real.toNNReal D, fun t ht => ?_⟩
  rw [← NNReal.coe_le_coe, coe_nnnorm, Real.coe_toNNReal']
  exact le_max_of_le_left (hD t ht)

/-- **The witness exists, with a speed bound.** `exists_restSchedule` (s863)
plus the one extra fact `IsRestTransport` needs about the traversal.

Stated as a single theorem on purpose: a caller who has to re-derive the
bound from `restScheduleDeriv`'s definition is a caller who has to know that
definition, and the point of this section is that it does not. -/
theorem exists_restSchedule_bounded {T ε : ℝ} (hε : 0 < ε) (hT : 2 * ε < T) :
    ∃ (φ dφ : ℝ → ℝ) (D : ℝ≥0),
      φ 0 = 0 ∧ φ T = T ∧
      Set.MapsTo φ (Set.Icc 0 T) (Set.Icc 0 T) ∧
      (∀ t ∈ Set.Icc (0 : ℝ) T, HasDerivWithinAt φ (dφ t) (Set.Icc 0 T) t) ∧
      RestsAtEnds dφ T ε ∧
      (∀ t ∈ Set.Icc (0 : ℝ) T, ‖dφ t‖₊ ≤ D) := by
  obtain ⟨D, hD⟩ := exists_restScheduleDeriv_nnbound T ε
  exact ⟨restSchedule T ε, restScheduleDeriv T ε, D,
    restSchedule_zero hε hT, restSchedule_end hε hT,
    restSchedule_mapsTo hε hT,
    fun t _ => (restSchedule_hasDerivAt hε hT t).hasDerivWithinAt,
    restScheduleDeriv_restsAtEnds hε hT, hD⟩

end Reparametrisation

-- Type-check verification (Core Principle 6)
#check @matrixLift_reparam
#check @matrixLift_reparam_cross
#check @reparam_mem_restingCoeffs
#check @reparam_into_restingCoeffs
#check @reparam_floor_witness
#check @restsAtEnds_covers_of_lt
#check @exists_restSchedule
#check @exists_reparam_into_restingCoeffs
#check @restSchedule_climbs
#check @restScheduleDeriv_continuous
#check @exists_restScheduleDeriv_nnbound
#check @exists_restSchedule_bounded
#check @RestsAtEnds
#check @restsAtEnds_reverse
#check @restsAtEnds_concat
#check @RestingCoeffs
#check @mapsTo_reverse_restingCoeffs
#check @concat_mem_restingCoeffs
#check @concatCoeff_eqOn_left
#check @seam_agree_of_restsAtEnds
#check @matrixLift_concat_Icc

/-! ### Non-degeneracy witness

The two probes below were anonymous `example`s until s861. An anonymous
`example` is a proved fact nothing can cite (s826), and the non-degeneracy of
the rest-at-ends class is exactly what the closure lemmas above need to not be
statements about the zero function. Named, they are reachable. -/

/-- A coefficient that is zero near both ends of `[0, 4]` and `1` in the
middle — the witness that `RestsAtEnds` is not satisfied only by `0`. -/
noncomputable def restBump : ℝ → ℂ := fun t => if 1 < t ∧ t < 3 then 1 else 0

/-- The bump rests at both ends of `[0, 4]` with `ε = 1`. -/
theorem restBump_restsAtEnds : RestsAtEnds restBump 4 1 := by
  constructor
  · intro t _ htε
    have : ¬ (1 < t ∧ t < 3) := fun h => absurd h.1 (by linarith)
    simp [restBump, this]
  · intro t htε _
    have : ¬ (1 < t ∧ t < 3) := fun h => absurd h.2 (by linarith)
    simp [restBump, this]

/-- …and is genuinely nonzero in the middle, so the previous theorem is not
satisfied vacuously by the zero function. -/
theorem restBump_ne_zero : restBump 2 ≠ 0 := by
  norm_num [restBump]

/-- **The closure lemmas have content.** Concatenating the bump with itself
lands in `RestingCoeffs 8 1`, and the result is nonzero in BOTH halves — at
`t = 2` from the first piece and at `t = 6` from the second. So
`concat_mem_restingCoeffs` is not a statement about the zero coefficient, and
the seam did not erase either half. -/
theorem concat_restBump_mem :
    concatCoeff restBump restBump 4 ∈ RestingCoeffs (4 + 4) 1 :=
  concat_mem_restingCoeffs (by norm_num) (by norm_num)
    restBump_restsAtEnds restBump_restsAtEnds

theorem concat_restBump_ne_zero_left : concatCoeff restBump restBump 4 2 ≠ 0 := by
  norm_num [concatCoeff, restBump]

theorem concat_restBump_ne_zero_right : concatCoeff restBump restBump 4 6 ≠ 0 := by
  norm_num [concatCoeff, restBump]

end EndpointRest

end MatrixHorizontalLift

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry MatrixHorizontalLift.lipschitzWith_neg_mulLeft
assert_no_sorry MatrixHorizontalLift.isPicardLindelof_neg_mulLeft
assert_no_sorry MatrixHorizontalLift.matrixLift_exists
assert_no_sorry MatrixHorizontalLift.matrixLift_unique
-- s861: the rest-at-ends class is closed under both transport laws.
assert_pure_kernel MatrixHorizontalLift.restsAtEnds_concat
assert_pure_kernel MatrixHorizontalLift.mapsTo_reverse_restingCoeffs
assert_pure_kernel MatrixHorizontalLift.concat_mem_restingCoeffs
assert_pure_kernel MatrixHorizontalLift.restBump_restsAtEnds
assert_pure_kernel MatrixHorizontalLift.concat_restBump_mem
assert_pure_kernel MatrixHorizontalLift.concat_restBump_ne_zero_left
assert_pure_kernel MatrixHorizontalLift.concat_restBump_ne_zero_right
-- s862: reparametrisation invariance + the honest floor.
assert_pure_kernel MatrixHorizontalLift.matrixLift_reparam
assert_pure_kernel MatrixHorizontalLift.reparam_mem_restingCoeffs
assert_pure_kernel MatrixHorizontalLift.reparam_endpoints
assert_pure_kernel MatrixHorizontalLift.reparam_into_restingCoeffs
assert_pure_kernel MatrixHorizontalLift.reparam_floor_witness
assert_pure_kernel MatrixHorizontalLift.restsAtEnds_covers_of_lt
-- s863: the witness, built.
assert_pure_kernel MatrixHorizontalLift.restSchedule_zero
assert_pure_kernel MatrixHorizontalLift.restSchedule_end
assert_pure_kernel MatrixHorizontalLift.restSchedule_mapsTo
assert_pure_kernel MatrixHorizontalLift.restSchedule_hasDerivAt
assert_pure_kernel MatrixHorizontalLift.restScheduleDeriv_restsAtEnds
assert_pure_kernel MatrixHorizontalLift.exists_restSchedule
assert_pure_kernel MatrixHorizontalLift.exists_reparam_into_restingCoeffs
assert_pure_kernel MatrixHorizontalLift.restSchedule_climbs
assert_no_sorry MatrixHorizontalLift.lipschitzWith_conjugationField
assert_no_sorry MatrixHorizontalLift.matrixLift_star_mul_conserved
assert_no_sorry MatrixHorizontalLift.matrixLift_mul_star_conserved
assert_no_sorry MatrixHorizontalLift.matrixLift_mem_unitary
assert_no_sorry MatrixHorizontalLift.matrixLift_chained_exists
assert_no_sorry MatrixHorizontalLift.matrixLift_det_conserved
assert_no_sorry MatrixHorizontalLift.matrixLift_det_one
assert_no_sorry MatrixHorizontalLift.matrixLift_mem_specialUnitaryGroup
assert_no_sorry MatrixHorizontalLift.linftyOp_nnnorm_entry_le
assert_no_sorry MatrixHorizontalLift.hasDerivWithinAt_entry
assert_no_sorry MatrixHorizontalLift.matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt
assert_no_sorry MatrixHorizontalLift.matrixLift_mul_const
assert_no_sorry MatrixHorizontalLift.matrixLift_eq_fundamental_mul
assert_no_sorry MatrixHorizontalLift.mul_left_bijective_of_mem_unitary
assert_no_sorry MatrixHorizontalLift.transport_comp
assert_no_sorry MatrixHorizontalLift.transport_mem_specialUnitaryGroup
assert_no_sorry MatrixHorizontalLift.exists_matrixLift_mem_specialUnitaryGroup
assert_no_sorry MatrixHorizontalLift.matrixLift_reverse
assert_no_sorry MatrixHorizontalLift.reverse_involutive
assert_no_sorry MatrixHorizontalLift.reverse_star_eq_neg
assert_no_sorry MatrixHorizontalLift.matrixLift_reverse_star_transport
assert_no_sorry MatrixHorizontalLift.concatCoeff
assert_no_sorry MatrixHorizontalLift.concatLift
assert_no_sorry MatrixHorizontalLift.concatLift_zero
assert_no_sorry MatrixHorizontalLift.concatLift_end
assert_no_sorry MatrixHorizontalLift.matrixLift_concat
assert_no_sorry MatrixHorizontalLift.RestsAtEnds
assert_no_sorry MatrixHorizontalLift.restsAtEnds_reverse
assert_no_sorry MatrixHorizontalLift.concatCoeff_eqOn_left
assert_no_sorry MatrixHorizontalLift.seam_agree_of_restsAtEnds
assert_no_sorry MatrixHorizontalLift.matrixLift_concat_Icc
assert_no_sorry MatrixHorizontalLift.matrixLift_reparam_cross
assert_no_sorry MatrixHorizontalLift.restScheduleDeriv_continuous
assert_no_sorry MatrixHorizontalLift.exists_restScheduleDeriv_nnbound
assert_no_sorry MatrixHorizontalLift.exists_restSchedule_bounded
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
assert_pure_kernel matrixLift_chained_exists
assert_pure_kernel matrixLift_det_conserved
assert_pure_kernel matrixLift_det_one
assert_pure_kernel matrixLift_mem_specialUnitaryGroup
assert_pure_kernel linftyOp_nnnorm_entry_le
assert_pure_kernel hasDerivWithinAt_entry
assert_pure_kernel matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt
assert_pure_kernel matrixLift_mul_const
assert_pure_kernel matrixLift_eq_fundamental_mul
assert_pure_kernel mul_left_bijective_of_mem_unitary
assert_pure_kernel transport_comp
assert_pure_kernel transport_mem_specialUnitaryGroup
assert_pure_kernel exists_matrixLift_mem_specialUnitaryGroup
assert_pure_kernel matrixLift_reverse
assert_pure_kernel reverse_involutive
assert_pure_kernel reverse_star_eq_neg
assert_pure_kernel matrixLift_reverse_star_transport
assert_pure_kernel concatCoeff
assert_pure_kernel concatLift
assert_pure_kernel concatLift_zero
assert_pure_kernel concatLift_end
assert_pure_kernel matrixLift_concat
assert_pure_kernel RestsAtEnds
assert_pure_kernel restsAtEnds_reverse
assert_pure_kernel concatCoeff_eqOn_left
assert_pure_kernel seam_agree_of_restsAtEnds
assert_pure_kernel matrixLift_concat_Icc
-- s864: the traversal speed is bounded on the window (extreme value on a compact).
assert_pure_kernel matrixLift_reparam_cross
assert_pure_kernel restScheduleDeriv_continuous
assert_pure_kernel exists_restScheduleDeriv_nnbound
assert_pure_kernel exists_restSchedule_bounded
end PhysProof.MatrixHorizontalLift
-- ============================================================
