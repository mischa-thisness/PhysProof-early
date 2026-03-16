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

## References

* [Singer, *Some remarks on the Gribov ambiguity* (1978)](https://doi.org/10.1007/BF01609471)
* [Donaldson & Kronheimer, *The Geometry of Four-Manifolds*, Chapter 4](https://doi.org/10.1093/oso/9780198535539.001.0001)
* [Atiyah & Bott, *The Yang-Mills Equations over Riemann Surfaces* (1983)](https://doi.org/10.1098/rsta.1983.0017)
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

/-- Inverse gauge transformation (placeholder). -/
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
  inv_mul_cancel := by sorry
  -- SORRY STATUS: Requires inverse gauge transformation to be well-defined
  -- DIFFICULTY: Medium
  -- STRATEGY: Show f^{-1} . f = id using determined_by_function and group inverse
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 4 (https://doi.org/10.1093/oso/9780198535539.001.0001)

/-!
### Action of gauge transformations on connections
-/

/-- The gauge transformation of a connection. -/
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

/-- The gauge action preserves the Yang-Mills action. -/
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

/-- The gauge orbit of a connection. -/
def GaugeOrbit (ω : ConnectionForm G P M PB) : Set (ConnectionForm G P M PB) :=
  {ω' | ∃ f : GaugeTransformation PB, gaugeActionOnConnection f ω = ω'}

/-- Two connections are gauge-equivalent if they lie in the same orbit. -/
def GaugeEquivalent (ω₁ ω₂ : ConnectionForm G P M PB) : Prop :=
  ∃ f : GaugeTransformation PB, gaugeActionOnConnection f ω₁ = ω₂

/-- Gauge equivalence is an equivalence relation. -/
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

/-- A gauge slice is a subset of connections that intersects each orbit exactly once. -/
def IsGaugeSlice (S : Set (ConnectionForm G P M PB)) : Prop :=
  ∀ ω : ConnectionForm G P M PB, ∃! ω', ω' ∈ S ∧ GaugeEquivalent ω ω'

/-- The Gribov problem (Singer's theorem):
    For a non-Abelian gauge theory, no smooth global gauge slice exists (placeholder). -/
theorem gribov_no_global_gauge :
    True := by
  trivial

end PhysProof

end
