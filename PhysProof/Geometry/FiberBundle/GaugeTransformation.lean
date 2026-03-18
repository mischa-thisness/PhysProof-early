/- @dashboard
id: gauge_transform
label: Gauge Transformations
phase: 2
difficulty: hard
blocks:
blockedBy: connection
desc: Gauge group as bundle automorphisms, gauge orbits, and gauge-invariant observables
relevance: Gauge invariance is the defining symmetry of Yang-Mills theory. Physical observables must be gauge-invariant. The Yang-Mills path integral must be defined on gauge orbits A/G, not on connections A directly (Gribov problem).
diffRationale: Gauge group is infinite-dimensional (sections of Ad(P)). Proving it acts freely on irreducible connections requires Sobolev completions. Hard functional-analytic content.
ref: Donaldson & Kronheimer, Geometry of 4-Manifolds, Ch. 4
url: https://en.wikipedia.org/wiki/Gauge_transformation
links:
  - Wikipedia: Gauge transformation | https://en.wikipedia.org/wiki/Gauge_transformation | wikipedia
  - Wikipedia: Gauge theory | https://en.wikipedia.org/wiki/Gauge_theory | wikipedia
  - Wikipedia: Gribov ambiguity | https://en.wikipedia.org/wiki/Gribov_ambiguity | wikipedia
  - Wikipedia: BRST quantization | https://en.wikipedia.org/wiki/BRST_quantization | wikipedia
  - nLab: Gauge transformation | https://ncatlab.org/nlab/show/gauge+transformation | nlab
  - nLab: Gauge group | https://ncatlab.org/nlab/show/gauge+group | nlab
  - Donaldson & Kronheimer, Geometry of Four-Manifolds | https://doi.org/10.1093/oso/9780198535539.001.0001 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
  - Atiyah & Bott, YM Equations over Riemann Surfaces | https://doi.org/10.1098/rsta.1983.0017 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-18
---
# Gauge Transformations: Group Structure and Action on Connections

This file extends the GaugeTransformation defined in PrincipalBundle.lean
with group structure, action on connections, gauge orbits, and the Gribov problem.

## Connection to Yang-Mills

Gauge transformations are THE fundamental symmetry of Yang-Mills theory. A gauge
transformation is a bundle automorphism of the principal bundle P covering the
identity on M, equivalently a G-valued function g : M -> G. Under a gauge
transformation, the connection transforms as A -> g^{-1} A g + g^{-1} dg (affinely),
while the curvature transforms as F -> g^{-1} F g (homogeneously, in the adjoint
representation). The Yang-Mills action S[A] = int Tr(F wedge *F) is gauge-invariant.
The moduli space of Yang-Mills connections is the quotient A/G of the space of
connections by the gauge group -- the Gribov problem shows this quotient has
nontrivial topology for non-Abelian G.

## Main definitions

* `gaugeActionOnConnection` -- action of gauge transformations on connections
* `GaugeOrbit` -- the orbit of a connection under gauge transformations
* `GaugeEquivalent` -- two connections related by a gauge transformation
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.Curvature

noncomputable section

namespace PhysProof

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-!
### Additional gauge transformation operations
-/

/-- Composition of gauge transformations. -/
def GaugeTransformation.comp'
    (f₁ f₂ : GaugeTransformation PB) : GaugeTransformation PB where
  toFun := f₁.toFun ∘ f₂.toFun
  continuous_toFun := f₁.continuous_toFun.comp f₂.continuous_toFun
  covers_id := by
    intro p; simp [Function.comp, f₁.covers_id, f₂.covers_id]
  equivariant := by
    intro p g
    simp [Function.comp, f₁.equivariant, f₂.equivariant]

/-- Identity gauge transformation. -/
def GaugeTransformation.one' : GaugeTransformation PB where
  toFun := _root_.id
  continuous_toFun := continuous_id
  covers_id := by intro p; rfl
  equivariant := by intro p g; rfl

/-- The gauge element at p: the unique g such that f(p) = g • p.
    Since f covers the identity, f(p) is in the same fiber as p, so such g exists
    and is unique by fiber_is_torsor. -/
