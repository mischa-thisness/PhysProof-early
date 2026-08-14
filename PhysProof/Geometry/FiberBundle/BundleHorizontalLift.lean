/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.

# The bundle-level horizontal lift — Layer 7, Stage 5

Stage 4 (`CrossChartLift.lean`) proved the *patching*: chart-local solutions transport
across a seam and assemble into one path in the total space. It was deliberately
parameterised by an abstract solution predicate `Sol`, and it said so — its own
`trivial_Sol_still_satisfies` exhibits the degenerate instance where `Sol := True` makes
the whole conclusion hold with constant "solutions" and a discontinuous path.

**This module supplies the missing `Sol`,** and with it the first statement in the
repository that is genuinely a *horizontal lift over a bundle* rather than a chart-local
ODE or an abstract patching scheme.

## The grade bridge

The bundle layer's fibre coordinate lives in a multiplicative `Group G` with
`MulAction G P`; the ODE layer solves in an **additive** Banach space `E`. The bridge is
`G := Multiplicative E`, which supplies `Group`, `TopologicalSpace` and
`IsTopologicalGroup` by instance search and is accepted by
`PrincipalBundle.LocalTrivialization`. `SolOde` below is the genuine chart-local
horizontal-lift equation `ġ = −A_i(t)·g` transported across that bridge, and
`exists_solOde` discharges Stage 4's solver hypothesis from Stage 3's `[a,b]` payload.

One hazard, paid explicitly: Stage 4's `hsolve` quantifies over **all** `lo hi`, while
`exists_horizontalLift_Icc_of_linear` requires `lo ≤ hi`. The degenerate case is real and
is discharged honestly — on `lo > hi` the window `Set.Icc lo hi` is empty, so the ODE
condition is vacuous and the constant function serves.

## What is proved, and what is still not claimed

`exists_bundle_horizontalLift` gives a subdivision, a patch assignment, a windowwise
family each member of which **solves the actual gauge equation on its own window**, and a
single `p : ℝ → P` lying over `γ` on `[0,1]`. That is a real theorem about parallel
transport in a principal bundle.

It is still **not** the Kobayashi–Nomizu statement, and the reason is recorded here rather
than left to be discovered:

* **Horizontality is per-chart.** Chart-independence needs the gauge law
  `A_j = g⁻¹A_i g + g⁻¹dg`, hence differentiability of the transition functions — a
  smooth-grade fact `LocalTriviality.lean` explicitly declines to supply.
* **No continuity or uniqueness of the assembled path** is claimed.
* **The two `Connection.lean` ODE axioms are NOT retired by this module**, and cannot be.
  See `§ S5d` — the obstruction is not a missing theorem, it is that the axioms' own
  statement quantifies over an opaque object. That analysis is the honest deliverable of
  this stage, and the retirement is a level-2 decision that belongs to the user.

REFERENCE: Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I,
Theorem II.3.1 (existence of the horizontal lift) and §II.3 generally.
-/

/- @dashboard
id: bundle_horizontal_lift
label: Bundle-Level Horizontal Lift
phase: 2
difficulty: hard
blocks:
blockedBy: cross_chart_lift, connection
desc: Stage 5 — the first statement in the repository that is genuinely a horizontal lift over a bundle, plus the proof that the two Connection.lean ODE axioms cannot be retired by it
relevance: Supplies the Sol predicate Stage 4 left as a hypothesis, bridging the bundle layer's multiplicative Group G to the ODE layer's additive Banach E via G := Multiplicative E. exists_bundle_horizontalLift delivers a subdivision, a patch assignment, a windowwise family each solving the actual gauge equation, and a single p over gamma on [0,1].
diffRationale: The headline deliverable is partly NEGATIVE and that is the point. ode_axiom_pair_unsatisfiable shows the two Connection.lean ODE axioms are jointly inconsistent, and existence_property_forces_zero plus horizontality_bundle_independent show why no bundle-side fix can work — horizontality is bundle-blind, so the obstruction is not a missing theorem but that the axioms quantify over an opaque object. Retirement is a level-2 decision reserved to the user. Still NOT the Kobayashi-Nomizu statement: horizontality remains per-chart, and neither continuity nor uniqueness of the assembled path is claimed.
ref: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 and §II.3
url: https://en.wikipedia.org/wiki/Parallel_transport
links:
  - Wikipedia: Parallel transport | https://en.wikipedia.org/wiki/Parallel_transport | wikipedia
  - Wikipedia: Connection on a principal bundle | https://en.wikipedia.org/wiki/Connection_(principal_bundle) | wikipedia
  - Mathlib: Picard-Lindelöf | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html | mathlib
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I | https://doi.org/10.1002/9781118165584 | textbook
  - Nakahara, Geometry, Topology and Physics §10.3 | https://doi.org/10.1201/9781315275826 | textbook
integrity: 90
findings: 0
contagion: 0
auditDate: 2026-08-05
---
# Bundle-Level Horizontal Lift

Stage 5 of the Layer-7 build. Two results of opposite sign: a genuine bundle-level
lift theorem, and a proof that the ODE axiom pair it was meant to retire is jointly
unsatisfiable — with the obstruction located in the axioms' own statement, not in
any missing lemma.
-/

import PhysProof.Geometry.FiberBundle.CrossChartLift
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ## S5a. The chart-local horizontal-lift equation, on the multiplicative fibre -/

section Ode

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- **The genuine chart-local horizontal-lift ODE**, `ġ = −A_i(t)·g`, phrased for a
    fibre coordinate valued in `Multiplicative E` so that it can serve as Stage 4's
    solution predicate `Sol`.

    `Multiplicative.toAdd` is the identity on the carrier; it is present only to move
    between the bundle layer's multiplicative fibre and the ODE layer's additive one. -/
