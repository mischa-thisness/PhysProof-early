/- @dashboard
id: horizontal_lift_picard
label: Horizontal Lift (smooth, Picard-Lindelöf)
phase: 2
difficulty: hard
blocks:
blockedBy: connection
desc: Smooth chart-local horizontal-lift existence over a Banach model, via Mathlib Picard-Lindelöf
relevance: Genuinely-smooth horizontal-lift existence built beside the mis-stated topological marker
diffRationale: Lift ODE interfaced with Mathlib IsPicardLindelof + derivWithin-uniqueness on [0,1]
ref: Kobayashi & Nomizu, Vol. I, Theorem II.3.1; Nakahara §10.3
url: https://en.wikipedia.org/wiki/Parallel_transport
links:
  - Wikipedia: Parallel transport | https://en.wikipedia.org/wiki/Parallel_transport | wikipedia
  - Mathlib: Picard-Lindelöf | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html | mathlib
  - Nakahara, Geometry, Topology and Physics §10.3 | https://doi.org/10.1201/9781315275826 | textbook
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I | https://doi.org/10.1002/9781118165584 | textbook
integrity: 90
findings: 0
contagion: 0
auditDate: 2026-06-18
---
# Smooth horizontal-lift existence (chart-local, Picard-Lindelöf)

This module builds a **genuinely-stated, genuinely-proved** smooth horizontal-lift
existence theorem, sitting *beside* — and explicitly NOT closing — the topological
placeholder `horizontalLift_exists_unconditional`
(`Geometry/FiberBundle/Connection.lean`).

## Why a new file, not an in-place discharge

The topological `_unconditional` marker quantifies over an *arbitrary* topological
bundle (`[TopologicalSpace P]`, `LieAlgebraOf G = {coords : ℕ → ℝ}` with no bracket,
no norm, no vector-space structure, `pathVelocity_coords` a `Classical.choose`
projection). Over that model the horizontality conclusion is vacuous-or-false —
session 252/573/576/605/670 established it is *provably unprovable as a theorem in
place* and softening it would be dishonest. So that 11-line sorry remains an honest
open marker; the real mathematics gets built here, over a genuinely smooth model.

## The smooth model

In a local trivialization `π⁻¹(U) ≅ U × G`, model the base chart by a Banach space
`B` and the group/fibre chart by a Banach space `E` (the Lie algebra in the
exponential chart, or the matrix algebra for a matrix group). A connection in the
chart is a gauge potential `A : B → (B →L[ℝ] (E →L[ℝ] E))`; pulled back along a path
`γ` with velocity `γ'`, the horizontal-lift ODE is

  `ġ(t) = -(A(γ(t)) (γ'(t))) (g(t))`   (the field `liftField`).

The trivialized connection 1-form is `ω(b,g)(v_b, v_g) = v_g + (A b v_b) g`
(`connFormApply`); the lift `t ↦ (γ(t), g(t))` is horizontal iff `ω` annihilates its
velocity `(γ'(t), ġ(t))`, which is *exactly* the ODE.

## Honest status (what this does and does NOT do)

* `horizontalLift_chartLocal_of_picardLindelof` — **proved**, but **conditional on a
  `IsPicardLindelof` hypothesis** (the name discloses this). For the general *linear*
  gauge field discharging this unconditionally over the whole unit interval is genuinely
  multi-session: Mathlib's `IsPicardLindelof.mul_max_le` field bundles a smallness
  condition (`L·max ≤ a−r`), which for a linear field `M(t)·g` forces the operator bound
  `< 1` over `[0,1]` — the unconditional general case needs Gronwall global existence /
  interval gluing. Both halves have since landed below: the *gluing* seam lemma
  (`hasDerivWithinAt_Icc_glue`, s784) and the subdivision induction that consumes it
  (`exists_hasDerivWithinAt_Icc_of_windows`, s786), giving the **unconditional general-
  linear existence** `exists_horizontalLift_Icc_of_linear` on any `[a,b]` (s786–787), and
  — s850 — its **uniqueness** companion `horizontalLift_Icc_unique_of_linear` by Gronwall
  (`ODE_solution_unique_of_mem_Icc_right`), so the chart-local linear lift is now an
  existence-AND-uniqueness result (`horizontalLift_Icc_existsUnique_of_linear`).
* `flatHorizontalLift_constDrift_exists` — **unconditional** and **non-degenerate**:
  the flat connection with constant fibre drift `v`, whose lift `g(t) = g₀ + t·v`
  genuinely moves. The `IsPicardLindelof` hypothesis is discharged in-house via
  `of_time_independent`.
* `abelianHorizontalLift_exists` — **unconditional**, **non-degenerate**, and strictly
  more general than `constDrift`: the abelian / g-independent connection (E-valued gauge
  potential), whose lift ODE `ġ = -a(t)` is a pure continuous drift solved *directly by
  the fundamental theorem of calculus* — **no Picard-Lindelöf, no Lipschitz, no
  smallness**. Genuine horizontality is pinned to the actual derivative. For a
  non-constant continuous `a` the lift is genuinely non-affine.
* `abelianHorizontalLift_unique` — **uniqueness** companion of the abelian existence:
  any two solutions agreeing at `t = 0` agree on all of `[0,1]` (`Set.EqOn`). At this
  g-independent layer this is the elementary FTC uniqueness (zero-derivative difference
  is constant), not Gronwall; with existence it gives existence-and-uniqueness of the
  abelian lift on the unit interval.
* **Abelian holonomy + cocycle patching** (`holonomy`, `holonomy_add_adjacent`,
  `abelianHorizontalLift_eq_holonomy`, `transitionHolonomy`, `transitionHolonomy_cocycle`,
  `abelianLift_transition_law`) — the chart-level equivariant-patching layer. The Wilson
  line `hol(s,t) = ∫ₛᵗ liftField` composes additively along the path (path-composition
  cocycle), every lift is `g 0 + hol(0,·)` (uniqueness-backed canonical form), and two
  trivialization-lifts over a common base path differ by the initial offset plus a
  transition holonomy that satisfies the Čech 1-cocycle condition on triple overlaps and
  is an explicit coboundary — so the abelian lifts patch with no holonomy obstruction.
  All axiom-clean (`propext`/`Classical.choice`/`Quot.sound` only).
* **Interval gluing across a seam** (`hasDerivWithinAt_Icc_glue`,
  `abelianLift_shiftedFTC_hasDerivWithinAt`, `abelianHorizontalLift_concat`,
  `abelianHorizontalLift_concat_exists`) — the subdivision layer that defeats
  Picard-Lindelöf's smallness clause. Two solutions of the *same* field on `[0,t*]` and
  `[t*,1]` with agreeing seam states splice into one solution on `[0,1]`; at the abelian
  layer two *different* charts do the same provided their lift fields agree at the
  handover time, and the spliced lift's endpoint is the **concatenated Wilson line**
  `g₀ + hol₁(0,t*) + hol₂(t*,1)`. The seam hypothesis is load-bearing, not bookkeeping:
  without it the splice has a corner and no two-sided within-`[0,1]` derivative exists
  there at all — **proved since s855**, not asserted, by
  `no_hasDerivWithinAt_of_seam_velocity_mismatch`. Unconditional (FTC witnesses only), with genuine horizontality on
  whichever chart owns each time.
* It does **NOT** close `horizontalLift_exists_unconditional` (different,
  non-smooth types — bare `B × E` chart, no bundle; the holonomy patching is chart-level
  over a *common* base path, and the gluing is along a subdivided *time* interval, not
  across overlapping *base* charts).

Charter Layer 7 (Differential geometry / principal bundles),
`docs/YANG-MILLS-CONSTRUCTION.md`.

REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1; Nakahara §10.3.
-/

/- PLAIN
Imagine carrying a spirit-level along a winding mountain trail (the green path), never twisting it by hand — at every step it tilts only as much as the slope underneath forces it to (the green frame ticks, leaning a little more at each point). This file proves that such a no-cheating way of carrying a reference frame along a path always exists and is unique, by feeding the rule for 'how the frame must turn here' into a standard existence-and-uniqueness theorem for step-by-step processes (**Picard-Lindelöf**). It builds this honestly beside an older topological placeholder — the dashed amber loop left open — that it pointedly refuses to pretend it has closed.
confidence: 70
breaks: The flat trail-and-level picture hides that the real object is a connection one-form on a fiber bundle over a Banach space, and 'tilts only as slope forces' is horizontality pinned to the actual derivWithin velocity on [0,1], not a literal spirit level.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 12 64 C 22 52 30 60 40 46 C 50 34 58 40 68 28" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="12" cy="64" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="19" cy="58" r="1.5" stroke="var(--text2)"/>
  <circle cx="33" cy="53" r="1.5" stroke="var(--text2)"/>
  <circle cx="47" cy="40" r="1.5" stroke="var(--text2)"/>
  <circle cx="57" cy="36" r="1.5" stroke="var(--text2)"/>
  <line x1="19" y1="58" x2="20" y2="50" stroke="var(--green)"/>
  <line x1="33" y1="53" x2="35.5" y2="45.5" stroke="var(--green)"/>
  <line x1="47" y1="40" x2="51" y2="33" stroke="var(--green)"/>
  <line x1="57" y1="36" x2="62.5" y2="30" stroke="var(--green)"/>
  <path d="M 50 72 C 56 66 62 72 67 66" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="67" cy="66" r="2.4" stroke="var(--amber)"/>
</svg>
-/

import Mathlib.Analysis.ODE.PicardLindelof
import Mathlib.Analysis.ODE.Gronwall
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Analysis.Calculus.TangentCone.Real
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

namespace PhysProof

open scoped NNReal Topology
open Metric Set

variable {B E : Type*}
  [NormedAddCommGroup B] [NormedSpace ℝ B]
  [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **Trivialized smooth connection data.** In a local trivialization `U × G`
    modelled as `B × E` (Banach base chart `B`, Banach fibre/Lie-algebra chart `E`):
    a base path `basePath : ℝ → B`, its velocity `baseVel : ℝ → B`, and a gauge
    potential `gaugePotential : B → (B →L[ℝ] (E →L[ℝ] E))`.

    This is the genuinely-smooth replacement for the coordinate-only
    `TangentData`/`LieAlgebraOf` placeholders of `Connection.lean`: here `E` carries
    a real Banach structure, so derivatives and Picard-Lindelöf are available. -/
structure TrivConnectionData (B E : Type*)
    [NormedAddCommGroup B] [NormedSpace ℝ B]
    [NormedAddCommGroup E] [NormedSpace ℝ E] where
  /-- The base path `γ : ℝ → B`. -/
  basePath : ℝ → B
  /-- The base-path velocity `γ' : ℝ → B`. -/
  baseVel : ℝ → B
  /-- The gauge potential `A : B → (B →L[ℝ] (E →L[ℝ] E))`. -/
  gaugePotential : B → (B →L[ℝ] (E →L[ℝ] E))

namespace TrivConnectionData

/-- The horizontal-lift vector field in the trivialization:
    `liftField t g = -(A (γ t) (γ' t)) g`. The horizontal-lift ODE is `ġ = liftField t g`. -/
noncomputable def liftField (D : TrivConnectionData B E) : ℝ → E → E :=
  fun t g => -(D.gaugePotential (D.basePath t) (D.baseVel t) g)

/-- The trivialized connection 1-form evaluated at the chart point `(b, g)` on a
    tangent vector `(v_b, v_g)`:  `ω(b,g)(v_b, v_g) = v_g + (A b v_b) g`.
    A lift velocity `(γ'(t), v_g)` is horizontal iff this vanishes, i.e. iff
    `v_g = liftField t g` (the ODE). -/
noncomputable def connFormApply (D : TrivConnectionData B E)
    (b : B) (g : E) (vb : B) (vg : E) : E :=
  vg + D.gaugePotential b vb g

/-- **Definitional horizontality of the lift field.** The connection form annihilates
    the lift-field velocity: `ω(γ'(t), liftField t g) = 0`. This is true *by
    construction of the field* (`x + (-x) = 0`); it is the bridge identity
    `ω(v) = 0 ↔ v = liftField`, not yet a statement about any solution's velocity.
    The genuine horizontality-of-the-solution claim lives in
    `horizontalLift_chartLocal_of_picardLindelof`, where the velocity slot is pinned
    to the *actual* derivative. -/
@[simp]
theorem connFormApply_liftField (D : TrivConnectionData B E) (t : ℝ) (g : E) :
    D.connFormApply (D.basePath t) g (D.baseVel t) (D.liftField t g) = 0 := by
  simp only [connFormApply, liftField, neg_add_cancel]

/-- **Horizontality characterisation.** In the trivialized chart, `ω(γ'(t), v) = 0`
    holds for a candidate velocity `v` **iff** `v` is the horizontal-lift field value.
    This is the genuine content "the connection form selects the horizontal velocity",
    with no reference to any particular `g`. -/
theorem connFormApply_eq_zero_iff (D : TrivConnectionData B E) (t : ℝ) (g v : E) :
    D.connFormApply (D.basePath t) g (D.baseVel t) v = 0 ↔ v = D.liftField t g := by
  rw [connFormApply, liftField, add_eq_zero_iff_eq_neg]

end TrivConnectionData

/-- **Chart-local smooth horizontal lift, conditional on Picard-Lindelöf.**

    Given trivialized connection data `D` over a Banach fibre chart `E`, an initial
    fibre point `g₀`, and the Picard-Lindelöf hypothesis `hPL` for the horizontal-lift
    field on `[0,1]` (radius `r = 0`, so the solution starts exactly at `g₀`), there
    exists a lift `g : ℝ → E` such that:

    1. `g 0 = g₀`                                          (initial condition);
    2. `∀ t ∈ [0,1], HasDerivWithinAt g (liftField t (g t)) [0,1] t`
                                                            (`g` solves the horizontal-lift ODE);
    3. `∀ t ∈ [0,1], ∀ v, HasDerivWithinAt g v [0,1] t → ω(γ'(t), v) = 0`
                                                            (**genuine horizontality**:
       the connection form annihilates the *actual* velocity `v` of the lift — `v` is
       pinned to `liftField t (g t)` by derivative-uniqueness on `[0,1]`, this is NOT
       the definitional `connFormApply_liftField` tautology).

    **Honest scope.** The `IsPicardLindelof` premise is *hypothesized*, so the name
    carries `_of_picardLindelof`. For the linear gauge field this premise is automatic
    (a continuous-linear field is Lipschitz); discharging it internally is the next
    brick. This theorem does **NOT** close `horizontalLift_exists_unconditional`
    (`Connection.lean`) — that is a different, non-smooth, bundle-level statement which
    remains an honest open marker. No equivariant patching across charts; no interval
    gluing beyond Picard-Lindelöf.

    Proof: conjuncts 1–2 are `IsPicardLindelof.exists_eq_forall_mem_Icc_hasDerivWithinAt₀`
    (Mathlib); conjunct 3 uses `uniqueDiffOn_Icc_zero_one` + `HasDerivWithinAt.derivWithin`
    to identify `v = liftField t (g t)`, then `connFormApply_liftField`.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1; Nakahara §10.3;
    Mathlib `Mathlib.Analysis.ODE.PicardLindelof`. -/
theorem horizontalLift_chartLocal_of_picardLindelof [CompleteSpace E]
    (D : TrivConnectionData B E) (g₀ : E) (a L K : ℝ≥0)
    (hPL : IsPicardLindelof D.liftField (⟨(0 : ℝ), by norm_num⟩ : Set.Icc (0 : ℝ) 1)
      g₀ a 0 L K) :
    ∃ g : ℝ → E,
      g 0 = g₀ ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1,
        HasDerivWithinAt g (D.liftField t (g t)) (Set.Icc (0 : ℝ) 1) t) ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1, ∀ v : E,
        HasDerivWithinAt g v (Set.Icc (0 : ℝ) 1) t →
          D.connFormApply (D.basePath t) (g t) (D.baseVel t) v = 0) := by
  -- Conjuncts 1–2: Mathlib's Picard-Lindelöf existence on the whole interval [0,1].
  obtain ⟨g, hg0, hgderiv⟩ := hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀
  refine ⟨g, ?_, hgderiv, ?_⟩
  · -- initial condition: ↑⟨0,_⟩ reduces to 0 definitionally
    simpa using hg0
  · -- conjunct 3: genuine horizontality over the ACTUAL velocity v
    intro t ht v hv
    have huniq : UniqueDiffWithinAt ℝ (Set.Icc (0 : ℝ) 1) t :=
      uniqueDiffOn_Icc_zero_one t ht
    have hode := hgderiv t ht
    -- both derivatives equal derivWithin g [0,1] t, hence v = liftField t (g t)
    have hv_eq : v = D.liftField t (g t) :=
      (hv.derivWithin huniq).symm.trans (hode.derivWithin huniq)
    rw [hv_eq]
    exact D.connFormApply_liftField t (g t)