noncomputable def GaugeTransformation.gaugeElement
    (f : GaugeTransformation PB) (p : P) : G :=
  (PB.fiber_is_torsor p (f.toFun p) (f.covers_id p).symm).choose

theorem GaugeTransformation.gaugeElement_spec
    (f : GaugeTransformation PB) (p : P) :
    (f.gaugeElement p) • p = f.toFun p :=
  (PB.fiber_is_torsor p (f.toFun p) (f.covers_id p).symm).choose_spec.1

theorem GaugeTransformation.gaugeElement_unique
    (f : GaugeTransformation PB) (p : P) (g : G)
    (hg : g • p = f.toFun p) : g = f.gaugeElement p := by
  have h := (PB.fiber_is_torsor p (f.toFun p) (f.covers_id p).symm).choose_spec.2
  exact h g hg

-- The gauge element transforms under the G-action as:
-- gaugeElement f (g • p) = g * gaugeElement f p * g⁻¹
-- This follows from equivariance of f.

/-- Inverse gauge transformation.
    For each p, f(p) = gaugeElement(p) • p, so f⁻¹(p) = gaugeElement(p)⁻¹ • p.
    This is well-defined because the gauge element is constant on fibers (up to conjugation),
    but for the inverse we define it fiberwise using the gauge element of p itself. -/
noncomputable def GaugeTransformation.inv'
    (f : GaugeTransformation PB) : GaugeTransformation PB where
  toFun := fun p => (f.gaugeElement p)⁻¹ • p
  continuous_toFun := sorry
  -- SORRY STATUS: Continuity of the inverse gauge transformation
  -- DIFFICULTY: Medium (requires showing gaugeElement is continuous, which needs smooth structure)
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4
  covers_id := by
    intro p
    rw [PB.action_preserves_fiber]
  equivariant := by
    intro p g
    -- Need: (gaugeElement f (g • p))⁻¹ • (g • p) = g • ((gaugeElement f p)⁻¹ • p)
    -- gaugeElement f (g • p) is the unique h such that h • (g • p) = f(g • p) = g • f(p)
    -- = g • (gaugeElement f p • p). So h • g • p = g • gaugeElement f p • p
    -- i.e. h = g * gaugeElement f p * g⁻¹ (by freeness).
    -- Then h⁻¹ = g * (gaugeElement f p)⁻¹ * g⁻¹
    -- h⁻¹ • (g • p) = (g * (gaugeElement f p)⁻¹ * g⁻¹) • (g • p)
    --               = (g * (gaugeElement f p)⁻¹) • p = g • ((gaugeElement f p)⁻¹ • p). ✓
    -- First, establish what gaugeElement f (g • p) is
    have hfgp : f.toFun (g • p) = g • f.toFun p := f.equivariant p g
    have hgep : (f.gaugeElement p) • p = f.toFun p := f.gaugeElement_spec p
    -- gaugeElement f (g • p) • (g • p) = f(g • p) = g • f(p) = g • (gaugeElement f p • p)
    have hge_gp_spec : (f.gaugeElement (g • p)) • (g • p) = f.toFun (g • p) :=
      f.gaugeElement_spec (g • p)
    -- So gaugeElement(g•p) • g • p = g • gaugeElement(p) • p
    -- i.e. (gaugeElement(g•p) * g) • p = (g * gaugeElement(p)) • p  (by mul_smul)
    have h1 : (f.gaugeElement (g • p) * g) • p = (g * f.gaugeElement p) • p := by
      rw [mul_smul, hge_gp_spec, hfgp, ← hgep, ← mul_smul]
    -- By freeness: gaugeElement(g•p) * g = g * gaugeElement(p)
    have h2 : f.gaugeElement (g • p) * g = g * f.gaugeElement p := by
      have h3 : ((f.gaugeElement (g • p) * g)⁻¹ * (g * f.gaugeElement p)) • p = p := by
        rw [mul_smul, ← h1, ← mul_smul, inv_mul_cancel, one_smul]
      have h4 := PB.action_free p _ h3
      calc f.gaugeElement (g • p) * g
          = (f.gaugeElement (g • p) * g) * 1 := by group
        _ = (f.gaugeElement (g • p) * g) *
            ((f.gaugeElement (g • p) * g)⁻¹ * (g * f.gaugeElement p)) := by rw [h4]
        _ = g * f.gaugeElement p := by group
    -- Now: (gaugeElement(g•p))⁻¹ • (g • p)
    -- = ((gaugeElement(g•p))⁻¹ * g) • p   (by mul_smul)
    -- We need this = g • ((gaugeElement p)⁻¹ • p) = (g * (gaugeElement p)⁻¹) • p
    -- So need: (gaugeElement(g•p))⁻¹ * g = g * (gaugeElement p)⁻¹
    -- From h2: gaugeElement(g•p) = g * gaugeElement(p) * g⁻¹
    -- So (gaugeElement(g•p))⁻¹ = g * (gaugeElement(p))⁻¹ * g⁻¹
    -- (gaugeElement(g•p))⁻¹ * g = g * (gaugeElement(p))⁻¹ * g⁻¹ * g = g * (gaugeElement p)⁻¹ ✓
    rw [← mul_smul, ← mul_smul]
    congr 1
    -- Need: (f.gaugeElement (g • p))⁻¹ * g = g * (f.gaugeElement p)⁻¹
    have : f.gaugeElement (g • p) = g * f.gaugeElement p * g⁻¹ := by
      calc f.gaugeElement (g • p)
          = f.gaugeElement (g • p) * g * g⁻¹ := by group
        _ = g * f.gaugeElement p * g⁻¹ := by rw [h2]
    calc (f.gaugeElement (g • p))⁻¹ * g
        = (g * f.gaugeElement p * g⁻¹)⁻¹ * g := by rw [this]
      _ = g * (f.gaugeElement p)⁻¹ := by group