def SolOde {ι : Type*} (A : ι → ℝ → (E →L[ℝ] E)) (i : ι) (lo hi : ℝ)
    (c : ℝ → Multiplicative E) : Prop :=
  ∀ t ∈ Set.Icc lo hi,
    HasDerivWithinAt (fun s => Multiplicative.toAdd (c s))
      (-(A i t (Multiplicative.toAdd (c t)))) (Set.Icc lo hi) t

/-- **Stage 4's solver hypothesis, discharged.** For a gauge field with a **per-chart**
    bound `Mb i` and continuous in time, every window is solvable from every starting
    coordinate — which is exactly what `exists_crossChart_pointCurve` demands. The bound
    is per-chart rather than uniform because each window is solved independently against
    its own chart's field; a uniform bound would be a gratuitous restriction.

    The `lo > hi` branch is not bookkeeping: Stage 4 quantifies over all pairs, while
    Stage 3's payload needs `lo ≤ hi`. On a reversed pair the window is empty and the ODE
    condition is vacuously satisfied by the constant function — stated here rather than
    hidden behind a `simp`. -/
theorem exists_solOde [CompleteSpace E] {ι : Type*}
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (hcont : ∀ (i : ι) (x : E), Continuous (fun t => -(A i t x)))
    (i : ι) (lo hi : ℝ) (a : Multiplicative E) :
    ∃ c : ℝ → Multiplicative E, c lo = a ∧ SolOde A i lo hi c := by
  by_cases hab : lo ≤ hi
  · obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear (A := A i) hab (Mb i)
      (fun t _ => hA i t) (fun x => (hcont i x).continuousOn) (Multiplicative.toAdd a)
    exact ⟨fun s => Multiplicative.ofAdd (g s), by simp [hg0], fun t ht => by
      simpa using hgd t ht⟩
  · refine ⟨fun _ => a, rfl, ?_⟩
    intro t ht
    exact absurd (le_trans ht.1 ht.2) hab

end Ode

/-! ## S5b. The bundle-level theorem

Stage 4's payload with the abstract predicate replaced by the real equation. This is the
statement the whole Layer-7 programme was built to reach.
-/

section Bundle

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
variable {P M ι : Type*} [TopologicalSpace P] [TopologicalSpace M]
variable [MulAction (Multiplicative E) P]

/-- **THE STAGE-5 PAYLOAD: a horizontal lift of a continuous base path, over a locally
    trivial principal bundle.**

    Given a locally trivial principal bundle with fibre `Multiplicative E`, a continuous
    base path `γ`, a per-chart gauge field `A` with a per-chart bound `Mb i` and
    continuous in time, and an initial fibre coordinate `c₀`, there exist a subdivision
    `t`, a patch assignment `idx`, a windowwise family `c`, and a single path `p : ℝ → P`
    such that

    1. `t` is a genuine subdivision of `[0,1]` and window `n` lies inside patch `idx n`;
    2. `c 0 (t 0) = c₀`                                       — the initial condition;
    3. **`SolOde A (idx n) (t n) (t (n+1)) (c n)` for every `n`** — each window's fibre
       motion solves the actual gauge equation `ġ = −A·g` on that window;
    4. `p` agrees with every window's chart point on that window — the family is one path;
    5. `π (p s) = γ s` for all `s ∈ [0,1]`                     — `p` lies over `γ`.

    Clause 3 is what distinguishes this from Stage 4: `Sol` is no longer a parameter, so
    the theorem can no longer be satisfied by constant junk. The transport across seams
    is Stage 4's, the per-window solving is Stage 3's, and the subdivision is Stage 2's.

    **Honest scope, and it is sharper than "horizontality is per-chart".** The per-chart
    fields `A i` are an arbitrary family: *nothing in the hypotheses relates `A i` to
    `A j` on an overlap*. A gauge-law-violating family is a legal input. So this theorem
    does **not** assert that a single connection admits a horizontal lift — it asserts
    that any bounded family of chart-local linear fields can be solved windowwise and
    patched by the transition into one path over `γ`. Imposing
    `A_j = g⁻¹A_i g + g⁻¹dg` is what would turn the family into one connection, and that
    needs differentiability of the transitions — the standing smooth-grade
    non-deliverable. No continuity or uniqueness of `p` is claimed either. -/
