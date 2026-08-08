/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: horizontal_velocity
label: Horizontal velocity (derivative interface)
phase: 2
difficulty: hard
blocks:
blockedBy: bundle_horizontal_lift
desc: The derivative-based horizontality interface for the option-(2) restatement of the two inconsistent ODE axioms — a lift is horizontal when its chart-local fibre coordinate has the gauge-prescribed HasDerivWithinAt velocity, replacing the Classical.choose pathVelocity that made horizontality bundle-blind
relevance: prop-2026-08-04-007 (approved 2026-08-06) reverted the failed [Nontrivial G] containment and chartered the mfderivWithin restatement; this module carries the interface AND, since s799, BOTH bundle-grade replacement statements as proved theorems — existence via the point-anchored exists_bundle_horizontalLift_from plus the coord_chartPoint window transfer, uniqueness via Gronwall window induction — with a moving-path positive control the old interface provably cannot certify
diffRationale: Hard rather than very-hard because window uniqueness reduces to Mathlib ODE_solution_unique_of_mem_Icc_right over the linear field and the interface defs are small; both bundle-grade replacement statements closed in s799 over the strengthened Stage-4/5 payloads (no new analysis), and what stays open is consumer migration off the two inconsistent axioms plus the smooth-grade gauge law
ref: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 and Proposition II.3.2; Nakahara §10.3
url: https://en.wikipedia.org/wiki/Parallel_transport
links:
  - Wikipedia: Parallel transport | https://en.wikipedia.org/wiki/Parallel_transport | wikipedia
  - Mathlib: Gronwall / ODE uniqueness | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/Gronwall.html | mathlib
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I | https://doi.org/10.1002/9781118165584 | textbook
  - Nakahara, Geometry, Topology and Physics §10.3 | https://doi.org/10.1201/9781315275826 | textbook
---
# Horizontal velocity: the derivative-based horizontality interface

**First brick of the option-(2) restatement** (`prop-2026-08-04-007`, approved
2026-08-06). The two `Connection.lean` ODE axioms `horizontalLift_ode_existence` /
`horizontalLift_ode_uniqueness` are **jointly inconsistent** (s787, re-verified s788;
`BundleHorizontalLift.lean` § S5e), and the cause is structural: their horizontality
conjunct speaks about `pathVelocity` — a `Classical.choose` from a `Prop`-valued
existential — so horizontality is provably **bundle-blind**
(`horizontality_bundle_independent`) and no bundle-side hypothesis can repair the pair.
The s787 `[Nontrivial G]` containment failed for exactly that reason and was reverted
in s797.

This module states what the repaired statements must quantify over instead: **a
velocity that is a real derivative.** The current `P` is only a `TopologicalSpace`,
so the derivative lives in a chart — the fibre coordinate of a lift, read through a
`LocallyTrivialPrincipalBundle` chart into the Banach space `E`, and required to
satisfy `HasDerivWithinAt` with the gauge-prescribed value `-(A t) g`. That is the
same executed-ODE shape as `SolOde` (`BundleHorizontalLift.lean`, Stage 5) and the
chart-local Picard–Lindelöf layer (`HorizontalLiftPicard.lean`), whose idioms this
interface deliberately reuses. When `P` gains a smooth atlas (charter Layer 7, full
grade), `HasHorizontalVelocityAt` becomes the coordinate expression of an
`mfderivWithin` statement; until then the chart-local form IS the honest statement.

## What is proved here (genuine, no axioms)

* `horizontalVelocity_forall_iff_solOde` — the interface is definitionally the
  executed chart ODE: windowwise derivative-horizontality of a bundle path is
  `SolOde` for its chart coordinate.
* `velocity_mem_horizontalVelocitySlice` — *any* certified within-derivative of the
  fibre coordinate lies in the horizontal-velocity slice (derivative uniqueness on a
  nondegenerate window). This is the property the `Classical.choose` interface could
  not state, let alone prove.
* `solOde_unique_on_window` — **the uniqueness replacement at window grade, PROVED**:
  two chart-local solutions of the linear lift ODE with the same start agree on the
  window (Mathlib `ODE_solution_unique_of_mem_Icc_right`; the bounded linear field is
  Lipschitz). The uniqueness AXIOM's honest successor needs no axiom at all here.
* `coord_unique_on_window` — the same statement read at the bundle-path level through
  a chart.
* `derivative_horizontality_certifies_motion` — **positive control**: a genuinely
  moving path (`exp(-t)` against the field `A = 1`) is certified horizontal by this
  interface. Under the old interface the only certifiably-horizontal paths are the
  constant ones (`horizontality_iff_velocity_zero` + `horizontal_of_const_path`), so
  this exhibits exactly the content the restatement recovers.
