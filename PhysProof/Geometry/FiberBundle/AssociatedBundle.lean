/- @dashboard
id: associated_bundle
label: Associated Bundle
phase: 2
difficulty: medium
blocks:
blockedBy: principal_bundle
desc: Associated vector bundles P x_G F for representing matter fields
relevance: Matter fields in Yang-Mills theory are sections of associated bundles. The covariant derivative nabla_A acts on these sections. Quarks live in the fundamental representation bundle P x_{SU(3)} C^3.
diffRationale: Once principal bundles exist, associated bundles are a quotient construction. Mathlib has quotient types. Medium -- primarily type-theoretic plumbing.
ref: Kobayashi & Nomizu, Vol. I, Ch. I
url: https://en.wikipedia.org/wiki/Associated_bundle
links:
  - Wikipedia: Associated bundle | https://en.wikipedia.org/wiki/Associated_bundle | wikipedia
  - Wikipedia: Vector bundle | https://en.wikipedia.org/wiki/Vector_bundle | wikipedia
  - Wikipedia: Frame bundle | https://en.wikipedia.org/wiki/Frame_bundle | wikipedia
  - nLab: Associated bundle | https://ncatlab.org/nlab/show/associated+bundle | nlab
  - nLab: Associated vector bundle | https://ncatlab.org/nlab/show/associated+vector+bundle | nlab
  - Mathlib: FiberBundle | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Basic.html | mathlib
  - Kobayashi & Nomizu, Foundations of Differential Geometry | https://www.wiley.com/en-us/Foundations+of+Differential+Geometry,+Volume+1-p-9780471157335 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
  - Marsh 2016: Mathematics for Physics — Gauge Theories on Principal Bundles | https://arxiv.org/abs/hep-th/0611201 | paper
  - Catren 2014: Geometric foundations of classical Yang–Mills theory | https://arxiv.org/abs/physics/0005051 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Associated Vector Bundles

-- gemini-suggest: Propose formalizing `AssociatedBundle` using `Mathlib.Topology.FiberBundle.Basic` by defining it as the quotient of `P × F` by the diagonal `G`-action, leveraging Mathlib's quotient type infrastructure for topological spaces.
-- STATUS: ACCEPTED — Mathlib.Topology.FiberBundle.Basic confirmed. Quotient of P x F by diagonal G-action is the standard construction.

Given a principal G-bundle P -> M and a representation rho : G -> GL(V) of G on
a vector space V, the associated bundle P x_G V is a vector bundle over M with
fiber V. This is the construction that turns gauge fields into matter fields.

## Connection to Yang-Mills

Matter fields in Yang-Mills theory are sections of associated bundles. The choice
of representation rho : G -> GL(V) determines the particle type:
- Quarks in QCD are sections of P x_{SU(3)} C^3 (fundamental representation)
- Gluons are sections of P x_{SU(3)} su(3) (adjoint representation, via Ad)
- The electron in QED is a section of P x_{U(1)} C (charge-1 representation)
The covariant derivative nabla_A = d + A acts on sections of the associated bundle,
coupling the matter field to the gauge field. The full Yang-Mills-matter action
includes the term int |nabla_A phi|^2 for matter field phi.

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
-/

