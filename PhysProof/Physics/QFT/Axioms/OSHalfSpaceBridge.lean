/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: os_halfspace_bridge
label: Positive Euclidean time, two definitions joined
phase: 3
difficulty: easy
blocks:
blockedBy: refl_pos, os_axioms
desc: A pure-kernel bridge between the two definitions of the positive-time half-space on the Osterwalder-Schrader road. ReflPos.positiveTimeHalfSpace (ReflectionPositivity.lean, written through EuclideanSpace.equiv) and positiveHalfSpace (OsterwalderSchrader.lean, written by direct coordinate application) are proved to be the same set, with the membership iff and the support-hypothesis form the OSTheory fields use. Controls fix what the set is not: it is nonempty and not everything, and it differs from the closed half-space, the negative-time half-space and a spatial half-space.
relevance: Reflection positivity (OS2) is stated on test functions supported in positive Euclidean time. The tree carries that region twice, in two modules neither of which imports the other, and Reconstruction.lean already passes proofs about one to goals about the other by definitional unfolding with no named theorem in between. This file names the identification so a change to either definition fails here instead of silently downstream.
ref: PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean, PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean, PhysProof/Physics/QFT/Axioms/Reconstruction.lean
links:
  - Osterwalder & Schrader, Axioms for Euclidean Green's functions, CMP 31 (1973) | https://doi.org/10.1007/BF01645738 | paper
  - Glimm & Jaffe, Quantum Physics, Ch. 6 | https://doi.org/10.1007/978-1-4612-4728-9 | book
integrity: 100
findings: 0
contagion: 0
---
# OS half-space bridge

`ReflPos.positiveTimeHalfSpace = positiveHalfSpace`, pure kernel, with boundary, sign and
coordinate controls.
-/

/- NARRATIVE
The Osterwalder-Schrader road needs one region of Euclidean spacetime above all others: the
positive-time half-space `{x ∈ ℝ⁴ | x₀ > 0}`. Reflection positivity is a statement about
test functions supported there, and the physical Hilbert space is built from them. The tree
defines that region twice. `ReflectionPositivity.lean` (the functional-integral layer) writes
`{x | 0 < EuclideanSpace.equiv (Fin 4) ℝ x 0}`, reading the time coordinate through the
continuous linear equivalence `EuclideanSpace ℝ (Fin 4) ≃L[ℝ] (Fin 4 → ℝ)`.
`OsterwalderSchrader.lean` (the axioms layer) writes `{x | x 0 > 0}`, applying the point
directly. Neither module imports the other, so no theorem could state the identification
until a module imported both; the s756 two-name sweep found the pair and proposal
prop-2026-07-29-004 (approved 2026-08-06) asked for the bridge.

The hinge is definitional. In this Mathlib, `EuclideanSpace.equiv` is
`PiLp.continuousLinearEquiv 2 ℝ _`, whose underlying function is `WithLp.ofLp`, and the
application `x 0` on `EuclideanSpace4` elaborates to `WithLp.ofLp x 0`; `a > b` is notation
for `b < a`. Both membership predicates therefore reduce to the same proposition
`0 < WithLp.ofLp x 0`, and `Iff.rfl` closes each coordinate form. That is also why
`Reconstruction.lean` could already hand a proof of `x ∈ positiveTimeHalfSpace` to a goal
`x ∈ positiveHalfSpace` (`exact f.prop x hx`, inside `OS_contraction_property`) without
any lemma: the identification was being used, but never stated. The value of this file is the
statement, and the controls that make it checkable: if either definition is edited (another
index, `≤` for `<`, a different coordinate map), the bridge or a control here stops
compiling.

The controls answer "is this the degenerate model?" (both sides empty, or both everything,
would make any set equality true): the unit time point `(1, 0, 0, 0)` is in the set and the
origin is not. Three mutants of the definition are refuted outright: the closed half-space
`{0 ≤ x₀}` (witness: the origin), the negative-time half-space `{x₀ < 0}` (witness: the unit
time point), and a spatial half-space `{0 < x₁}` (witness: the unit time point, whose `x₁` is
`0`). A support-level control shows the boundary is load-bearing for test functions too: the
indicator of the origin is supported in the closed half-space but not in positive time.
Finally the reflection `θ` of `ReflectionPositivity.lean` is checked against the bridged set:
`θ x ∈ positiveHalfSpace ↔ x₀ < 0`, the pointwise content of the docstring claim there that
`θ` swaps the positive- and negative-time half-spaces.
-/

