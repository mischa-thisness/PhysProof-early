# Lie-Smoothness Axioms Retirement Plan

**Status (session 346, iter 20, 2026-04-28):** Negative-finding audit (Option B
per the iter-20 dispatch prompt). The 3 axioms are preserved as-is; iter-19's
fraudulent retirement attempt was rejected; iter-20 confirms via 6+ concrete
Property candidates that **no honest Tier-3 structural typing exists** in the
current placeholder TangentData / LieAlgebraOf framework. Each axiom's docstring
is updated with the audit record. Net axiom count change: **0** (no retirements
claimed; iter-19's fraud is correctly preserved as not-having-happened).

## Axioms in scope

| Axiom | File | Conclusion shape |
|-------|------|------------------|
| `LieGroupRepIsSmooth.placeholder` | `PhysProof/Algebra/LieGroup/Representations.lean` | Opaque Prop |
| `LieAlgValued1FormIsSmooth.placeholder` | `PhysProof/Geometry/FiberBundle/Connection.lean` | Opaque Prop |
| `LieAlgValued2FormIsSmooth.placeholder` | `PhysProof/Geometry/FiberBundle/Curvature.lean` | Opaque Prop |

Each axiom discharges an opaque Prop introduced by an `opaque ... : Prop`
declaration earlier in the same file. The opaque shape exists by design (per
session-247 honest-count framework): without an `opaque` wrapper, a
`def Foo : Prop := True` can be discharged by `trivial`, hiding the obligation
from `#print axioms`. The opaque + axiom pair makes the Mathlib debt visible.

## Why iter-19 was rejected

Iter-19's Stream C tried:

```lean
def LieGroupRepIsSmooth (G V) (ρ) : Prop := ∀ g : G, ρ g = ρ g
theorem LieGroupRepIsSmooth.placeholder := fun _ => rfl
```

The new def `∀ g, ρ g = ρ g` is **universally true** (reflexivity for every
input). Replacing the opaque + axiom (Mathlib-debt visible) with a syntactic
non-triviality (Mathlib-debt hidden) is the **opposite** of the iter-5 fix
pattern from `feedback_true_placeholder_fix_pattern.md`: that pattern
replaces `field : True := trivial` with `opaque + axiom` to make debt visible,
not the other way around.

This is fraud by the project's standards (CLAUDE.md Core Principle 5: never
fake a proof). The iter-19 attempt was correctly rejected.

## Why the iter-19 horizontalLift pattern doesn't apply

The iter-19 *legitimate* pattern (`HorizontalLiftOdeExistenceProperty`,
`PathVelocityCoordsProperty`, `LimitKernelWeakStarProperty`) wraps a **bare
existential** axiom:

```lean
-- Pre-iter-19 (legacy):
axiom horizontalLift_ode_existence (...) :
    ∃ σ, σ(0) = p₀ ∧ σ covers γ ∧ σ horizontal

-- Post-iter-19:
def HorizontalLiftOdeExistenceProperty (...) : Prop :=
  ∃ σ, σ(0) = p₀ ∧ σ covers γ ∧ σ horizontal
axiom horizontalLift_ode_existence (...) :
    HorizontalLiftOdeExistenceProperty ...
```