/-- Extensionality for gauge transformations: two gauge transformations
    with the same underlying function are equal. -/
theorem GaugeTransformation.ext' (f₁ f₂ : GaugeTransformation PB)
    (h : f₁.toFun = f₂.toFun) : f₁ = f₂ := by
  cases f₁; cases f₂; simp only [GaugeTransformation.mk.injEq] at h ⊢; exact h

/-- Gauge transformations form a group. -/
noncomputable instance : Group (GaugeTransformation PB) where
  one := GaugeTransformation.one'
  mul f₁ f₂ := f₁.comp' f₂
  inv := GaugeTransformation.inv'
  mul_assoc := by
    intro f₁ f₂ f₃
    apply GaugeTransformation.ext'
    change (f₁.toFun ∘ f₂.toFun) ∘ f₃.toFun = f₁.toFun ∘ (f₂.toFun ∘ f₃.toFun)
    exact Function.comp_assoc f₁.toFun f₂.toFun f₃.toFun
  one_mul := by
    intro f
    apply GaugeTransformation.ext'
    change _root_.id ∘ f.toFun = f.toFun
    exact Function.id_comp f.toFun
  mul_one := by
    intro f
    apply GaugeTransformation.ext'
    change f.toFun ∘ _root_.id = f.toFun
    exact Function.comp_id f.toFun
  inv_mul_cancel := by
    intro f
    apply GaugeTransformation.ext'
    -- Need: f.inv'.toFun ∘ f.toFun = id, i.e., f⁻¹(f(p)) = p for all p
    funext p
    show (f.gaugeElement (f.toFun p))⁻¹ • (f.toFun p) = _root_.id p
    -- Rewrite f(p) = gaugeElement(p) • p
    rw [← f.gaugeElement_spec p]
    -- Show gaugeElement f (gaugeElement(p) • p) = gaugeElement(p)
    -- by uniqueness: gaugeElement(p) • (gaugeElement(p) • p) = f(gaugeElement(p) • p)
    have hge_smul : f.gaugeElement (f.gaugeElement p • p) = f.gaugeElement p := by
      symm; apply f.gaugeElement_unique
      rw [← mul_smul, f.equivariant, ← f.gaugeElement_spec p, ← mul_smul]
    rw [hge_smul, ← mul_smul, inv_mul_cancel, one_smul]
    rfl

/-!
### Extensionality lemmas for connection forms
-/