theorem exists_bundle_horizontalLift
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    {γ : ℝ → M} (hγ : Continuous γ)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (hcont : ∀ (i : ι) (x : E), Continuous (fun t => -(A i t x)))
    (c₀ : Multiplicative E) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → Multiplicative E) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      c 0 (t 0) = c₀ ∧
      (∀ n, SolOde A (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) :=
  LTB.exists_crossChart_pointCurve hγ (SolOde A) c₀
    (exists_solOde A Mb hA hcont)

/-- **The point-anchored Stage-5 payload** (s799, option-(2) restatement brick 2): the
    same lift as `exists_bundle_horizontalLift`, but started at a prescribed **point**
    `p₀ : P` over `γ 0` rather than at a chart coordinate, and with **windows-in-patch**
    (`γ s ∈ baseSet (idx n)` on each window) exposed in the statement.

    Both strengthenings come from `exists_crossChart_pointCurve_from` (Stage 4), where
    they cost nothing: the subdivision always carried windows-in-patch, and once the
    subdivision is fixed the right starting coordinate is `(LTB.triv (idx 0)).coord p₀`
    — a choice only the construction itself can make, since `idx 0` is not known to the
    caller. This is the form `HorizontalVelocity.lean`'s derivative-interface existence
    statement consumes: windows-in-patch is exactly what `coord_chartPoint` needs to
    read the windowwise solutions back off the assembled path.

    The honest-scope caveats of `exists_bundle_horizontalLift` apply verbatim: the
    per-chart fields `A i` are an arbitrary family, horizontality is per-chart, and no
    continuity of `p` is claimed. -/
theorem exists_bundle_horizontalLift_from
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    {γ : ℝ → M} (hγ : Continuous γ)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (hcont : ∀ (i : ι) (x : E), Continuous (fun t => -(A i t x)))
    (p₀ : P) (hp₀ : LTB.proj p₀ = γ 0) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → Multiplicative E) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      p 0 = p₀ ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) ∧
      (∀ n, SolOde A (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) :=
  LTB.exists_crossChart_pointCurve_from hγ (SolOde A) p₀ hp₀
    (exists_solOde A Mb hA hcont)

end Bundle

/-! ## S5c. Non-vacuity: the payload on the genuine two-patch bundle

Stage 4 shipped a two-patch bundle with a nontrivial transition
(`CrossChartWitness.twoPatch`) precisely so that cross-chart theorems would stop being
unexercised. The Stage-5 payload runs on it: the group is `Multiplicative ℝ`, the base
path is the identity, and `subdivision_crosses_seam` (Stage 4) says every admissible
subdivision of this configuration must use **both** patches — so the lift below genuinely
crosses a chart boundary and is transported through a transition that is not `1`.
-/

namespace CrossChartWitness

open scoped PhysProof.CrossChartWitness

/-- **The Stage-5 payload is inhabited on a bundle whose transition is not the identity,
    at a field that genuinely moves the fibre.**

    The field is `A ≡ 1` (the identity operator), so each window's equation is `ġ = −g` —
    the exponential, **not** a constant. That choice is deliberate and was forced by an
    adversarial review of an earlier draft of this very theorem, which instantiated at the
    flat field `A ≡ 0`: there every window's "solution" is a constant function, i.e.
    precisely the degenerate shape `trivial_Sol_still_satisfies` was written to warn
    about. A non-vacuity witness that is itself degenerate witnesses nothing, and the
    first draft of this probe had exactly that defect.

    So on this instance: the structure group is not a subsingleton, the transition is not
    `1`, the seam is unavoidable (`subdivision_crosses_seam`), and the fibre motion is not
    constant. All four of the degeneracies this arc has had to name are excluded at once.

    The `open scoped` above is load-bearing: the witness's `MulAction` is scoped precisely
    because Mathlib's `Prod.mulAction` competes for the same type. -/
theorem exists_bundle_horizontalLift_twoPatch (c₀ : Multiplicative ℝ) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → Bool) (c : ℕ → ℝ → Multiplicative ℝ) (p : ℝ → ℝ × Gc),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      c 0 (t 0) = c₀ ∧
      (∀ n, SolOde (fun _ (_ : ℝ) => (1 : ℝ →L[ℝ] ℝ)) (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, (twoPatch hc).proj (p s) = id s) := by
  obtain ⟨t, idx, c, p, h0, hm, hN, hc0, hsol, -, hproj⟩ :=
    exists_bundle_horizontalLift (twoPatch hc) continuous_id
      (fun _ _ => (1 : ℝ →L[ℝ] ℝ)) (fun _ => 1)
      (fun _ _ => by simpa using ContinuousLinearMap.norm_id_le)
      (fun _ _ => by simpa using continuous_const)
      c₀
  exact ⟨t, idx, c, p, h0, hm, hN, hc0, hsol, hproj⟩

end CrossChartWitness

/-! ## S5d. Why the two `Connection.lean` ODE axioms are NOT retired here

The programme's Stage-5 line proposed retiring `horizontalLift_ode_existence`
(`Connection.lean`) and `horizontalLift_ode_uniqueness` by transporting a proof into
`HorizontalLiftOdeExistenceProperty` / `..UniquenessProperty` for the enriched class.
**That cannot be done honestly, and this section is the machine-checked reason.**

The existence property has three conjuncts. Stages 2–5 deliver the first two — `σ 0 = p₀`
and `π ∘ σ = γ` are exactly what `exists_bundle_horizontalLift` produces. The third is

    `∀ t, ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G`

and it is unreachable, for a reason that is structural rather than merely hard:

* `pathVelocity σ t = ⟨σ t, pathVelocity_coords σ t⟩`, and `pathVelocity_coords` is
  `Classical.choose` applied to `PathVelocityCoordsProperty P` — **a `Prop`-valued
  existential**. Proof irrelevance means the witness supplied in the proof
  (`fun _ _ _ => 0`) is *not* recoverable: nothing can prove `pathVelocity_coords` equals
  it *from the property alone*. (The axioms themselves do pin it — fatally; see § S5e.)
  The only specification available from the property is its own
  body, i.e. `Classical.choose_spec`: **the coordinates vanish on constant paths, and
  nothing more**.
* So for a non-constant `σ` the velocity is an opaque `ℕ → ℝ`, and `ω.form.apply` at an
  opaque tangent vector is an opaque Lie-algebra element.
* It cannot be rescued by choosing a different `ω`, and the reason is stronger than
  "some `ω` might be degenerate". `connectionForm_apply_coords` below proves that
  **every** connection form is the identity on coordinates at a tangent vector based at
  its own point — `reproduces_fundamental` plus the placeholder definition of
  `fundamentalVectorField` determine `ω` completely. The connection is not a parameter
  one could choose badly; on this surface it is not a parameter at all.

That turns the obstruction into an exact statement rather than an argument.
`horizontality_iff_velocity_zero` proves the third conjunct is **equivalent** to
`pathVelocity_coords σ t = fun _ => 0`, for every `ω`, every `σ`, every `t` — so the
conjunct says nothing whatever about the connection, and everything about an opaque
function. `horizontal_of_const_path` then discharges it exactly where the one available
specification reaches: constant lifts.

Together: **horizontality here is equivalent to the velocity vanishing, and the only
paths whose velocity is *known* to vanish are the constant ones.** No amount of
local-triviality structure changes that, because the obstruction lives in the axioms' own
statement, not in the bundle.

(The zero-velocity case is already in the repository as
`connectionForm_apply_zero`; it is not restated here. What is new is the *equivalence*,
which is what makes the negative result checkable rather than argued.)

**A named fraud route, recorded so it is not walked into.** The uniqueness property is
*not* vacuous — its horizontality hypotheses are satisfiable, because the constant lift
really is horizontal (`horizontal_of_const_path`), so there is no `exfalso` shortcut. But
it **is** provable on a degenerate instance class: at `Subsingleton G` or
`Subsingleton P` any two lifts are equal outright, three of its five hypotheses go
unused, and a "retirement" that quietly instantiated the enriched class at a trivial
structure group would typecheck. That would discharge the axiom while proving nothing
about parallel transport. The two-patch witness in `CrossChartLift.lean` exists partly to
make this failure mode visible: its structure group is `Multiplicative ℝ`, which is not a
subsingleton, and its transition is not `1`.

**Consequence, and the governance boundary.** Retiring the two axioms would require
either (a) proving a statement that quantifies over an opaque object — impossible, or
(b) restating them over a velocity that is a real derivative (the `mfderivWithin`
replacement the `Connection.lean` docstrings already anticipate) — which is a *change of
statement*, not a discharge. That is a level-2 restatement decision and it belongs to the
user, not to this module. A proposal is filed; nothing here retires anything.
-/

section Boundary

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-- **The connection form is the coordinate identity — it carries no information.**

    `reproduces_fundamental` says `ω(ξ_P(p)) = ξ`, and in this framework the fundamental
    vector field is *defined* as the tangent vector at `p` whose coordinates are `ξ`'s
    (`fundamentalVectorField`, a placeholder standing in for
    `d/dt|₀ exp(tξ)·p`). Those two facts together do not merely make `ω` nondegenerate —
    they **determine it completely**: at a tangent vector based at its own point, every
    connection form is the identity on coordinates.

    This is sharper than the "some `ω` might be degenerate" worry, and it points the
    other way. The connection is not a parameter one could choose badly; it is not a
    parameter at all. -/
theorem connectionForm_apply_coords (ω : ConnectionForm G P M PB) (p : P) (c : ℕ → ℝ) :
    ω.form.apply p ⟨p, c⟩ = ⟨c⟩ := by
  have h := ω.reproduces_fundamental ⟨c⟩ p
  simpa [fundamentalVectorField] using h

/-- **The horizontality conjunct says nothing about the connection.**

    Combining `connectionForm_apply_coords` with the definitional unfolding of
    `pathVelocity`, the third conjunct of `HorizontalLiftOdeExistenceProperty` is
    *equivalent* to the bare statement that the path's velocity coordinates vanish —
    for **every** `ω`, **every** `σ`, and **every** `t`.

    This is the exact form of the obstruction, and it is why no bundle-side theorem can
    reach it. `pathVelocity_coords σ t` is `Classical.choose` of a `Prop`-valued
    existential whose only content is constant-path vanishing; by proof irrelevance the
    zero witness written in that proof is unrecoverable. So the right-hand side below is
    provable exactly when `σ` is (propositionally) constant, and unreachable otherwise —
    no matter what local-triviality data the bundle carries. -/
theorem horizontality_iff_velocity_zero (ω : ConnectionForm G P M PB)
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) :
    ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G
      ↔ pathVelocity_coords σ t = fun _ => 0 := by
  rw [show pathVelocity σ t = ⟨σ t, pathVelocity_coords σ t⟩ from rfl,
    connectionForm_apply_coords ω (σ t) (pathVelocity_coords σ t)]
  constructor
  · intro h
    simpa [LieAlgebraOf.zero, LieAlgebraOf.mk.injEq] using h
  · intro h
    simp [LieAlgebraOf.zero, h]

