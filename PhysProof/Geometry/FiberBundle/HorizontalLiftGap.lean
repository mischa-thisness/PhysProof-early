/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: horizontal_lift_gap
label: Why horizontalLift_unique is underdetermined, as a theorem
phase: 2
difficulty: hard
blocks:
blockedBy: connection
desc: The wall under the ranked #1 target, converted from an in-file NOTE into kernel-checked mathematics. horizontalLift_unique has been the briefing's #1 for ten consecutive sessions and declined every time on a measured warrant; its in-file note says the obstacle is "the type gap, not ODE mathematics", and nothing checked that. This module checks it. It builds the first concrete ConnectionForm witness in the tree (canonicalConnection, on the tautological bundle G -> Unit for any topological group), exhibits two lifts of the same base path that agree at t=0 and differ at t=1, and proves BOTH are horizontal with respect to the zero velocity assignment -- which is a valid PathVelocityCoordsProperty witness, indeed the very term pathVelocity_coords_property is proved by. Consequence: no proof of horizontalLift_unique can use only the constant-path-vanishing property that the tree exposes; the marker's truth turns on which witness Classical.choose selected, and nothing can inspect that. NOT a refutation -- stated explicitly, because the honest boundary is exactly where an overclaim would sit.
relevance: Ten declines of the same ranked target produced a verdict and no artifact. This is the artifact: the wall stated as a theorem instead of a note, so the next session inherits something checkable rather than something to re-derive. It also supplies the tree's first ConnectionForm and HorizontalPath-adjacent witnesses, so the family of theorems quantifying over ConnectionForm is no longer unwitnessed.
diffRationale: Hard -- not for the proofs, which are short, but because the statement had to be found: the useful claim is neither "it is true" nor "it is false" but "it is underdetermined by the definitions", and that had to be phrased so it says exactly that and no more.
ref: Connection.lean horizontalLift_unique + pathVelocity_coords_property (iter-18, s346/s398); docs/EFFORT-PROTOCOL.md vocabulary ban; s855 seam_corner_theorem (converting a docstring into a theorem)
integrity: 100
findings: 1
contagion: 0
auditDate: 2026-08-31
---
# The horizontal-lift uniqueness gap, made checkable

`horizontalLift_unique` (`Connection.lean`) has been the session
briefing's #1 ranked target for ten consecutive sessions and has been
declined every one of them. The in-file note explains why:

> What separates that from THIS marker is the type gap (bare
> `TopologicalSpace` total space, `Classical.choose` velocity), not ODE
> mathematics.

Nothing in the build checks that sentence. This module does.

## What is actually going on

`HorizontalPath ω γ` carries three fields: `lift`, `covers`, and
`is_horizontal`. Unfolding the last one,

    is_horizontal t : ω.form.apply (lift t) (pathVelocity lift t) = 0

and `pathVelocity σ t = ⟨σ t, pathVelocity_coords σ t⟩`, where
`pathVelocity_coords` is `Exists.choose` applied to
`pathVelocity_coords_property`. That property says exactly one thing:

    ∃ V, ∀ p t, V (fun _ => p) t = fun _ => 0

— *constant paths have zero velocity*, and nothing else. Its proof in
the tree is `⟨fun _ _ _ => 0, fun _ _ => rfl⟩`: the **zero assignment**.
`Exists.choose` does not reduce to that term, so which assignment is in
play is not inspectable; but the zero assignment is a legitimate value of
it, and under the zero assignment every path is horizontal, because
`connectionForm_apply_zero` already proves `ω(p, 0) = 0` for every
connection form.

So the theorem below exhibits, for **any** topological group with a
non-identity element, two lifts of one base path that agree at `t = 0`,
differ at `t = 1`, and are both horizontal with respect to the zero
assignment.

## What this does and does not establish

**Does.** No proof of `horizontalLift_unique` can go through the only
handle the tree exposes on `is_horizontal` — the constant-path-vanishing
clause — because that clause is satisfied by an assignment under which
the conclusion fails. The obstruction is in the definitions, not in the
difficulty of Picard–Lindelöf.

**Does not.** This is *not* a refutation of `horizontalLift_unique`.
`Classical.choose` may have selected an assignment that is a genuine
derivative, under which the marker is true. The honest verdict is
**underdetermined**, and the reason ten sessions of proof effort would
have failed is that there is nothing there to prove *or* refute until the
velocity is replaced by a real derivative (`mfderivWithin` under
`SmoothManifoldWithCorners`, charter Layer 7) — which is what the marker's
own note names and what the retirement plan schedules.

## Axiom disclosure