* `horizontalLift_deriv_uniqueness` — **bundle-grade uniqueness, PROVED (s799)**,
  over a common subdivision (`HorizontalLiftDerivUniquenessProperty`): window
  induction over `solOde_unique_on_window`, path agreement in `P` through
  `eq_of_coord_eq`, and a `Nat.find` coverage argument.
* `horizontalLift_deriv_existence` — **bundle-grade existence, PROVED (s799)**
  (`HorizontalLiftDerivExistenceProperty`): the point-anchored
  `exists_bundle_horizontalLift_from` (§ S5b, s799) exposes windows-in-patch and a
  prescribed initial *point*, and on each window `coord_chartPoint` +
  `HasDerivWithinAt.congr_of_mem` transfer the windowwise `SolOde` derivative to
  `fibreCoordPath`.

## What is honestly open

Both replacement statements are now theorems; the open surface has moved, not
vanished:

* **Consumer migration.** The two inconsistent `Connection.lean` ODE axioms still
  stand, with their live consumers; migrating those consumers onto the replacement
  statements — and the level-2 retirement decision — is later-session work.
* **Cross-subdivision uniqueness and chart-independent horizontality** remain out
  of honest reach at this grade (see Honest scope below — the gauge law needs
  differentiable transitions, the standing smooth-grade non-deliverable).

## Honest scope

* The connection enters through its chart-local gauge potentials
  `A : ι → ℝ → (E →L[ℝ] E)`, NOT through `ConnectionForm` — deliberately.
  `connectionForm_apply_coords` proves every `ConnectionForm` is the coordinate
  identity on `TangentData`, and `horizontality_bundle_independent` proves
  horizontality stated through it sees no bundle data at all. Tying this interface to
  that type would inherit the defect it exists to remove. A `ConnectionForm`-carrying
  bridge belongs to the smooth-grade migration, a later brick.
* Nothing here relates `A i` to `A j` on chart overlaps (the gauge law
  `A_j = g⁻¹A_i g + g⁻¹dg` needs differentiable transitions — the standing
  smooth-grade non-deliverable, `LocalTriviality.lean` D5). That is why the
  bundle-grade uniqueness property is stated over a common subdivision and patch
  assignment; cross-subdivision uniqueness is out of honest reach at this grade.
* The two `Connection.lean` axioms are untouched. Consumers migrate to the
  replacement statements in a later session; until then
  `assert_axiom_cooccurrence_confined` (`PhysProof.lean`) keeps pinning the two
  vacuous carriers of the inconsistent pair.

Charter Layer 7 (Differential geometry / principal bundles),
`docs/YANG-MILLS-CONSTRUCTION.md`.

REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1, Proposition II.3.2;
Nakahara §10.3.
-/

/- PLAIN
The project found that its two rulebook entries about "carrying a frame along a path
without twisting it" secretly contradict each other, because they describe the frame's
motion using a sealed black box (an arbitrary 'chosen' velocity) instead of the actual
speed of the moving frame. This file is the first brick of the repair: it writes down,
in a coordinate window (green chart), what "no twisting" must mean — the frame's
coordinate must change at exactly the rate the gauge field dictates, as a genuine
calculus derivative (green tangent arrows), not a black-box value (dashed amber box).
With the real derivative in hand, both halves of the repair are now theorems: a
frame CAN always be carried along any path by the rule, starting from any given
position (existence, s799), and two frames that start together and both follow the
rule stay together (uniqueness, s799). And a frame that genuinely moves can now be
certified as twist-free — something the black-box version provably could never do
for any moving frame.
confidence: 78
breaks: The 'sealed black box' is Classical.choose over a Prop existential, and 'the rate the gauge field dictates' is HasDerivWithinAt equal to -(A t)g in a trivialization chart — the picture hides that the interface is chart-local (P has no smooth structure yet), that 'no twisting' is per-chart-window rather than chart-independent, and that the two old rulebook entries remain in place until consumers migrate.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="14" width="46" height="52" rx="4" stroke="var(--green)" stroke-width="1.2"/>
  <path d="M 14 58 C 24 48 30 52 40 38 C 46 30 48 28 50 22" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="24" y1="50" x2="31" y2="45" stroke="var(--green)"/>
  <path d="M 31 45 l -3 0 m 3 0 l -1 3" stroke="var(--green)"/>
  <line x1="40" y1="38" x2="45" y2="30" stroke="var(--green)"/>
  <path d="M 45 30 l -3 1 m 3 -1 l 0 3" stroke="var(--green)"/>
  <rect x="58" y="30" width="16" height="16" rx="2" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <path d="M 62 38 h 8 m -4 -4 v 8" stroke="var(--amber)" stroke-dasharray="2 2"/>