/-- **Horizontality holds for a constant lift** — the reachable side of the boundary.

    Immediate from `horizontality_iff_velocity_zero` and the one specification
    `pathVelocity_coords` has. Read with the section docstring: horizontality is provable
    for constant lifts and unreachable otherwise, which is why the two ODE axioms cannot
    be retired by any amount of bundle-side work. -/
theorem horizontal_of_const_path (ω : ConnectionForm G P M PB) (p : P)
    (t : Set.Icc (0 : ℝ) 1) :
    ω.form.apply ((fun _ => p) t) (pathVelocity (fun _ => p) t)
      = LieAlgebraOf.zero G :=
  (horizontality_iff_velocity_zero ω (fun _ => p) t).mpr
    ((pathVelocity_coords_property P).choose_spec p t)

/-- **The uniqueness axiom is NOT conservative — it decides the opaque choice.**

    This is the sharpest thing this stage found, and it is a fact *about the axiom*, not
    about the bundle.

    `pathVelocity_coords` is `Classical.choose` of `PathVelocityCoordsProperty P`, and the
    **only** witness ever exhibited for that property — the one its own proof
    (`pathVelocity_coords_property`) uses — is the **zero** assignment. Yet on any bundle
    carrying a genuinely free action of a nontrivial group, `horizontalLift_ode_uniqueness`
    *implies that the chosen assignment is not zero*.

    Why: under the zero reading every path is horizontal (by
    `horizontality_iff_velocity_zero`), so uniqueness would identify the constant lift at
    `p₀` with the lift that jumps to `g • p₀` — contradicting freeness.

    This is not an inconsistency: the property is non-categorical, so `Classical.choose`
    may land on a non-zero witness. But it means the axiom **carries hidden content**. It
    is not the conservative "Mathlib-debt placeholder" its docstring describes; it silently
    rules out the only witness anyone has written down. Any restatement or retirement must
    account for that content rather than assume it is free.

    **Superseded in scope by § S5e:** an earlier draft added "the existence axiom has no
    such defect — only uniqueness bites". That is wrong. Existence *entails* the zero
    reading, so the two axioms contradict each other outright; see
    `ode_axiom_pair_unsatisfiable`. -/