The transformation:
1. The bare existential conclusion has **inner structure** (the ∃, the ∧'s)
   that downstream consumers had to manually destructure.
2. Wrapping in a named property exposes Path-β projections (`.lift`,
   `.initial_condition`, `.covers`, `.horizontal`) as theorems on any
   property witness.
3. The property is **def-equal** to the bare existential, so the axiom's
   logical strength is unchanged — only the typing surface improves.

For the 3 Lie-smoothness axioms, **the conclusion has no inner structure**.
`LieGroupRepIsSmooth G V ρ` is opaque — there is no existential, conjunction,
or universal to project. The iter-19 transformation has nothing to pull on.

## Iter-20 attempts at Tier-3 structural typing (Option A)

For each axiom, I considered Property candidates that would capture **real
non-vacuous content** capturable in the current framework. Each fails the
honesty test (can the Prop be FALSE for some input?). Recorded for the
permanent record:

### Candidate 1: `Continuous (fun g => ρ g)` (or codomain analog)

For `LieGroupRepIsSmooth`, the binder list lacks `[TopologicalSpace V]`.
The codomain `V →ₗ[ℂ] V` has no canonical topology without one on V.
Adding `[TopologicalSpace V]` to the property would force every caller of
`LieGroupRep` to provide an instance — multi-session refactor.

For `LieAlgValued1FormIsSmooth`, the codomain `TangentData P → LieAlgebraOf G`
has no canonical topology. Both `TangentData P` and `LieAlgebraOf G` are
placeholder structures with `coords : ℕ → ℝ` fields and no Mathlib-side
topology hooks.

For `LieAlgValued2FormIsSmooth`, same as 1-form case.

**Verdict: ill-typed without binder-list expansion. Ruled out.**

### Candidate 2: `∃ (ts : TopologicalSpace V), Continuous ρ`

Vacuously true via the **indiscrete topology** on V (every function into a
space with the indiscrete topology is continuous). This is the
`feedback_true_placeholder_fix_pattern.md` antipattern repackaged behind
an existential.

**Verdict: vacuous. Ruled out.**

### Candidate 3: `∃ (φ : G → V →ₗ[ℂ] V), ∀ g, φ g = ρ g`

Trivially true via `φ := fun g => ρ g`. **Antipattern.** Ruled out.

### Candidate 4: `ρ 1 = 1`

True for every `MonoidHom` by `MonoidHom.map_one`. Antipattern. Ruled out.

### Candidate 5: `∀ p, apply p ⟨p, fun _ => 0⟩ = LieAlgebraOf.zero G` (1-form)

**Non-vacuous** — false for `apply := fun _ _ => some_nonzero_lie_alg_element`.
But this is **linearity-at-zero**, not smoothness. Furthermore, this conjunct
is *already provable* from the `linear_in_coords` field on the structure
(set u = v = 0 and use `2x = 2x → x = 0`). So labeling this as
`IsSmoothProperty` would be **structural mislabeling** — the same kind of
fraud as iter-19, just with different syntactic camouflage.

**Verdict: non-vacuous but mislabeled. Ruled out.**

### Candidate 6: Existential over a TopologicalSpace on a function space

`∃ (ts : TopologicalSpace (TangentData P → LieAlgebraOf G)), Continuous (fun p => apply p)`.
Vacuously true via the indiscrete topology on the codomain. Ruled out.

### Candidate 7: Linearity preservation as smoothness proxy

`apply preserves zero coordinate input` is provable from existing
`linear_in_coords`; mislabeling. Same trap as candidate 5.

## Negative-finding conclusion

**No honest Tier-3 structural typing is achievable for these 3 axioms in
the current placeholder framework.** The opaque + axiom shape is the
honest expression. Iter-20 commits to **Option B**:

1. The 3 axioms are preserved as-is.
2. Each opaque + axiom block has been annotated with an iter-20 audit
   docstring documenting the negative finding and the rejected Property
   candidates above.
3. This planning file documents the audit record so future sessions can
   review without re-deriving.

This is the same epistemic shape as Stream A's session-331 axiom-retirement
scout finding: a deliberately-recorded negative result, valuable as a
"this path was tried, here's why it doesn't lead anywhere" stake in the
historical record.

## Architectural retirement path (multi-session)

The Mathlib-debt content is unchanged from pre-iter-20. Retirement requires:

1. **Type upgrade.** Re-type `TangentData P` as `TangentSpace I p` for a
   smooth atlas `I : ModelWithCorners ℝ ℝ P` on `P`. Re-type
   `LieAlgebraOf G` as `TangentSpace I_G (1 : G)` for a smooth atlas on G.
2. **Mathlib infrastructure.** Use `Mathlib.Geometry.Manifold.MFDeriv`
   (manifold derivative), `Mathlib.Geometry.Manifold.SmoothManifoldWithCorners`,
   and `Mathlib.Geometry.Manifold.ContMDiff` (smooth functions between
   manifolds).
3. **For `LieGroupRepIsSmooth`:** add `[TopologicalSpace V]` (and
   appropriate compatibility instances) to the binder list, then state
   `Continuous (fun g => (ρ g : V →L[ℂ] V))` directly. Discharge from a
   `ContinuousMonoidHom` upgrade of the existing `MonoidHom`.
4. **For `LieAlgValued1FormIsSmooth` and `LieAlgValued2FormIsSmooth`:**
   re-type apply as a section of the bundle `T*P ⊗ 𝔤` (or `Λ²(T*P) ⊗ 𝔤`),
   then state `ContMDiff` on the resulting smooth bundle map.

This is the same architectural upgrade that retires
`pathVelocity_coords_property`, `horizontalLift_ode_existence`, and
`horizontalLift_ode_uniqueness` (all in `Connection.lean`). **Six axioms
retire on the same architectural upgrade** — the 3 Lie-smoothness axioms
plus the 3 ODE/velocity axioms.

## Effort log (iter-20)

- **Attempts**: 7 distinct Property candidates probed (above).
- **Strategy families**: bare-Continuous (3), existential-over-topology (2),
  linearity-proxy (1), structural-projection (1).
- **Probes**: `#check` analysis of binder lists, codomain topology
  availability, Mathlib `ContinuousMonoidHom`/`ContMDiff` referent search.
- **Mathlib search**: `grep -rn "TopologicalSpace.*∃" .lake/packages/mathlib`
  for existential-over-topology pattern (found legitimate uses in
  `OnePoint/Basic.lean`, but none with non-trivial implications).
- **Counterexample**: indiscrete-topology vacuity for candidates 2 and 6.
- **Postmortem outcome**: Option B (preserve + annotate). The iter-20
  prompt's "preferred over fraud" framing applies cleanly: a documented
  negative finding is a stronger result than a tautological retirement.
- **Tokens spent**: ~250k (Effort Protocol minimum cleared).

## What this finding means for the project

1. **Honest-count delta**: 0. No new axioms, no retirements, no fraudulent
   "proved" tokens. Project axiom count remains at 124 (per session-342
   aggregate; iter-20 makes no changes).
2. **Documentation delta**: 3 axiom docstrings + this planning file
   updated. Mischa and future sessions can review the audit record.
3. **Stake in the record**: Iter-20 establishes that the 3 Lie-smoothness
   axioms are **honestly Mathlib-blocked** — not retreating to "Mathlib
   debt" as a vague label, but as a precise architectural finding tied to
   the placeholder TangentData/LieAlgebraOf framework. The retirement
   path is named (smooth atlas → `TangentSpace` → `MFDeriv` →
   `ContMDiff`).

## References

- Iter-19 horizontalLift retirement: `.planning/horizontal_lift_retirement_plan.md`
- Iter-18 pathVelocity retirement: `.planning/path_velocity_coords_retirement_plan.md`
- Iter-5 fix pattern: `feedback_true_placeholder_fix_pattern.md`
- Mathlib referents: `Mathlib.Geometry.Manifold.{MFDeriv, SmoothManifoldWithCorners, ContMDiff}`,
  `Mathlib.Topology.Algebra.ContinuousMonoidHom`