/-- **Unconditional, non-degenerate smooth horizontal lift: constant fibre drift.**

    The flat connection (`gaugePotential = 0`) along which the lift moves at constant
    fibre velocity `v` (`‖v‖ ≤ 1`). The horizontal-lift ODE is `ġ(t) = v`, with the
    genuinely-moving solution `g(t) = g₀ + t·v`. The `IsPicardLindelof` premise is
    discharged **in-house** via `IsPicardLindelof.of_time_independent` (a constant
    field is `0`-Lipschitz and norm-bounded by `‖v‖`), so this existence is
    **unconditional**. Non-degenerate: for `v ≠ 0` the lift is non-constant.

    This certifies the `horizontalLift_chartLocal_of_picardLindelof` hypothesis class
    is genuinely (and non-degenerately) inhabited. -/
theorem flatHorizontalLift_constDrift_exists [CompleteSpace E]
    (g₀ v : E) (hv : ‖v‖ ≤ 1) :
    ∃ g : ℝ → E,
      g 0 = g₀ ∧
      ∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g v (Set.Icc (0 : ℝ) 1) t := by
  have hPL : IsPicardLindelof (fun (_ : ℝ) (_ : E) => v)
      (⟨(0 : ℝ), by norm_num⟩ : Set.Icc (0 : ℝ) 1) g₀ 1 0 1 0 := by
    apply IsPicardLindelof.of_time_independent (f := fun _ : E => v)
    · intro x _; simpa using hv
    · exact (LipschitzWith.const v).lipschitzOnWith
    · simp
  obtain ⟨g, hg0, hgderiv⟩ := hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀
  exact ⟨g, by simpa using hg0, fun t ht => by simpa using hgderiv t ht⟩

/-! ## The abelian (g-independent) horizontal lift — unconditional, via FTC

For an **abelian** structure group (`U(1)`, `ℝⁿ`, any torus) in the additive
exponential chart, the fibre action is a *translation* independent of the fibre point
`g`. The horizontal-lift ODE then decouples completely:

  `ġ(t) = -a(t)`,   where `a(t) = α(γ(t))(γ'(t)) ∈ E`   (the pulled-back connection),

and is solved *directly* by the fundamental theorem of calculus —
`g(t) = g₀ - ∫₀ᵗ a` — with **no Picard-Lindelöf, no Lipschitz hypothesis, and no
smallness condition** (carry-forward s671 #8). This is strictly more general than
`flatHorizontalLift_constDrift_exists` (the constant-`a` case): here `a` is an arbitrary
*continuous* drift, so the lift can be genuinely non-affine.

The abelian gauge potential is **`E`-valued** (`α : B → (B →L[ℝ] E)`), not
`(E →L[ℝ] E)`-valued as in `TrivConnectionData`: a continuous-linear `E →L[ℝ] E` that
acts on `g` independently of `g` would have to be constant, hence zero — so the abelian
translation genuinely requires a *different* model. This is honest distinct Layer-7
mathematics, not a special case of the matrix file. -/

/-- **Abelian (g-independent) trivialized connection data.** In a local trivialization
    `U × G` with `G` abelian, modelled as `B × E`: a base path `basePath : ℝ → B`, its
    velocity `baseVel : ℝ → B`, and an `E`-valued gauge potential
    `gaugePotential : B → (B →L[ℝ] E)`. The `E`-valued (rather than `E →L[ℝ] E`-valued)
    potential is exactly the abelian-translation structure: the fibre action is a shift
    independent of the fibre point. -/
structure AbelianTrivConnectionData (B E : Type*)
    [NormedAddCommGroup B] [NormedSpace ℝ B]
    [NormedAddCommGroup E] [NormedSpace ℝ E] where
  /-- The base path `γ : ℝ → B`. -/
  basePath : ℝ → B
  /-- The base-path velocity `γ' : ℝ → B`. -/
  baseVel : ℝ → B
  /-- The abelian (`E`-valued) gauge potential `α : B → (B →L[ℝ] E)`. -/
  gaugePotential : B → (B →L[ℝ] E)

namespace AbelianTrivConnectionData

/-- The pulled-back connection along the path: `a(t) = α(γ(t))(γ'(t)) ∈ E`. -/
noncomputable def drift (D : AbelianTrivConnectionData B E) : ℝ → E :=
  fun t => D.gaugePotential (D.basePath t) (D.baseVel t)

/-- The horizontal-lift field `liftField t = -a(t)` — g-independent (abelian).
    The horizontal-lift ODE is `ġ = liftField t`. -/
noncomputable def liftField (D : AbelianTrivConnectionData B E) : ℝ → E :=
  fun t => -(D.drift t)

/-- The abelian connection 1-form evaluated at the chart base point `b` on a tangent
    vector `(v_b, v_g)`:  `ω(b)(v_b, v_g) = v_g + α(b)(v_b)`. Note the **absence of any
    `g` argument** — for an abelian group the form is genuinely fibre-point-independent,
    unlike `TrivConnectionData.connFormApply` whose `(A b v_b) g` term depends on `g`. -/
noncomputable def connFormApply (D : AbelianTrivConnectionData B E)
    (b : B) (vb : B) (vg : E) : E :=
  vg + D.gaugePotential b vb

/-- **Definitional horizontality of the lift field.** The abelian connection form
    annihilates the lift-field value: `ω(γ'(t), liftField t) = 0`, by `x + (-x) = 0`.
    This is the bridge identity, not yet a statement about a solution's velocity; the
    genuine horizontality-of-the-solution claim lives in `abelianHorizontalLift_exists`,
    where the velocity slot is pinned to the *actual* derivative. -/
@[simp]
theorem connFormApply_liftField (D : AbelianTrivConnectionData B E) (t : ℝ) :
    D.connFormApply (D.basePath t) (D.baseVel t) (D.liftField t) = 0 := by
  simp only [connFormApply, liftField, drift, neg_add_cancel]

/-- **Horizontality characterisation.** `ω(γ'(t), v) = 0` holds for a candidate velocity
    `v` **iff** `v` is the horizontal-lift field value. The genuine content "the
    connection form selects the horizontal velocity". -/
theorem connFormApply_eq_zero_iff (D : AbelianTrivConnectionData B E) (t : ℝ) (v : E) :
    D.connFormApply (D.basePath t) (D.baseVel t) v = 0 ↔ v = D.liftField t := by
  rw [connFormApply, liftField, drift, add_eq_zero_iff_eq_neg]

end AbelianTrivConnectionData

/-- **Inhabitation guard (session 904).** The flat abelian chart at every parameter:
    constant base path `0`, zero velocity, zero gauge potential. This is **degenerate** —
    the pulled-back drift vanishes identically, the lift field is `0`, and every horizontal
    lift is constant (`g ≡ g₀`) — so it carries no curvature, no holonomy, and none of the
    non-affine content of the theorems below. What it does carry is that the structure is
    inhabited for **every** Banach base/fibre pair `B E`, so no theorem quantifying over
    `AbelianTrivConnectionData B E` is vacuous at any parameter. For the non-degenerate
    witness over `ℝ` see `linearDriftAbelianTrivConnectionData` just below. Named `def`
    rather than `example` so the witness census sees a producer. -/
noncomputable def trivialAbelianTrivConnectionData (B E : Type*)
    [NormedAddCommGroup B] [NormedSpace ℝ B]
    [NormedAddCommGroup E] [NormedSpace ℝ E] : AbelianTrivConnectionData B E where
  basePath := fun _ => 0
  baseVel := fun _ => 0
  gaugePotential := fun _ => 0

theorem abelianTrivConnectionData_nonempty (B E : Type*)
    [NormedAddCommGroup B] [NormedSpace ℝ B]
    [NormedAddCommGroup E] [NormedSpace ℝ E] :
    Nonempty (AbelianTrivConnectionData B E) :=
  ⟨trivialAbelianTrivConnectionData B E⟩

assert_no_sorry abelianTrivConnectionData_nonempty
assert_pure_kernel abelianTrivConnectionData_nonempty

/-- **Non-degenerate inhabitation witness (session 904), modelled on the inline tests.** It is
    the literal `⟨id, fun t => t, fun _ => (1 : ℝ →L[ℝ] ℝ)⟩ : AbelianTrivConnectionData ℝ ℝ`
    the inline tests at the end of this file use anonymously, with `basePath` corrected to
    `γ(t) = t²/2` so that `baseVel` really is its derivative (the structure ties nothing).
    Base path `γ(t) = t²/2` in `ℝ`, velocity `γ'(t) = t`, gauge potential the constant identity
    `ℝ →L[ℝ] ℝ`; the pulled-back drift is `a(t) = t` (`linearDrift_drift`), so the lift ODE
    `ġ = -t` has the genuinely **non-affine** solution `g(t) = g₀ - t²/2`. Honest scope: the
    base and fibre are both one-dimensional, so there is still no curvature (no 2-forms on a
    1-D base), no bundle, and no non-abelian content — it is a chart-level object, exactly
    what the theorems quantify over. -/
noncomputable def linearDriftAbelianTrivConnectionData : AbelianTrivConnectionData ℝ ℝ where
  basePath := fun t => t ^ 2 / 2
  baseVel := fun t => t
  gaugePotential := fun _ => (1 : ℝ →L[ℝ] ℝ)

/-- The lifted witness is non-degenerate: its pulled-back drift is `a(t) = t`, not `0`
    (definitional — `(1 : ℝ →L[ℝ] ℝ) t` reduces to `t`). -/
theorem linearDrift_drift :
    linearDriftAbelianTrivConnectionData.drift = fun t => t := rfl

assert_no_sorry linearDrift_drift
assert_pure_kernel linearDrift_drift

/-- **Unconditional abelian horizontal-lift existence, via the fundamental theorem of
    calculus.**

    Given abelian trivialized connection data `D` over a (complete) Banach fibre chart
    `E`, a **continuous** pulled-back drift `a = D.drift`, and an initial fibre point
    `g₀`, there exists a lift `g : ℝ → E` such that:

    1. `g 0 = g₀`                                          (initial condition);
    2. `∀ t ∈ [0,1], HasDerivWithinAt g (liftField t) [0,1] t`
                                                            (`g` solves `ġ = -a(t)`);
    3. `∀ t ∈ [0,1], ∀ v, HasDerivWithinAt g v [0,1] t → ω(γ'(t), v) = 0`
                                                            (**genuine horizontality**:
       the connection form annihilates the *actual* velocity `v`, which is pinned to
       `liftField t` by derivative-uniqueness on `[0,1]` — NOT the definitional
       `connFormApply_liftField` tautology, per the s671 lesson).

    The solution is `g(t) = g₀ + ∫₀ᵗ liftField = g₀ - ∫₀ᵗ a`. **Unconditional**: no
    Picard-Lindelöf, no Lipschitz bound, no smallness — the abelian ODE is a pure drift,
    so FTC alone suffices. **Non-degenerate / strictly stronger than `constDrift`**: for
    a non-constant continuous `a` the lift is non-affine (see the inline example
    `a(t) = t ⟹ g(t) = g₀ - t²/2`).

    Charter Layer 7. Proof: conjuncts 1–2 are FTC-1
    (`intervalIntegral.integral_hasDerivAt_right` + `HasDerivAt.const_add`); conjunct 3
    is `uniqueDiffOn_Icc_zero_one` + `HasDerivWithinAt.derivWithin` to identify
    `v = liftField t`, then `connFormApply_liftField`.

    REFERENCE: Kobayashi & Nomizu, Vol. I, §II.3 (abelian / linear holonomy);
    Nakahara §10.5 (Wilson line `g = exp(-∮ A)` for `U(1)`). -/
theorem abelianHorizontalLift_exists [CompleteSpace E]
    (D : AbelianTrivConnectionData B E) (hcont : Continuous D.drift) (g₀ : E) :
    ∃ g : ℝ → E,
      g 0 = g₀ ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1,
        HasDerivWithinAt g (D.liftField t) (Set.Icc (0 : ℝ) 1) t) ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1, ∀ v : E,
        HasDerivWithinAt g v (Set.Icc (0 : ℝ) 1) t →
          D.connFormApply (D.basePath t) (D.baseVel t) v = 0) := by
  -- The lift field is continuous (negation of the continuous drift).
  have hlf : Continuous D.liftField := hcont.neg
  -- Conjunct 2 (reused in conjunct 3): FTC-1 gives the within-derivative everywhere,
  -- for the candidate lift `g(t) = g₀ + ∫₀ᵗ liftField`.
  have hderiv : ∀ t : ℝ, HasDerivWithinAt (fun u => g₀ + ∫ x in (0 : ℝ)..u, D.liftField x)
      (D.liftField t) (Set.Icc (0 : ℝ) 1) t := by
    intro t
    have h : HasDerivAt (fun u => ∫ x in (0 : ℝ)..u, D.liftField x) (D.liftField t) t :=
      intervalIntegral.integral_hasDerivAt_right
        (hlf.intervalIntegrable 0 t) (hlf.stronglyMeasurableAtFilter _ _) hlf.continuousAt
    exact (h.const_add g₀).hasDerivWithinAt
  refine ⟨fun u => g₀ + ∫ x in (0 : ℝ)..u, D.liftField x, ?_, fun t _ => hderiv t, ?_⟩
  · -- initial condition: ∫₀⁰ = 0.
    simp only [intervalIntegral.integral_same, add_zero]
  · -- conjunct 3: genuine horizontality over the ACTUAL velocity v.
    intro t ht v hv
    have huniq : UniqueDiffWithinAt ℝ (Set.Icc (0 : ℝ) 1) t :=
      uniqueDiffOn_Icc_zero_one t ht
    have hv_eq : v = D.liftField t :=
      (hv.derivWithin huniq).symm.trans ((hderiv t).derivWithin huniq)
    rw [hv_eq]
    exact D.connFormApply_liftField t