theorem uniqueness_property_refutes_zero_witness
    (ω : ConnectionForm G P M PB) {x : M} {p₀ : P} (hp₀ : PB.proj p₀ = x)
    {g : G} (hfree : g • p₀ ≠ p₀)
    (hprop : HorizontalLiftOdeUniquenessProperty ω (fun _ => x)) :
    ∃ (s : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1),
      pathVelocity_coords s t ≠ fun _ => 0 := by
  by_contra hcon
  push_neg at hcon
  have hhoriz : ∀ (s : Set.Icc (0:ℝ) 1 → P) (t : Set.Icc (0:ℝ) 1),
      ω.form.apply (s t) (pathVelocity s t) = LieAlgebraOf.zero G :=
    fun s t => (horizontality_iff_velocity_zero ω s t).mpr (hcon s t)
  set s₁ : Set.Icc (0:ℝ) 1 → P := fun _ => p₀ with hs₁
  set s₂ : Set.Icc (0:ℝ) 1 → P := fun u => if (u : ℝ) = 0 then p₀ else g • p₀ with hs₂
  have hcov₁ : ∀ t, PB.proj (s₁ t) = x := fun _ => hp₀
  have hcov₂ : ∀ t, PB.proj (s₂ t) = x := by
    intro t; simp only [hs₂]; split
    · exact hp₀
    · rw [PB.action_preserves_fiber]; exact hp₀
  have hstart : s₁ ⟨0, by norm_num⟩ = s₂ ⟨0, by norm_num⟩ := by simp [hs₁, hs₂]
  have huniq := hprop s₁ s₂ hstart hcov₁ hcov₂
    (fun t => hhoriz s₁ t) (fun t => hhoriz s₂ t)
  have h1 := huniq ⟨1, by norm_num⟩
  simp only [hs₁, hs₂] at h1
  norm_num at h1
  exact hfree h1.symm

/- **`uniqueness_axiom_refutes_zero_witness` — DELETED s840.** It was the
   against-the-live-axiom form of `uniqueness_property_refutes_zero_witness`
   above, existing to show that the AXIOM itself carried the content. The axiom
   was deleted in s840 (DIRECTIVES.md), so the form has no referent left.

   Nothing is lost: `uniqueness_property_refutes_zero_witness` takes the
   uniqueness *property* as a hypothesis, is pure kernel, and states exactly the
   same mathematics — that on a bundle with a genuinely free action the property
   forces a non-zero velocity witness, contradicting the only witness ever
   exhibited for `PathVelocityCoordsProperty`. The hypothesis form was always the
   load-bearing one; the axiom form was the demonstration that the hypothesis was
   live in the environment, and it no longer is. -/

/-! ### S5e. THE INCONSISTENCY, AND THE CONTAINMENT APPLIED IN s787

**Status: the defect below is REAL and is NOT contained. The s787 patch FAILED.**

`prop-2026-08-04-006` was approved at option (1) and `[Nontrivial G]` was added to
`horizontalLift_ode_existence`. That closes the *original* derivation (which used
`G := PUnit`) — but an adversarial re-attack broke the patched pair by a second route,
and the second route shows **no bundle-side hypothesis can work at all**:

* `horizontality_bundle_independent` (below) — horizontality depends only on the path and
  the total space, never on the bundle. So a path certified horizontal by one bundle is
  horizontal for *every* bundle structure on the same total space.
* `horizontal_collapses_to_const_of_subsingleton_base` (below) — uniqueness over a
  **single-point base** says every horizontal path is constant, and no hypothesis on `G`
  touches that.

Combine them: take existence at a well-behaved bundle (nontrivial group, nontrivial base)
to get a horizontal lift of a *non-constant* path; transfer horizontality for free; apply
uniqueness at a point-based bundle on the same total space; conclude the path is constant.
Contradiction. Both structure groups involved are `Nontrivial`, so **strengthening the
group hypothesis on either axiom cannot help** — the biting degeneracy is on the **base**,
and it is reachable from any total space whatever.

**Therefore option (1) is not merely insufficient, it is the wrong shape of fix**, and the
`[Nontrivial G]` hypothesis bought nothing while excluding trivial-structure-group
bundles for which the classical theorem is true. The revert decision was filed as
`prop-2026-08-04-007` and **approved 2026-08-06**: session 797 removed `[Nontrivial G]`
from `horizontalLift_ode_existence` and its nine s787 consumers, restoring the pre-patch
signatures. The pair is inconsistent either way — the revert trades a useless hypothesis
for honest generality, and the original `PUnit` derivation is again expressible from the
global axioms, which is what `assert_axiom_cooccurrence_confined` (`PhysProof.lean`)
continues to pin to exactly two carriers.

