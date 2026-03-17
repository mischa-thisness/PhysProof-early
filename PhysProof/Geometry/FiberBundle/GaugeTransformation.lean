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

/-- Composition of two gauge transformations.

If f₁ corresponds to G-valued function g₁ : M → G and f₂ to g₂ : M → G
(via `GaugeTransformation.determined_by_function`), then f₁ ∘ f₂
corresponds to g₁ · g₂ : M → G (pointwise multiplication).

Composition is the group multiplication in the gauge group Aut(P),
the infinite-dimensional group of all bundle automorphisms of P
covering the identity on M.

Reference: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4. -/
def GaugeTransformation.comp'
    (f₁ f₂ : GaugeTransformation PB) : GaugeTransformation PB where
  toFun := f₁.toFun ∘ f₂.toFun
  continuous_toFun := f₁.continuous_toFun.comp f₂.continuous_toFun
  covers_id := by
    intro p; simp [Function.comp, f₁.covers_id, f₂.covers_id]
  equivariant := by
    intro p g
    simp [Function.comp, f₁.equivariant, f₂.equivariant]

/-- The identity gauge transformation, acting as the identity on the total space P.

This corresponds to the constant function g(x) = 1 ∈ G for all x ∈ M.
It is the neutral element of the gauge group Aut(P). Under the identity
gauge transformation, the connection is unchanged: A^id = A. -/
def GaugeTransformation.one' : GaugeTransformation PB where
  toFun := _root_.id
  continuous_toFun := continuous_id
  covers_id := by intro p; rfl
  equivariant := by intro p g; rfl

/-- The inverse of a gauge transformation.

If f corresponds to the G-valued function g : M → G (so f(p) = g(π(p)) · p),
then f⁻¹ corresponds to g⁻¹ : M → G (so f⁻¹(p) = g(π(p))⁻¹ · p).
This is the group inverse in the gauge group Aut(P).

Under the inverse gauge transformation, if A^g = Ad(g⁻¹)A + g⁻¹dg
then (A^g)^{g⁻¹} = A, recovering the original connection.