/-- **Uniqueness of the abelian horizontal lift on `[0,1]`.**

    Any two solutions `f, g : ℝ → E` of the abelian horizontal-lift ODE `ġ = liftField t`
    (with within-derivatives on `[0,1]`) that agree at the initial time `t = 0` agree on
    all of `[0,1]`. Together with `abelianHorizontalLift_exists` this gives existence *and*
    uniqueness of the abelian lift on the unit interval (carry-forward s671 #9).

    Because the abelian lift field `liftField t = -a(t)` is **independent of the fibre
    point** `g`, uniqueness is the elementary FTC fact "two antiderivatives of the same
    function with the same initial value coincide": the difference `f - g` has zero
    within-derivative on `[0,1]`, hence is constant (`constant_of_derivWithin_zero`), hence
    zero. No Gronwall / Lipschitz machinery is needed at this g-independent layer; the
    Gronwall route (`ODE_solution_unique_of_mem_Icc_right`) is what generalises to the
    non-abelian linear field — landed s850 as `horizontalLift_Icc_unique_of_linear` below.
    Uniqueness is on `[0,1]` only (the lift is not pinned off the
    interval), so the conclusion is `Set.EqOn` rather than global equality. -/
theorem abelianHorizontalLift_unique
    (D : AbelianTrivConnectionData B E) (f g : ℝ → E)
    (hf : ∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt f (D.liftField t) (Set.Icc (0 : ℝ) 1) t)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g (D.liftField t) (Set.Icc (0 : ℝ) 1) t)
    (h0 : f 0 = g 0) :
    Set.EqOn f g (Set.Icc (0 : ℝ) 1) := by
  -- The difference is constant on [0,1] because its within-derivative vanishes.
  have hconst : ∀ x ∈ Set.Icc (0 : ℝ) 1,
      (fun t => f t - g t) x = (fun t => f t - g t) 0 := by
    apply constant_of_derivWithin_zero
    · -- differentiability of the difference on [0,1]
      intro t ht
      exact ((hf t ht).sub (hg t ht)).differentiableWithinAt
    · -- the within-derivative of the difference is 0 on [0,1)
      intro t ht
      have ht' : t ∈ Set.Icc (0 : ℝ) 1 := ⟨ht.1, ht.2.le⟩
      have hd : HasDerivWithinAt (fun t => f t - g t) 0 (Set.Icc (0 : ℝ) 1) t := by
        convert (hf t ht').sub (hg t ht') using 1 <;> simp
      exact hd.derivWithin (uniqueDiffOn_Icc_zero_one t ht')
  intro x hx
  have hx0 := hconst x hx
  simp only at hx0
  rw [h0, sub_self] at hx0
  exact sub_eq_zero.mp hx0

/-! ## Abelian holonomy and cocycle patching across trivialization overlaps

The abelian horizontal lift `g(t) = g₀ + ∫₀ᵗ liftField` has an explicit closed form, so
its parallel transport is governed by a single **holonomy displacement**
`hol(s,t) = ∫ₛᵗ liftField = -∫ₛᵗ a` — the abelian `U(1)` Wilson line between two times.
Two structural laws follow, both elementary (FTC additivity + abelian-group algebra), and
together they realise the **equivariant patching** of the abelian lift toward the
bundle-level statement (carry-forward s673 #8):

* **Path-composition cocycle** (`holonomy_add_adjacent`): `hol(a,b) + hol(b,c) = hol(a,c)` —
  parallel-transport functoriality, the 1-cocycle condition in the *time* direction (the
  Wilson line composes additively along the path).
* **Transition / gauge equivariance** across two trivializations of a common base path
  (`abelianLift_transition_law`): any two horizontal lifts of abelian data `D₁, D₂` differ
  on `[0,1]` by the initial offset plus the **transition holonomy**
  `θ₁₂(0,t) = hol₂(0,t) - hol₁(0,t)`. On triple overlaps these transition holonomies satisfy
  the **Čech 1-cocycle condition** (`transitionHolonomy_cocycle`); being a difference of the
  0-cochain `D ↦ hol_D(0,t)`, the cocycle is an explicit *coboundary*, so the abelian lifts
  patch with **no holonomy obstruction**. That the cocycle is exact is the precise statement
  that abelian parallel transport has a global primitive (the Wilson line) — the same reason
  the abelian case needs no Picard-Lindelöf.

This stays at the chart level over a common base path and does **not** close the topological
marker `horizontalLift_exists_unconditional` (no bundle, no base-chart overlap gluing).
Charter Layer 7.

REFERENCE: Kobayashi & Nomizu, Vol. I §II.3-4 (holonomy of a linear connection);
  Nakahara §10.5 (`U(1)` Wilson line and the gauge transformation `A ↦ A + dλ`). -/

namespace AbelianTrivConnectionData

/-- Continuity of the abelian lift field from continuity of the drift
    (`liftField = -drift`). -/
theorem liftField_continuous (D : AbelianTrivConnectionData B E)
    (hcont : Continuous D.drift) : Continuous D.liftField :=
  hcont.neg

/-- The **abelian holonomy displacement** from time `s` to time `t`,
    `hol(s,t) = ∫ₛᵗ liftField = -∫ₛᵗ a` — the `U(1)` Wilson-line phase accumulated along the
    base path between the two times (the explicit primitive of abelian parallel transport). -/
noncomputable def holonomy (D : AbelianTrivConnectionData B E) (s t : ℝ) : E :=
  ∫ x in s..t, D.liftField x

@[simp]
theorem holonomy_self (D : AbelianTrivConnectionData B E) (t : ℝ) :
    D.holonomy t t = 0 := by
  simp only [holonomy, intervalIntegral.integral_same]

/-- **Path-composition cocycle (parallel-transport functoriality).** The abelian holonomy
    is additive under concatenation of adjacent path segments: `hol(a,b) + hol(b,c) = hol(a,c)`.
    This is the 1-cocycle condition in the *time* direction — the abelian Wilson line composes
    additively along the path. -/
theorem holonomy_add_adjacent (D : AbelianTrivConnectionData B E)
    (hcont : Continuous D.drift) (a b c : ℝ) :
    D.holonomy a b + D.holonomy b c = D.holonomy a c := by
  have hlf : Continuous D.liftField := D.liftField_continuous hcont
  simp only [holonomy]
  exact intervalIntegral.integral_add_adjacent_intervals
    (hlf.intervalIntegrable a b) (hlf.intervalIntegrable b c)

/-- **Canonical form of every abelian horizontal lift.** Any solution `g` of the abelian
    horizontal-lift ODE on `[0,1]` (with the within-derivatives `ġ = liftField`) equals its
    initial value plus the holonomy displacement: `g t = g 0 + hol(0,t)` for `t ∈ [0,1]`. The
    FTC witness `G u = g 0 + ∫₀ᵘ liftField` solves the same ODE with the same initial value, so
    `abelianHorizontalLift_unique` identifies `g` with `G` on `[0,1]`. -/
theorem abelianHorizontalLift_eq_holonomy [CompleteSpace E]
    (D : AbelianTrivConnectionData B E) (hcont : Continuous D.drift) (g : ℝ → E)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt g (D.liftField t) (Set.Icc (0 : ℝ) 1) t) :
    ∀ t ∈ Set.Icc (0 : ℝ) 1, g t = g 0 + D.holonomy 0 t := by
  have hlf : Continuous D.liftField := D.liftField_continuous hcont
  -- FTC witness with the same initial value, solving the same ODE on [0,1].
  have hGderiv : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt (fun u => g 0 + ∫ x in (0 : ℝ)..u, D.liftField x)
        (D.liftField t) (Set.Icc (0 : ℝ) 1) t := by
    intro t _
    have h : HasDerivAt (fun u => ∫ x in (0 : ℝ)..u, D.liftField x) (D.liftField t) t :=
      intervalIntegral.integral_hasDerivAt_right
        (hlf.intervalIntegrable 0 t) (hlf.stronglyMeasurableAtFilter _ _) hlf.continuousAt
    exact (h.const_add (g 0)).hasDerivWithinAt
  have hG0 : (fun u => g 0 + ∫ x in (0 : ℝ)..u, D.liftField x) 0 = g 0 := by
    simp only [intervalIntegral.integral_same, add_zero]
  have heqon : Set.EqOn g (fun u => g 0 + ∫ x in (0 : ℝ)..u, D.liftField x)
      (Set.Icc (0 : ℝ) 1) :=
    abelianHorizontalLift_unique D g _ hg hGderiv hG0.symm
  intro t ht
  simpa [holonomy] using heqon ht

/-- The **transition holonomy** between two abelian connection data over a common base path:
    the difference of their holonomy displacements, `θ₁₂(s,t) = hol₂(s,t) - hol₁(s,t)`. On a
    trivialization overlap this is the accumulated gauge transition relating the two local
    lifts. -/
noncomputable def transitionHolonomy
    (D₁ D₂ : AbelianTrivConnectionData B E) (s t : ℝ) : E :=
  D₂.holonomy s t - D₁.holonomy s t

/-- **Čech 1-cocycle condition on a triple overlap.** The transition holonomies of three
    abelian connection data over a common base path satisfy `θ₁₂ + θ₂₃ = θ₁₃`. Being the
    difference of the 0-cochain `D ↦ hol_D`, the cocycle is an explicit coboundary, so it
    carries **no obstruction** to patching the local lifts into a global section. -/
theorem transitionHolonomy_cocycle
    (D₁ D₂ D₃ : AbelianTrivConnectionData B E) (s t : ℝ) :
    transitionHolonomy D₁ D₂ s t + transitionHolonomy D₂ D₃ s t
      = transitionHolonomy D₁ D₃ s t := by
  simp only [transitionHolonomy]; abel

/-- **Equivariant patching across two trivializations.** Let `D₁, D₂` be abelian connection
    data over a common base path, and `g₁, g₂` horizontal lifts of `D₁, D₂` respectively on
    `[0,1]`. Then on `[0,1]` the two lifts differ by the initial offset plus the transition
    holonomy: `g₂ t - g₁ t = (g₂ 0 - g₁ 0) + θ₁₂(0,t)`. With `transitionHolonomy_cocycle` the
    triple-overlap consistency needed to glue local lifts holds automatically — the abelian
    lift has no holonomy obstruction. -/
theorem abelianLift_transition_law [CompleteSpace E]
    (D₁ D₂ : AbelianTrivConnectionData B E)
    (hcont₁ : Continuous D₁.drift) (hcont₂ : Continuous D₂.drift)
    (g₁ g₂ : ℝ → E)
    (hg₁ : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt g₁ (D₁.liftField t) (Set.Icc (0 : ℝ) 1) t)
    (hg₂ : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt g₂ (D₂.liftField t) (Set.Icc (0 : ℝ) 1) t) :
    ∀ t ∈ Set.Icc (0 : ℝ) 1,
      g₂ t - g₁ t = (g₂ 0 - g₁ 0) + transitionHolonomy D₁ D₂ 0 t := by
  intro t ht
  have h1 := D₁.abelianHorizontalLift_eq_holonomy hcont₁ g₁ hg₁ t ht
  have h2 := D₂.abelianHorizontalLift_eq_holonomy hcont₂ g₂ hg₂ t ht
  rw [h1, h2]
  simp only [transitionHolonomy]
  abel

assert_no_sorry holonomy_add_adjacent
assert_no_sorry abelianHorizontalLift_eq_holonomy
assert_no_sorry transitionHolonomy_cocycle
assert_no_sorry abelianLift_transition_law

end AbelianTrivConnectionData

/-! ## Interval gluing: two chart solutions spliced across a seam

Mathlib's Picard-Lindelöf carries a **smallness clause**
(`IsPicardLindelof.mul_max_le`, `L · max ≤ a − r`), which for a general *linear* gauge
field `M(t)·g` forces an operator bound `< 1` over the whole of `[0,1]`. The classical
way around it is not a better one-shot theorem but a change of strategy: **subdivide**
the unit interval into windows small enough for one Picard-Lindelöf application each,
then **glue** the pieces back together. This section is the glue.

`hasDerivWithinAt_Icc_glue` is the pure-analysis brick. Two solutions of the *same*
field `f` — one on `[0,t*]`, one on `[t*,1]` — whose states agree at the seam splice
into a single solution on all of `[0,1]`. Two structural facts do the work:
`Set.Icc_union_Icc_eq_Icc` (the windows cover the interval) and
`HasDerivWithinAt.union` (a derivative within each of two sets is a derivative within
their union). Off its own window each piece contributes nothing — the point lies outside
the closure of that `Icc`, the neighbourhood filter is `⊥`, and *every* vector is a
derivative there (`HasFDerivWithinAt.of_notMem_closure`); this is the honest content of
the two `_vacuous` lemmas below, which assert a lot and say nothing. At the seam itself
both one-sided derivatives are live, and their **values** agree because the field is
shared and `hseam` identifies the states — which is why `f` is a single function of
`(t, g)` rather than two.

`abelianHorizontalLift_concat_exists` is the geometric payload: two abelian charts
`D₁, D₂` handed over at a seam time `t*` splice into one horizontal lift of the
concatenated data on `[0,1]`, with genuine horizontality on each side and an endpoint
that is the **sum of the two chart holonomies** — the concatenated Wilson line. Its seam
hypothesis `D₁.liftField t* = D₂.liftField t*` is not bookkeeping and cannot be dropped:
without it the spliced lift has a corner at `t*`, where a two-sided `[0,1]`-derivative
does not exist at all and no restatement can recover one. It holds automatically in the
case Stage 3 needs — subdividing a *single* field — and is exactly the abelian condition
that the two chart potentials pull back to the same drift at the handover time.

This is gluing along a subdivided *time* interval, at the chart level. It does **NOT**
close `horizontalLift_exists_unconditional` (`Connection.lean` — a different, non-smooth,
bundle-level statement), and it does not yet glue across overlapping *base* charts.
Charter Layer 7.

REFERENCE: Hartman, *Ordinary Differential Equations*, §II.3 (continuation of solutions);
Kobayashi & Nomizu, Vol. I, Theorem II.3.1; Nakahara §10.3. -/

/-- **Vacuity above the window.** For `t` strictly to the right of `[a,b]` the point is
    off `closure (Icc a b)`, so `𝓝[Icc a b] t = ⊥` and *every* vector is a derivative of
    *every* function within that set. Not a statement about `f` or `v` — it is the
    filter-`⊥` escape hatch that lets the gluing argument feed a piece its own window's
    hypothesis and discard it everywhere else. -/
theorem hasDerivWithinAt_Icc_vacuous_of_gt {f : ℝ → E} {v : E} {a b t : ℝ} (h : b < t) :
    HasDerivWithinAt f v (Set.Icc a b) t := by
  apply HasFDerivWithinAt.of_notMem_closure
  rw [isClosed_Icc.closure_eq]
  exact fun hc => absurd hc.2 (not_le.mpr h)

/-- **Vacuity below the window.** Mirror of `hasDerivWithinAt_Icc_vacuous_of_gt` for `t`
    strictly to the left of `[a,b]`. -/
theorem hasDerivWithinAt_Icc_vacuous_of_lt {f : ℝ → E} {v : E} {a b t : ℝ} (h : t < a) :
    HasDerivWithinAt f v (Set.Icc a b) t := by
  apply HasFDerivWithinAt.of_notMem_closure
  rw [isClosed_Icc.closure_eq]
  exact fun hc => absurd hc.1 (not_le.mpr h)

/-- **Interval gluing of ODE solutions across an interior seam.**

    Let `f : ℝ → E → E` be a (Banach-valued, state-dependent) field and `t* ∈ [0,1]` a
    seam time. If

    * `g₁` solves `ġ = f t g` on `[0,t*]` (within-derivatives on that window),
    * `g₂` solves the **same** field on `[t*,1]`, and
    * the two states agree at the seam, `g₁ t* = g₂ t*`,

    then the spliced function `u ↦ if u ≤ t* then g₁ u else g₂ u` solves `ġ = f t g` on
    all of `[0,1]`.

    **Why the seam works.** At `t*` both one-sided derivatives are live and the union
    lemma needs them to carry the *same* value. They do, because the field is shared:
    `g₁`'s left derivative is `f t* (g₁ t*)`, `g₂`'s right derivative is `f t* (g₂ t*)`,
    and `hseam` makes those the same vector. A two-field version of this statement is
    **false** in general — the splice acquires a corner — which is why
    `abelianHorizontalLift_concat_exists` below must hypothesise seam compatibility of
    the two chart fields explicitly. That falseness is itself a theorem since s855:
    `no_hasDerivWithinAt_of_seam_velocity_mismatch` shows that when the two one-sided
    velocities differ, the splice has **no** within-`[a,c]` derivative at the seam for
    any value — so no restatement recovers the conclusion.

    This is the brick that lets Picard-Lindelöf's smallness clause be defeated by
    subdivision: apply the existence theorem on each of finitely many short windows, then
    glue. Charter Layer 7.

    Proof: `Set.Icc_union_Icc_eq_Icc` rewrites the target set as the union of the two
    windows; `HasDerivWithinAt.union` combines the pieces; each piece is the relevant
    hypothesis transported along `HasDerivWithinAt.congr` (the splice agrees with `g₁` on
    `[0,t*]`, and with `g₂` on `[t*,1]` — at the seam *through* `hseam`), or else vacuous
    by `hasDerivWithinAt_Icc_vacuous_of_gt` / `_of_lt`. -/
theorem hasDerivWithinAt_Icc_glue_gen {f : ℝ → E → E} {g₁ g₂ : ℝ → E} {a b c : ℝ}
    (hab : a ≤ b) (hbc : b ≤ c)
    (h₁ : ∀ t ∈ Set.Icc a b, HasDerivWithinAt g₁ (f t (g₁ t)) (Set.Icc a b) t)
    (h₂ : ∀ t ∈ Set.Icc b c, HasDerivWithinAt g₂ (f t (g₂ t)) (Set.Icc b c) t)
    (hseam : g₁ b = g₂ b) :
    ∀ t ∈ Set.Icc a c,
      HasDerivWithinAt (fun u => if u ≤ b then g₁ u else g₂ u)
        (f t ((fun u => if u ≤ b then g₁ u else g₂ u) t)) (Set.Icc a c) t := by
  intro t ht
  set g : ℝ → E := fun u => if u ≤ b then g₁ u else g₂ u with hgdef
  -- On the left window the splice IS `g₁` (the `if` fires positively, seam included).
  have hEq₁ : Set.EqOn g g₁ (Set.Icc a b) := by
    intro s hs
    simp only [hgdef, if_pos hs.2]
  -- On the right window the splice IS `g₂` — at the seam only because of `hseam`.
  have hEq₂ : Set.EqOn g g₂ (Set.Icc b c) := by
    intro s hs
    simp only [hgdef]
    by_cases hle : s ≤ b
    · rw [if_pos hle]
      have hs' : s = b := le_antisymm hle hs.1
      rw [hs', hseam]
    · rw [if_neg hle]
  -- LEFT piece: the hypothesis on `[a,b]`, or vacuous above it.
  have hL : HasDerivWithinAt g (f t (g t)) (Set.Icc a b) t := by
    by_cases hle : t ≤ b
    · have htm : t ∈ Set.Icc a b := ⟨ht.1, hle⟩
      rw [hEq₁ htm]
      exact (h₁ t htm).congr (fun s hs => hEq₁ hs) (hEq₁ htm)
    · exact hasDerivWithinAt_Icc_vacuous_of_gt (not_le.mp hle)
  -- RIGHT piece: the hypothesis on `[b,c]`, or vacuous below it.
  have hR : HasDerivWithinAt g (f t (g t)) (Set.Icc b c) t := by
    by_cases hge : b ≤ t
    · have htm : t ∈ Set.Icc b c := ⟨hge, ht.2⟩
      rw [hEq₂ htm]
      exact (h₂ t htm).congr (fun s hs => hEq₂ hs) (hEq₂ htm)
    · exact hasDerivWithinAt_Icc_vacuous_of_lt (not_le.mp hge)
  have hset : Set.Icc a b ∪ Set.Icc b c = Set.Icc a c :=
    Set.Icc_union_Icc_eq_Icc hab hbc
  rw [← hset]
  exact hL.union hR

/-- **Interval gluing across an interior seam, on the unit interval.** The `a = 0`,
    `c = 1` case of `hasDerivWithinAt_Icc_glue_gen` — the form the two-chart
    concatenation consumes. Retained under its Stage-1 name and signature; the proof
    now delegates rather than duplicating. -/
theorem hasDerivWithinAt_Icc_glue {f : ℝ → E → E} {g₁ g₂ : ℝ → E} {tStar : ℝ}
    (ht0 : 0 ≤ tStar) (ht1 : tStar ≤ 1)
    (h₁ : ∀ t ∈ Set.Icc (0 : ℝ) tStar,
      HasDerivWithinAt g₁ (f t (g₁ t)) (Set.Icc (0 : ℝ) tStar) t)
    (h₂ : ∀ t ∈ Set.Icc tStar (1 : ℝ),
      HasDerivWithinAt g₂ (f t (g₂ t)) (Set.Icc tStar (1 : ℝ)) t)
    (hseam : g₁ tStar = g₂ tStar) :
    ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt (fun u => if u ≤ tStar then g₁ u else g₂ u)
        (f t ((fun u => if u ≤ tStar then g₁ u else g₂ u) t)) (Set.Icc (0 : ℝ) 1) t :=
  hasDerivWithinAt_Icc_glue_gen ht0 ht1 h₁ h₂ hseam

/-- **The seam hypothesis is load-bearing — proved, not asserted (session 855).**

The header of this file, the docstring of `hasDerivWithinAt_Icc_glue_gen`, and
the docstring of `abelianHorizontalLift_concat` all state the same thing three
different ways: drop the seam compatibility and *"the spliced path has a
genuine corner at `t*`, where the two-sided within-`[0,1]` derivative does not
exist for **any** value"*. Nothing in the build checks a docstring, and that
sentence is a proposition. Here it is as a theorem.

Hypotheses: two curves whose one-sided velocities at the seam are `v₁` and
`v₂`, whose **states agree** there (so the splice is continuous and the naive
reading "the pieces match up" holds), and whose **velocities differ**. Then
the splice has no derivative within `[a, c]` at `b`, for any value at all —
not merely "not the expected one".

Why it is exactly the claim: at the abelian, `g`-independent grade the field
mismatch `liftField₁ b ≠ liftField₂ b` IS the velocity mismatch `v₁ ≠ v₂`, so
`abelianHorizontalLift_concat`'s `hfield` premise cannot be dropped or
weakened by any restatement. At the state-dependent grade the correspondence
is `f₁ b (g₁ b) ≠ f₂ b (g₂ b)`, which `hseam` turns into a statement about the
two fields at one point.

Proof: restrict the assumed derivative to each closed half. `Icc a b` and
`Icc b c` are nontrivial intervals with `b` in them, so each is a
unique-differentiability set at `b` (`uniqueDiffOn_Icc`); on the left half the
splice IS `g₁`, on the right half it IS `g₂` — at the seam only through
`hseam`, the same place the positive theorem uses it — so uniqueness forces
`v = v₁` and `v = v₂` at once. -/
theorem no_hasDerivWithinAt_of_seam_velocity_mismatch
    {g₁ g₂ : ℝ → E} {v₁ v₂ : E} {a b c : ℝ} (hab : a < b) (hbc : b < c)
    (h₁ : HasDerivWithinAt g₁ v₁ (Set.Icc a b) b)
    (h₂ : HasDerivWithinAt g₂ v₂ (Set.Icc b c) b)
    (hseam : g₁ b = g₂ b) (hne : v₁ ≠ v₂) :
    ¬ ∃ v : E, HasDerivWithinAt (fun u => if u ≤ b then g₁ u else g₂ u) v
        (Set.Icc a c) b := by
  rintro ⟨v, hv⟩
  set g : ℝ → E := fun u => if u ≤ b then g₁ u else g₂ u with hgdef
  -- On the left half the splice IS `g₁` (the `if` fires positively, seam included).
  have hEq₁ : Set.EqOn g g₁ (Set.Icc a b) := by
    intro s hs
    simp only [hgdef, if_pos hs.2]
  -- On the right half the splice IS `g₂` — at the seam only via `hseam`.
  have hEq₂ : Set.EqOn g g₂ (Set.Icc b c) := by
    intro s hs
    simp only [hgdef]
    by_cases hle : s ≤ b
    · rw [if_pos hle]
      have hs' : s = b := le_antisymm hle hs.1
      rw [hs', hseam]
    · rw [if_neg hle]
  have hbL : b ∈ Set.Icc a b := ⟨le_of_lt hab, le_rfl⟩
  have hbR : b ∈ Set.Icc b c := ⟨le_rfl, le_of_lt hbc⟩
  -- the assumed derivative, restricted to each half
  have hvL : HasDerivWithinAt g v (Set.Icc a b) b :=
    hv.mono (Set.Icc_subset_Icc le_rfl (le_of_lt hbc))
  have hvR : HasDerivWithinAt g v (Set.Icc b c) b :=
    hv.mono (Set.Icc_subset_Icc (le_of_lt hab) le_rfl)
  -- each half's own velocity, transported onto the splice
  have hgL : HasDerivWithinAt g v₁ (Set.Icc a b) b :=
    h₁.congr (fun s hs => hEq₁ hs) (hEq₁ hbL)
  have hgR : HasDerivWithinAt g v₂ (Set.Icc b c) b :=
    h₂.congr (fun s hs => hEq₂ hs) (hEq₂ hbR)
  -- both halves are unique-differentiability sets at the seam
  have hudL : UniqueDiffWithinAt ℝ (Set.Icc a b) b := uniqueDiffOn_Icc hab b hbL
  have hudR : UniqueDiffWithinAt ℝ (Set.Icc b c) b := uniqueDiffOn_Icc hbc b hbR
  exact hne (((hudL.eq_deriv _ hvL hgL).symm.trans (hudR.eq_deriv _ hvR hgR)))

-- Type-check verification (Core Principle 6)
#check @no_hasDerivWithinAt_of_seam_velocity_mismatch

-- Inline probe (Core Principle 6): the hypothesis set is inhabited, and by
-- the SIMPLEST possible mismatch — a curve at rest handed over to a curve
-- moving at unit speed, states agreeing at the seam. This is what the
-- abelian two-chart splice looks like when chart 1 has zero drift and
-- chart 2 has drift 1: continuous, and with no velocity at the handover.
example : ¬ ∃ v : ℝ, HasDerivWithinAt
    (fun u : ℝ => if u ≤ (1/2 : ℝ) then (0 : ℝ) else u - 1/2) v
    (Set.Icc (0 : ℝ) 1) (1/2 : ℝ) := by
  refine no_hasDerivWithinAt_of_seam_velocity_mismatch (a := 0) (b := 1/2) (c := 1)
    (g₁ := fun _ => (0 : ℝ)) (g₂ := fun u => u - 1/2) (v₁ := 0) (v₂ := 1)
    (by norm_num) (by norm_num)
    (hasDerivWithinAt_const _ _ _) ?_ (by norm_num) (by norm_num)
  simpa using (hasDerivWithinAt_id ((1 : ℝ)/2) (Set.Icc ((1:ℝ)/2) 1)).sub_const (1/2 : ℝ)

-- Inline probe: the positive theorem and this one meet exactly at the seam
-- condition — with the SAME velocity on both sides the splice does have a
-- derivative, so the obstruction is the mismatch and not the `if`.
example : HasDerivWithinAt
    (fun u : ℝ => if u ≤ (1/2 : ℝ) then u else u) (1 : ℝ)
    (Set.Icc (0 : ℝ) 1) (1/2 : ℝ) := by
  convert hasDerivWithinAt_id ((1 : ℝ)/2) (Set.Icc (0:ℝ) 1) using 1
  funext u
  simp

/-- **Shifted FTC witness for the abelian lift.** For a continuous drift, the primitive
    `u ↦ c + ∫ₛᵘ liftField` solves the abelian horizontal-lift ODE `ġ = liftField t` at
    every time, within every set. Both the base point `s` and the offset `c` are free, and
    that freedom is precisely what lets a second chart pick up where the first left off:
    `g₂ u = g₁ t* + ∫_{t*}^u liftField₂`. Generalises the `s = 0` witness used inside
    `abelianHorizontalLift_exists`. -/
theorem abelianLift_shiftedFTC_hasDerivWithinAt [CompleteSpace E]
    (D : AbelianTrivConnectionData B E) (hcont : Continuous D.drift)
    (c : E) (s t : ℝ) (S : Set ℝ) :
    HasDerivWithinAt (fun u => c + ∫ x in s..u, D.liftField x) (D.liftField t) S t := by
  have hlf : Continuous D.liftField := D.liftField_continuous hcont
  have h : HasDerivAt (fun u => ∫ x in s..u, D.liftField x) (D.liftField t) t :=
    intervalIntegral.integral_hasDerivAt_right
      (hlf.intervalIntegrable s t) (hlf.stronglyMeasurableAtFilter _ _) hlf.continuousAt
  exact (h.const_add c).hasDerivWithinAt

/-- **Two-chart concatenation of abelian horizontal lifts (gluing form).**

    Let `D₁, D₂` be abelian connection data handed over at a seam time `t* ∈ [0,1]`, and
    let `g₁, g₂` be horizontal lifts of `D₁` on `[0,t*]` and of `D₂` on `[t*,1]` whose
    fibre states agree at the seam. Then the spliced path
    `u ↦ if u ≤ t* then g₁ u else g₂ u` is a horizontal lift on all of `[0,1]` of the
    **concatenated field** `t ↦ if t ≤ t* then liftField₁ t else liftField₂ t`.

    **The seam hypothesis is load-bearing — and that is now a theorem (s855).**
    `hfield : D₁.liftField t* = D₂.liftField t*` cannot be dropped or weakened: without it
    the spliced path has a genuine corner at `t*`, where the two-sided within-`[0,1]`
    derivative does not exist for *any* value, so no restatement recovers the conclusion.
    See `no_hasDerivWithinAt_of_seam_velocity_mismatch`. At this abelian, `g`-independent
    grade the field mismatch IS the velocity mismatch, so that theorem's hypothesis and
    this premise are the same condition. It is automatic whenever the two data share a
    field (subdivision of a single chart — the Stage-3 case, see the inline probe), and it
    is exactly the abelian condition that the two chart potentials pull back to the same
    drift at the handover time.

    Charter Layer 7. Proof: `hasDerivWithinAt_Icc_glue` at the `g`-independent field
    `fun t _ => if t ≤ t* then liftField₁ t else liftField₂ t`, whose right-window
    hypothesis is discharged by `hfield` exactly at the seam. -/
theorem abelianHorizontalLift_concat
    (D₁ D₂ : AbelianTrivConnectionData B E) {tStar : ℝ}
    (ht0 : 0 ≤ tStar) (ht1 : tStar ≤ 1)
    (hfield : D₁.liftField tStar = D₂.liftField tStar)
    (g₁ g₂ : ℝ → E)
    (hg₁ : ∀ t ∈ Set.Icc (0 : ℝ) tStar,
      HasDerivWithinAt g₁ (D₁.liftField t) (Set.Icc (0 : ℝ) tStar) t)
    (hg₂ : ∀ t ∈ Set.Icc tStar (1 : ℝ),
      HasDerivWithinAt g₂ (D₂.liftField t) (Set.Icc tStar (1 : ℝ)) t)
    (hstate : g₁ tStar = g₂ tStar) :
    ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt (fun u => if u ≤ tStar then g₁ u else g₂ u)
        (if t ≤ tStar then D₁.liftField t else D₂.liftField t) (Set.Icc (0 : ℝ) 1) t := by
  -- Left window: the `if` fires positively, so the concatenated field IS `liftField₁`.
  have h₁ : ∀ t ∈ Set.Icc (0 : ℝ) tStar,
      HasDerivWithinAt g₁ (if t ≤ tStar then D₁.liftField t else D₂.liftField t)
        (Set.Icc (0 : ℝ) tStar) t := by
    intro t ht
    rw [if_pos ht.2]
    exact hg₁ t ht
  -- Right window: the `if` fires negatively away from the seam, and AT the seam it fires
  -- positively — where `hfield` says the two fields deliver the same vector anyway.
  have h₂ : ∀ t ∈ Set.Icc tStar (1 : ℝ),
      HasDerivWithinAt g₂ (if t ≤ tStar then D₁.liftField t else D₂.liftField t)
        (Set.Icc tStar (1 : ℝ)) t := by
    intro t ht
    by_cases hle : t ≤ tStar
    · rw [if_pos hle]
      have hts : t = tStar := le_antisymm hle ht.1
      subst hts
      rw [hfield]
      exact hg₂ t ht
    · rw [if_neg hle]
      exact hg₂ t ht
  intro t ht
  exact hasDerivWithinAt_Icc_glue
    (f := fun s (_ : E) => if s ≤ tStar then D₁.liftField s else D₂.liftField s)
    ht0 ht1 h₁ h₂ hstate t ht

/-- **Two-chart concatenated abelian horizontal lift: unconditional existence.**

    Given two abelian charts `D₁, D₂` with continuous drifts, a seam time `t* ∈ [0,1]`
    at which their lift fields agree, and an initial fibre point `g₀`, there exists a
    single `g : ℝ → E` with:

    1. `g 0 = g₀`                                       (initial condition);
    2. `∀ t ∈ [0,1], HasDerivWithinAt g (if t ≤ t* then liftField₁ t else liftField₂ t) [0,1] t`
                                                        (`g` solves the concatenated ODE
       across both charts, on the whole interval);
    3. `∀ t ∈ [0,1], ∀ v, HasDerivWithinAt g v [0,1] t → ω_{chart at t}(γ'(t), v) = 0`
                                                        (**genuine horizontality**, on
       whichever chart owns `t`: the actual velocity `v` is pinned by derivative-uniqueness
       on `[0,1]` via `uniqueDiffOn_Icc_zero_one`, then annihilated by that chart's
       connection form — NOT the definitional `connFormApply_liftField` tautology);
    4. `g 1 = g₀ + hol₁(0,t*) + hol₂(t*,1)`             (**the concatenated Wilson line**:
       the endpoint is the initial point displaced by the first chart's holonomy up to the
       seam, then the second chart's holonomy from the seam onward).

    **Unconditional**: no Picard-Lindelöf, no Lipschitz hypothesis, no smallness clause —
    the witness is the pair of FTC primitives `g₁ u = g₀ + ∫₀ᵘ liftField₁` and
    `g₂ u = g₁ t* + ∫_{t*}^u liftField₂` (the shifted FTC witness), spliced by
    `abelianHorizontalLift_concat`. Conjunct 4 identifies the splice with the composite
    Wilson line, so the holonomy layer above (`holonomy_add_adjacent`,
    `transitionHolonomy_cocycle`) extends verbatim across the handover.

    **Honest scope.** Two *time* windows, one base path, one Banach chart pair. No base-chart
    overlap gluing, no bundle, and no closure of `horizontalLift_exists_unconditional`
    (`Connection.lean`), which remains an open marker over a different, non-smooth type.
    Charter Layer 7.

    REFERENCE: Kobayashi & Nomizu, Vol. I, §II.3-4; Nakahara §10.5 (`U(1)` Wilson line). -/
theorem abelianHorizontalLift_concat_exists [CompleteSpace E]
    (D₁ D₂ : AbelianTrivConnectionData B E)
    (hcont₁ : Continuous D₁.drift) (hcont₂ : Continuous D₂.drift)
    {tStar : ℝ} (ht0 : 0 ≤ tStar) (ht1 : tStar ≤ 1)
    (hfield : D₁.liftField tStar = D₂.liftField tStar) (g₀ : E) :
    ∃ g : ℝ → E,
      g 0 = g₀ ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1,
        HasDerivWithinAt g (if t ≤ tStar then D₁.liftField t else D₂.liftField t)
          (Set.Icc (0 : ℝ) 1) t) ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1, ∀ v : E,
        HasDerivWithinAt g v (Set.Icc (0 : ℝ) 1) t →
          (if t ≤ tStar then D₁.connFormApply (D₁.basePath t) (D₁.baseVel t) v
            else D₂.connFormApply (D₂.basePath t) (D₂.baseVel t) v) = 0) ∧
      g 1 = g₀ + D₁.holonomy 0 tStar + D₂.holonomy tStar 1 := by
  -- Chart-1 primitive from `g₀`; chart-2 primitive restarted at the chart-1 seam value.
  have hG₁ : ∀ (t : ℝ) (S : Set ℝ),
      HasDerivWithinAt (fun u => g₀ + ∫ x in (0 : ℝ)..u, D₁.liftField x)
        (D₁.liftField t) S t :=
    fun t S => abelianLift_shiftedFTC_hasDerivWithinAt D₁ hcont₁ g₀ 0 t S
  have hG₂ : ∀ (t : ℝ) (S : Set ℝ),
      HasDerivWithinAt (fun u =>
          (g₀ + ∫ x in (0 : ℝ)..tStar, D₁.liftField x) + ∫ x in tStar..u, D₂.liftField x)
        (D₂.liftField t) S t :=
    fun t S => abelianLift_shiftedFTC_hasDerivWithinAt D₂ hcont₂
      (g₀ + ∫ x in (0 : ℝ)..tStar, D₁.liftField x) tStar t S
  -- The seam states agree: the chart-2 primitive starts at the chart-1 seam value.
  have hstate : g₀ + ∫ x in (0 : ℝ)..tStar, D₁.liftField x
      = (g₀ + ∫ x in (0 : ℝ)..tStar, D₁.liftField x)
        + ∫ x in tStar..tStar, D₂.liftField x := by
    simp
  have hglue := abelianHorizontalLift_concat D₁ D₂ ht0 ht1 hfield _ _
    (fun t _ => hG₁ t _) (fun t _ => hG₂ t _) hstate
  refine ⟨_, ?_, hglue, ?_, ?_⟩
  · -- initial condition: `0 ≤ t*` selects chart 1, and `∫₀⁰ = 0`
    simp [ht0]
  · -- genuine horizontality on whichever chart owns `t`
    intro t ht v hv
    have huniq : UniqueDiffWithinAt ℝ (Set.Icc (0 : ℝ) 1) t :=
      uniqueDiffOn_Icc_zero_one t ht
    have hv_eq : v = (if t ≤ tStar then D₁.liftField t else D₂.liftField t) :=
      (hv.derivWithin huniq).symm.trans ((hglue t ht).derivWithin huniq)
    by_cases hle : t ≤ tStar
    · rw [if_pos hle] at hv_eq ⊢
      rw [hv_eq]
      exact D₁.connFormApply_liftField t
    · rw [if_neg hle] at hv_eq ⊢
      rw [hv_eq]
      exact D₂.connFormApply_liftField t
  · -- the concatenated Wilson line
    by_cases h1 : (1 : ℝ) ≤ tStar
    · have hts : tStar = 1 := le_antisymm ht1 h1
      subst hts
      simp [AbelianTrivConnectionData.holonomy]
    · simp only [if_neg h1, AbelianTrivConnectionData.holonomy]

/-! ## Stage 3: subdivision — from finitely many windows to the whole interval

Stage 1 glued **two** windows. The smallness clause
(`IsPicardLindelof.mul_max_le`, `L · max (tmax − t₀) (t₀ − tmin) ≤ a − r`) is not
defeated by two windows but by *finitely many*, so the brick this section adds is the
**induction**: per-window solvability, from an arbitrary starting state, yields a
solution on the whole of `[0, T N]`.

Two design points, both forced by the consumer rather than by taste.

**The glue needed a general right endpoint.** `hasDerivWithinAt_Icc_glue` splices
`[0,t*]` to `[t*,1]`, with the `1` hardcoded. The induction splices `[0, T n]` to
`[T n, T (n+1)]`, so the endpoint must be a variable. `hasDerivWithinAt_Icc_glue_gen`
below is that statement; the Stage-1 name is retained verbatim as a one-line corollary,
so its existing consumer (`abelianHorizontalLift_concat`) is untouched.

**The lift is carried as a TOTAL function with junk off-window**, not as a function on
`↥(Set.Icc 0 (T n))`. This was the open question left by Stage 2, and the answer comes
from the glue: `hasDerivWithinAt_Icc_glue_gen` consumes and produces total functions, so
a dependent carrier would force a coercion at every induction step and buy nothing. The
`if u ≤ T n then g u else h u` splice is literally the induction's accumulator.

**What the base case actually says.** At `N = 0` the window `Set.Icc 0 (T 0)` collapses
to the singleton `{0}`, where *every* vector is a derivative — the same filter-`⊥`
vacuity that powers the off-window pieces of the glue, in its accumulation-point form
(`hasDerivWithinAt_singleton_any`). The base case is therefore honest but empty: it
asserts a lot and says nothing, and all the content lives in the successor step.

The per-window hypothesis `hstep` quantifies over **every** starting state `x`, because
window `n+1` starts wherever window `n` happened to end, which is not known in advance.
That is exactly the shape Picard-Lindelöf delivers on a short window, which is what the
next section discharges.

Charter Layer 7. REFERENCE: Hartman, *Ordinary Differential Equations*, §II.3
(continuation of solutions); Kobayashi & Nomizu, Vol. I, Theorem II.3.1. -/

/-- **Any vector is a derivative within a singleton.** `x` is not an accumulation point
    of `{x}`, so the little-o condition defining the derivative is imposed along the
    trivial filter and holds for every candidate value. The accumulation-point sibling of
    `hasDerivWithinAt_Icc_vacuous_of_gt` / `_of_lt`: those escape via a point off the
    window's closure, this one via a window with empty interior. Mathlib's
    `hasFDerivWithinAt_singleton` fixes the derivative at `0`; the induction's base case
    needs the value `f 0 (g 0)`, so the arbitrary-value form is stated here. -/
theorem hasDerivWithinAt_singleton_any (g : ℝ → E) (v : E) (x : ℝ) :
    HasDerivWithinAt g v {x} x := by
  apply HasFDerivWithinAt.of_not_accPt
  rw [accPt_iff_clusterPt, Filter.inf_principal]
  simp [ClusterPt]

/-- **Subdivision induction: finitely many windows compose into one solution.**

    Let `T : ℕ → ℝ` be a monotone subdivision starting at `T 0 = 0`. If the field `f` is
    solvable on each window `[T n, T (n+1)]` **from an arbitrary initial state**, then for
    every `N` there is a single `g : ℝ → E` with `g 0 = g₀` solving `ġ = f t g` on all of
    `[0, T N]`.

    This is the theorem that turns Picard-Lindelöf's smallness clause from an obstruction
    into a bookkeeping cost: the clause constrains how long one window may be, and this
    induction says the window length is all it constrains.

    The quantification over the starting state in `hstep` is load-bearing — window `n+1`
    begins at whatever value the accumulated solution reached at `T n`, which no
    hypothesis fixes in advance.

    Proof: induction on `N`. The base case is the singleton window `{0}`, where every
    vector is a derivative (`hasDerivWithinAt_singleton_any`). The successor step feeds
    the accumulated solution's terminal value into `hstep` and splices with
    `hasDerivWithinAt_Icc_glue_gen`. Charter Layer 7. -/
theorem exists_hasDerivWithinAt_Icc_of_windows_gen
    {f : ℝ → E → E} {T : ℕ → ℝ} {a : ℝ} (hTmono : Monotone T) (hT0 : T 0 = a) (g₀ : E)
    (hstep : ∀ (n : ℕ) (x : E), ∃ g : ℝ → E, g (T n) = x ∧
      ∀ t ∈ Set.Icc (T n) (T (n + 1)),
        HasDerivWithinAt g (f t (g t)) (Set.Icc (T n) (T (n + 1))) t) :
    ∀ N : ℕ, ∃ g : ℝ → E, g a = g₀ ∧
      ∀ t ∈ Set.Icc a (T N),
        HasDerivWithinAt g (f t (g t)) (Set.Icc a (T N)) t := by
  intro N
  induction N with
  | zero =>
      -- The window is `[a, T 0] = [a,a] = {a}`: honest, and empty of content.
      refine ⟨fun _ => g₀, rfl, ?_⟩
      intro t ht
      rw [hT0, Set.Icc_self, Set.mem_singleton_iff] at ht
      subst ht
      rw [hT0, Set.Icc_self]
      exact hasDerivWithinAt_singleton_any _ _ _
  | succ n ih =>
      obtain ⟨g, hg0, hgd⟩ := ih
      -- The next window starts where the accumulated solution ended.
      obtain ⟨h, hh0, hhd⟩ := hstep n (g (T n))
      have h0Tn : a ≤ T n := by rw [← hT0]; exact hTmono (Nat.zero_le n)
      have hTnn : T n ≤ T (n + 1) := hTmono (Nat.le_succ n)
      refine ⟨fun u => if u ≤ T n then g u else h u, ?_, ?_⟩
      · simpa [if_pos h0Tn] using hg0
      · exact hasDerivWithinAt_Icc_glue_gen h0Tn hTnn hgd hhd hh0.symm

/-- **Subdivision induction anchored at `0`.** The `a = 0` case of
    `exists_hasDerivWithinAt_Icc_of_windows_gen`, retained under its Stage-3 name and
    signature; the proof now delegates rather than duplicating. -/
theorem exists_hasDerivWithinAt_Icc_of_windows
    {f : ℝ → E → E} {T : ℕ → ℝ} (hTmono : Monotone T) (hT0 : T 0 = 0) (g₀ : E)
    (hstep : ∀ (n : ℕ) (x : E), ∃ g : ℝ → E, g (T n) = x ∧
      ∀ t ∈ Set.Icc (T n) (T (n + 1)),
        HasDerivWithinAt g (f t (g t)) (Set.Icc (T n) (T (n + 1))) t) :
    ∀ N : ℕ, ∃ g : ℝ → E, g 0 = g₀ ∧
      ∀ t ∈ Set.Icc (0 : ℝ) (T N),
        HasDerivWithinAt g (f t (g t)) (Set.Icc (0 : ℝ) (T N)) t :=
  exists_hasDerivWithinAt_Icc_of_windows_gen hTmono hT0 g₀ hstep

/-- **Subdivision induction, specialised to the unit interval.** A monotone subdivision
    with `T 0 = 0` that *reaches* `1` at some index `N` carries per-window solvability all
    the way to a solution on `[0,1]` — the interval the horizontal-lift problem is posed
    on. Immediate from `exists_hasDerivWithinAt_Icc_of_windows` at `N`. Charter Layer 7. -/
theorem exists_hasDerivWithinAt_Icc_zero_one_of_windows
    {f : ℝ → E → E} {T : ℕ → ℝ} {N : ℕ}
    (hTmono : Monotone T) (hT0 : T 0 = 0) (hTN : T N = 1) (g₀ : E)
    (hstep : ∀ (n : ℕ) (x : E), ∃ g : ℝ → E, g (T n) = x ∧
      ∀ t ∈ Set.Icc (T n) (T (n + 1)),
        HasDerivWithinAt g (f t (g t)) (Set.Icc (T n) (T (n + 1))) t) :
    ∃ g : ℝ → E, g 0 = g₀ ∧
      ∀ t ∈ Set.Icc (0 : ℝ) 1,
        HasDerivWithinAt g (f t (g t)) (Set.Icc (0 : ℝ) 1) t := by
  have h := exists_hasDerivWithinAt_Icc_of_windows hTmono hT0 g₀ hstep N
  rwa [hTN] at h

/-! ### The smallness clause, discharged for a linear field

The horizontal-lift field of a gauge connection is `f t x = −(A t) x` with `A t` a
*continuous linear* map — the case the charter cares about. For such a field the
Picard-Lindelöf premise is not an assumption to be carried but an arithmetic fact about
the window, and this is where the `mul_max_le` obstruction is actually paid off.

The obstruction, stated honestly: with `‖A t‖ ≤ M`, the field's sup-norm over
`closedBall x₀ a` is `L = M(‖x₀‖ + a)`, so the clause `L · w ≤ a` reads

  `M(‖x₀‖ + a)·w ≤ a`.

`L` grows with the ball radius `a`, so enlarging the ball does *not* by itself buy room —
which is exactly why the clause looks unbeatable on `[0,1]`. But the growth is affine
with slope `M·w`, so once `M·w < 1` the inequality becomes satisfiable, and a large
enough `a` closes it. Here the choice is made concrete: demand `M·w ≤ 1/2` and take
`a = 2M‖x₀‖w + 1`, whence `L·w ≤ a − 1/2 ≤ a`.

Two consequences worth naming. First, the window length is the *only* thing constrained:
nothing above mentions `[0,1]`. Second, the bound `a` depends on `‖x₀‖`, so each window
needs its own ball — which is precisely why the induction's `hstep` quantifies over the
starting state. -/

/-- **Picard-Lindelöf for a linear field on a short window.**

    For `f t x = −(A t) x` with `‖A t‖ ≤ M` on `[tmin, tmax]`, continuous in `t`, and a
    window short enough that `M · (tmax − tmin) ≤ 1/2`, the Picard-Lindelöf hypothesis
    holds — with a ball radius and sup-norm bound produced by the proof rather than
    supplied by the caller.

    The Lipschitz constant is `M` (a linear map is `‖A t‖`-Lipschitz), the sup-norm bound
    over `closedBall x₀ a` is `L = M(‖x₀‖ + a)`, and the smallness clause closes at
    `a = 2M‖x₀‖(tmax − tmin) + 1`. Charter Layer 7. -/
theorem exists_isPicardLindelof_of_linear
    {A : ℝ → (E →L[ℝ] E)} {tmin tmax : ℝ} (t₀ : Set.Icc tmin tmax) (x₀ : E) (M : ℝ≥0)
    (hA : ∀ t ∈ Set.Icc tmin tmax, ‖A t‖ ≤ (M : ℝ))
    (hcont : ∀ x : E, ContinuousOn (fun t => -(A t x)) (Set.Icc tmin tmax))
    (hsmall : (M : ℝ) * (tmax - tmin) ≤ 1 / 2) :
    ∃ a L : ℝ≥0, IsPicardLindelof (fun t x => -(A t x)) t₀ x₀ a 0 L M := by
  obtain ⟨htmin, htmax⟩ := t₀.2
  have hM0 : (0 : ℝ) ≤ (M : ℝ) := M.coe_nonneg
  have hw0 : (0 : ℝ) ≤ tmax - tmin := by linarith
  have hc0 : (0 : ℝ) ≤ ‖x₀‖ := norm_nonneg _
  -- the ball radius that closes the clause, and the sup-norm bound it forces
  set av : ℝ := 2 * (M : ℝ) * ‖x₀‖ * (tmax - tmin) + 1 with hav
  have hav0 : (0 : ℝ) ≤ av := by positivity
  set Lv : ℝ := (M : ℝ) * (‖x₀‖ + av) with hLv
  have hLv0 : (0 : ℝ) ≤ Lv := by positivity
  refine ⟨⟨av, hav0⟩, ⟨Lv, hLv0⟩, ?_, ?_, ?_, ?_⟩
  · -- Lipschitz: a linear map is `‖A t‖`-Lipschitz, and `‖A t‖ ≤ M`.
    intro t ht
    refine LipschitzOnWith.of_dist_le_mul fun x _ y _ => ?_
    have hlin : ‖(A t) x - (A t) y‖ ≤ ‖A t‖ * ‖x - y‖ := by
      rw [← map_sub]; exact (A t).le_opNorm _
    have hd : dist (-(A t x)) (-(A t y)) = ‖(A t) x - (A t) y‖ := by
      rw [dist_neg_neg, dist_eq_norm]
    rw [hd, dist_eq_norm]
    exact le_trans hlin (mul_le_mul_of_nonneg_right (hA t ht) (norm_nonneg _))
  · -- continuity in time, on the ball
    intro x _
    exact hcont x
  · -- sup-norm bound: `‖A t x‖ ≤ M‖x‖ ≤ M(‖x₀‖ + a)` on the ball
    intro t ht x hx
    have hxb : ‖x‖ ≤ ‖x₀‖ + av := by
      have hd : dist x x₀ ≤ av := hx
      have h1 : ‖x - x₀‖ ≤ av := by rwa [dist_eq_norm] at hd
      have h2 : ‖x‖ - ‖x₀‖ ≤ ‖x - x₀‖ := norm_sub_norm_le x x₀
      linarith
    calc ‖-(A t) x‖ = ‖(A t) x‖ := norm_neg _
      _ ≤ ‖A t‖ * ‖x‖ := (A t).le_opNorm _
      _ ≤ (M : ℝ) * (‖x₀‖ + av) := by
          apply mul_le_mul (hA t ht) hxb (norm_nonneg _) hM0
  · -- the smallness clause: `L·w ≤ a − 1/2 ≤ a`
    have hmax : max (tmax - (t₀ : ℝ)) ((t₀ : ℝ) - tmin) ≤ tmax - tmin := by
      apply max_le <;> linarith
    have hmax0 : (0 : ℝ) ≤ max (tmax - (t₀ : ℝ)) ((t₀ : ℝ) - tmin) :=
      le_trans (by linarith) (le_max_left _ _)
    have key : Lv * (tmax - tmin) ≤ av := by
      have hMa : (M : ℝ) * (tmax - tmin) * av ≤ av / 2 := by nlinarith
      have hMc : (M : ℝ) * ‖x₀‖ * (tmax - tmin) = (av - 1) / 2 := by rw [hav]; ring
      rw [hLv]; nlinarith
    show (⟨Lv, hLv0⟩ : ℝ≥0) * max (tmax - (t₀ : ℝ)) ((t₀ : ℝ) - tmin)
        ≤ ((⟨av, hav0⟩ : ℝ≥0) : ℝ) - ((0 : ℝ≥0) : ℝ)
    simp only [NNReal.coe_mk, NNReal.coe_zero, sub_zero]
    calc Lv * max (tmax - (t₀ : ℝ)) ((t₀ : ℝ) - tmin)
        ≤ Lv * (tmax - tmin) := mul_le_mul_of_nonneg_left hmax hLv0
      _ ≤ av := key

/-- **Chart-local horizontal lift on ALL of `[0,1]`, for a linear field — unconditional.**

    The Stage-3 payload. For a gauge field `A` bounded by `M` and continuous in time on
    `[0,1]`, the horizontal-lift ODE `ġ = −(A t) g` has a solution on the **whole** unit
    interval, from any initial fibre point. No `IsPicardLindelof` premise is hypothesized:
    contrast `horizontalLift_chartLocal_of_picardLindelof`, whose name carries
    `_of_picardLindelof` precisely because it assumes what this theorem proves.

    **How the smallness clause is paid.** Mathlib's Picard-Lindelöf cannot be applied to
    `[0,1]` directly — `mul_max_le` would force an operator bound below `1` over the whole
    interval. Instead the interval is cut into `N = ⌈2M⌉ + 1` windows, each short enough
    that `M · (window) ≤ 1/2`, which is exactly the hypothesis
    `exists_isPicardLindelof_of_linear` needs; the windows are then reassembled by
    `exists_hasDerivWithinAt_Icc_zero_one_of_windows`. The bound `M` is a *hypothesis*, not
    a constraint discovered by the proof: any bounded linear field works, however large.

    **The subdivision is capped at `1`** (`T n = min (n/N) 1`) rather than running off the
    end. The induction demands a window for every `n : ℕ`, and past `n = N` those windows
    are the degenerate `[1,1]`; the capped subdivision keeps them inside `[0,1]`, where the
    hypotheses on `A` hold, and Picard-Lindelöf handles a degenerate window without a case
    split (`M · 0 ≤ 1/2`). Charter Layer 7. -/
theorem exists_horizontalLift_Icc_zero_one_of_linear [CompleteSpace E]
    {A : ℝ → (E →L[ℝ] E)} (M : ℝ≥0)
    (hA : ∀ t ∈ Set.Icc (0 : ℝ) 1, ‖A t‖ ≤ (M : ℝ))
    (hcont : ∀ x : E, ContinuousOn (fun t => -(A t x)) (Set.Icc (0 : ℝ) 1))
    (g₀ : E) :
    ∃ g : ℝ → E, g 0 = g₀ ∧
      ∀ t ∈ Set.Icc (0 : ℝ) 1,
        HasDerivWithinAt g (-(A t (g t))) (Set.Icc (0 : ℝ) 1) t := by
  have hM0 : (0 : ℝ) ≤ (M : ℝ) := M.coe_nonneg
  -- Enough windows that each is short enough for one Picard-Lindelöf application.
  set N : ℕ := ⌈2 * (M : ℝ)⌉₊ + 1 with hNdef
  have hN0 : 0 < N := Nat.succ_pos _
  have hNR : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN0
  have h2M : 2 * (M : ℝ) ≤ (N : ℝ) := by
    have hceil := Nat.le_ceil (2 * (M : ℝ))
    have : ((⌈2 * (M : ℝ)⌉₊ : ℕ) : ℝ) + 1 = (N : ℝ) := by rw [hNdef]; push_cast; ring
    linarith
  -- The subdivision, capped at 1 so that every window stays inside `[0,1]`.
  set T : ℕ → ℝ := fun n => min ((n : ℝ) / (N : ℝ)) 1 with hTdef
  have hT0 : T 0 = 0 := by simp [hTdef]
  have hTN : T N = 1 := by
    simp only [hTdef]
    rw [div_self (ne_of_gt hNR), min_self]
  have hTmono : Monotone T := by
    intro p q hpq
    have hpq' : (p : ℝ) ≤ (q : ℝ) := Nat.cast_le.mpr hpq
    simp only [hTdef]
    exact min_le_min (by gcongr) le_rfl
  have hTnonneg : ∀ n, (0 : ℝ) ≤ T n := fun n => le_min (by positivity) (by norm_num)
  have hTle1 : ∀ n, T n ≤ 1 := fun n => min_le_right _ _
  have hwidth : ∀ n : ℕ, T (n + 1) - T n ≤ 1 / (N : ℝ) := by
    intro n
    have hpos : (0 : ℝ) < 1 / (N : ℝ) := by positivity
    have hsucc : (((n + 1 : ℕ) : ℝ)) / (N : ℝ) = (n : ℝ) / (N : ℝ) + 1 / (N : ℝ) := by
      push_cast; ring
    simp only [hTdef, hsucc, min_def]
    split_ifs <;> linarith
  -- Every window is short enough, so Picard-Lindelöf applies on it.
  refine exists_hasDerivWithinAt_Icc_zero_one_of_windows (f := fun t x => -(A t x))
    hTmono hT0 hTN g₀ ?_
  intro n x
  have hsub : Set.Icc (T n) (T (n + 1)) ⊆ Set.Icc (0 : ℝ) 1 :=
    Set.Icc_subset_Icc (hTnonneg n) (hTle1 (n + 1))
  have hsmall : (M : ℝ) * (T (n + 1) - T n) ≤ 1 / 2 := by
    have h1 : (M : ℝ) * (T (n + 1) - T n) ≤ (M : ℝ) * (1 / (N : ℝ)) :=
      mul_le_mul_of_nonneg_left (hwidth n) hM0
    have h2 : (M : ℝ) * (1 / (N : ℝ)) ≤ 1 / 2 := by
      have hu : (0 : ℝ) ≤ 1 / (N : ℝ) := by positivity
      have hNu : (N : ℝ) * (1 / (N : ℝ)) = 1 := by field_simp
      have hmul := mul_le_mul_of_nonneg_right h2M hu
      rw [hNu] at hmul
      linarith
    linarith
  obtain ⟨a, L, hPL⟩ := exists_isPicardLindelof_of_linear
    (A := A) (⟨T n, ⟨le_rfl, hTmono (Nat.le_succ n)⟩⟩) x M
    (fun t ht => hA t (hsub ht))
    (fun y => (hcont y).mono hsub)
    hsmall
  exact hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀

/-- **Subdivision induction reaching an arbitrary right endpoint.** Instantiating
    `exists_hasDerivWithinAt_Icc_of_windows_gen` at an index where the subdivision has
    reached `b`. This is the `[a,b]` sibling of
    `exists_hasDerivWithinAt_Icc_zero_one_of_windows`. Charter Layer 7. -/
theorem exists_hasDerivWithinAt_Icc_ab_of_windows
    {f : ℝ → E → E} {T : ℕ → ℝ} {N : ℕ} {a b : ℝ}
    (hTmono : Monotone T) (hT0 : T 0 = a) (hTN : T N = b) (g₀ : E)
    (hstep : ∀ (n : ℕ) (x : E), ∃ g : ℝ → E, g (T n) = x ∧
      ∀ t ∈ Set.Icc (T n) (T (n + 1)),
        HasDerivWithinAt g (f t (g t)) (Set.Icc (T n) (T (n + 1))) t) :
    ∃ g : ℝ → E, g a = g₀ ∧
      ∀ t ∈ Set.Icc a b, HasDerivWithinAt g (f t (g t)) (Set.Icc a b) t := by
  have h := exists_hasDerivWithinAt_Icc_of_windows_gen hTmono hT0 g₀ hstep N
  rwa [hTN] at h

/-- **Chart-local horizontal lift on an ARBITRARY window `[a,b]` — unconditional.**

    The `[a,b]` generalisation of `exists_horizontalLift_Icc_zero_one_of_linear`, and
    the form Stage 4 actually consumes: a base-cover window handed over by
    `LocallyTrivialPrincipalBundle.exists_subdivision_along_path` is *not* `[0,1]`, and
    the lift on it must start from wherever the previous window's transported endpoint
    landed — so both the window and the initial value have to be free.

    The proof is the `[0,1]` proof with the interval length restored to the arithmetic:
    the window count becomes `N = ⌈2M(b−a)⌉₊ + 1` and the subdivision
    `T n = min (a + n(b−a)/N) b`, so that each window again satisfies `M·w ≤ 1/2`, the
    hypothesis `exists_isPicardLindelof_of_linear` needs. That lemma required no change
    at all — it was already stated over an arbitrary `[tmin, tmax]`.

    One genuinely new hypothesis appears: `hab : a ≤ b`. At `[0,1]` it was discharged
    silently by `norm_num`; here it is load-bearing twice over (it gives `0 ≤ b − a` for
    the positivity side-conditions, and `T 0 = a` needs `min (a + 0) b = a`).
    Charter Layer 7. -/
theorem exists_horizontalLift_Icc_of_linear [CompleteSpace E]
    {A : ℝ → (E →L[ℝ] E)} {a b : ℝ} (hab : a ≤ b) (M : ℝ≥0)
    (hA : ∀ t ∈ Set.Icc a b, ‖A t‖ ≤ (M : ℝ))
    (hcont : ∀ x : E, ContinuousOn (fun t => -(A t x)) (Set.Icc a b))
    (g₀ : E) :
    ∃ g : ℝ → E, g a = g₀ ∧
      ∀ t ∈ Set.Icc a b, HasDerivWithinAt g (-(A t (g t))) (Set.Icc a b) t := by
  have hM0 : (0 : ℝ) ≤ (M : ℝ) := M.coe_nonneg
  have hba0 : (0 : ℝ) ≤ b - a := by linarith
  set N : ℕ := ⌈2 * (M : ℝ) * (b - a)⌉₊ + 1 with hNdef
  have hN0 : 0 < N := Nat.succ_pos _
  have hNR : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN0
  have h2M : 2 * (M : ℝ) * (b - a) ≤ (N : ℝ) := by
    have hceil := Nat.le_ceil (2 * (M : ℝ) * (b - a))
    have hc : ((⌈2 * (M : ℝ) * (b - a)⌉₊ : ℕ) : ℝ) + 1 = (N : ℝ) := by
      rw [hNdef]; push_cast; ring
    linarith
  set T : ℕ → ℝ := fun n => min (a + (n : ℝ) * (b - a) / (N : ℝ)) b with hTdef
  have hT0 : T 0 = a := by simp [hTdef, hab]
  have hTN : T N = b := by
    have hc : ((N : ℕ) : ℝ) * (b - a) / (N : ℝ) = b - a := by field_simp
    simp only [hTdef]
    rw [hc]
    exact min_eq_right (by linarith)
  have hTmono : Monotone T := by
    intro p q hpq
    have hpq' : (p : ℝ) ≤ (q : ℝ) := Nat.cast_le.mpr hpq
    simp only [hTdef]
    refine min_le_min ?_ le_rfl
    have hstep : (p : ℝ) * (b - a) / (N : ℝ) ≤ (q : ℝ) * (b - a) / (N : ℝ) := by gcongr
    linarith
  have hTge : ∀ n, a ≤ T n := fun n => by rw [← hT0]; exact hTmono (Nat.zero_le n)
  have hTle : ∀ n, T n ≤ b := fun n => min_le_right _ _
  have hwidth : ∀ n : ℕ, T (n + 1) - T n ≤ (b - a) / (N : ℝ) := by
    intro n
    have hpos : (0 : ℝ) ≤ (b - a) / (N : ℝ) := by positivity
    have hsucc : a + (((n + 1 : ℕ) : ℝ)) * (b - a) / (N : ℝ)
        = (a + (n : ℝ) * (b - a) / (N : ℝ)) + (b - a) / (N : ℝ) := by push_cast; ring
    simp only [hTdef, hsucc, min_def]
    split_ifs <;> linarith
  refine exists_hasDerivWithinAt_Icc_ab_of_windows (f := fun t x => -(A t x))
    (N := N) hTmono hT0 hTN g₀ ?_
  intro n x
  have hsub : Set.Icc (T n) (T (n + 1)) ⊆ Set.Icc a b :=
    Set.Icc_subset_Icc (hTge n) (hTle (n + 1))
  have hsmall : (M : ℝ) * (T (n + 1) - T n) ≤ 1 / 2 := by
    have h1 : (M : ℝ) * (T (n + 1) - T n) ≤ (M : ℝ) * ((b - a) / (N : ℝ)) :=
      mul_le_mul_of_nonneg_left (hwidth n) hM0
    have h2 : (M : ℝ) * ((b - a) / (N : ℝ)) ≤ 1 / 2 := by
      rw [mul_div_assoc'] at *
      rw [div_le_iff₀ hNR]
      linarith
    linarith
  obtain ⟨aa, L, hPL⟩ := exists_isPicardLindelof_of_linear
    (A := A) (⟨T n, ⟨le_rfl, hTmono (Nat.le_succ n)⟩⟩) x M
    (fun t ht => hA t (hsub ht))
    (fun y => (hcont y).mono hsub)
    hsmall
  exact hPL.exists_eq_forall_mem_Icc_hasDerivWithinAt₀

/-! ## Uniqueness at the general-linear grade (session 850)

`abelianHorizontalLift_unique` (s671) closed uniqueness for the g-independent field by the
FTC, and its docstring named the Gronwall route as "what will generalise to the non-abelian
linear field". This section is that generalisation. The mechanism is the one Mathlib
already packages as `ODE_solution_unique_of_mem_Icc_right`: a field that is uniformly
Lipschitz in the state on `[a,b)` admits at most one right-differentiable trajectory per
initial value. For `f t x = −(A t) x` the Lipschitz constant is `‖A t‖` (a continuous
linear map is `‖·‖₊`-Lipschitz), so a uniform operator bound `‖A t‖ ≤ M` is the only
hypothesis beyond the two solutions themselves.

The statement is shaped to compose with `exists_horizontalLift_Icc_of_linear`: both
solutions are given as within-`[a,b]` derivatives at every point of `[a,b]` (the form the
existence theorem produces), and the two conversions the Gronwall lemma needs —
continuity on `[a,b]` and right-derivatives on `[a,b)` — are derived, not assumed
(`HasDerivWithinAt.continuousOn`; `Icc_mem_nhdsGE_of_mem` +
`HasDerivWithinAt.mono_of_mem_nhdsWithin`).

Read against the topological marker `horizontalLift_unique` (`Connection.lean`), this is
Kobayashi–Nomizu I, Prop. II.3.2 at the chart-local Banach grade: the "same ODE theory"
that marker's docstring appeals to, executed. It does NOT close the marker — that
statement lives over a bare `TopologicalSpace` total space with a `Classical.choose`
velocity (see the module header) — but it is the honest decomposition step: what remains
between here and the bundle-grade twin is the type gap, not the ODE mathematics. -/

/-- **Uniqueness of the chart-local horizontal lift for a linear field, by Gronwall.**

    For `A : ℝ → (E →L[ℝ] E)` with `‖A t‖ ≤ M` on `[a,b)`, any two solutions of
    `ġ = −(A t) g` on `[a,b]` (within-`[a,b]` derivatives at every point of `[a,b]`) that
    agree at `t = a` agree on all of `[a,b]`. Mechanism: `ODE_solution_unique_of_mem_Icc_right`
    (Gronwall) with the state-Lipschitz constant `‖A t‖₊ ≤ M` supplied by
    `ContinuousLinearMap.lipschitz`; continuity on `[a,b]` and right-derivatives on `[a,b)`
    are derived from the within-`[a,b]` derivatives. Charter Layer 7. Pure kernel.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.2; Hartman, *Ordinary
    Differential Equations*, Ch. III (Gronwall). -/
theorem horizontalLift_Icc_unique_of_linear
    {A : ℝ → (E →L[ℝ] E)} {a b : ℝ} (M : ℝ≥0)
    (hA : ∀ t ∈ Set.Ico a b, ‖A t‖ ≤ (M : ℝ))
    {g₁ g₂ : ℝ → E}
    (hg₁ : ∀ t ∈ Set.Icc a b, HasDerivWithinAt g₁ (-(A t (g₁ t))) (Set.Icc a b) t)
    (hg₂ : ∀ t ∈ Set.Icc a b, HasDerivWithinAt g₂ (-(A t (g₂ t))) (Set.Icc a b) t)
    (h0 : g₁ a = g₂ a) :
    Set.EqOn g₁ g₂ (Set.Icc a b) := by
  have hcont₁ : ContinuousOn g₁ (Set.Icc a b) := HasDerivWithinAt.continuousOn hg₁
  have hcont₂ : ContinuousOn g₂ (Set.Icc a b) := HasDerivWithinAt.continuousOn hg₂
  -- within-`[a,b]` derivatives at points of `[a,b)` are right-derivatives (`Icc a b ∈ 𝓝[≥] t`)
  have hright : ∀ (g : ℝ → E),
      (∀ t ∈ Set.Icc a b, HasDerivWithinAt g (-(A t (g t))) (Set.Icc a b) t) →
      ∀ t ∈ Set.Ico a b, HasDerivWithinAt g (-(A t (g t))) (Set.Ici t) t := by
    intro g hg t ht
    exact (hg t (Set.Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin
      (Icc_mem_nhdsGE_of_mem ht)
  refine ODE_solution_unique_of_mem_Icc_right
    (v := fun t x => -(A t x)) (s := fun _ => Set.univ) (K := M)
    (fun t ht => ?_) hcont₁ (hright g₁ hg₁) (fun t _ => Set.mem_univ _)
    hcont₂ (hright g₂ hg₂) (fun t _ => Set.mem_univ _) h0
  -- the state-Lipschitz constant of `x ↦ −(A t) x` is `‖A t‖₊`, weakened to `M`
  have hlip : LipschitzWith ‖A t‖₊ (fun x : E => -(A t x)) := by
    exact (A t).lipschitzWith.neg
  exact (hlip.weaken (by exact_mod_cast hA t ht)).lipschitzOnWith

/-- **Existence AND uniqueness of the chart-local linear horizontal lift on `[a,b]`.**
    Composition of `exists_horizontalLift_Icc_of_linear` (s786–787) with
    `horizontalLift_Icc_unique_of_linear` (s850): for a continuous linear field with a
    uniform operator bound there is a lift from every initial state, and every other lift
    from the same state agrees with it on `[a,b]`. Charter Layer 7. -/
theorem horizontalLift_Icc_existsUnique_of_linear [CompleteSpace E]
    {A : ℝ → (E →L[ℝ] E)} {a b : ℝ} (hab : a ≤ b) (M : ℝ≥0)
    (hA : ∀ t ∈ Set.Icc a b, ‖A t‖ ≤ (M : ℝ))
    (hcont : ∀ x : E, ContinuousOn (fun t => -(A t x)) (Set.Icc a b))
    (g₀ : E) :
    ∃ g : ℝ → E, g a = g₀ ∧
      (∀ t ∈ Set.Icc a b, HasDerivWithinAt g (-(A t (g t))) (Set.Icc a b) t) ∧
      ∀ g' : ℝ → E, g' a = g₀ →
        (∀ t ∈ Set.Icc a b, HasDerivWithinAt g' (-(A t (g' t))) (Set.Icc a b) t) →
        Set.EqOn g' g (Set.Icc a b) := by
  obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear hab M hA hcont g₀
  refine ⟨g, hg0, hgd, fun g' hg'0 hg'd => ?_⟩
  exact horizontalLift_Icc_unique_of_linear M
    (fun t ht => hA t (Set.Ico_subset_Icc_self ht)) hg'd hgd (by rw [hg'0, hg0])