The only route that removes the cause is option (2), the `mfderivWithin` restatement:
the defect exists because horizontality is a claim about `Classical.choose` instead of
about a derivative, which is exactly what makes it blind to the bundle. That road is now
open: its first brick, the chart-local derivative-based horizontality interface, is
`HorizontalVelocity.lean` (s797); consumers migrate in a later session.

---

**The original finding.**

THE TWO ODE AXIOMS WERE JOINTLY INCONSISTENT

This supersedes the weaker "not conservative" reading recorded earlier in this module.
The uniqueness axiom does not merely decide the opaque choice — the **pair** decides it
both ways.

* **Existence forces the zero reading, universally.** Instantiate the existence axiom at
  the degenerate bundle `G := PUnit`, `M := P`, `π := id`. There "σ covers γ" pins
  `σ = γ` *exactly*, so the axiom hands back the very path it was given, now certified
  horizontal — and horizontality is `pathVelocity_coords σ t = 0`
  (`horizontality_iff_velocity_zero`). Because `γ` was arbitrary, this proves
  `pathVelocity_coords σ t = fun _ => 0` for **every** `σ` and `t`.
* **Uniqueness forbids it** (`uniqueness_axiom_refutes_zero_witness`).

Together: `False`. Verified end-to-end; the closure is
`[propext, Classical.choice, horizontalLift_ode_existence, horizontalLift_ode_uniqueness,
Quot.sound, LieAlgValued1FormIsSmooth.placeholder]`.

**How it is stated here, and why.** The theorem below takes the two axioms' *statements*
as *hypotheses* rather than invoking the global axioms. That is deliberate: a global
`theorem … : False` would put a proof of `False` in the environment and quietly void every
`assert_no_sorry` and `assert_pure_kernel` downstream. The hypothesis form proves exactly
the same mathematical fact — the pair is unsatisfiable — while keeping this module's own
closure clean, which `assert_pure_kernel` below certifies.

**This is a soundness defect, not a documentation defect**, and repairing it is beyond
what a docstring pass may do: at least one of the two axioms has to change, and both have
live consumers (`horizontalLift_exists`, `horizontalLift_unique`). Filed for decision.
Anything proved from *both* axioms is vacuous; anything proved from *one* is unaffected by
this argument.

---

**s788 CORRECTION — the blast radius is NOT zero. Two declarations are vacuous today.**

Session 787 recorded, in the `prop-2026-08-04-007` rationale and in commit `1df43df2c`,
that "no live declaration's closure contains BOTH axioms (**checked**: `horizontalLift_exists`
and `parallelTransport`/`holonomy` carry existence only; `horizontalLift_unique` carries
uniqueness only)". The parenthetical asserts a verification that did not happen. A
whole-environment `collectAxioms` sweep (`PhysProof/Util/AxiomCooccurrence.lean`, s788)
over all 774,015 declarations finds **two** carriers, confirmed independently with
`#print axioms`:

| declaration | how it reaches both |
|---|---|
| `parallelTransport_const_loop` | `horizontalLift_exists` (existence) **and** `horizontalLift_unique` (uniqueness), both in its own proof |
| `holonomyGroup_one_mem`        | inherits the pair through `parallelTransport_const_loop` |

By the paragraph directly above, **both are vacuous as of this writing** — each is
derivable from `False`, so neither is evidence for its own statement. Their *statements*
are true mathematics (Kobayashi–Nomizu II.3.2); what they lack is a proof.

The seven other consumers named in s787's list do check out: `horizontalLift_exists`,
`parallelTransport`, `parallelTransport_fiber`, `parallelTransport_same_fiber`, `holonomy`,
`holonomy_spec` and `holonomyGroup` carry existence only, and `horizontalLift_unique`
carries uniqueness only. The claim was right about the design and wrong about the code —
`parallelTransport_const_loop` needs uniqueness *by construction* (it identifies the chosen
lift with the constant path), and its own docstring at `Connection.lean` says so in
English, three hundred lines below the axiom it was said not to use.

**Now enforced rather than observed.** `PhysProof.lean` carries
`assert_axiom_cooccurrence_confined … to holonomyGroup_one_mem parallelTransport_const_loop`,
which fails the build if any *further* declaration reaches both, and also fails if either
listed name stops reaching both — so the list cannot rot into a silent suppression list,
and a genuine repair is forced to update it. What was "a property of today's code that any
new theorem using both would destroy" is now a property the build checks.
-/

/-- **The degeneracy the contradiction exploited is exactly a trivial structure group.**

    If the projection is injective and the total space is inhabited, `G` is a
    subsingleton: `action_preserves_fiber` gives `π (g • p) = π p`, injectivity gives
    `g • p = p`, and `action_free` gives `g = 1`.

    This is the justification for the shape of the s787 patch. An injective projection is
    what let "σ covers γ" pin `σ = γ`, and that is available *only* when the structure
    group is trivial — so `[Nontrivial G]` excludes it precisely, without excluding
    anything else. -/
theorem subsingleton_group_of_proj_injective {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] {P M : Type*} [TopologicalSpace P] [MulAction G P]
    [TopologicalSpace M] (PB : PrincipalBundle G P M)
    (hinj : Function.Injective PB.proj) (p : P) : Subsingleton G := by
  constructor
  intro a b
  have ha : a • p = p := hinj (PB.action_preserves_fiber p a)
  have hb : b • p = p := hinj (PB.action_preserves_fiber p b)
  rw [PB.action_free p a ha, PB.action_free p b hb]