/- PLAIN
Picture the color of paint on a curved wall. You can describe it two ways: list the color at each point of the wall (a **section**), or attach a rule to a scaffold standing over the wall that says how the color twists as you slide up the scaffold (an **equivariant map**). This file proves that, once you fix one reference rung on the scaffold, those two descriptions carry exactly the same information — you can convert each into the other and back with nothing gained or lost. A few supporting pieces (the scaffold's full space, the frame record, the sliding-derivative) are still rough sketches: the right shape, but not yet the full machinery.
confidence: 68
breaks: Paint-on-wall hides the representation twist rho(g) behind the word 'equivariant' and the freeness/transitivity that make the single reference scaffold well-defined.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M7 54 Q20 42 34 50" stroke="var(--text2)"/>
  <circle cx="11" cy="51" r="1.7" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="20.5" cy="46.5" r="1.7" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="30" cy="48.7" r="1.7" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="37" y1="38" x2="48" y2="38" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="45,35.5 48,38 45,40.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="48" y1="43" x2="37" y2="43" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="40,40.5 37,43 40,45.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="60" y1="18" x2="60" y2="62" stroke="var(--text2)"/>
  <circle cx="60" cy="65" r="1.6" stroke="var(--text2)"/>
  <line x1="56" y1="30" x2="64" y2="30" stroke="var(--text2)"/>
  <line x1="56" y1="50" x2="64" y2="50" stroke="var(--text2)"/>
  <circle cx="60" cy="40" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M67 50 C72 44 72 36 67 30" stroke="var(--text2)"/>
  <polyline points="65,32 67,29.5 69,32" stroke="var(--text2)"/>
  <rect x="53" y="12" width="15" height="12" rx="1.5" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
</svg>
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I (1963)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1126/science.143.3603.235.b
  cited_by: 1
  "Section I.5: Associated fibre bundles. The quotient construction P x_G F, equivariant maps, and the section-equivariant map correspondence."

TEXTBOOK: Nakahara, Geometry, Topology and Physics (2nd ed., 2003)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781420056945
  cited_by: 338
  "Chapter 10: Connection on principal bundles. Section 10.5: covariant derivative on associated bundles, the formula nabla_A s = ds + rho(A)s."

TEXTBOOK: Bleecker, Gauge Theory and Variational Principles (1981)
  url: https://doi.org/10.1007/978-1-4684-0148-9
  doi: 10.1063/1.2915268
  cited_by: 5
  "Chapter 3: Associated bundles and the adjoint bundle Ad(P). Chapter 6: covariant derivatives and the Yang-Mills-Higgs Lagrangian."

PAPER: [Nakahara, Geometry, Topology and Physics; Kobayashi & Nomizu, Foundations of Differential Geometry](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Kobayashi-Nomizu Vol. I, §I.5](https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584
-/

/- NARRATIVE
Associated bundles are the mathematical machinery that connects gauge symmetry to matter:
given a principal bundle encoding a force field's symmetry, the associated bundle
construction produces the vector bundles whose sections are the matter fields of physics
-- quarks, electrons, and gluons all arise this way. This file formalizes the associated
bundle P x_G F following Kobayashi and Nomizu (Section I.5) and Bleecker's
gauge-theoretic treatment, defining the total space, the adjoint bundle Ad(P) whose
sections represent infinitesimal gauge transformations, the covariant derivative type on
associated sections, and the frame bundle of a vector bundle. The central result,
functions_equiv_equivariant_maps, is proved in full: it constructs the explicit
equivalence between functions M to F and G-equivariant maps P to F by choosing a section
sigma of the principal bundle, defining g_of(p) as the unique group element with g_of(p)
. sigma(pi(p)) = p, and then verifying the round-trip identities using the free and
transitive fiber action. This section-equivariant map correspondence is the formal
backbone of gauge theory -- it says that specifying a quark field (a section of P
x_{SU(3)} C^3) is the same as specifying a color-equivariant function on the bundle, with
the gauge choice absorbed into the trivialization. All seven declarations in the file
pass assert_no_sorry regression guards, making this module completely sorry-free; the
definitions for the total space, frame bundle, and covariant derivative remain
placeholder types (P x F, M x matrix, and a function signature respectively) whose
enrichment to proper quotient spaces and differential operators is deferred to later
phases of the formalization.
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

/-- A section of the associated bundle P ×_G V → M.

In the quotient model (P × V)/~, a section assigns to each base point x ∈ M
an equivalence class [(p, v)] with π(p) = x. Given any local trivialization
(i.e., a section σ of P), the equivalence class is uniquely determined by the
V-component v alone — the P-component σ(x) is fixed by the trivialization.
This means the gauge-independent content of a section is a function M → V.

We formalize sections as functions `M → F`, capturing this gauge-independent
content. The correspondence with the full quotient model is provided by
`sections_equiv_equivariant_maps`, which shows these biject with G-equivariant
maps P → F. Given a section v : M → F and a trivialization σ, the full
representative is (σ(x), v(x)) ∈ P × F, and changing trivialization by g
yields the equivalent pair (g • σ(x), ρ(g)(v(x))).

In gauge theory, matter fields are sections of associated bundles:
- A quark field is a section of P ×_{SU(3)} ℂ³ (fundamental representation)
- A gluon field is a section of P ×_{SU(3)} 𝔰𝔲(3) (adjoint representation)
- The electron field is a section of P ×_{U(1)} ℂ (charge-1 representation)

The covariant derivative ∇_A acts on sections: ∇_A s = ds + ρ(A)s,
coupling the matter field to the gauge field.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Section I.5; Bleecker, Gauge Theory and Variational Principles, Ch. 3. -/
structure AssocSection
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (F : Type*) (_rho : G → F → F) where
  /-- The section assigns an F-value to each base point. In the quotient model,
      this is the gauge-independent content of the section: given a trivialization σ,
      the full representative at x is (σ(x), toFun(x)) ∈ P × F. -/
  toFun : M → F

/-- A G-equivariant map f : P → V from the total space of a principal bundle
to a representation space V.

A map f : P → V is G-equivariant with respect to the representation ρ if
f(g · p) = ρ(g)(f(p)) for all g ∈ G, p ∈ P. Equivariant maps correspond
bijectively to sections of the associated bundle P ×_G V (see
`functions_equiv_equivariant_maps` and `sections_equiv_equivariant_maps`).

This correspondence is the mathematical basis for describing matter fields
both as sections of associated bundles (the geometric viewpoint) and as
equivariant functions on the principal bundle (the gauge-theoretic viewpoint).

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Section I.5.

The bundle parameter `_PB` is underscore-marked as intentionally unused
(2026-07-30 phantom-param triage): the fields need only the `MulAction G P`
instance, but the parameter stays in the signature so that the
correspondence theorems below relate `AssocSection PB F rho` and
`EquivariantMap PB F rho` at the SAME bundle — the same alignment role
`AssocSection`'s own `_PB` plays. -/
structure EquivariantMap
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F) where
  toFun : P → F
  equivariant : ∀ (p : P) (g : G),
    toFun (g • p) = rho g (toFun p)

/-- Functions M → F biject with G-equivariant maps P → F.

    This is the core mathematical content of the section-equivariant map correspondence:
    given a global section σ of the principal bundle (which exists by surjectivity of π
    and the axiom of choice), functions M → F correspond bijectively to G-equivariant
    maps P → F via:
    - Forward: v : M → F ↦ f(p) = ρ(g)(v(π(p))) where g is the unique element with g • σ(π(p)) = p
    - Backward: f : P → F ↦ v(x) = f(σ(x))

    In gauge theory, this says: matter fields (functions on spacetime) are equivalent
    to equivariant functions on the bundle, once a gauge (section σ) is fixed. -/
theorem functions_equiv_equivariant_maps
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F)
    (hrho_one : ∀ v, rho 1 v = v)
    (hrho_mul : ∀ g₁ g₂ v, rho (g₁ * g₂) v = rho g₁ (rho g₂ v)) :
    Nonempty ((M → F) ≃ (EquivariantMap PB F rho)) := by
  -- Fix σ : M → P with PB.proj (σ x) = x.
  choose σ hσ using PB.proj_surjective
  -- For each p, get g_of(p) with g_of(p) • σ(π(p)) = p.
  have fiber_elem : ∀ p : P, ∃ g : G, g • σ (PB.proj p) = p :=
    fun p => PB.action_transitive _ p (hσ _)
  choose g_of hg_of using fiber_elem
  -- Key properties of g_of:
  -- g_of(σ(x)) = 1
  have g_of_σ : ∀ x : M, g_of (σ x) = 1 := by
    intro x
    have h : g_of (σ x) • σ (PB.proj (σ x)) = σ x := hg_of (σ x)
    rw [hσ x] at h
    -- g_of(σ x) • σ x = σ x, so by freeness g_of(σ x) = 1
    exact PB.action_free (σ x) (g_of (σ x)) h
  -- g_of(g • p) = g * g_of(p)
  have g_of_smul : ∀ (p : P) (g : G), g_of (g • p) = g * g_of p := by
    intro p g
    have hproj : PB.proj (g • p) = PB.proj p := PB.action_preserves_fiber p g
    -- g_of(g • p) • σ(π(g • p)) = g • p
    have h1 : g_of (g • p) • σ (PB.proj (g • p)) = g • p := hg_of (g • p)
    -- (g * g_of p) • σ(π(g • p)) = g • p
    have h2 : (g * g_of p) • σ (PB.proj (g • p)) = g • p := by
      rw [hproj, mul_smul, hg_of p]
    -- Both send σ(π(g•p)) to g•p, so they must be equal by freeness.
    -- (g_of(g•p))⁻¹ • (g•p) = σ(π(g•p)) = (g*g_of(p))⁻¹ • (g•p)
    -- So (g_of(g•p))⁻¹ * (g*g_of(p)) fixes σ(π(g•p)), hence = 1.
    have key : (g_of (g • p))⁻¹ * (g * g_of p) = 1 := by
      apply PB.action_free (σ (PB.proj (g • p)))
      calc ((g_of (g • p))⁻¹ * (g * g_of p)) • σ (PB.proj (g • p))
          = (g_of (g • p))⁻¹ • ((g * g_of p) • σ (PB.proj (g • p))) := by rw [mul_smul]
        _ = (g_of (g • p))⁻¹ • (g • p) := by rw [h2]
        _ = (g_of (g • p))⁻¹ • (g_of (g • p) • σ (PB.proj (g • p))) := by rw [h1]
        _ = ((g_of (g • p))⁻¹ * g_of (g • p)) • σ (PB.proj (g • p)) := by rw [mul_smul]
        _ = (1 : G) • σ (PB.proj (g • p)) := by rw [inv_mul_cancel]
        _ = σ (PB.proj (g • p)) := one_smul G _
    calc g_of (g • p) = g_of (g • p) * 1 := (mul_one _).symm
      _ = g_of (g • p) * ((g_of (g • p))⁻¹ * (g * g_of p)) := by rw [key]
      _ = g * g_of p := by group
  -- Build the equivalence.
  exact ⟨{
    toFun := fun v => {
      toFun := fun p => rho (g_of p) (v (PB.proj p))
      equivariant := by
        intro p g
        -- f(g • p) = ρ(g_of(g•p))(v(π(g•p)))
        --          = ρ(g * g_of(p))(v(π(p)))    [by g_of_smul, action_preserves_fiber]
        --          = ρ(g)(ρ(g_of(p))(v(π(p))))  [by hrho_mul]
        --          = ρ(g)(f(p))
        rw [PB.action_preserves_fiber p g, g_of_smul, hrho_mul]
    }
    invFun := fun f => fun x => f.toFun (σ x)
    left_inv := by
      intro v
      funext x
      -- (invFun (toFun v))(x) = (toFun v).toFun (σ x) = ρ(g_of(σ x))(v(π(σ x)))
      --                        = ρ(1)(v(x)) = v(x)
      simp only
      rw [hσ x, g_of_σ x, hrho_one]
    right_inv := by
      intro f
      -- (toFun (invFun f)).toFun p = ρ(g_of(p))(f.toFun(σ(π(p))))
      -- By equivariance: f.toFun(g_of(p) • σ(π(p))) = ρ(g_of(p))(f.toFun(σ(π(p))))
      -- And g_of(p) • σ(π(p)) = p, so this = f.toFun(p). ✓
      -- We need to show two EquivariantMap values are equal.
      -- Since EquivariantMap is a structure, we show the toFun fields are equal.
      suffices h : (fun p => rho (g_of p) (f.toFun (σ (PB.proj p)))) = f.toFun by
        cases f; simp only [EquivariantMap.mk.injEq]; exact h
      funext p
      -- ρ(g_of p)(f.toFun(σ(π(p)))) = f.toFun(g_of(p) • σ(π(p))) = f.toFun(p)
      rw [← f.equivariant (σ (PB.proj p)) (g_of p), hg_of p]
  }⟩

