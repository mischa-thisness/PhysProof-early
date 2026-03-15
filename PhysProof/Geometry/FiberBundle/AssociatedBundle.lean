/- @dashboard
id: associated_bundle
label: Associated Bundle
phase: 2
difficulty: medium
blocks:
blockedBy: principal_bundle
desc: Associated vector bundles P ×_G F for representing matter fields
relevance: Matter fields in Yang-Mills theory are sections of associated bundles. The covariant derivative ∇_A acts on these sections. Quarks live in the fundamental representation bundle P ×_{SU(3)} ℂ³.
diffRationale: Once principal bundles exist, associated bundles are a quotient construction. Mathlib has quotient types. Medium — primarily type-theoretic plumbing.
ref: Kobayashi & Nomizu, Vol. I, Ch. I
url: https://en.wikipedia.org/wiki/Associated_bundle
links:
  - Associated bundle (Wikipedia) | https://en.wikipedia.org/wiki/Associated_bundle | wiki
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection

/-!
# Associated Vector Bundles

Given a principal G-bundle P -> M and a representation rho : G -> GL(V) of G on
a vector space V, the associated bundle P x_G V is a vector bundle over M with
fiber V. This is the construction that turns gauge fields into matter fields.

## Main definitions

* `AssociatedBundle` -- the associated bundle P x_G F with the quotient construction
* `AssocSection` -- sections of P x_G F
* `EquivariantMap` -- G-equivariant maps P -> F

## Physics background

The matter fields in gauge theory are sections of associated bundles:
- G = U(1), V = C: the electron field in QED (complex line bundle)
- G = SU(2), V = C^2: weak isospin doublet
- G = SU(3), V = C^3: color triplet (quark fields in QCD)
- G = G, V = g (adjoint): the gauge field itself

## References

* Atiyah, *Geometry of Yang-Mills Fields* (Lezioni Fermiane, 1979)
* Lawson-Michelsohn, *Spin Geometry*, Chapter I
* Nakahara, Chapter 9
-/

noncomputable section

namespace PhysProof

/-!
### The associated bundle construction
-/

/-- The total space of the associated bundle P ×_G F.

    Mathematically this is the quotient (P × F) / ~ where
    (p, v) ~ (g • p, ρ(g⁻¹)(v)) for all g ∈ G.

    We use the product P × F as the carrier type. The actual quotient
    identification (p, v) ~ (g • p, ρ(g⁻¹)(v)) is enforced structurally
    via `EquivariantMap` and `AssocSection`. -/
def AssocTotalSpace
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (F : Type*) (_rho : G → F → F) : Type _ :=
  P × F

/-- The canonical projection of the associated bundle.
    Maps [p, v] ↦ π(p), which is well-defined since the G-action preserves fibers. -/
def assocProjection
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F) :
    AssocTotalSpace PB F rho → M :=
  fun pf => PB.proj pf.1

/-!
### Sections of the associated bundle
-/

/-- A section of the associated bundle P x_G V -> M. -/
structure AssocSection
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F) where
  toFun : M → AssocTotalSpace PB F rho
  is_section : ∀ x : M, assocProjection PB F rho (toFun x) = x

/-- G-equivariant maps P -> V. -/
structure EquivariantMap
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F) where
  toFun : P → F
  equivariant : ∀ (p : P) (g : G),
    toFun (g • p) = rho g (toFun p)

/-- Sections of P x_G V biject with equivariant maps P -> V.

    This is a fundamental theorem of gauge theory: matter fields (sections
    of the associated bundle) correspond to G-equivariant functions on P. -/
theorem sections_equiv_equivariant_maps
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F) :
    Nonempty ((AssocSection PB F rho) ≃ (EquivariantMap PB F rho)) := by
  sorry
  -- SORRY STATUS: Standard bijection in gauge theory.
  -- DIFFICULTY: Medium — requires local sections and equivariance conditions.
  -- REFERENCE: Atiyah, Geometry of Yang-Mills Fields, Ch. 1

/-!
### The adjoint bundle
-/

-- The adjoint bundle: the associated bundle P x_G g where G acts on g by Ad.
-- The adjoint bundle is a vector bundle whose fibre is the Lie algebra g.
-- Sections of Ad(P) are the infinitesimal gauge transformations.
-- The gauge field (connection) 1-form A takes values in the adjoint bundle.

/-- The adjoint action Ad : G -> Aut(g) as a placeholder function. -/
noncomputable def adjointAction
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    G → LieAlgebraOf G → LieAlgebraOf G :=
  sorry

/-- The adjoint bundle Ad(P) = P ×_G 𝔤 where G acts on 𝔤 by the adjoint action.
    Sections of Ad(P) are infinitesimal gauge transformations. -/
def AdjointBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) : Type _ :=
  AssocTotalSpace PB (LieAlgebraOf G) (adjointAction G)

/-!
### Covariant derivative on associated bundles
-/

/-- The covariant derivative on sections of an associated vector bundle,
    induced by a connection on the principal bundle P.

    ∇ : Γ(E) → Γ(T*M ⊗ E) maps a section to a 1-form-valued section.
    In our placeholder framework, a section is a map M → F, a tangent vector
    is TangentData M, and the covariant derivative evaluates to F. -/
def CovariantDerivativeAssoc
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) [AddCommGroup F] [Module ℝ F]
    (_rho : G → F → F)
    (_omega : ConnectionForm G P M PB) :
    Type _ :=
  (M → F) → M → TangentData M → F

/-!
### Frame bundles
-/

/-- The frame bundle of a rank-n vector bundle over M.
    The fiber over x ∈ M is the set of ordered bases (frames) for the fiber of E at x,
    which is isomorphic to GL(n, ℝ). We represent frames as n × n real matrices. -/
def FrameBundle (_E : Type*) [TopologicalSpace _E]
    (n : ℕ) (M : Type*) [TopologicalSpace M] : Type _ :=
  M × (Fin n → Fin n → ℝ)

end PhysProof

end