/- PLAIN
Physicists who rebuild quantum theory from "imaginary time" calculations need to talk about
the future half of spacetime: every point whose time coordinate is positive. This project had
written that half twice, in two different files, in two slightly different notations, and
other proofs were already treating the two as the same thing without ever saying so. This
file proves they are the same set of points, and then checks that the proof is not passing
for a cheap reason: the set really contains a point (one second in the future, at the
origin of space) and really leaves one out (the present instant at the origin), and it is
not the half that includes the present, not the past half, and not a half cut along a space
direction instead of time.
confidence: 85
breaks: "The future half" here is a flat four-dimensional Euclidean region with an open
boundary; it carries no causal structure, and nothing in this file says anything about
reflection positivity itself, only about the region where it is posed. The two definitions
agree by unfolding, so the proof is short; the work is in naming it and testing its edges.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="8" x2="40" y2="72" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <rect x="43" y="12" width="29" height="56" stroke="var(--green)"/>
  <rect x="45" y="14" width="25" height="52" stroke="var(--text2)" stroke-dasharray="2 3"/>
  <circle cx="57" cy="40" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="23" cy="40" r="3" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="2.4" stroke="var(--amber)"/>
  <path d="M26 46 q14 10 28 0" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Osterwalder, K. & Schrader, R., "Axioms for Euclidean Green's functions", CMP 31 (1973) 83-112
  doi: 10.1007/BF01645738
  "Reflection positivity is posed on test functions supported in positive Euclidean time"

TEXTBOOK: Glimm, J. & Jaffe, A., "Quantum Physics: A Functional Integral Point of View", 2nd ed. (Springer, 1987)
  url: https://doi.org/10.1007/978-1-4612-4728-9
  "Ch. 6 — the positive-time half-space and the OS inner product"

REFERENCE: PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean
  "positiveTimeHalfSpace, supportedInPositiveTime, euclideanTimeReflection, unitTimePoint, unitTimePoint_mem (read only)"

REFERENCE: PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean
  "EuclideanSpace4, positiveHalfSpace; the support form used by OSTheory.temperedness (read only)"
-/

import PhysProof.Analysis.FunctionalIntegral.ReflectionPositivity
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The two positive-time half-spaces of the OS road are one set

One-line answer: `ReflPos.positiveTimeHalfSpace = positiveHalfSpace`; both are
`{x ∈ ℝ⁴ | 0 < x₀}`, the identification is definitional, and it is now a named theorem
with controls.

## Main definitions

None. The file only relates existing definitions.

## Main results

* `mem_positiveTimeHalfSpace_iff`, `mem_positiveHalfSpace_iff` — each definition, read as
  `0 < x 0` in the time coordinate `x 0 = WithLp.ofLp x 0`.
* `mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace` — the membership iff.
* `positiveTimeHalfSpace_eq_positiveHalfSpace` — the set equality.
* `supportedInPositiveTime_iff_forall_mem_positiveHalfSpace` — `ReflPos.supportedInPositiveTime f`
  is exactly the support hypothesis `∀ x, f x ≠ 0 → x ∈ positiveHalfSpace` that
  `OSTheory.temperedness` and `OSReconstructionTwoPointTie` take.
* `euclideanTimeReflection_mem_positiveHalfSpace_iff` — `θ x ∈ positiveHalfSpace ↔ x 0 < 0`
  for the reflection `θ` of `ReflectionPositivity.lean`.
* Controls: `positiveHalfSpace_nonempty_ne_univ`, `zero_notMem_positiveHalfSpace`,
  `positiveHalfSpace_ne_closedHalfSpace`, `positiveHalfSpace_ne_negativeTimeHalfSpace`,
  `positiveHalfSpace_ne_spatialHalfSpace`, `originIndicator_closed_not_supportedInPositiveTime`.

## Why this matters

Reflection positivity (OS2) is posed on test functions supported in positive Euclidean time,
and the reconstructed Hilbert space is built from them. The functional-integral layer and
the OS-axioms layer each define that region, and `Reconstruction.lean`, which imports both,
already uses the identification by definitional unfolding. A named theorem turns that silent
reliance into a checked one: if either definition changes, this file fails to compile.

## Where it breaks

* The equality is definitional (`Iff.rfl` on the coordinate forms). The file adds no
  mathematical content beyond naming it and testing its edges; it is a guard, not a result
  about quantum fields.
