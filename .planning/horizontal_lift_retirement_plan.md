# `horizontalLift_ode_existence` / `horizontalLift_ode_uniqueness` Retirement Plan

**Status (session 346, iter 19, 2026-04-28):** Iter-19 structural-typing
upgrade landed (Path α partial, Tier 3). Both ODE axioms restated
through named Prop properties; **net axiom delta: 0**, but the
conclusion shape now exposes a stable Path β projection surface for
downstream consumers.

## Pre-iter-19 state (legacy)

Two axioms in `PhysProof/Geometry/FiberBundle/Connection.lean` with
bare-existential / bare-`∀` conclusions:

```
axiom horizontalLift_ode_existence
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) :
    ∃ (σ : Set.Icc (0 : ℝ) 1 → P),
      σ ⟨0, by norm_num⟩ = p₀ ∧
      (∀ t, PB.proj (σ t) = γ t) ∧
      (∀ t, ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G)

axiom horizontalLift_ode_uniqueness
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P)
    (h_start : σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩)
    (h_covers₁ : ∀ t, PB.proj (σ₁ t) = γ t)
    (h_covers₂ : ∀ t, PB.proj (σ₂ t) = γ t)
    (h_horiz₁ : ∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G)
    (h_horiz₂ : ∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G) :
    ∀ t, σ₁ t = σ₂ t
```

Both conclusions were *bare* — the existence axiom an existential, the
uniqueness axiom a universal. Downstream consumers had to manually
destructure / curry to extract the structural content.

## Post-iter-19 state (this iteration)

Two Prop-form named properties precede the axioms, and each axiom
returns the named property:

```
def HorizontalLiftOdeExistenceProperty
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (_hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) : Prop :=
  ∃ (σ : Set.Icc (0 : ℝ) 1 → P),
    σ ⟨0, by norm_num⟩ = p₀ ∧
    (∀ t, PB.proj (σ t) = γ t) ∧
    (∀ t, ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G)

axiom horizontalLift_ode_existence
    ... :
    HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀

def HorizontalLiftOdeUniquenessProperty
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) : Prop :=
  ∀ (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P),
    σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩ →
    (∀ t, PB.proj (σ₁ t) = γ t) →
    (∀ t, PB.proj (σ₂ t) = γ t) →
    (∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G) →
    (∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G) →
    ∀ t, σ₁ t = σ₂ t

axiom horizontalLift_ode_uniqueness
    ... : HorizontalLiftOdeUniquenessProperty ω γ
```

Logically equivalent to the legacy bare-conclusion forms, but typed
through the named properties. Downstream consumers
(`horizontalLift_exists`, `horizontalLift_unique`) continue to work
via def-equality (the property unfolds to the same existential / `∀`).

## Path β consequences (added iter-19, sorry-free)

**Existence-side (7 path-β projections):**

1. `HorizontalLiftOdeExistenceProperty.lift` — extract the lift `σ`.
2. `HorizontalLiftOdeExistenceProperty.initial_condition` — `σ(0) = p₀`.
3. `HorizontalLiftOdeExistenceProperty.covers` — `π ∘ σ = γ`.
4. `HorizontalLiftOdeExistenceProperty.horizontal` — `ω(σ̇) = 0`.
5. `HorizontalLiftOdeExistenceProperty.covers_at_zero` — `π(σ(0)) = γ(0)`.
6. `HorizontalLiftOdeExistenceProperty.covers_at_one` — `π(σ(1)) = γ(1)`
   (the parallel-transport endpoint identity).
7. `HorizontalLiftOdeExistenceProperty.proj_lift_zero` — bridges
   `initial_condition` and the input `hp₀`.
8. `HorizontalLiftOdeExistenceProperty.toHorizontalPath` — packages the
   property witness as a `HorizontalPath ω γ` (the bridge to the
   structural API).

**Uniqueness-side (5 path-β projections):**

1. `HorizontalLiftOdeUniquenessProperty.unique_at` — pointwise equality
   at any `t`.
2. `HorizontalLiftOdeUniquenessProperty.endpoint_eq` — `σ₁(1) = σ₂(1)`,
   the most useful case for `parallelTransport`.
3. `HorizontalLiftOdeUniquenessProperty.lift_eq` — function equality
   `σ₁ = σ₂` via `funext`.
4. `HorizontalLiftOdeUniquenessProperty.refl` — reflexivity sanity
   check.
5. `HorizontalLiftOdeUniquenessProperty.existsUnique_lift` — combines
   existence and uniqueness into a single `∃!` statement (the natural
   shape for downstream definitions).

Total: **13 path-β projections** sorry-free, no new axioms introduced.

## Architectural retirement path (unchanged from session 252)

The Mathlib gap is unchanged:

* `SmoothManifoldWithCorners I P` (Mathlib, ready)
* `MFDeriv` for paths in `P` (Mathlib, ready)
* `IsPicardLindelof f t₀ x₀ a r L K` instance for the horizontal-lift
  vector field on `TangentSpace I p` (gap — needs manifold-valued
  Picard-Lindelöf; Mathlib has only Banach-space version)
* `ODE_solution_unique_of_eventually` or equivalent manifold-valued
  uniqueness statement (gap — Mathlib has Banach-space Gronwall)
* Local-to-global extension: composing local flows to cover `[0,1]`
  (standard but unformalized for manifolds in Mathlib)

When Mathlib lands manifold-valued Picard-Lindelöf, the existence axiom
becomes a theorem proving `HorizontalLiftOdeExistenceProperty …`, and
the uniqueness axiom becomes a theorem proving
`HorizontalLiftOdeUniquenessProperty …`. The 13 path-β projections
**continue to work without modification** — they only depend on the
property's definitional shape, not on the axiom.

## References

- Kobayashi & Nomizu, *Foundations of Differential Geometry, Vol. I*,
  Theorem II.3.1 (existence) + Proposition II.3.2 (uniqueness).
- Mathlib referent: `Mathlib.Analysis.ODE.PicardLindelof` (existence) +
  `Mathlib.Analysis.ODE.Gronwall` (uniqueness via Gronwall's lemma).
- Architectural prerequisite: `Mathlib.Geometry.Manifold.MFDeriv`
  + `Mathlib.Geometry.Manifold.SmoothManifoldWithCorners` on the
  total space `P`.

## Cross-iteration link

This iter-19 mirrors iter-18 (`PathVelocityCoordsProperty` immediately
above in the same file): both upgrade Connection.lean's placeholder
ODE machinery from bare-conclusion axioms to named-property axioms.
Together they cover the three ODE axioms in the file
(`pathVelocity_coords_property`, `horizontalLift_ode_existence`,
`horizontalLift_ode_uniqueness`).