Reference: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4. -/
noncomputable def GaugeTransformation.inv'
    (f : GaugeTransformation PB) : GaugeTransformation PB where
  toFun := sorry
  -- SORRY STATUS: Inverse gauge transformation requires constructing the inverse map
  -- DIFFICULTY: Medium
  -- STRATEGY: Use equivariance and fiber_is_torsor: for each p, f(p) = g(pi(p)) . p, so f^{-1}(p) = g(pi(p))^{-1} . p
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4 (https://doi.org/10.1093/oso/9780198535539.001.0001)
  continuous_toFun := sorry
  covers_id := by sorry
  equivariant := by sorry

/-- Extensionality for gauge transformations: two gauge transformations
with the same underlying function on the total space P are equal.

This is a structural lemma reflecting the fact that a gauge transformation
is completely determined by its action on points of P. The continuity,
fiber-covering, and equivariance properties are propositional (proof-irrelevant),
so equality of `toFun` suffices. -/
theorem GaugeTransformation.ext' (f₁ f₂ : GaugeTransformation PB)
    (h : f₁.toFun = f₂.toFun) : f₁ = f₂ := by
  cases f₁; cases f₂; simp only [GaugeTransformation.mk.injEq] at h ⊢; exact h

/-- Gauge transformations form a group under composition.

The gauge group 𝒢 = Aut(P) is the group of all G-equivariant bundle
automorphisms of P covering the identity on M. It is an infinite-dimensional
Lie group (a Fréchet Lie group for smooth gauge transformations, or a
Banach Lie group for Sobolev-class gauge transformations).

The group structure is:
- Multiplication: composition of automorphisms (= pointwise product of
  G-valued functions on M)
- Identity: the identity map on P (= constant function g(x) = 1)
- Inverse: the inverse automorphism (= pointwise group inverse g(x)⁻¹)

The gauge group acts on the space of connections 𝒜 by affine transformations:
A ↦ Ad(g⁻¹)A + g⁻¹dg. The moduli space of gauge theory is the quotient 𝒜/𝒢.

Reference: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4;
Atiyah & Bott, The Yang-Mills Equations over Riemann Surfaces, Section 2. -/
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
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Requires inverse gauge transformation to be well-defined
  -- DIFFICULTY: Medium
  -- STRATEGY: Show f^{-1} . f = id using determined_by_function and group inverse
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4 (https://doi.org/10.1093/oso/9780198535539.001.0001)

/-!
### Action of gauge transformations on connections
-/

/-- The gauge transformation of a connection (the gauge group action on 𝒜).

Given a gauge transformation f corresponding to g : M → G, and a connection
ω on P, the gauge-transformed connection f*ω is defined by:

  (f*ω)_p(v) = Ad(g(π(p))⁻¹)(ω_p(v)) + (g⁻¹dg)_p(v)

In local coordinates with gauge potential A = σ*ω:
  A^g_μ = g⁻¹ A_μ g + g⁻¹ ∂_μ g

The transformation is affine (not linear) in A due to the inhomogeneous
g⁻¹dg term. This is why the space of connections 𝒜 is an affine space
modeled on Ω¹(M; Ad P), not a vector space.

For U(1) (electromagnetism): A^g_μ = A_μ + ∂_μ θ where g = e^{iθ}.

Reference: Nakahara, Geometry, Topology and Physics, Section 10.5;
Bleecker, Gauge Theory and Variational Principles, Ch. 5. -/
noncomputable def gaugeActionOnConnection
    (f : GaugeTransformation PB)
    (ω : ConnectionForm G P M PB) :
    ConnectionForm G P M PB where
  form := sorry
  -- SORRY STATUS: Gauge-transformed connection f*omega
  -- DIFFICULTY: Hard
  -- STRATEGY: Define (f*omega)(v) = Ad(g^{-1})(omega(v)) + g^{-1} dg(v) where f corresponds to g : M -> G
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.5 (https://doi.org/10.1201/9781315275826)
  reproduces_fundamental := by sorry
  equivariant := by sorry

/-- The Yang-Mills action is gauge-invariant: S_YM[A^g] = S_YM[A].

This is the fundamental symmetry of Yang-Mills theory. The proof uses:
1. The curvature transforms homogeneously: F^g = Ad(g⁻¹) F
2. The Killing form Tr is Ad-invariant: Tr(Ad(g)X · Ad(g)Y) = Tr(X · Y)
3. The Hodge star commutes with the Ad action (acts on different indices)

Gauge invariance ensures that the Yang-Mills equations D_A ⋆F_A = 0 are
covariant: if A solves YM, so does A^g for any gauge transformation g.
It also means the path integral Z = ∫ DA e^{-S[A]} has infinite gauge
volume, motivating the Faddeev-Popov procedure and BRST quantization.

Reference: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2;
Nakahara, Geometry, Topology and Physics, Section 10.5. -/
theorem yangMills_gauge_invariant_bundle
    (f : GaugeTransformation PB)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M)
    (killingForm : KillingFormPlaceholder G) :
    yangMillsActionBundle PB g_metric killingForm (gaugeActionOnConnection f ω) =
    yangMillsActionBundle PB g_metric killingForm ω := by
  sorry
  -- SORRY STATUS: Gauge invariance of the Yang-Mills action
  -- DIFFICULTY: Medium
  -- STRATEGY: F transforms as F -> Ad(g^{-1}) . F; Tr is Ad-invariant; Hodge star commutes with Ad
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2 (https://doi.org/10.1093/oso/9780198535539.001.0001)

/-!
### Gauge orbits
-/

/-- The gauge orbit of a connection ω under the gauge group action.

The orbit 𝒪(ω) = {ω^f | f ∈ 𝒢} is the set of all connections gauge-equivalent
to ω. Two connections in the same orbit represent the same physical field
configuration, differing only by a choice of gauge.

The quotient space 𝒜/𝒢 of connections modulo gauge equivalence is the
physical configuration space. For non-abelian G, this quotient has nontrivial
topology (the Gribov problem): no smooth global section of the projection
𝒜 → 𝒜/𝒢 exists, which complicates gauge fixing in the path integral.

Reference: Atiyah & Bott, The Yang-Mills Equations over Riemann Surfaces;
Singer, Some Remarks on the Gribov Ambiguity, Comm. Math. Phys. 60 (1978). -/
def GaugeOrbit (ω : ConnectionForm G P M PB) : Set (ConnectionForm G P M PB) :=
  {ω' | ∃ f : GaugeTransformation PB, gaugeActionOnConnection f ω = ω'}

/-- Two connections are gauge-equivalent if one can be obtained from the other
by a gauge transformation.

Gauge equivalence is the physical equivalence relation on connections:
ω₁ ~ ω₂ if and only if there exists f ∈ 𝒢 = Aut(P) with ω₂ = f*ω₁.
Gauge-equivalent connections have the same curvature up to conjugation
(F₂ = Ad(g⁻¹) F₁), the same holonomies (up to conjugation), and the
same Yang-Mills action (S[ω₁] = S[ω₂]).

Physical observables in gauge theory are functions on the space of
connections that are constant on gauge orbits (gauge-invariant). -/
def GaugeEquivalent (ω₁ ω₂ : ConnectionForm G P M PB) : Prop :=
  ∃ f : GaugeTransformation PB, gaugeActionOnConnection f ω₁ = ω₂

/-- Gauge equivalence is an equivalence relation on the space of connections.

This is immediate from the group structure of gauge transformations:
- Reflexivity: the identity gauge transformation preserves any connection
- Symmetry: if ω₂ = f*ω₁ then ω₁ = f⁻¹*ω₂
- Transitivity: if ω₂ = f₁*ω₁ and ω₃ = f₂*ω₂ then ω₃ = (f₁ ∘ f₂)*ω₁

The quotient 𝒜/~ is the moduli space of connections, whose points are
the physically distinct field configurations.

Reference: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4. -/
theorem gaugeEquivalent_equiv :
    Equivalence (@GaugeEquivalent G _ _ _ P M _ _ _ PB) where
  refl := fun ω => ⟨GaugeTransformation.one', by sorry⟩
  -- SORRY STATUS: Identity gauge transformation preserves connection
  -- DIFFICULTY: Easy
  -- STRATEGY: Show gaugeActionOnConnection one' omega = omega since Ad(1) = id and d(1) = 0
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.5 (https://doi.org/10.1201/9781315275826)
  symm := fun ⟨f, hf⟩ => ⟨f.inv', by sorry⟩
  -- SORRY STATUS: Inverse gauge transformation reverses the action
  -- DIFFICULTY: Medium
  -- STRATEGY: Show gaugeActionOnConnection f^{-1} (gaugeActionOnConnection f omega) = omega
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4 (https://doi.org/10.1093/oso/9780198535539.001.0001)
  trans := fun ⟨f₁, hf₁⟩ ⟨f₂, hf₂⟩ => ⟨f₁.comp' f₂, by sorry⟩
  -- SORRY STATUS: Composition of gauge transformations
  -- DIFFICULTY: Medium
  -- STRATEGY: Show gaugeActionOnConnection (f1 . f2) = gaugeActionOnConnection f1 . gaugeActionOnConnection f2
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4 (https://doi.org/10.1093/oso/9780198535539.001.0001)

/-!
### The Gribov problem
-/

/-- A gauge slice (gauge-fixing condition) is a subset S ⊆ 𝒜 of connections
that intersects each gauge orbit exactly once.

A gauge slice provides a unique representative for each physical field
configuration, eliminating the gauge redundancy. Common gauge-fixing
conditions in physics include:
- Coulomb gauge: ∂_i A_i = 0 (divergence-free in spatial components)
- Lorenz gauge: ∂_μ A^μ = 0 (Lorentz-covariant)
- Axial gauge: A_3 = 0 (fixes one component)

The Gribov problem (Singer's theorem) shows that for non-abelian gauge
theories on compact manifolds, no smooth global gauge slice exists:
the gauge orbits have nontrivial topology that prevents a continuous
global section of 𝒜 → 𝒜/𝒢.

Reference: Gribov, Quantization of Non-Abelian Gauge Theories, Nucl. Phys. B139 (1978);
Singer, Some Remarks on the Gribov Ambiguity, Comm. Math. Phys. 60 (1978). -/
def IsGaugeSlice (S : Set (ConnectionForm G P M PB)) : Prop :=
  ∀ ω : ConnectionForm G P M PB, ∃! ω', ω' ∈ S ∧ GaugeEquivalent ω ω'

/-- The Gribov problem (Singer's theorem): for a non-abelian gauge theory
on a compact manifold, no smooth global gauge slice exists.

More precisely, for a principal G-bundle P → M with non-abelian compact G
and M compact, the projection 𝒜 → 𝒜/𝒢 is a principal 𝒢-bundle that is
topologically nontrivial. This means every gauge-fixing condition (Coulomb,
Lorenz, etc.) will have Gribov copies: distinct connections in the slice
that are gauge-equivalent.

This is a deep topological obstruction with profound consequences for
quantization of non-abelian gauge theories. It shows that the Faddeev-Popov
procedure is only valid perturbatively (near a given connection), not globally.

Currently a placeholder (`True`); the full statement requires Sobolev
completions of the connection space and gauge group, and the homotopy
theory of the classifying space B𝒢.

Reference: Singer, Some Remarks on the Gribov Ambiguity, Comm. Math. Phys. 60 (1978);
Gribov, Quantization of Non-Abelian Gauge Theories, Nucl. Phys. B139 (1978). -/
theorem gribov_no_global_gauge :
    True := by
  trivial

end PhysProof

end