* It does not unify or re-home the two definitions: both remain, and other code may keep
  using either. It does not bridge the two time reflections (`timeReflection` in
  OsterwalderSchrader.lean and `ReflPos.euclideanTimeReflection`); that identification is a
  `private` theorem of Reconstruction.lean and is not re-exported here.
* `euclideanTimeReflection_mem_positiveHalfSpace_iff` is the pointwise (preimage) form of
  "θ swaps the half-spaces"; no image-equality statement is made.
* Nothing here proves reflection positivity, OS reconstruction or any property of a Schwinger
  function, and no open target is closed.
* Read-only dependency on `ReflPos.positiveTimeHalfSpace`, `ReflPos.supportedInPositiveTime`,
  `ReflPos.euclideanTimeReflection`, `ReflPos.unitTimePoint`, `ReflPos.unitTimePoint_mem`,
  `EuclideanSpace4` and `positiveHalfSpace`. If any of them is redefined, re-check this file.

Provenance: task claude-os-halfspace-bridge-2026-11-15 (session 1061 worker), executing item 1
of proposal prop-2026-07-29-004 (approved 2026-08-06); the pair was found by
`scripts/detect-two-name-objects.py` in s756.
-/

set_option autoImplicit false

namespace PhysProof

/-! ### The two definitions, each read in the time coordinate -/

/-- **`ReflPos.positiveTimeHalfSpace` in coordinates.** A point lies in the
functional-integral layer's positive-time half-space iff its time coordinate `x 0` is
positive. Definitional: `EuclideanSpace.equiv (Fin 4) ℝ` is `PiLp.continuousLinearEquiv`,
whose function is `WithLp.ofLp`, and `x 0` is `WithLp.ofLp x 0`. -/
theorem mem_positiveTimeHalfSpace_iff (x : EuclideanSpace4) :
    x ∈ ReflPos.positiveTimeHalfSpace ↔ 0 < x 0 :=
  Iff.rfl

/-- **`positiveHalfSpace` in coordinates.** A point lies in the OS-axioms layer's
positive half-space iff its time coordinate `x 0` is positive. Definitional: the set is
written `{x | x 0 > 0}` and `a > b` is notation for `b < a`. -/
theorem mem_positiveHalfSpace_iff (x : EuclideanSpace4) :
    x ∈ positiveHalfSpace ↔ 0 < x 0 :=
  Iff.rfl

/-! ### The bridge -/

/-- **Membership bridge.** A point of ℝ⁴ is in the functional-integral layer's
positive-time half-space exactly when it is in the OS-axioms layer's positive half-space.

What this does not prove: anything about functions or measures on these sets; it relates
two definitions of one region. -/
theorem mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace (x : EuclideanSpace4) :
    x ∈ ReflPos.positiveTimeHalfSpace ↔ x ∈ positiveHalfSpace :=
  (mem_positiveTimeHalfSpace_iff x).trans (mem_positiveHalfSpace_iff x).symm

/-- **The two positive-time half-spaces of the OS road are the same set**, both equal to
`{x ∈ ℝ⁴ | 0 < x₀}`. `ReflPos.positiveTimeHalfSpace` (ReflectionPositivity.lean) and
`positiveHalfSpace` (OsterwalderSchrader.lean) are written in two notations in two modules
that do not import each other; this is the named identification.

What this does not prove: that the two definitions should stay separate or be merged; it
only states that, as written, they agree. -/
theorem positiveTimeHalfSpace_eq_positiveHalfSpace :
    ReflPos.positiveTimeHalfSpace = positiveHalfSpace :=
  Set.ext mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace

/-- **Support bridge.** `ReflPos.supportedInPositiveTime f` (the hypothesis of the
`ReflectionPositive` fields) is exactly the support hypothesis
`∀ x, f x ≠ 0 → x ∈ positiveHalfSpace` that `OSTheory.temperedness` and
`OSReconstructionTwoPointTie` take, so a function certified on one side can be passed to
the other by this iff rather than by definitional unfolding. -/
theorem supportedInPositiveTime_iff_forall_mem_positiveHalfSpace (f : EuclideanSpace4 → ℝ) :
    ReflPos.supportedInPositiveTime f ↔ ∀ x, f x ≠ 0 → x ∈ positiveHalfSpace := by
  rw [ReflPos.supportedInPositiveTime, positiveTimeHalfSpace_eq_positiveHalfSpace]

/-! ### The reflection against the bridged set -/

