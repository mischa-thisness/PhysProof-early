/- @dashboard
id: matrix_horizontal_lift
label: Matrix Horizontal Lift
phase: 2
difficulty: medium
blockedBy: connection
desc: The s840 item-2 falsifier, RUN — does Mathlib's existing ODE API solve the matrix-group lift equation g' = -A(t)g at a fraction of the Layer-7 estimate? Measured answer — YES at the Banach-algebra grade — existence on a full Icc from one IsPicardLindelof instance (locality is only the L*T <= a arithmetic) and Gronwall uniqueness, both landed here. What remains for the full re-pricing is NAMED with measurements — interval chaining, the unitary-stay conservation argument, and the type gap to the bundle-grade twins.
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
auditDate: 2026-08-15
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
2. What remains for a full matrix-grade lift: interval CHAINING past the
   `L·T ≤ a` step bound (finite induction, elementary), and the
   unitary-stay conservation argument (g·g† solves a linear ODE with
   constant solution 1; uniqueness forces g·g† ≡ 1 for anti-Hermitian A
   — the Gronwall route landed here is exactly the tool). Both are
   bounded, named bricks — nothing in them is manifold PL.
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
types carry no norm), and the remaining matrix-grade bricks — interval
chaining and the unitary-conservation argument — are named with their
mechanisms rather than estimated. The probe's value is the corrected price:
what was quoted at the manifold rate is, for matrices, an application of
library theorems.
-/

/- PLAIN
A renovation was quoted at the price of rebuilding the whole staircase,
because "the building code requires custom carpentry." This file walks the
inspector through the specific staircase in question and finds it is a
standard size: the parts are on the shelf (Mathlib's existence and uniqueness
theorems fit it directly), and only two small fittings remain, each named.
The quote was for a different, genuinely custom staircase elsewhere in the
building — that one still costs what it costs.
confidence: 80
breaks: the "parts on the shelf" image understates that assembling the four
IsPicardLindelof bounds is real work shown in this file, and the "different
staircase" (the topological-grade bundle statements) is not merely elsewhere —
its types cannot host these parts at all.
-/

import Mathlib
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
`L·T ≤ a`, and extending past it is finite chaining, not new analysis. -/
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

end MatrixHorizontalLift

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry MatrixHorizontalLift.lipschitzWith_neg_mulLeft
assert_no_sorry MatrixHorizontalLift.isPicardLindelof_neg_mulLeft
assert_no_sorry MatrixHorizontalLift.matrixLift_exists
assert_no_sorry MatrixHorizontalLift.matrixLift_unique
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 847). The probe rides only Mathlib's ODE
-- API — no project axiom, no sorry, no native_decide.
namespace PhysProof.MatrixHorizontalLift
assert_pure_kernel lipschitzWith_neg_mulLeft
assert_pure_kernel isPicardLindelof_neg_mulLeft
assert_pure_kernel matrixLift_exists
assert_pure_kernel matrixLift_unique
end PhysProof.MatrixHorizontalLift
-- ============================================================