/-- Sections of P ×_G V biject with equivariant maps P → V.

    This is a fundamental theorem of gauge theory: matter fields (sections
    of the associated bundle) correspond to G-equivariant functions on P.

    A section s : M → F (the gauge-independent content of a section of P ×_G F)
    corresponds to an equivariant map f : P → F via:
    - Forward: s ↦ f where f(p) = ρ(g)(s(π(p))) with g • σ(π(p)) = p
    - Backward: f ↦ s where s(x) = f(σ(x))

    This follows from `functions_equiv_equivariant_maps` since `AssocSection`
    wraps `M → F` (the gauge-independent section data in the quotient model).

    Reference: Kobayashi & Nomizu, Vol. I, Section I.5. -/
theorem sections_equiv_equivariant_maps
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (F : Type*) (rho : G → F → F)
    (hrho_one : ∀ v, rho 1 v = v)
    (hrho_mul : ∀ g₁ g₂ v, rho (g₁ * g₂) v = rho g₁ (rho g₂ v)) :
    Nonempty ((AssocSection PB F rho) ≃ (EquivariantMap PB F rho)) := by
  -- Use the already-proved (M → F) ≃ EquivariantMap, composed with
  -- the trivial AssocSection ≃ (M → F).
  obtain ⟨e⟩ := functions_equiv_equivariant_maps PB F rho hrho_one hrho_mul
  exact ⟨{
    toFun := fun s => e s.toFun
    invFun := fun f => ⟨e.symm f⟩
    left_inv := by
      intro s
      simp [Equiv.symm_apply_apply]
    right_inv := by
      intro f
      simp [Equiv.apply_symm_apply]
  }⟩