/-- The time coordinate of `θ x` is `-(x 0)`, for the reflection `θ` of
ReflectionPositivity.lean. -/
theorem euclideanTimeReflection_apply_zero (x : EuclideanSpace4) :
    ReflPos.euclideanTimeReflection x 0 = -(x 0) := by
  simp [ReflPos.euclideanTimeReflection]

/-- **`θ` sends a point into the positive half-space iff the point has negative time.**
This is the pointwise (preimage) content of the docstring claim in ReflectionPositivity.lean
that `θ` swaps the positive- and negative-time half-spaces, now stated against the
OS-axioms layer's `positiveHalfSpace`.

What this does not prove: an image equality, or anything about the other reflection
`timeReflection` of OsterwalderSchrader.lean. -/
theorem euclideanTimeReflection_mem_positiveHalfSpace_iff (x : EuclideanSpace4) :
    ReflPos.euclideanTimeReflection x ∈ positiveHalfSpace ↔ x 0 < 0 := by
  rw [mem_positiveHalfSpace_iff, euclideanTimeReflection_apply_zero, neg_pos]

/-! ### Controls: the set is not degenerate, and the bridge would catch a mutant -/

/-- The unit time point `(1, 0, 0, 0)` has time coordinate `1`. -/
theorem unitTimePoint_apply_zero : ReflPos.unitTimePoint 0 = 1 := by
  simp [ReflPos.unitTimePoint]

/-- The unit time point `(1, 0, 0, 0)` has first spatial coordinate `0`. -/
theorem unitTimePoint_apply_one : ReflPos.unitTimePoint 1 = 0 := by
  simp [ReflPos.unitTimePoint]

/-- **Transport across the bridge.** `ReflPos.unitTimePoint_mem` (stated for
`ReflPos.positiveTimeHalfSpace`) carried to the OS-axioms layer's `positiveHalfSpace` by
rewriting with the bridge. -/
theorem unitTimePoint_mem_positiveHalfSpace : ReflPos.unitTimePoint ∈ positiveHalfSpace :=
  positiveTimeHalfSpace_eq_positiveHalfSpace ▸ ReflPos.unitTimePoint_mem

/-- **Boundary control.** The origin, at time `0`, is not in the open half-space. -/
theorem zero_notMem_positiveHalfSpace : (0 : EuclideanSpace4) ∉ positiveHalfSpace := by
  rw [mem_positiveHalfSpace_iff]
  simp

/-- **Degenerate-model control.** The bridged set is neither empty nor all of ℝ⁴, so the
set equality is not the trivial agreement of two empty (or two full) sets. -/
theorem positiveHalfSpace_nonempty_ne_univ :
    positiveHalfSpace.Nonempty ∧ positiveHalfSpace ≠ Set.univ :=
  ⟨⟨_, unitTimePoint_mem_positiveHalfSpace⟩,
   fun h => zero_notMem_positiveHalfSpace (h ▸ Set.mem_univ _)⟩

/-- **Mutant control 1, closed boundary.** The positive half-space is not the closed
half-space `{0 ≤ x₀}`: the origin separates them. A definition edited from `<` to `≤`
would be caught here. -/
theorem positiveHalfSpace_ne_closedHalfSpace :
    positiveHalfSpace ≠ {x : EuclideanSpace4 | 0 ≤ x 0} := by
  intro h
  have h0 : (0 : EuclideanSpace4) ∈ {x : EuclideanSpace4 | 0 ≤ x 0} := by simp
  rw [← h] at h0
  exact zero_notMem_positiveHalfSpace h0

/-- **Mutant control 2, sign.** The positive half-space is not the negative-time
half-space `{x₀ < 0}`: the unit time point separates them. -/
theorem positiveHalfSpace_ne_negativeTimeHalfSpace :
    positiveHalfSpace ≠ {x : EuclideanSpace4 | x 0 < 0} := by
  intro h
  have h1 := unitTimePoint_mem_positiveHalfSpace
  rw [h] at h1
  change ReflPos.unitTimePoint 0 < 0 at h1
  rw [unitTimePoint_apply_zero] at h1
  norm_num at h1

/-- **Mutant control 3, coordinate.** The positive half-space is not the spatial
half-space `{0 < x₁}`: the unit time point, with `x₁ = 0`, separates them. A definition
edited to read another coordinate would be caught here. -/
theorem positiveHalfSpace_ne_spatialHalfSpace :
    positiveHalfSpace ≠ {x : EuclideanSpace4 | 0 < x 1} := by
  intro h
  have h1 := unitTimePoint_mem_positiveHalfSpace
  rw [h] at h1
  change 0 < ReflPos.unitTimePoint 1 at h1
  rw [unitTimePoint_apply_one] at h1
  exact lt_irrefl _ h1