assert_no_sorry horizontalLift_chartLocal_of_picardLindelof
assert_no_sorry flatHorizontalLift_constDrift_exists
assert_no_sorry abelianHorizontalLift_exists
assert_no_sorry abelianHorizontalLift_unique
assert_no_sorry hasDerivWithinAt_Icc_vacuous_of_gt
assert_no_sorry hasDerivWithinAt_Icc_vacuous_of_lt
assert_no_sorry hasDerivWithinAt_Icc_glue
assert_no_sorry no_hasDerivWithinAt_of_seam_velocity_mismatch
assert_no_sorry abelianLift_shiftedFTC_hasDerivWithinAt
assert_no_sorry abelianHorizontalLift_concat
assert_no_sorry abelianHorizontalLift_concat_exists
assert_no_sorry hasDerivWithinAt_singleton_any
assert_no_sorry hasDerivWithinAt_Icc_glue_gen
assert_no_sorry exists_hasDerivWithinAt_Icc_of_windows
assert_no_sorry exists_hasDerivWithinAt_Icc_zero_one_of_windows
assert_no_sorry exists_isPicardLindelof_of_linear
assert_no_sorry exists_horizontalLift_Icc_zero_one_of_linear
assert_no_sorry exists_horizontalLift_Icc_of_linear
assert_no_sorry horizontalLift_Icc_unique_of_linear
assert_no_sorry horizontalLift_Icc_existsUnique_of_linear