/-- **Contrapositive — the form the patch relies on.** A nontrivial structure group
    forbids an injective projection, so the degenerate instantiation is unreachable
    under `[Nontrivial G]`. -/
theorem proj_not_injective_of_nontrivial {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] [Nontrivial G] {P M : Type*} [TopologicalSpace P]
    [MulAction G P] [TopologicalSpace M] (PB : PrincipalBundle G P M) (p : P) :
    ¬ Function.Injective PB.proj := by
  intro hinj
  obtain ⟨a, b, hab⟩ := exists_pair_ne G
  exact hab ((subsingleton_group_of_proj_injective PB hinj p).allEq a b)

/-- **The existence property, at an identity bundle, forces the zero reading — for every
    path.** The degenerate bundle `G = PUnit`, `M = P`, `π = id` is what makes this bite:
    "covers `γ`" becomes `σ = γ`, so the existentially-produced lift *is* the given path,
    now certified horizontal. Stated over the property so no global axiom is invoked. -/
theorem existence_property_forces_zero {P : Type} [TopologicalSpace P]
    [MulAction PUnit.{1} P] {PB : PrincipalBundle PUnit.{1} P P} (hproj : ∀ p, PB.proj p = p)
    (ω : ConnectionForm PUnit.{1} P P PB)
    (σ₀ : Set.Icc (0:ℝ) 1 → P) (t : Set.Icc (0:ℝ) 1)
    (hex : HorizontalLiftOdeExistenceProperty ω σ₀ (σ₀ ⟨0, by norm_num⟩) (hproj _)) :
    pathVelocity_coords σ₀ t = fun _ => 0 := by
  obtain ⟨σ, _, hcov, hhor⟩ := hex
  have hσ : σ = σ₀ := funext fun u => by have h := hcov u; rwa [hproj] at h
  have h := (horizontality_iff_velocity_zero ω σ t).mp (hhor t)
  rwa [hσ] at h

/-- **HORIZONTALITY DOES NOT SEE THE BUNDLE.** Two connection forms on *any* two
    principal-bundle structures that merely share a total space `P` agree, pointwise,
    about which paths are horizontal — because by `horizontality_iff_velocity_zero` each
    side reduces to the same bundle-free statement `pathVelocity_coords σ t = 0`.

    **This is why no hypothesis on the bundle can repair the inconsistency.** The two
    axioms need not be instantiated at the same bundle. One may take existence at a
    well-behaved bundle (nontrivial group, nontrivial base) to obtain a horizontal path,
    transfer horizontality across this lemma for free, and then apply uniqueness at a
    *degenerate* bundle on the same total space — one whose base is a single point, where
    "covers γ" is vacuous and uniqueness collapses every horizontal path to a constant.

    That is exactly how the s787 `[Nontrivial G]` containment was defeated. The
    degeneracy that bites is on the **base**, not on the group, and it is reachable from
    any total space whatever. -/
theorem horizontality_bundle_independent
    {G₁ : Type*} [Group G₁] [TopologicalSpace G₁] [IsTopologicalGroup G₁]
    {G₂ : Type*} [Group G₂] [TopologicalSpace G₂] [IsTopologicalGroup G₂]
    {P : Type*} [TopologicalSpace P] [MulAction G₁ P] [MulAction G₂ P]
    {M₁ M₂ : Type*} [TopologicalSpace M₁] [TopologicalSpace M₂]
    {PB₁ : PrincipalBundle G₁ P M₁} {PB₂ : PrincipalBundle G₂ P M₂}
    (ω₁ : ConnectionForm G₁ P M₁ PB₁) (ω₂ : ConnectionForm G₂ P M₂ PB₂)
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) :
    ω₁.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G₁
      ↔ ω₂.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G₂ :=
  (horizontality_iff_velocity_zero ω₁ σ t).trans
    (horizontality_iff_velocity_zero ω₂ σ t).symm

/-- **Uniqueness over a single-point base collapses horizontal to constant.** When the
    base is a subsingleton the `covers` hypotheses of the uniqueness property are free, so
    the property says outright that any horizontal path starting at `p₀` *is* the constant
    path at `p₀`. No hypothesis on the structure group prevents this — the group may be as
    nontrivial as you like. -/