</svg>
-/

import PhysProof.Geometry.FiberBundle.BundleHorizontalLift
import Mathlib.Analysis.ODE.Gronwall
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ## H1. The horizontal-velocity slice and the chart-local interface -/

section DerivInterface

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **The horizontal-velocity slice of the chart-local horizontal subspace.** In a
    trivialization chart the connection's horizontal subspace at the point over base
    velocity `γ'(t)` is `{(v_b, v_g) | v_g + A(γ(t))(γ'(t)) g = 0}`
    (`TrivConnectionData.connFormApply`, `HorizontalLiftPicard.lean`); pulled back
    along the base path — the time-parametrized gauge field `A i t` — its fibre-velocity
    slice is this set. A candidate fibre velocity is horizontal iff it lies here. -/
def horizontalVelocitySlice {ι : Type*} (A : ι → ℝ → (E →L[ℝ] E)) (i : ι)
    (t : ℝ) (g : E) : Set E :=
  {v : E | v + A i t g = 0}

/-- The slice is the graph condition `v = -(A i t) g` — the same characterisation as
    `TrivConnectionData.connFormApply_eq_zero_iff`, at the pulled-back field. -/
theorem mem_horizontalVelocitySlice_iff {ι : Type*} (A : ι → ℝ → (E →L[ℝ] E))
    (i : ι) (t : ℝ) (g v : E) :
    v ∈ horizontalVelocitySlice A i t g ↔ v = -(A i t g) := by
  rw [horizontalVelocitySlice, Set.mem_setOf_eq, add_eq_zero_iff_eq_neg]

variable {P M ι : Type*} [TopologicalSpace P] [TopologicalSpace M]
variable [MulAction (Multiplicative E) P]

/-- **The fibre coordinate of a bundle path, read through chart `i` into the Banach
    space `E`.** This is the object whose derivative the restated horizontality is
    about: `P` is only a `TopologicalSpace`, so the honest real-derivative statement
    lives on this chart-local read-out, exactly as in `SolOde`
    (`BundleHorizontalLift.lean`). `Multiplicative.toAdd` is the identity on the
    carrier, moving the bundle layer's multiplicative fibre to the ODE layer's
    additive one. -/
