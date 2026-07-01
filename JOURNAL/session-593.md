# Session 593 — essential self-adjointness ⇔ self-adjoint closure, and a self-adjoint `D̄`

## Goal

Iteration 6. Close the characterization opened in s592: prove the **forward**
direction `T.IsEssSelfAdjoint → (closure T).IsSelfAdjoint`, giving the full
**`IsEssSelfAdjoint ↔ closure self-adjoint`** equivalence — then cash it out on the
concrete diagonal/number operator, whose essential self-adjointness (s585, Nelson)
now yields a genuine *self-adjoint* `D̄` / `N̄`: the operator the full spectrum
`σ(D̄) = closure{λₖ}` lives on.

## What we proved

In `Closure.lean` (+2) and `DiagonalOperatorSpectrum.lean` (+2):

- **`isSelfAdjoint_closure_of_isEssSelfAdjoint`** — the forward direction. The
  abstract minimal closed self-adjoint extension `T_bar` of `IsEssSelfAdjoint`
  *coincides* with the concrete `closure T`: both are minimal closed extensions of
  `T`, so by **mutual minimality** their graphs are mutually included, hence equal,
  hence (by `UnboundedOperator.ext`) `closure T = T_bar` — and `T_bar` is
  self-adjoint by hypothesis. Axiom-free.
- **`isEssSelfAdjoint_iff_closure_isSelfAdjoint`** — the omnibus `↔` (closable `T`),
  pairing s592's reverse with this forward. Axiom-free.
- **`diagOp_closure_isSelfAdjoint`** — `D̄ = closure (diagOp λ)` is self-adjoint,
  from `diagOp_isEssSelfAdjoint` (s585) via the forward direction.
- **`numberOperator_closure_isSelfAdjoint`** — `N̄` is a genuine self-adjoint
  `UnboundedOperator`.

## The honest footprint split (the point of the session)

`#print axioms` makes the honesty visible and *exact*:

- `isEssSelfAdjoint_iff_closure_isSelfAdjoint`, `isSelfAdjoint_closure_of_isEssSelfAdjoint`:
  `[propext, Classical.choice, Quot.sound]` — **axiom-free.** The general theory
  (closure exists, is minimal, ⇔ self-adjoint) rests on nothing but Lean.
- `numberOperator_closure_isSelfAdjoint`:
  `[propext, Classical.choice, Quot.sound, nelson_analytic_vector_ess_self_adjoint_axiom]`
  — honestly inherits Nelson, because the *specific* operator's essential
  self-adjointness (s585) does. The one physics axiom enters only at the concrete
  physics result, never in the abstract scaffolding.

This is the project's culture in one `#print axioms`: the machinery is clean; the
physics carries its one declared debt, in the open.

## What worked / what didn't

- **Worked — mutual minimality is the whole proof.** `IsEssSelfAdjoint` bundles a
  minimality clause; `closure_isMinimal` (s592) is the matching one. Feed each
  operator into the other's minimality and the graphs pin each other; `ext` finishes.
  ~8 lines, no errors.
- **Worked — the abstract existential became a concrete identity.** s585 produced
  `∃ T_bar, …`; this session proves that `T_bar` *is* `closure T`. The existential
  witness is no longer anonymous — it is the operator s591 built.
- **Clean import wiring.** `DiagonalOperatorSpectrum` gained a `Closure` import (no
  cycle: `Closure` sits on the `Adjoint`/`Basic` spine that the diagonal files
  also sit above).

## Proof patterns discovered

- **Two minimality clauses collapse an existential to an identity.** When a
  predicate is "∃ minimal X with property P" and you have a *concrete* minimal Y,
  mutual minimality (X ≤ Y and Y ≤ X) + an extensionality lemma give X = Y, so Y
  inherits P. This pins abstract existence to a named object — and is what lets the
  concrete closure absorb the abstract `IsEssSelfAdjoint` witness.

## Difficulty calibration

Predicted: clean composition. Actual: matched — the forward direction was the
8-line mutual-minimality argument anticipated in s592's open question, and the
`ext`-from-graph-equality concern there resolved trivially (self-adjointness rode
along once the operators were proved equal, since `=` transports everything).

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I*, VIII.2,
  Theorem VIII.3 — `T` essentially self-adjoint ⇔ `T̄` self-adjoint ⇔ `T` has a
  *unique* self-adjoint extension. This session formalizes the first equivalence
  with a constructive closure.
- **E. Nelson**, *Analytic vectors*, Ann. of Math. **70** (1959) — the axiom the
  concrete `N̄` self-adjointness inherits (general symmetric-`T` case).

## In plain language
Picture an operator as an oddly shaped object first sketched on only a small patch of paper (its "core"); to use it in physics you must fill that sketch out to its complete, closed-up form. Two recipes each promise "the tightest closed completion that still contains the original sketch": one is a pure existence guarantee (an earlier theorem says such a completion exists but never hands you the object), the other builds the completion by hand (the "closure"). This session shows each completion fits inside the other, so by mutual tightness they must be one and the same drawing — which lets the hand-built version inherit the perfect self-matching balance ("self-adjointness") that only the abstract one had been promised. Cashed out on the particle-counting "number operator," this turns an anonymous "some balanced operator exists" into a concrete, named, balanced object the rest of the machinery can finally pick up and use.
Analogy confidence: 75/100

## How this connects to the bigger picture

This is the keystone of the s588→s593 unbounded-operator arc. The pieces now form a
single span: `D` has point spectrum `{λₖ}` on its core (s588); `D` is essentially
self-adjoint (s585, Nelson); `closure D = D̄` exists and is closed (s591) and
minimal (s592); and now `D̄` is *self-adjoint* (s593). Self-adjointness is the
hypothesis the spectral theorem, Stone's theorem, and the PVM all require — so
`D̄` is finally the kind of operator the rest of the unbounded pipeline can consume.
The last unbuilt rung is the full spectrum `σ(D̄) = closure{λₖ}` via the bounded
resolvent — now stateable, because `D̄` is a concrete self-adjoint operator.

## What should happen next

- **The full spectrum** `σ(D̄) = closure{λₖ}`: build the bounded resolvent
  `(D̄ − z)⁻¹` (diagonal `1/(λₖ − z)`, norm `≤ 1/dist(z, {λₖ})`) for
  `z ∉ closure{λₖ}`, and combine with `σₚ(D) = {λₖ}` (s588). This is the headline
  the whole arc has been approaching.
- **Uniqueness of the self-adjoint extension**: `IsEssSelfAdjoint` ⇒ the
  self-adjoint extension is unique (a corollary of the minimality identity proved
  here).

## Open questions

- The full-spectrum resolvent is the one genuinely analytic step left (bounding the
  diagonal inverse on the closure domain, which is the abstract closed-graph
  projection rather than the concrete core). Does it factor cleanly through the
  closure's `LinearPMap` structure, or does it want a fresh concrete handle on
  `D̄.domain`? (The latter, likely — `D̄.domain = {x : Σλₖ²|xₖ|² < ∞}`, the maximal
  domain, which is a separate concrete characterization worth proving.)

## Sorry status changes

None. 4 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/Closure.lean` (+2: forward direction + iff)
- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+2: the
  self-adjoint `D̄` / `N̄` capstones; +Closure import)

## Session audit

- Full build: green (8568 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: abstract theory clean; concrete `N̄` self-adjointness honestly
  Nelson-dependent (documented).

## Activity log highlights

forward direction via mutual minimality → iff complete (axiom-free) → concrete
self-adjoint D̄/N̄ (Nelson use-site) → footprint split verified → full build green.