theorem horizontal_collapses_to_const_of_subsingleton_base
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    [Subsingleton M] {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    {x : M} (huniq : HorizontalLiftOdeUniquenessProperty ω (fun _ => x))
    (σ : Set.Icc (0 : ℝ) 1 → P)
    (hhor : ∀ t, ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G)
    (t : Set.Icc (0 : ℝ) 1) :
    σ t = σ ⟨0, by norm_num⟩ := by
  have hconstlift : ∀ u, ω.form.apply ((fun _ => σ ⟨0, by norm_num⟩) u)
      (pathVelocity (fun _ => σ ⟨0, by norm_num⟩) u) = LieAlgebraOf.zero G :=
    fun u => horizontal_of_const_path ω _ u
  exact huniq σ (fun _ => σ ⟨0, by norm_num⟩) rfl
    (fun _ => Subsingleton.elim _ _) (fun _ => Subsingleton.elim _ _)
    hhor hconstlift t

/-- **THE PAIR IS UNSATISFIABLE.** Both axioms' statements, over a common total space
    `P`, yield `False`: existence (at an identity bundle) forces the opaque velocity to
    vanish everywhere, uniqueness (at any bundle with a genuinely moved point) forbids it.

    No global axiom is invoked, so this module's own closure stays pure — see
    `assert_pure_kernel` below. The content is precisely that the two `Connection.lean`
    axioms cannot both be true. -/
theorem ode_axiom_pair_unsatisfiable {P : Type} [TopologicalSpace P]
    [MulAction PUnit.{1} P] {PB : PrincipalBundle PUnit.{1} P P} (hproj : ∀ p, PB.proj p = p)
    (ω : ConnectionForm PUnit.{1} P P PB)
    (hex : ∀ σ₀ : Set.Icc (0:ℝ) 1 → P,
      HorizontalLiftOdeExistenceProperty ω σ₀ (σ₀ ⟨0, by norm_num⟩) (hproj _))
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {M : Type*} [TopologicalSpace M] [MulAction G P]
    {PB' : PrincipalBundle G P M} (ω' : ConnectionForm G P M PB')
    {x : M} {p₀ : P} (hp₀ : PB'.proj p₀ = x) {g : G} (hfree : g • p₀ ≠ p₀)
    (huniq : HorizontalLiftOdeUniquenessProperty ω' (fun _ => x)) :
    False := by
  obtain ⟨s, t, hs⟩ := uniqueness_property_refutes_zero_witness ω' hp₀ hfree huniq
  exact hs (existence_property_forces_zero hproj ω s t (hex s))

end Boundary

assert_no_sorry exists_solOde
assert_no_sorry exists_bundle_horizontalLift
assert_no_sorry exists_bundle_horizontalLift_from
assert_no_sorry CrossChartWitness.exists_bundle_horizontalLift_twoPatch
assert_no_sorry connectionForm_apply_coords
assert_no_sorry horizontality_iff_velocity_zero
assert_no_sorry horizontal_of_const_path
assert_no_sorry uniqueness_property_refutes_zero_witness
assert_no_sorry existence_property_forces_zero
assert_no_sorry ode_axiom_pair_unsatisfiable
assert_no_sorry horizontality_bundle_independent
assert_no_sorry horizontal_collapses_to_const_of_subsingleton_base
assert_no_sorry subsingleton_group_of_proj_injective
assert_no_sorry proj_not_injective_of_nontrivial

/-! ### Control pins (the s771 supersession idiom, negative half only)

s771's precedent for an axiom that a new theorem *partially* displaces is supersession
**without deletion**: a negative closure pin on the superseding theorem, plus a positive
presence pin next to the axiom that fires when its last consumer disappears.

Only the **negative** half is appropriate here, and the asymmetry is the point. These pins
certify that the new bundle-level lift owes nothing to the two ODE axioms it was supposed
to displace — it is built from Stages 1–4 and Mathlib alone. They do **not** certify that
it displaces them, because it does not: `§ S5d` shows the third conjunct is out of reach
for a reason no bundle-side theorem can address. Writing the positive presence pin now
would assert a supersession that has not happened.

`assert_pure_kernel` is the strongest available statement: no PhysProof axiom of any
kind, no Mathlib-debt axiom, no `sorryAx` — only `propext`, `Classical.choice`,
`Quot.sound`. It subsumes the two named pins, which are kept anyway because they name the
specific axioms this stage was chartered to retire, and a future refactor that quietly
routed the lift through one of them should fail loudly at exactly that name. -/

assert_pure_kernel exists_solOde
assert_pure_kernel exists_bundle_horizontalLift
assert_pure_kernel exists_bundle_horizontalLift_from
assert_pure_kernel connectionForm_apply_coords
assert_pure_kernel horizontality_iff_velocity_zero
assert_pure_kernel horizontal_of_const_path
-- The unsatisfiability results take the axioms' STATEMENTS as hypotheses, never the
-- axioms themselves — so proving the pair inconsistent does not itself import the
-- inconsistency. These two pins are what make that claim checkable rather than asserted.
assert_pure_kernel existence_property_forces_zero
assert_pure_kernel uniqueness_property_refutes_zero_witness
assert_pure_kernel ode_axiom_pair_unsatisfiable
assert_pure_kernel horizontality_bundle_independent
assert_pure_kernel horizontal_collapses_to_const_of_subsingleton_base
assert_pure_kernel subsingleton_group_of_proj_injective
assert_pure_kernel proj_not_injective_of_nontrivial
assert_pure_kernel CrossChartWitness.exists_bundle_horizontalLift_twoPatch

assert_not_axiom_matching exists_bundle_horizontalLift uses
  "PhysProof.horizontalLift_ode_existence"
assert_not_axiom_matching exists_bundle_horizontalLift uses
  "PhysProof.horizontalLift_ode_uniqueness"
assert_not_axiom_matching exists_bundle_horizontalLift_from uses
  "PhysProof.horizontalLift_ode_existence"
assert_not_axiom_matching exists_bundle_horizontalLift_from uses
  "PhysProof.horizontalLift_ode_uniqueness"
assert_not_axiom_matching horizontal_of_const_path uses
  "PhysProof.horizontalLift_ode_existence"

-- [RETIRED s840] The one positive pin in this module recorded that
-- `uniqueness_axiom_refutes_zero_witness` genuinely drew its content FROM the
-- uniqueness axiom. Both the axiom and that theorem are now gone; the pin is
-- retired with them rather than left to pass vacuously. Its own error message
-- named this case exactly ("if that axiom was renamed or retired, update the
-- paired pins — they may now be vacuous"), which is how the deletion was caught.

/-! ## Inline tests (`#check` / `example`) -/

#check @exists_solOde
#check @exists_bundle_horizontalLift
#check @exists_bundle_horizontalLift_from
#check @CrossChartWitness.exists_bundle_horizontalLift_twoPatch
#check @connectionForm_apply_coords
#check @horizontality_iff_velocity_zero
#check @horizontal_of_const_path

end PhysProof