def fibreCoordPath (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (i : ι) (σ : ℝ → P) : ℝ → E :=
  fun s => Multiplicative.toAdd ((LTB.triv i).coord (σ s))

/-- **THE DERIVATIVE-BASED HORIZONTALITY INTERFACE.** `σ` has horizontal velocity at
    `t` (in chart `i`, on the window `[lo, hi]`) when its fibre coordinate has a
    genuine `HasDerivWithinAt` velocity equal to the gauge-prescribed horizontal value
    `-(A i t) g` — i.e. the actual derivative exists AND lies in
    `horizontalVelocitySlice`.

    This is the strong (existence-asserting) form, deliberately: a conditional form
    "every derivative that exists is horizontal" would be vacuously satisfiable by a
    nowhere-differentiable coordinate path, which is exactly the vacuity class the
    honest-count framework exists to catch. The conditional consequence is the
    theorem `velocity_mem_horizontalVelocitySlice` below, not the definition.

    Contrast with what it replaces: the axioms' conjunct
    `ω.form.apply (σ t) (pathVelocity σ t) = 0` quantifies over `Classical.choose`
    junk, is equivalent to "the opaque coordinates vanish"
    (`horizontality_iff_velocity_zero`), and is therefore blind to the bundle
    (`horizontality_bundle_independent`) — the root cause of the s787 inconsistency. -/
def HasHorizontalVelocityAt (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (i : ι) (σ : ℝ → P) (lo hi t : ℝ) : Prop :=
  HasDerivWithinAt (fibreCoordPath LTB i σ)
    (-(A i t (fibreCoordPath LTB i σ t))) (Set.Icc lo hi) t

/-- **The interface is the executed chart ODE, definitionally.** Windowwise
    derivative-horizontality of the bundle path `σ` is precisely `SolOde` — the Stage-5
    solution predicate the landed Layer-7 stack already produces — for `σ`'s chart-`i`
    coordinate path. This pins the new interface to executed mathematics rather than a
    fresh quantifier shape. -/
theorem horizontalVelocity_forall_iff_solOde
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (i : ι) (σ : ℝ → P) (lo hi : ℝ) :
    (∀ t ∈ Set.Icc lo hi, HasHorizontalVelocityAt LTB A i σ lo hi t) ↔
      SolOde A i lo hi (fun s => (LTB.triv i).coord (σ s)) :=
  Iff.rfl

/-- **Any certified velocity lies in the horizontal slice.** On a nondegenerate window,
    if `σ` has horizontal velocity at `t`, then EVERY `v` witnessed as a within-derivative
    of the fibre coordinate at `t` lies in the horizontal-velocity slice — by uniqueness
    of derivatives on `Set.Icc` (`uniqueDiffOn_Icc`). This is the honest reading of
    "σ's velocity at t lies in the horizontal subspace of ω": the velocity slot is
    pinned to the actual derivative, not to an opaque chosen value. -/
theorem velocity_mem_horizontalVelocitySlice
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (i : ι) (σ : ℝ → P) {lo hi t : ℝ}
    (hlt : lo < hi) (ht : t ∈ Set.Icc lo hi)
    (h : HasHorizontalVelocityAt LTB A i σ lo hi t) :
    ∀ v : E, HasDerivWithinAt (fibreCoordPath LTB i σ) v (Set.Icc lo hi) t →
      v ∈ horizontalVelocitySlice A i t (fibreCoordPath LTB i σ t) := by
  intro v hv
  have huniq : UniqueDiffWithinAt ℝ (Set.Icc lo hi) t := uniqueDiffOn_Icc hlt t ht
  have hv_eq : v = -(A i t (fibreCoordPath LTB i σ t)) :=
    (hv.derivWithin huniq).symm.trans (h.derivWithin huniq)
  rw [mem_horizontalVelocitySlice_iff]
  exact hv_eq

end DerivInterface

/-! ## H2. Window-grade uniqueness — the uniqueness replacement, PROVED

The uniqueness AXIOM's derivative-based successor needs no axiom: over the real
derivative, window uniqueness is Grönwall, and Mathlib's
`ODE_solution_unique_of_mem_Icc_right` delivers it for the Lipschitz (here: bounded
linear) field. This is the concrete demonstration that option (2) removes the cause —
what had to be assumed about `Classical.choose` velocities is *proved* about real
ones. -/

section WindowUniqueness

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **Uniqueness of the chart-local horizontal lift on a window** — the window-grade
    form of the `horizontalLift_ode_uniqueness` replacement, and a genuine theorem.
    Two solutions of the lift ODE `ġ = −A_i(t)·g` on `[lo, hi]` agreeing at `lo`
    agree throughout. The bounded linear field is Lipschitz with constant `Mb i`,
    so Mathlib's Grönwall-based `ODE_solution_unique_of_mem_Icc_right` applies.

    The abelian (g-independent) sibling is `abelianHorizontalLift_unique`
    (`HorizontalLiftPicard.lean`, elementary FTC); this covers the general linear
    field the Layer-7 stack actually solves (`exists_solOde`). -/
theorem solOde_unique_on_window {ι : Type*}
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (i : ι) (lo hi : ℝ)
    {c₁ c₂ : ℝ → Multiplicative E}
    (h₁ : SolOde A i lo hi c₁) (h₂ : SolOde A i lo hi c₂)
    (hstart : c₁ lo = c₂ lo) :
    ∀ t ∈ Set.Icc lo hi, c₁ t = c₂ t := by
  have key : Set.EqOn (fun s => Multiplicative.toAdd (c₁ s))
      (fun s => Multiplicative.toAdd (c₂ s)) (Set.Icc lo hi) := by
    have hv : ∀ u ∈ Set.Ico lo hi,
        LipschitzOnWith (Mb i) ((fun u x => -(A i u x)) u)
          ((fun (_ : ℝ) => (Set.univ : Set E)) u) := by
      intro u _
      have hK : ‖-(A i u)‖₊ ≤ Mb i := by
        rw [nnnorm_neg, ← NNReal.coe_le_coe, coe_nnnorm]
        exact hA i u
      have hlip : LipschitzOnWith (Mb i) (⇑(-(A i u))) (Set.univ : Set E) :=
        ((-(A i u)).lipschitz.weaken hK).lipschitzOnWith
      have hfun : ⇑(-(A i u)) = fun x : E => -(A i u x) := by
        funext x
        simp
      rw [hfun] at hlip
      exact hlip
    exact ODE_solution_unique_of_mem_Icc_right
      (v := fun u x => -(A i u x)) (s := fun _ => (Set.univ : Set E))
      hv
      (fun u hu => (h₁ u hu).continuousWithinAt)
      (fun u hu => (h₁ u ⟨hu.1, hu.2.le⟩).mono_of_mem_nhdsWithin
        (Icc_mem_nhdsGE_of_mem hu))
      (fun _ _ => Set.mem_univ _)
      (fun u hu => (h₂ u hu).continuousWithinAt)
      (fun u hu => (h₂ u ⟨hu.1, hu.2.le⟩).mono_of_mem_nhdsWithin
        (Icc_mem_nhdsGE_of_mem hu))
      (fun _ _ => Set.mem_univ _)
      (congrArg (fun x => Multiplicative.toAdd x) hstart)
  intro t ht
  exact Multiplicative.toAdd.injective (key ht)

variable {P M ι : Type*} [TopologicalSpace P] [TopologicalSpace M]
variable [MulAction (Multiplicative E) P]

/-- **Window uniqueness read at the bundle-path level.** Two bundle paths that are
    derivative-horizontal in the same chart throughout a window and whose chart
    coordinates agree at the window start have equal chart coordinates throughout the
    window. (Equality of the paths *in `P`* additionally needs the covering property
    and `chartPoint_coord` — that is the bundle-grade uniqueness road, see
    `horizontalLift_deriv_uniqueness` below.) -/
theorem coord_unique_on_window
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (i : ι) (lo hi : ℝ) {σ₁ σ₂ : ℝ → P}
    (h₁ : ∀ t ∈ Set.Icc lo hi, HasHorizontalVelocityAt LTB A i σ₁ lo hi t)
    (h₂ : ∀ t ∈ Set.Icc lo hi, HasHorizontalVelocityAt LTB A i σ₂ lo hi t)
    (hstart : (LTB.triv i).coord (σ₁ lo) = (LTB.triv i).coord (σ₂ lo)) :
    ∀ t ∈ Set.Icc lo hi, (LTB.triv i).coord (σ₁ t) = (LTB.triv i).coord (σ₂ t) :=
  solOde_unique_on_window A Mb hA i lo hi
    ((horizontalVelocity_forall_iff_solOde LTB A i σ₁ lo hi).mp h₁)
    ((horizontalVelocity_forall_iff_solOde LTB A i σ₂ lo hi).mp h₂)
    hstart

end WindowUniqueness

/-! ## H3. Positive control: the interface certifies genuine motion

Under the `Classical.choose` interface the only paths certifiably horizontal are the
constant ones (`horizontality_iff_velocity_zero` + `horizontal_of_const_path`, and the
one available specification reaches no further). The derivative interface certifies a
genuinely moving path. This is the content the restatement recovers, exhibited rather
than argued. -/

section PositiveControl

/-- **A moving path, certified horizontal by its actual derivative.** Against the
    field `A ≡ 1` (the identity operator — the same non-flat choice as the Stage-5
    two-patch witness, forced there by an adversarial review of a degenerate first
    draft), the lift ODE is `ġ = −g` and `g(t) = exp(−t)` solves it on `[0, 1]` with
    its genuine `HasDerivWithinAt` velocity. The path moves: `g(0) ≠ g(1)`.

    No constant path could stand here: for the field `A ≡ 1` a constant `g ≠ 0` has
    velocity `0 ≠ −g`, so the certificate is not the degenerate-shape junk
    `trivial_Sol_still_satisfies` warns about. -/
theorem derivative_horizontality_certifies_motion :
    ∃ c : ℝ → Multiplicative ℝ,
      SolOde (fun (_ : Unit) (_ : ℝ) => (1 : ℝ →L[ℝ] ℝ)) () 0 1 c ∧
      c 0 ≠ c 1 := by
  refine ⟨fun s => Multiplicative.ofAdd (Real.exp (-s)), ?_, ?_⟩
  · intro t ht
    have h : HasDerivAt (fun s : ℝ => Real.exp (-s)) (Real.exp (-t) * (-1)) t :=
      ((hasDerivAt_id t).neg).exp
    have h2 := h.hasDerivWithinAt (s := Set.Icc (0 : ℝ) 1)
    simpa [mul_neg_one] using h2
  · intro hcontra
    have h' : Real.exp (-(0 : ℝ)) = Real.exp (-(1 : ℝ)) := by
      have := congrArg (fun x => Multiplicative.toAdd x) hcontra
      simp only [toAdd_ofAdd] at this
      exact this
    have h'' := Real.exp_injective h'
    norm_num at h''

end PositiveControl

/-! ## H4. The two replacement statements — both PROVED (s799)

The shapes the repaired `Connection.lean` surface will carry. Both are stated over
the derivative interface; neither is an axiom, and that is the point of option (2):
with the velocity a real derivative, both are **theorems** — existence via the
point-anchored `exists_bundle_horizontalLift_from` (s799) plus the
`coord_chartPoint`/`congr_of_mem` window transfer, uniqueness via
`solOde_unique_on_window` + seam induction (s799). What had to be *assumed* about
`Classical.choose` velocities is *proved* about real ones, at bundle grade. -/

section ReplacementStatements

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
variable {P M ι : Type*} [TopologicalSpace P] [TopologicalSpace M]
variable [MulAction (Multiplicative E) P]

/-- **Intended form of the existence replacement.** A derivative-horizontal lift of
    `γ` through `p₀`: a subdivision of `[0, 1]`, a patch assignment with each window's
    base image inside its patch, and a single path over `γ` starting at `p₀` that is
    derivative-horizontal (in the window's chart) on every window.

    Replaces `HorizontalLiftOdeExistenceProperty`, whose third conjunct quantified
    over the opaque `pathVelocity`. Every conjunct here is chart-checkable; the
    windows-in-patch conjunct is what lets `fibreCoordPath` be converted to and from
    the windowwise coordinate solutions (`coord_chartPoint` needs the base point in
    the patch). -/
def HorizontalLiftDerivExistenceProperty
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (γ : ℝ → M) (p₀ : P) : Prop :=
  ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (σ : ℝ → P),
    t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
    σ 0 = p₀ ∧
    (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (σ s) = γ s) ∧
    (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) ∧
    (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
      HasHorizontalVelocityAt LTB A (idx n) σ (t n) (t (n + 1)) s)

/-- **Intended form of the uniqueness replacement** — over a COMMON subdivision and
    patch assignment, deliberately: nothing at this grade relates `A i` to `A j` on
    overlaps (the gauge law needs differentiable transitions, the standing
    smooth-grade non-deliverable), so cross-subdivision uniqueness is not honestly
    stateable yet. Two lifts of `γ` that start together, cover `γ`, and are
    derivative-horizontal on every window of the same subdivision agree on `[0, 1]`.

    Replaces `HorizontalLiftOdeUniquenessProperty`, whose horizontality hypotheses
    quantified over the opaque `pathVelocity` — the shape that let a point-base
    degeneracy collapse every horizontal path to a constant
    (`horizontal_collapses_to_const_of_subsingleton_base`). Here the same degeneracy
    is harmless: over a point base a window's chart ODE still has its genuine
    solutions, and uniqueness among THEM is simply true. -/
def HorizontalLiftDerivUniquenessProperty
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (γ : ℝ → M) : Prop :=
  ∀ (t : ℕ → ℝ) (idx : ℕ → ι) (σ₁ σ₂ : ℝ → P),
    t 0 = 0 → Monotone t → (∃ N : ℕ, ∀ m ≥ N, t m = 1) →
    σ₁ 0 = σ₂ 0 →
    (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (σ₁ s) = γ s) →
    (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (σ₂ s) = γ s) →
    (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) →
    (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
      HasHorizontalVelocityAt LTB A (idx n) σ₁ (t n) (t (n + 1)) s) →
    (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
      HasHorizontalVelocityAt LTB A (idx n) σ₂ (t n) (t (n + 1)) s) →
    ∀ s ∈ Set.Icc (0 : ℝ) 1, σ₁ s = σ₂ s

/-- **Bundle-grade existence of a derivative-horizontal lift — PROVED (s799).** The
    road the s797 NOTE named is exactly the one walked: the point-anchored
    `exists_bundle_horizontalLift_from` (§ S5b, s799) supplies the subdivision,
    windows-in-patch, the windowwise `SolOde` solutions, the covering path, and
    `σ 0 = p₀`; on each window `coord_chartPoint` (which needs precisely
    windows-in-patch) folds the chart read-out of `σ` back to the windowwise
    solution, so `fibreCoordPath` agrees with it ON THE WINDOW and
    `HasDerivWithinAt.congr_of_mem` transfers the `SolOde` derivative across the
    agreement. No new analysis — the ODE content was landed (`exists_solOde`); what
    closed the gap was statement surface on the Stage-4/5 stack
    (`exists_crossChart_pointCurve_from`). -/
theorem horizontalLift_deriv_existence [CompleteSpace E]
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    {γ : ℝ → M} (hγ : Continuous γ)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (hcont : ∀ (i : ι) (x : E), Continuous (fun t => -(A i t x)))
    (p₀ : P) (hp₀ : LTB.proj p₀ = γ 0) :
    HorizontalLiftDerivExistenceProperty LTB A γ p₀ := by
  -- PROVED s799 (charter Layer 7, option-(2) restatement brick 2,
  -- prop-2026-08-04-007): exists_bundle_horizontalLift_from + the
  -- coord_chartPoint/congr_of_mem window transfer. Exactly the route the
  -- s797 NOTE predicted; no new analysis.
  obtain ⟨t, idx, c, σ, ht0, hmono, hfin, hσ0, hwin, hsol, hchart, hcov⟩ :=
    exists_bundle_horizontalLift_from LTB hγ A Mb hA hcont p₀ hp₀
  refine ⟨t, idx, σ, ht0, hmono, hfin, hσ0, hcov, hwin, ?_⟩
  intro n s hs
  -- On window n the assembled path's chart-(idx n) read-out IS the windowwise
  -- solution: σ u = chartPoint (c n u) (γ u) with γ u in the patch, and
  -- coord_chartPoint folds the coordinate back to c n u.
  have hagree : ∀ u ∈ Set.Icc (t n) (t (n + 1)),
      fibreCoordPath LTB (idx n) σ u = Multiplicative.toAdd (c n u) := by
    intro u hu
    show Multiplicative.toAdd ((LTB.triv (idx n)).coord (σ u))
      = Multiplicative.toAdd (c n u)
    rw [hchart n u hu,
      PrincipalBundle.LocalTrivialization.coord_chartPoint _ _ (hwin n u hu)]
  -- The SolOde derivative transfers across the window agreement.
  show HasDerivWithinAt (fibreCoordPath LTB (idx n) σ)
      (-(A (idx n) s (fibreCoordPath LTB (idx n) σ s))) (Set.Icc (t n) (t (n + 1))) s
  rw [hagree s hs]
  exact (hsol n s hs).congr_of_mem hagree hs

/-- **Bundle-grade uniqueness of the derivative-horizontal lift — PROVED (s799).**
    The route: induct along the common subdivision; on each window
    `coord_unique_on_window` (Grönwall, above) gives coordinate agreement from seam
    agreement; coordinate agreement plus the covering property and windows-in-patch
    recovers path agreement in `P` through `eq_of_coord_eq` (the chart separates
    points of a fibre); a `Nat.find` argument covers `[0, 1]` by the windows.
    Bookkeeping over proved pieces, exactly as the s797 road predicted. -/
theorem horizontalLift_deriv_uniqueness
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (γ : ℝ → M) :
    HorizontalLiftDerivUniquenessProperty LTB A γ := by
  -- PROVED s799 (charter Layer 7, option-(2) restatement brick 3,
  -- prop-2026-08-04-007): window induction over coord_unique_on_window
  -- (Grönwall, proved above) + eq_of_coord_eq (the chart separates points
  -- of a fibre) + a Nat.find subdivision-coverage argument. Exactly the
  -- route the s797 NOTE predicted; no new analysis.
  intro t idx σ₁ σ₂ ht0 hmono hfin hstart hcov₁ hcov₂ hpatch hhor₁ hhor₂
  obtain ⟨N, hN⟩ := hfin
  -- Every subdivision point lies in [0, 1].
  have htmem : ∀ n, t n ∈ Set.Icc (0 : ℝ) 1 := by
    intro n
    constructor
    · simpa [ht0] using hmono (Nat.zero_le n)
    · rcases le_total n N with h | h
      · calc t n ≤ t N := hmono h
          _ = 1 := hN N le_rfl
      · exact le_of_eq (hN n h)
  -- Every window is contained in [0, 1].
  have hwin_sub : ∀ n, Set.Icc (t n) (t (n + 1)) ⊆ Set.Icc (0 : ℝ) 1 := by
    intro n s hs
    exact ⟨le_trans (htmem n).1 hs.1, le_trans hs.2 (htmem (n + 1)).2⟩
  -- Window step: seam agreement at t n propagates through window n, in P.
  have hwindow : ∀ n, σ₁ (t n) = σ₂ (t n) →
      ∀ s ∈ Set.Icc (t n) (t (n + 1)), σ₁ s = σ₂ s := by
    intro n hseam s hs
    have hcoord :=
      coord_unique_on_window LTB A Mb hA (idx n) (t n) (t (n + 1))
        (hhor₁ n) (hhor₂ n)
        (congrArg (LTB.triv (idx n)).coord hseam) s hs
    have hs01 := hwin_sub n hs
    have hproj₁ : LTB.proj (σ₁ s) = γ s := hcov₁ s hs01
    have hproj₂ : LTB.proj (σ₂ s) = γ s := hcov₂ s hs01
    exact (LTB.triv (idx n)).eq_of_coord_eq
      (by rw [hproj₁]; exact hpatch n s hs)
      (hproj₁.trans hproj₂.symm) hcoord
  -- Seam invariant, by induction along the subdivision.
  have hseam : ∀ n, σ₁ (t n) = σ₂ (t n) := by
    intro n
    induction n with
    | zero => simpa [ht0] using hstart
    | succ m ih =>
        exact hwindow m ih (t (m + 1))
          ⟨hmono (Nat.le_succ m), le_rfl⟩
  -- Coverage: every s ∈ [0, 1] lies in some window [t n, t (n+1)].
  intro s hs
  classical
  have hex : ∃ k, s ≤ t k := ⟨N, by rw [hN N le_rfl]; exact hs.2⟩
  obtain ⟨n, hlo, hhi⟩ : ∃ n, t n ≤ s ∧ s ≤ t (n + 1) := by
    rcases Nat.eq_zero_or_pos (Nat.find hex) with h0 | hpos
    · -- s ≤ t 0 = 0 and 0 ≤ s force s = 0 = t 0.
      have hs0 : s ≤ t 0 := h0 ▸ Nat.find_spec hex
      have hst0 : s = t 0 := le_antisymm hs0 (by simpa [ht0] using hs.1)
      refine ⟨0, le_of_eq hst0.symm, ?_⟩
      calc s = t 0 := hst0
        _ ≤ t 1 := hmono (Nat.zero_le 1)
    · obtain ⟨m, hm⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.pos_iff_ne_zero.mp hpos)
      have hupper : s ≤ t (m + 1) := by
        have := Nat.find_spec hex
        rwa [hm] at this
      have hlower : ¬ s ≤ t m := Nat.find_min hex (by omega)
      exact ⟨m, (not_le.mp hlower).le, hupper⟩
  exact hwindow n (hseam n) s ⟨hlo, hhi⟩

end ReplacementStatements

end PhysProof

/-! ## Inline tests (`#check` / `example`) -/

namespace PhysProof

#check @horizontalVelocitySlice
#check @HasHorizontalVelocityAt
#check @solOde_unique_on_window
#check @HorizontalLiftDerivExistenceProperty
#check @HorizontalLiftDerivUniquenessProperty

/-- The slice at field `A ≡ 1`, time `t`, fibre value `3` contains exactly `-3`. -/
example : (-(3 : ℝ)) ∈
    horizontalVelocitySlice (fun (_ : Unit) (_ : ℝ) => (1 : ℝ →L[ℝ] ℝ)) () 0 3 := by
  rw [mem_horizontalVelocitySlice_iff]
  simp

/-- And a wrong velocity is excluded — the slice is not everything. -/
example : (0 : ℝ) ∉
    horizontalVelocitySlice (fun (_ : Unit) (_ : ℝ) => (1 : ℝ →L[ℝ] ℝ)) () 0 3 := by
  rw [mem_horizontalVelocitySlice_iff]
  norm_num

-- Sorry regression pins for the genuine theorems of this module.
assert_no_sorry mem_horizontalVelocitySlice_iff
assert_no_sorry horizontalVelocity_forall_iff_solOde
assert_no_sorry velocity_mem_horizontalVelocitySlice
assert_no_sorry solOde_unique_on_window
assert_no_sorry coord_unique_on_window
assert_no_sorry derivative_horizontality_certifies_motion

-- The proved surface of the restatement owes nothing to any PhysProof axiom — in
-- particular not to the two inconsistent ODE axioms it is chartered to replace.
assert_pure_kernel mem_horizontalVelocitySlice_iff
assert_pure_kernel horizontalVelocity_forall_iff_solOde
assert_pure_kernel velocity_mem_horizontalVelocitySlice
assert_pure_kernel solOde_unique_on_window
assert_pure_kernel coord_unique_on_window
assert_pure_kernel derivative_horizontality_certifies_motion
-- s799: BOTH bundle-grade replacement statements PROVED, one session after
-- they were stated. Uniqueness: window induction over the Grönwall window
-- lemma + eq_of_coord_eq + Nat.find coverage. Existence: the point-anchored
-- exists_bundle_horizontalLift_from (S5b/S4 _from variants, s799) + the
-- coord_chartPoint/congr_of_mem window transfer. The option-(2) restatement
-- now has its full replacement surface as theorems; what remains is consumer
-- migration off the two inconsistent Connection.lean axioms.
assert_no_sorry horizontalLift_deriv_uniqueness
assert_pure_kernel horizontalLift_deriv_uniqueness
assert_no_sorry horizontalLift_deriv_existence
assert_pure_kernel horizontalLift_deriv_existence

assert_not_axiom_matching horizontalLift_deriv_existence uses
  "PhysProof.horizontalLift_ode_existence"
assert_not_axiom_matching horizontalLift_deriv_existence uses
  "PhysProof.horizontalLift_ode_uniqueness"

assert_not_axiom_matching solOde_unique_on_window uses
  "PhysProof.horizontalLift_ode_uniqueness"
assert_not_axiom_matching solOde_unique_on_window uses
  "PhysProof.horizontalLift_ode_existence"

end PhysProof