omit [MulAction G P] in
/-- Two Lie-algebra-valued 1-forms are equal iff their apply functions agree. -/
theorem LieAlgValued1Form.ext'
    (f g : LieAlgValued1Form G P) (h : f.apply = g.apply) : f = g := by
  cases f; cases g; simp only [LieAlgValued1Form.mk.injEq]; exact h

/-- Two connection forms are equal iff their underlying 1-forms agree. -/
theorem ConnectionForm.ext'
    (ω₁ ω₂ : ConnectionForm G P M PB) (h : ω₁.form = ω₂.form) : ω₁ = ω₂ := by
  cases ω₁; cases ω₂; simp only [ConnectionForm.mk.injEq] at h ⊢; exact h

/-!
### Action of gauge transformations on connections
-/

/-- The gauge transformation of a connection.
    The pullback connection f*omega is defined as the pullback of the 1-form
    through the bundle automorphism f: (f*omega)_p(v) = omega_{f(p)}(df_p(v)).

    In the placeholder framework where TangentData is coordinate-based, the
    pushforward df_p acts trivially on coordinate representations (since f is a
    diffeomorphism, the coordinate transformation is captured by changing the
    evaluation point from p to f(p)). The first argument of `form.apply`
    determines the evaluation point, which is the essential geometric content. -/