`canonicalForm` fills `LieAlgValued1Form`'s `smooth` field with the
project's disclosed placeholder axiom `LieAlgValued1FormIsSmooth.placeholder`
(the structure's own default). Every declaration below that mentions a
connection form therefore carries that axiom, and is guarded with
`assert_no_sorry` rather than `assert_pure_kernel`. The two declarations
that do not mention one are pure-kernel and are guarded as such.
-/

import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.LocalTriviality
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace HorizontalLiftGap

open Set

/-! ## §1 — the tautological bundle, and the first concrete connection form

Both are constructed for an arbitrary topological group. The bundle is
`G → Unit` with `G` acting on itself; the connection form is the identity
on tangent coordinates, which is what `reproduces_fundamental` forces
once `fundamentalVectorField` is coordinate-transport and `adjointAction`
is the identity. -/

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]

/-! `probeUnitBundle` (`LocalTriviality.lean`, PROBE 1) is the bundle used
below: the group over a point, `G → Unit`. It was already in the tree. A
first draft of this module rebuilt it as `tautBundle` — an exact duplicate,
written because the grep that would have found it was truncated by a
`head -8`. Deleted; the existing definition is used. -/

/-- **The canonical Lie-algebra-valued 1-form**: the identity on tangent
coordinates. In the placeholder framework `LieAlgebraOf G` and
`TangentData P` both carry `coords : ℕ → ℝ`, and
`reproduces_fundamental` demands `ω(p, ⟨p, ξ.coords⟩) = ξ`, so this is
the only shape available. Linearity is `rfl`. -/
def canonicalForm (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (P : Type*) [TopologicalSpace P] :
    LieAlgValued1Form G P where
  apply := fun _ v => ⟨v.coords⟩
  linear_in_coords := fun _ _ _ => rfl

/-- **The first GROUND witness of `ConnectionForm` in the tree**, measured
rather than asserted. The s845 witness census does not flag `ConnectionForm`
as unwitnessed — it credits three producers — but reading all three shows
none of them inhabits the type from nothing:
`gaugeSetoid` produces a `Setoid (ConnectionForm …)`, `GaugeOrbit` produces
a `Set (ConnectionForm …)`, and `gaugeActionOnConnection` is a transformer
`ConnectionForm → ConnectionForm`. The census's witness rule is "the final
arrow segment MENTIONS the name", so all three count; none of them can be
used to build a first one. This can, for any principal bundle at all —
which is what makes the 82 binder sites over `ConnectionForm` non-vacuous. -/
def canonicalConnection {P M : Type*} [TopologicalSpace P] [MulAction G P]
    [TopologicalSpace M] (PB : PrincipalBundle G P M) :
    ConnectionForm G P M PB where
  form := canonicalForm G P
  reproduces_fundamental := fun _ _ => rfl
  equivariant := fun _ _ _ => rfl

/-! ## §2 — the zero assignment is a legitimate velocity witness -/

/-- **The zero assignment satisfies `PathVelocityCoordsProperty`.** This is
not an observation about it — it is literally the term
`pathVelocity_coords_property` is proved by (`⟨fun _ _ _ => 0, fun _ _ => rfl⟩`,
`Connection.lean`). Stated here so the countermodel below can name the
assignment it uses and have that name mean something. Pure kernel. -/
theorem zeroAssignment_isWitness (P : Type*) [TopologicalSpace P] :
    ∀ (p : P) (t : Set.Icc (0 : ℝ) 1),
      (fun (_ : Set.Icc (0 : ℝ) 1 → P) (_ : Set.Icc (0 : ℝ) 1) (_ : ℕ) => (0 : ℝ))
        (fun _ => p) t = fun _ => 0 :=
  fun _ _ => rfl

/-- **Under the zero assignment every path is horizontal**, for every
connection form on every bundle. The horizontality condition evaluates the
form on a tangent vector whose coordinates are all zero, and
`connectionForm_apply_zero` (a theorem, not an axiom) says that is `0`.
This is the whole mechanism of the gap in one line. -/
theorem horizontal_of_zeroAssignment {P M : Type*} [TopologicalSpace P]
    [MulAction G P] [TopologicalSpace M] {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB) (l : Set.Icc (0 : ℝ) 1 → P) :
    ∀ t : Set.Icc (0 : ℝ) 1,
      ω.form.apply (l t) ⟨l t, fun _ => (0 : ℝ)⟩ = LieAlgebraOf.zero G :=
  fun t => ConnectionForm.connectionForm_apply_zero ω (l t)

/-! ## §3 — the two lifts -/

/-- The endpoints of the parameter interval, named once. -/
def zeroPt : Set.Icc (0 : ℝ) 1 := ⟨0, by norm_num⟩

/-- The right endpoint. -/
def onePt : Set.Icc (0 : ℝ) 1 := ⟨1, by norm_num⟩

open scoped Classical in
/-- **The jumping lift**: `1` at the left endpoint, `x` everywhere else.
No continuity is demanded of a `HorizontalPath`'s `lift` field, so this is
an admissible lift; that absence is itself part of the finding. -/
noncomputable def jumpLift (x : G) : Set.Icc (0 : ℝ) 1 → G :=
  fun t => if (t : ℝ) = 0 then 1 else x

theorem jumpLift_zero (x : G) : jumpLift x zeroPt = 1 := by
  simp [jumpLift, zeroPt]

theorem jumpLift_one (x : G) : jumpLift x onePt = x := by
  simp [jumpLift, onePt]

/-! ## §4 — the gap, stated -/

/-- **The gap theorem.**

For any topological group with a non-identity element there are two lifts
of one base path which

* both cover it,
* agree at `t = 0`,
* differ at `t = 1`, and
* are **both horizontal** with respect to the zero velocity assignment —
  the assignment `pathVelocity_coords_property` is proved by.

Hence the constant-path-vanishing clause, which is the entire content the
tree exposes about the velocity, does not entail uniqueness of horizontal
lifts. `horizontalLift_unique` is therefore *underdetermined* by its own
definitions rather than merely unproved: proving it needs a property of
`Classical.choose`'s selection that nothing can state.

**This is not a refutation** — the selected assignment may be a genuine
derivative, under which the marker holds. The claim earned here is
exactly the one written: no proof can route through the exposed clause. -/
theorem lift_uniqueness_underdetermined (x : G) (hx : x ≠ 1) :
    ∃ (PB : PrincipalBundle G G Unit) (ω : ConnectionForm G G Unit PB)
      (γ : Set.Icc (0 : ℝ) 1 → Unit) (l₁ l₂ : Set.Icc (0 : ℝ) 1 → G),
      (∀ t, PB.proj (l₁ t) = γ t)
      ∧ (∀ t, PB.proj (l₂ t) = γ t)
      ∧ (∀ t, ω.form.apply (l₁ t) ⟨l₁ t, fun _ => (0 : ℝ)⟩ = LieAlgebraOf.zero G)
      ∧ (∀ t, ω.form.apply (l₂ t) ⟨l₂ t, fun _ => (0 : ℝ)⟩ = LieAlgebraOf.zero G)
      ∧ l₁ zeroPt = l₂ zeroPt
      ∧ l₁ onePt ≠ l₂ onePt := by
  refine ⟨probeUnitBundle, canonicalConnection (probeUnitBundle), fun _ => (),
    fun _ => 1, jumpLift x, fun _ => rfl, fun _ => rfl,
    horizontal_of_zeroAssignment _ _, horizontal_of_zeroAssignment _ _, ?_, ?_⟩
  · exact (jumpLift_zero x).symm
  · rw [jumpLift_one]
    exact fun h => hx h.symm

/-- **The gap is not vacuous**: a group with a non-identity element exists,
so the hypothesis of `lift_uniqueness_underdetermined` is inhabited. Without
this the theorem above would be a statement about an empty class — the
`vacuous_existential` trap the project's own detectors chase. -/
theorem gap_hypothesis_inhabited :
    ∃ (x : Multiplicative (ZMod 2)), x ≠ 1 := by
  refine ⟨Multiplicative.ofAdd 1, ?_⟩
  intro h
  have : (1 : ZMod 2) = 0 := by
    simpa using congrArg Multiplicative.toAdd h
  exact absurd this (by decide)

-- Type-check verification (Core Principle 6)
#check @canonicalForm
#check @canonicalConnection
#check @zeroAssignment_isWitness
#check @horizontal_of_zeroAssignment
#check @lift_uniqueness_underdetermined
#check @gap_hypothesis_inhabited

-- Inline probe (Core Principle 6): the canonical form really is the identity
-- on tangent coordinates — the shape `reproduces_fundamental` forces.
example (P : Type) [TopologicalSpace P] (p : P) (v : TangentData P) :
    ((canonicalForm (Multiplicative (ZMod 2)) P).apply p v).coords = v.coords := rfl

end HorizontalLiftGap
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.HorizontalLiftGap
assert_no_sorry canonicalForm
assert_no_sorry canonicalConnection
assert_no_sorry zeroAssignment_isWitness
assert_no_sorry horizontal_of_zeroAssignment
assert_no_sorry lift_uniqueness_underdetermined
assert_no_sorry gap_hypothesis_inhabited
end PhysProof.HorizontalLiftGap
-- ============================================================

-- ============================================================
-- Pure-kernel guards — ONLY the two declarations that do not mention a
-- connection form. Everything else carries the disclosed placeholder axiom
-- `LieAlgValued1FormIsSmooth.placeholder` via `LieAlgValued1Form.smooth`'s
-- default, and guarding those as pure would be false.
namespace PhysProof.HorizontalLiftGap
assert_pure_kernel zeroAssignment_isWitness
assert_pure_kernel gap_hypothesis_inhabited
end PhysProof.HorizontalLiftGap
-- ============================================================
