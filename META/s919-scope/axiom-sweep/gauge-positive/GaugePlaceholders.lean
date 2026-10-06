import PhysProof.Geometry.FiberBundle.Curvature

/-!
# s919 gauge-positive: the two opaque smoothness placeholders in Geometry/FiberBundle

`LieAlgValued1FormIsSmooth.placeholder` (Connection.lean:183) and
`LieAlgValued2FormIsSmooth.placeholder` (Curvature.lean:272) each assert an OPAQUE
predicate for every argument. Model: the opaque predicate is `fun _ => True`. The
statements are copied below and checked against the axioms; with `True` in place of the
opaque predicate they are provable, and nothing in them mentions a bundle, a projection or
a division map, so they cannot need local triviality.
-/

set_option autoImplicit false

open PhysProof

example {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] (apply : P → TangentData P → LieAlgebraOf G) :
    LieAlgValued1FormIsSmooth G P apply :=
  @LieAlgValued1FormIsSmooth.placeholder G _ _ _ P _ apply

example {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P]
    (apply : P → TangentData P → TangentData P → LieAlgebraOf G) :
    LieAlgValued2FormIsSmooth G P apply :=
  @LieAlgValued2FormIsSmooth.placeholder G _ _ _ P _ apply

/-- Model check, shape form: replacing the opaque predicate by `True` makes each
    statement provable. -/
theorem placeholder1_model {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] (S : (P → TangentData P → LieAlgebraOf G) → Prop)
    (hS : S = fun _ => True) : ∀ apply, S apply := by
  subst hS; intro _; trivial

theorem placeholder2_model {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P]
    (S : (P → TangentData P → TangentData P → LieAlgebraOf G) → Prop)
    (hS : S = fun _ => True) : ∀ apply, S apply := by
  subst hS; intro _; trivial

#print axioms placeholder1_model
#print axioms placeholder2_model
#print axioms LieAlgValued1FormIsSmooth.placeholder
#print axioms LieAlgValued2FormIsSmooth.placeholder