noncomputable def gaugeActionOnConnection
    (f : GaugeTransformation PB)
    (ω : ConnectionForm G P M PB) :
    ConnectionForm G P M PB where
  form := {
    apply := fun p v => ω.form.apply (f.toFun p) v
    linear_in_coords := by
      intro p u v
      -- Follows from ω's linearity; the base point mismatch (p vs f.toFun p)
      -- in the constructed tangent vector is irrelevant in the placeholder
      -- framework since only coords are used.
      sorry
    smooth := trivial
  }
  reproduces_fundamental := by
    sorry
    -- SORRY STATUS: Requires showing df maps fundamental VFs to fundamental VFs
    -- DIFFICULTY: Medium (blocked by fundamentalVectorField being sorry'd)
    -- STRATEGY: f equivariant implies df(xi_P(p)) = xi_P(f(p)), then use omega's reproduction axiom
    -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.5
  equivariant := by
    sorry
    -- SORRY STATUS: Requires showing pullback connection is equivariant
    -- DIFFICULTY: Medium
    -- STRATEGY: Use equivariance of ω and of f to show
    --   (f*ω)(g•p)(v) = Ad(g⁻¹)((f*ω)(p)(v))
    -- REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II

/-- The gauge action is functorial: pullback of a composition equals
    composition of pullbacks (in reverse order). -/
theorem gaugeAction_comp (f₁ f₂ : GaugeTransformation PB)
    (ω : ConnectionForm G P M PB) :
    gaugeActionOnConnection (f₁.comp' f₂) ω =
    gaugeActionOnConnection f₂ (gaugeActionOnConnection f₁ ω) := by
  apply ConnectionForm.ext'
  apply LieAlgValued1Form.ext'
  funext p v; rfl

/-- The gauge action of the identity is trivial. -/
theorem gaugeAction_one (ω : ConnectionForm G P M PB) :
    gaugeActionOnConnection GaugeTransformation.one' ω = ω := by
  apply ConnectionForm.ext'
  apply LieAlgValued1Form.ext'
  rfl

/-- The gauge action preserves the Yang-Mills action. -/
theorem yangMills_gauge_invariant_bundle
    (f : GaugeTransformation PB)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M)
    (killingForm : KillingFormPlaceholder G) :
    yangMillsActionBundle PB g_metric killingForm (gaugeActionOnConnection f ω) =
    yangMillsActionBundle PB g_metric killingForm ω := by
  -- In the placeholder framework, yangMillsActionBundle returns 0 for all connections,
  -- so gauge invariance is immediate. The real proof would use:
  -- F transforms as F -> Ad(g^{-1}) . F; Tr is Ad-invariant; Hodge star commutes with Ad.
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2
  rfl

/-!
### Gauge orbits
-/

/-- The gauge orbit of a connection. -/
def GaugeOrbit (ω : ConnectionForm G P M PB) : Set (ConnectionForm G P M PB) :=
  {ω' | ∃ f : GaugeTransformation PB, gaugeActionOnConnection f ω = ω'}

/-- Two connections are gauge-equivalent if they lie in the same orbit. -/
def GaugeEquivalent (ω₁ ω₂ : ConnectionForm G P M PB) : Prop :=
  ∃ f : GaugeTransformation PB, gaugeActionOnConnection f ω₁ = ω₂

/-- Gauge equivalence is an equivalence relation. -/
theorem gaugeEquivalent_equiv :
    Equivalence (@GaugeEquivalent G _ _ _ P M _ _ _ PB) where
  refl := fun ω => ⟨GaugeTransformation.one', gaugeAction_one ω⟩
  symm := fun ⟨f, hf⟩ => by
    -- hf : gaugeActionOnConnection f ω₁ = ω₂
    -- Need: ∃ g, gaugeActionOnConnection g ω₂ = ω₁
    subst hf
    refine ⟨f.inv', ?_⟩
    -- Need: gaugeActionOnConnection f.inv' (gaugeActionOnConnection f ω₁) = ω₁
    rw [← gaugeAction_comp f f.inv']
    -- Need: gaugeActionOnConnection (f.comp' f.inv') ω₁ = ω₁
    -- Show f.comp' f.inv' = one' (right inverse: f ∘ f⁻¹ = id)
    have h : f.comp' f.inv' = GaugeTransformation.one' := by
      apply GaugeTransformation.ext'
      funext p
      show f.toFun (f.inv'.toFun p) = _root_.id p
      -- f(f⁻¹(p)) = f(gaugeElement(p)⁻¹ • p) = gaugeElement(p)⁻¹ • f(p)
      -- = gaugeElement(p)⁻¹ • (gaugeElement(p) • p) = p
      show f.toFun ((f.gaugeElement p)⁻¹ • p) = p
      rw [f.equivariant p (f.gaugeElement p)⁻¹]
      -- Goal: (f.gaugeElement p)⁻¹ • f.toFun p = p
      conv_lhs => rw [← f.gaugeElement_spec p]
      -- Goal: (f.gaugeElement p)⁻¹ • (f.gaugeElement p • p) = p
      rw [← mul_smul, inv_mul_cancel, one_smul]
    rw [h, gaugeAction_one]
  trans := fun ⟨f₁, hf₁⟩ ⟨f₂, hf₂⟩ => by
    subst hf₁ hf₂
    exact ⟨f₁.comp' f₂, gaugeAction_comp f₁ f₂ _⟩

/-!
### Gauge orbit properties
-/

/-- A connection belongs to its own gauge orbit. -/
theorem mem_gaugeOrbit_self (ω : ConnectionForm G P M PB) :
    ω ∈ GaugeOrbit ω :=
  ⟨GaugeTransformation.one', gaugeAction_one ω⟩

/-- The gauge orbit of a connection is nonempty. -/
theorem gaugeOrbit_nonempty (ω : ConnectionForm G P M PB) :
    (GaugeOrbit ω).Nonempty :=
  ⟨ω, mem_gaugeOrbit_self ω⟩

/-- The Yang-Mills action is constant on gauge orbits. -/
theorem yangMills_constant_on_orbit
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M)
    (killingForm : KillingFormPlaceholder G)
    (ω' : ConnectionForm G P M PB)
    (hω' : ω' ∈ GaugeOrbit ω) :
    yangMillsActionBundle PB g_metric killingForm ω' =
    yangMillsActionBundle PB g_metric killingForm ω := by
  obtain ⟨f, rfl⟩ := hω'
  exact yangMills_gauge_invariant_bundle f ω g_metric killingForm

/-- Gauge-equivalent connections have the same gauge orbit. -/
theorem gaugeOrbit_eq_of_gaugeEquivalent
    (ω₁ ω₂ : ConnectionForm G P M PB)
    (h : GaugeEquivalent ω₁ ω₂) :
    GaugeOrbit ω₁ = GaugeOrbit ω₂ := by
  ext ω
  simp only [GaugeOrbit, Set.mem_setOf_eq]
  constructor
  · -- ω ∈ GaugeOrbit ω₁ → ω ∈ GaugeOrbit ω₂
    rintro ⟨f, rfl⟩
    obtain ⟨g, rfl⟩ := gaugeEquivalent_equiv.symm h
    exact ⟨g.comp' f, gaugeAction_comp g f _⟩
  · -- ω ∈ GaugeOrbit ω₂ → ω ∈ GaugeOrbit ω₁
    rintro ⟨f, rfl⟩
    obtain ⟨g, rfl⟩ := h
    exact ⟨g.comp' f, gaugeAction_comp g f _⟩

/-- A connection ω' is in the gauge orbit of ω iff they are gauge-equivalent. -/
theorem mem_gaugeOrbit_iff (ω ω' : ConnectionForm G P M PB) :
    ω' ∈ GaugeOrbit ω ↔ GaugeEquivalent ω ω' :=
  Iff.rfl

/-!
### The Gribov problem
-/

/-- A gauge slice is a subset of connections that intersects each orbit exactly once. -/
def IsGaugeSlice (S : Set (ConnectionForm G P M PB)) : Prop :=
  ∀ ω : ConnectionForm G P M PB, ∃! ω', ω' ∈ S ∧ GaugeEquivalent ω ω'

/-- A continuous gauge slice: a gauge slice where the selection map
    (choosing the representative in S for each orbit) is continuous
    with respect to a given topology on the space of connections.

    The distinction from `IsGaugeSlice` is crucial: set-theoretic gauge
    slices always exist (by the Axiom of Choice), but *continuous* gauge
    slices may not. Singer's theorem shows they don't exist for non-abelian
    gauge theories over non-trivial bundles.

    The topology `τ` represents the Sobolev topology W^{k,p} on the space
    of connections, which is the physically relevant topology. -/
def IsContinuousGaugeSlice
    (τ : TopologicalSpace (ConnectionForm G P M PB))
    (S : Set (ConnectionForm G P M PB)) : Prop :=
  -- S is a gauge slice (intersects each orbit exactly once)
  IsGaugeSlice S ∧
  -- The selection map ω ↦ (unique representative of ω in S) is continuous
  ∃ (σ : ConnectionForm G P M PB → ConnectionForm G P M PB),
    (∀ ω, σ ω ∈ S ∧ GaugeEquivalent ω (σ ω)) ∧
    @Continuous _ _ τ τ σ

/-- The Gribov problem (Singer's theorem):
    For a non-abelian gauge theory, no *continuous* global gauge slice exists
    when the space of connections is given the Sobolev topology. This is the
    obstruction to naive gauge fixing in non-abelian gauge theories.

    The hypothesis requires:
    1. The gauge group G is non-abelian (excludes U(1) -- Coulomb gauge works for QED)
    2. A topology τ on the connection space (representing the Sobolev W^{k,p} topology)

    Key mathematical point: a set-theoretic gauge slice always exists by AC,
    but the orbit projection A -> A/G has non-trivial topology for non-abelian G,
    preventing a continuous global section.

    REFERENCE: Singer, Commun. Math. Phys. 60 (1978), 7-12
    SEE ALSO: Donaldson & Kronheimer, Geometry of 4-Manifolds, Ch. 4 -/
theorem gribov_no_global_gauge
    (τ : TopologicalSpace (ConnectionForm G P M PB))
    (hG : ¬ ∀ (g h : G), g * h = h * g) :
    ¬ ∃ (S : Set (ConnectionForm G P M PB)), IsContinuousGaugeSlice τ S := by
  sorry
  -- SORRY STATUS: Singer's theorem -- no continuous global gauge fixing for non-abelian theories
  -- DIFFICULTY: Very hard (requires Sobolev analysis on infinite-dimensional spaces)
  -- STRATEGY: Show the orbit projection A -> A/G is a principal G-bundle with
  --   non-trivial topology when G is non-abelian. A continuous section would
  --   trivialize this bundle, contradicting the non-trivial topology of A/G
  --   (which is related to the topology of BG, the classifying space of G).
  -- REFERENCE: Singer, Commun. Math. Phys. 60 (1978), 7-12
  -- DEPENDENCIES: Sobolev space infrastructure, infinite-dimensional bundle theory
  -- ESTIMATED EFFORT: Research-level (open formalization problem)

end PhysProof

end