/-- **Support control.** The indicator of the origin is supported in the closed
half-space `{0 ≤ x₀}` but not in positive time: the open boundary of the bridged set is
load-bearing for the support predicate that reflection positivity is posed on. -/
theorem originIndicator_closed_not_supportedInPositiveTime :
    (∀ x : EuclideanSpace4,
        ({0} : Set EuclideanSpace4).indicator (1 : EuclideanSpace4 → ℝ) x ≠ 0 → 0 ≤ x 0) ∧
      ¬ ReflPos.supportedInPositiveTime
          (({0} : Set EuclideanSpace4).indicator (1 : EuclideanSpace4 → ℝ)) := by
  refine ⟨fun x hx => ?_, fun h => ?_⟩
  · have hx0 : x = 0 := by
      by_contra hne
      exact hx (Set.indicator_of_notMem (by simpa using hne) _)
    subst hx0
    simp
  · refine zero_notMem_positiveHalfSpace
      ((supportedInPositiveTime_iff_forall_mem_positiveHalfSpace _).1 h 0 ?_)
    simp

-- Inline sanity checks (Core Principle 6).
#check @positiveTimeHalfSpace_eq_positiveHalfSpace
#check @mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace
#check @supportedInPositiveTime_iff_forall_mem_positiveHalfSpace
#check @euclideanTimeReflection_mem_positiveHalfSpace_iff

/-- The bridge used left to right on a concrete point: `(2, 0, 0, 0)`, certified in the
functional-integral layer's half-space, lands in the OS-axioms layer's. -/
example : EuclideanSpace.single (0 : Fin 4) (2 : ℝ) ∈ positiveHalfSpace := by
  refine (mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace _).1 ?_
  rw [mem_positiveTimeHalfSpace_iff]
  simp

/-- The bridge used right to left on a concrete point: `(-3, 0, 0, 0)` is outside the
OS-axioms layer's half-space, hence outside the functional-integral layer's. -/
example : EuclideanSpace.single (0 : Fin 4) (-3 : ℝ) ∉ ReflPos.positiveTimeHalfSpace := by
  rw [mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace, mem_positiveHalfSpace_iff]
  simp

/-- A `ReflPos` support certificate supplies the hypothesis shape of
`OSTheory.temperedness` with no unfolding at the call site. -/
example (f : EuclideanSpace4 → ℝ) (hf : ReflPos.supportedInPositiveTime f) :
    ∀ x, f x ≠ 0 → x ∈ positiveHalfSpace :=
  (supportedInPositiveTime_iff_forall_mem_positiveHalfSpace f).1 hf

/-- `θ` moves the unit time point out of the positive half-space, as the reflection
statement predicts for a point of positive time. -/
example : ReflPos.euclideanTimeReflection ReflPos.unitTimePoint ∉ positiveHalfSpace := by
  rw [euclideanTimeReflection_mem_positiveHalfSpace_iff, unitTimePoint_apply_zero]
  norm_num

-- ============================================================
-- Mechanical-honesty guards: every declaration here rests on Lean's three standard
-- axioms alone (no project axiom, no sorry).
assert_pure_kernel mem_positiveTimeHalfSpace_iff
assert_pure_kernel mem_positiveHalfSpace_iff
assert_pure_kernel mem_positiveTimeHalfSpace_iff_mem_positiveHalfSpace
assert_pure_kernel positiveTimeHalfSpace_eq_positiveHalfSpace
assert_pure_kernel supportedInPositiveTime_iff_forall_mem_positiveHalfSpace
assert_pure_kernel euclideanTimeReflection_apply_zero
assert_pure_kernel euclideanTimeReflection_mem_positiveHalfSpace_iff
assert_pure_kernel unitTimePoint_apply_zero
assert_pure_kernel unitTimePoint_apply_one
assert_pure_kernel unitTimePoint_mem_positiveHalfSpace
assert_pure_kernel zero_notMem_positiveHalfSpace
assert_pure_kernel positiveHalfSpace_nonempty_ne_univ
assert_pure_kernel positiveHalfSpace_ne_closedHalfSpace
assert_pure_kernel positiveHalfSpace_ne_negativeTimeHalfSpace
assert_pure_kernel positiveHalfSpace_ne_spatialHalfSpace
assert_pure_kernel originIndicator_closed_not_supportedInPositiveTime
-- ============================================================

end PhysProof
