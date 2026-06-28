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
  interval gluing.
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
* It does **NOT** close `horizontalLift_exists_unconditional` (different,
  non-smooth types — bare `B × E` chart, no bundle; the holonomy patching is chart-level
  over a *common* base path, not base-chart overlap gluing, and there is no interval gluing
  beyond what Picard-Lindelöf already provides).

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
import Mathlib.Analysis.Calculus.TangentCone.Real
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry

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
    Gronwall route (`ODE_solution_unique_of_mem_Icc_right`) is what will generalise to the
    non-abelian linear field. Uniqueness is on `[0,1]` only (the lift is not pinned off the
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
        simpa using (hf t ht').sub (hg t ht')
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

assert_no_sorry horizontalLift_chartLocal_of_picardLindelof
assert_no_sorry flatHorizontalLift_constDrift_exists
assert_no_sorry abelianHorizontalLift_exists
assert_no_sorry abelianHorizontalLift_unique

/-! ## Inline tests (`#check` / `example`) -/

-- The main theorems typecheck with the intended signatures.
#check @horizontalLift_chartLocal_of_picardLindelof
#check @flatHorizontalLift_constDrift_exists
#check @abelianHorizontalLift_exists
#check @abelianHorizontalLift_unique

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

end PhysProof
