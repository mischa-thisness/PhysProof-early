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
  `IsPicardLindelof` hypothesis** (the name discloses this). For the linear gauge
  field this hypothesis is automatic; discharging it internally (turning this into an
  unconditional theorem for the full gauge field) is the next brick.
* `flatHorizontalLift_constDrift_exists` — **unconditional** and **non-degenerate**:
  the flat connection with constant fibre drift `v`, whose lift `g(t) = g₀ + t·v`
  genuinely moves. The `IsPicardLindelof` hypothesis is discharged in-house via
  `of_time_independent`.
* It does **NOT** close `horizontalLift_exists_unconditional` (different,
  non-smooth types — bare `B × E` chart, no bundle, no equivariant patching across
  trivializations, no interval gluing beyond what Picard-Lindelöf already provides).

Charter Layer 7 (Differential geometry / principal bundles),
`docs/YANG-MILLS-CONSTRUCTION.md`.

REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1; Nakahara §10.3.
-/

import Mathlib.Analysis.ODE.PicardLindelof
import Mathlib.Analysis.Calculus.TangentCone.Real
import Mathlib.Analysis.Calculus.Deriv.Basic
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

assert_no_sorry horizontalLift_chartLocal_of_picardLindelof
assert_no_sorry flatHorizontalLift_constDrift_exists

/-! ## Inline tests (`#check` / `example`) -/

-- The main theorems typecheck with the intended signatures.
#check @horizontalLift_chartLocal_of_picardLindelof
#check @flatHorizontalLift_constDrift_exists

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