/-! ## Inline tests (`#check` / `example`) -/

-- The main theorems typecheck with the intended signatures.
#check @horizontalLift_chartLocal_of_picardLindelof
#check @flatHorizontalLift_constDrift_exists
#check @abelianHorizontalLift_exists
#check @abelianHorizontalLift_unique
#check @hasDerivWithinAt_Icc_glue
#check @abelianHorizontalLift_concat
#check @abelianHorizontalLift_concat_exists

-- Existence + uniqueness compose into existence-AND-uniqueness of the abelian lift on
-- `[0,1]`: for any continuous drift there is a lift, and any other lift with the same
-- initial value agrees with it on `[0,1]`.
example [CompleteSpace E] (D : AbelianTrivConnectionData B E) (hcont : Continuous D.drift)
    (g₀ : E) :
    ∃ g : ℝ → E, g 0 = g₀ ∧
      (∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g (D.liftField t) (Set.Icc (0 : ℝ) 1) t) ∧
      ∀ g' : ℝ → E, g' 0 = g₀ →
        (∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g' (D.liftField t) (Set.Icc (0 : ℝ) 1) t) →
        Set.EqOn g' g (Set.Icc (0 : ℝ) 1) := by
  obtain ⟨g, hg0, hgd, _⟩ := abelianHorizontalLift_exists D hcont g₀
  exact ⟨g, hg0, hgd, fun g' hg'0 hg'd =>
    abelianHorizontalLift_unique D g' g hg'd hgd (by rw [hg'0, hg0])⟩

-- Non-vacuity, NON-degenerate AND non-affine (strictly beyond `constDrift`): the abelian
-- connection with pulled-back drift `a(t) = t` (gauge potential ≡ identity, baseVel = t).
-- The horizontal lift solves `ġ = -t`, i.e. `g(t) = g₀ - t²/2` — genuinely NON-affine,
-- which the constant-drift case cannot produce. The existence theorem applies (the drift
-- `t ↦ (1 : ℝ →L ℝ) t = t` is continuous).
example (g₀ : ℝ) :
    ∃ g : ℝ → ℝ, g 0 = g₀ ∧
      ∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g (-t) (Set.Icc (0 : ℝ) 1) t := by
  obtain ⟨g, hg0, hgderiv, _⟩ := abelianHorizontalLift_exists
    (⟨id, fun t => t, fun _ => (1 : ℝ →L[ℝ] ℝ)⟩ : AbelianTrivConnectionData ℝ ℝ)
    (1 : ℝ →L[ℝ] ℝ).continuous g₀
  refine ⟨g, hg0, fun t ht => ?_⟩
  simpa [AbelianTrivConnectionData.liftField, AbelianTrivConnectionData.drift] using hgderiv t ht

-- Non-vacuity, NON-degenerate: a genuinely moving lift exists (E = ℝ, drift v = 1).
example : ∃ g : ℝ → ℝ, g 0 = (0 : ℝ) ∧
    ∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g (1 : ℝ) (Set.Icc (0 : ℝ) 1) t :=
  flatHorizontalLift_constDrift_exists (0 : ℝ) (1 : ℝ) (by norm_num)

-- Non-vacuity, DEGENERATE (flat, zero gauge potential ⇒ liftField ≡ 0): the
-- Picard-Lindelöf hypothesis of the main theorem is satisfiable, witnessing that the
-- theorem is not vacuously true. Here the lift is constant (g ≡ g₀), an allowed instance.
example (g₀ : ℝ) :
    IsPicardLindelof (TrivConnectionData.liftField
        (⟨fun _ => (0 : ℝ), fun _ => (0 : ℝ), fun _ => 0⟩ : TrivConnectionData ℝ ℝ))
      (⟨(0 : ℝ), by norm_num⟩ : Set.Icc (0 : ℝ) 1) g₀ 1 0 1 0 := by
  have hzero : (TrivConnectionData.liftField
      (⟨fun _ => (0 : ℝ), fun _ => (0 : ℝ), fun _ => 0⟩ : TrivConnectionData ℝ ℝ))
      = fun _ _ => (0 : ℝ) := by
    funext t g; simp [TrivConnectionData.liftField]
  rw [hzero]
  apply IsPicardLindelof.of_time_independent (f := fun _ : ℝ => (0 : ℝ))
  · intro x _; simp
  · exact (LipschitzWith.const (0 : ℝ)).lipschitzOnWith
  · simp

-- GLUE PROBE 1 — the case Stage 3 will consume: **subdivision of a single chart**. When
-- both windows carry the same data `D` the seam hypothesis is `rfl`, so two half-interval
-- solutions agreeing at the seam splice into a solution of `ġ = D.liftField t` on all of
-- `[0,1]`. This is the shared-field corollary, obtained as a *consequence* of the
-- two-chart theorem rather than as a separate statement.
example (D : AbelianTrivConnectionData B E) {tStar : ℝ}
    (ht0 : 0 ≤ tStar) (ht1 : tStar ≤ 1) (g₁ g₂ : ℝ → E)
    (hg₁ : ∀ t ∈ Set.Icc (0 : ℝ) tStar,
      HasDerivWithinAt g₁ (D.liftField t) (Set.Icc (0 : ℝ) tStar) t)
    (hg₂ : ∀ t ∈ Set.Icc tStar (1 : ℝ),
      HasDerivWithinAt g₂ (D.liftField t) (Set.Icc tStar (1 : ℝ)) t)
    (hstate : g₁ tStar = g₂ tStar) :
    ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt (fun u => if u ≤ tStar then g₁ u else g₂ u) (D.liftField t)
        (Set.Icc (0 : ℝ) 1) t := by
  intro t ht
  have h := abelianHorizontalLift_concat D D ht0 ht1 rfl g₁ g₂ hg₁ hg₂ hstate t ht
  by_cases hle : t ≤ tStar
  · rwa [if_pos hle] at h
  · rwa [if_neg hle] at h

-- GLUE PROBE 2 — non-vacuity with **two genuinely different charts**. Over `ℝ`, chart 1
-- pulls back the drift `a₁(t) = t` (lift field `-t`) and chart 2 the drift `a₂(t) = 1 - t`
-- (lift field `t - 1`); the two fields agree at the handover time `t* = 1/2` (both `-1/2`),
-- which is exactly the seam hypothesis. The spliced lift solves a field that is the lift
-- field of NEITHER chart alone — so the concatenation theorem is not a disguised
-- single-chart statement.
example : ∃ g : ℝ → ℝ, g 0 = 0 ∧
    ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt g (if t ≤ (1 : ℝ) / 2 then -t else t - 1) (Set.Icc (0 : ℝ) 1) t := by
  obtain ⟨g, hg0, hgd, -, -⟩ := abelianHorizontalLift_concat_exists (tStar := 1 / 2)
    (⟨id, fun t => t, fun _ => (1 : ℝ →L[ℝ] ℝ)⟩ : AbelianTrivConnectionData ℝ ℝ)
    (⟨id, fun t => 1 - t, fun _ => (1 : ℝ →L[ℝ] ℝ)⟩ : AbelianTrivConnectionData ℝ ℝ)
    (1 : ℝ →L[ℝ] ℝ).continuous
    ((1 : ℝ →L[ℝ] ℝ).continuous.comp (continuous_const.sub continuous_id))
    (by norm_num) (by norm_num)
    (by norm_num [AbelianTrivConnectionData.liftField, AbelianTrivConnectionData.drift])
    (0 : ℝ)
  refine ⟨g, hg0, fun t ht => ?_⟩
  simpa [AbelianTrivConnectionData.liftField, AbelianTrivConnectionData.drift, neg_sub]
    using hgd t ht

-- GLUE PROBE 3 — the `⊥`-filter vacuity is real, not a typo: at a point strictly to the
-- right of the window, `2` is a derivative of the constant function within `[0,1]`.
-- (Within `[0,1]` at an interior point this would be false; off the closure everything
-- holds, which is exactly what makes the gluing bookkeeping legal.)
example : HasDerivWithinAt (fun _ : ℝ => (0 : ℝ)) (2 : ℝ) (Set.Icc (0 : ℝ) 1) 2 :=
  hasDerivWithinAt_Icc_vacuous_of_gt (by norm_num)

#check @hasDerivWithinAt_singleton_any
#check @hasDerivWithinAt_Icc_glue_gen
#check @exists_hasDerivWithinAt_Icc_of_windows
#check @exists_hasDerivWithinAt_Icc_zero_one_of_windows
#check @exists_isPicardLindelof_of_linear
#check @exists_horizontalLift_Icc_zero_one_of_linear
#check @exists_horizontalLift_Icc_of_linear
#check @horizontalLift_Icc_unique_of_linear
#check @horizontalLift_Icc_existsUnique_of_linear

-- UNIQUENESS PROBE (s850) — the general-linear uniqueness is not vacuous and it bites on a
-- state-dependent field: for `A t = 10·id` on `[0,1]` the decaying exponential
-- `g₀·exp(−10t)` is A solution, and by the theorem it is THE solution from `g₀`.
example (g₀ : ℝ) (g : ℝ → ℝ) (hg0 : g 0 = g₀)
    (hg : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      HasDerivWithinAt g (-(((10 : ℝ) • ContinuousLinearMap.id ℝ ℝ) (g t)))
        (Set.Icc (0 : ℝ) 1) t) :
    Set.EqOn g (fun t => g₀ * Real.exp (-(10 * t))) (Set.Icc (0 : ℝ) 1) := by
  refine horizontalLift_Icc_unique_of_linear
    (A := fun _ => (10 : ℝ) • ContinuousLinearMap.id ℝ ℝ) 10 (fun t _ => ?_) hg
    (fun t _ => ?_) (by simp [hg0])
  · rw [norm_smul]
    have hid : ‖ContinuousLinearMap.id ℝ ℝ‖ ≤ 1 := ContinuousLinearMap.norm_id_le
    have h10 : ‖(10 : ℝ)‖ = 10 := by norm_num
    have hc : ((10 : ℝ≥0) : ℝ) = 10 := by norm_num
    rw [h10, hc]
    linarith
  · have h1 : HasDerivAt (fun u : ℝ => -(10 * u)) (-10) t := by
      convert ((hasDerivAt_id t).const_mul (10 : ℝ)).neg using 1 <;>
        first | rfl | norm_num
    have h2 := (h1.exp.const_mul g₀).hasDerivWithinAt (s := Set.Icc (0 : ℝ) 1)
    convert h2 using 1
    simp; ring

-- STAGE-3 PROBE — subdivision bought something the one-shot route cannot have. Take
-- `E = ℝ` and the constant gauge field `A t = 10·id`. A single Picard-Lindelöf
-- application on `[0,1]` would need `L · 1 ≤ a` with `L = 10(|g₀| + a)`, i.e. `10a ≤ a`,
-- which fails for EVERY `a > 0` — on this field the whole-interval route is not merely
-- harder, it is unavailable. Cutting `[0,1]` into `⌈2·10⌉ + 1 = 21` windows makes each
-- application legal, and the theorem returns a solution of `ġ = −10g` on all of `[0,1]`
-- (the decaying exponential). This is the probe that distinguishes Stage 3 from Stage 1.
example (g₀ : ℝ) :
    ∃ g : ℝ → ℝ, g 0 = g₀ ∧
      ∀ t ∈ Set.Icc (0 : ℝ) 1,
        HasDerivWithinAt g (-(((10 : ℝ) • ContinuousLinearMap.id ℝ ℝ) (g t)))
          (Set.Icc (0 : ℝ) 1) t := by
  refine exists_horizontalLift_Icc_zero_one_of_linear
    (A := fun _ => (10 : ℝ) • ContinuousLinearMap.id ℝ ℝ) 10 (fun t _ => ?_)
    (fun x => continuousOn_const) g₀
  rw [norm_smul]
  have hid : ‖ContinuousLinearMap.id ℝ ℝ‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  have h10 : ‖(10 : ℝ)‖ = 10 := by norm_num
  have hc : ((10 : ℝ≥0) : ℝ) = 10 := by norm_num
  rw [h10, hc]
  linarith

-- STAGE-3 PROBE — the subdivision induction is not vacuous, on a **state-dependent**
-- field. Every earlier non-vacuity witness in this file is abelian, i.e. the field does
-- not read the fibre state (`f t g = liftField t`), so gluing them exercises none of the
-- `f t (g t)` bookkeeping. Here `f t g = g` genuinely reads the state: over the two-window
-- subdivision `T n = n/2` (so `T 0 = 0`, `T 2 = 1`) each window is solved from an
-- arbitrary starting value `x` by `u ↦ x·exp(u − T n)`, and the induction returns a single
-- solution of `ġ = g` on all of `[0,1]` — the exponential, reassembled from two pieces.
example : ∃ g : ℝ → ℝ, g 0 = 1 ∧
    ∀ t ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt g (g t) (Set.Icc (0 : ℝ) 1) t := by
  apply exists_hasDerivWithinAt_Icc_zero_one_of_windows
    (f := fun _ (g : ℝ) => g) (T := fun n : ℕ => (n : ℝ) / 2) (N := 2)
  · exact fun p q hpq => by
      have : (p : ℝ) ≤ (q : ℝ) := Nat.cast_le.mpr hpq
      linarith
  · norm_num
  · norm_num
  · intro n x
    refine ⟨fun u => x * Real.exp (u - (n : ℝ) / 2), by simp, ?_⟩
    intro t _
    have h1 : HasDerivAt (fun u : ℝ => u - (n : ℝ) / 2) 1 t := (hasDerivAt_id t).sub_const _
    simpa using (h1.exp.const_mul x).hasDerivWithinAt

end PhysProof

-- ============================================================
-- Pure-kernel guards (session 850): the linear chart-local lift, existence + uniqueness,
-- rides only Mathlib's ODE API — no project axiom, no sorry, no native_decide.
namespace PhysProof
assert_pure_kernel exists_horizontalLift_Icc_of_linear
assert_pure_kernel horizontalLift_Icc_unique_of_linear
assert_pure_kernel horizontalLift_Icc_existsUnique_of_linear
assert_pure_kernel no_hasDerivWithinAt_of_seam_velocity_mismatch
end PhysProof
-- ============================================================