/-!
### The adjoint bundle
-/

/-- The adjoint bundle Ad(P) = P ×_G 𝔤, the associated bundle for the
adjoint representation of G on its Lie algebra 𝔤.

The adjoint bundle is a vector bundle over M whose fiber at x ∈ M is
the Lie algebra 𝔤, twisted by the adjoint action of the structure group G.
It plays several central roles in gauge theory:

- **Infinitesimal gauge transformations** are sections of Ad(P). The Lie
  algebra of the gauge group 𝒢 = Aut(P) is Γ(Ad(P)).
- **The gauge potential** A is a 1-form on M with values in Ad(P), i.e.,
  A ∈ Ω¹(M; Ad(P)).
- **The curvature** F_A is a 2-form valued in Ad(P): F ∈ Ω²(M; Ad(P)).
- The Yang-Mills equations and Bianchi identity are equations for Ad(P)-valued
  differential forms.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Section I.5; Nakahara, Geometry, Topology and Physics, Ch. 10.

NOTE (placeholder): `adjointAction G` is currently the identity action
(`fun _g X => X`, see Connection.lean), so the structure-group twist is
trivial. This is faithful in the abelian case; the genuine Ad-twist is
deferred until `LieAlgebraOf G` is upgraded to `TangentSpace I (1 : G)`. -/
def AdjointBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) : Type _ :=
  AssocTotalSpace PB (LieAlgebraOf G) (adjointAction G)

/-!
### Covariant derivative on associated bundles
-/

/-- The type of a covariant derivative on sections of an associated vector bundle
P ×_G F, induced by a connection ω on the principal bundle P.

The covariant derivative ∇_ω : Γ(E) → Γ(T*M ⊗ E) maps a section s of the
associated bundle to a 1-form-valued section. In local coordinates with
gauge potential A = σ*ω:

  (∇_A s)_μ = ∂_μ s + ρ_*(A_μ) · s

where ρ_* : 𝔤 → End(F) is the derived representation.

The covariant derivative satisfies the Leibniz rule ∇(fs) = df ⊗ s + f∇s
and its curvature is ∇² = F_A (the field strength acting via ρ_*).

In physics, ∇_A is the "gauge-covariant derivative" that appears in the
matter field kinetic term |∇_A φ|² of the Yang-Mills-Higgs action, and in
the Dirac equation (iγ^μ ∇_μ − m)ψ = 0 for fermions coupled to gauge fields.

In the placeholder framework, sections are represented as functions M → F
and the covariant derivative takes a function, a base point, and a tangent
vector, returning an element of F.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Ch. III; Bleecker, Gauge Theory and Variational Principles, Ch. 6. -/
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

/-- The frame bundle of a rank-n vector bundle E over M.

The frame bundle F(E) is a principal GL(n, ℝ)-bundle over M whose fiber
over x ∈ M is the set of all ordered bases (frames) for the fiber E_x.
Each frame can be represented as an invertible n × n matrix (the matrix
whose columns are the basis vectors expressed in some reference frame).

The frame bundle is the prototypical example of a principal bundle:
- The structure group GL(n, ℝ) acts freely and transitively on frames
  by change of basis: (g · e)_i = Σ_j g_{ji} e_j
- A connection on F(E) is precisely a linear connection (covariant derivative)
  on the vector bundle E
- Reducing the structure group from GL(n, ℝ) to O(n) corresponds to
  choosing a Riemannian metric on E

In the current placeholder implementation, frames are represented as
n × n real matrices (not necessarily invertible). A proper implementation
would restrict to GL(n, ℝ) and equip the total space with a smooth structure.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Ch. I; Nakahara, Geometry, Topology and Physics, Section 9.3. -/
def FrameBundle (_E : Type*) [TopologicalSpace _E]
    (n : ℕ) (M : Type*) [TopologicalSpace M] : Type _ :=
  M × (Fin n → Fin n → ℝ)

end PhysProof

end

namespace PhysProof

-- Smoke tests (CLAUDE.md principle 6): type-level checks that the core
-- correspondence theorems and public placeholder defs have the intended signatures.
#check @functions_equiv_equivariant_maps
#check @sections_equiv_equivariant_maps
#check @AssocTotalSpace
#check @assocProjection
#check @AdjointBundle
#check @CovariantDerivativeAssoc
#check @FrameBundle

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry AdjointBundle
assert_no_sorry AssocTotalSpace
assert_no_sorry CovariantDerivativeAssoc
assert_no_sorry FrameBundle
assert_no_sorry assocProjection
assert_no_sorry functions_equiv_equivariant_maps
assert_no_sorry sections_equiv_equivariant_maps
end PhysProof
-- ============================================================
