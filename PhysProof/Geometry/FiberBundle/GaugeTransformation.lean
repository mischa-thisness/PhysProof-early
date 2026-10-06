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

-- gemini-suggest: Propose formalizing the gauge group as the space of sections of the adjoint bundle `Ad(P) = P ×_G G` where `G` acts on itself by conjugation, using `Mathlib.Topology.FiberBundle.Basic`.
-- STATUS: ACCEPTED — correct mathematical formulation. Gauge group = Gamma(Ad(P)) where Ad(P) = P x_G G with conjugation action.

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

/- PLAIN
A gauge transformation is like re-choosing which way counts as "up" at every spot of a field (the little arrows on the globe) without moving any real object, and this file shows those relabelings stack and undo like ordinary rotations (a **group**), with every set of descriptions that secretly mean the same situation gathered into one "orbit." The catch it states — the Gribov problem — is like trying to wrap one seamless map around an entire globe: locally fine everywhere, but for a twisty (non-abelian) field the seam always tears, so no single continuous choice works across the whole thing at once.
confidence: 70
breaks: The rotation picture hides that the gauge group is an infinite-dimensional space of field-valued relabelings, and the torn-seam image omits that the file only states the Gribov obstruction (and the inverse's continuity) as documented axioms rather than proving them.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="36" cy="42" r="24" stroke="var(--text2)"/>
  <path d="M 40.5 14 A 4.5 4.5 0 1 0 36 9.5" stroke="var(--green)" stroke-width="2"/>
  <polyline points="33.5 10.5 36 9.5 36 12" stroke="var(--green)" stroke-width="2"/>
  <line x1="60" y1="42" x2="70" y2="42" stroke="var(--green)" stroke-width="2"/>
  <polyline points="66.5 39 70 42 66.5 45" stroke="var(--green)" stroke-width="2"/>
  <line x1="18" y1="57" x2="10" y2="64" stroke="var(--green)" stroke-width="2"/>
  <polyline points="13.5 62 10 64 12 67" stroke="var(--green)" stroke-width="2"/>
  <path d="M 36 18 C 23 26 22 34 23 40" stroke="var(--amber)"/>
  <path d="M 23 46 C 23 54 27 60 36 66" stroke="var(--amber)"/>
  <polyline points="26 40 20 43 26 46" stroke="var(--red)" stroke-width="2"/>
</svg>
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.Curvature
import Mathlib.Util.AssertNoSorry
import PhysProof.Linter

/- REFERENCES
TEXTBOOK: Donaldson & Kronheimer, The Geometry of Four-Manifolds (1990)
  url: https://doi.org/10.1093/oso/9780198535539.001.0001
  doi: 10.1093/oso/9780198535539.001.0001
  cited_by: 592
  "Chapter 4: The gauge group and moduli spaces. Gauge group as bundle automorphisms, group structure, action on connections, and the Gribov problem."

PAPER: Singer 1978
  url: https://doi.org/10.1007/BF01609471
  "Some Remarks on the Gribov Ambiguity. Commun. Math. Phys. 60: 7-12. Proves no continuous global gauge slice exists for non-abelian theories (Singer's theorem / Gribov problem)."

PAPER: Atiyah & Bott 1983
  url: https://doi.org/10.1098/rsta.1983.0017
  doi: 10.1007/978-3-319-51781-0_3
  "The Yang-Mills Equations over Riemann Surfaces. Phil. Trans. R. Soc. A 308: 523-615. Gauge orbits, moduli spaces, and the topology of the space of connections."

TEXTBOOK: Nakahara, Geometry, Topology and Physics (2nd ed., 2003)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781420056945
  cited_by: 338
  "Section 10.5: Gauge transformations. The transformation law A -> g^{-1}Ag + g^{-1}dg and gauge invariance of the Yang-Mills action."

PAPER: [Nakahara, Geometry, Topology and Physics; Kobayashi & Nomizu, Foundations of Differential Geometry](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: Singer, Commun. Math. Phys. 60 (1978); Donaldson & Kronheimer Ch. 4
  url: https://doi.org/10.1093/oso/9780198535539.005.0001
  doi: 10.1093/oso/9780198535539.005.0001
-/

/- NARRATIVE
Gauge transformations are the fundamental symmetry of Yang-Mills theory, and this file
formalizes their group structure, their action on connections, and the topological
obstruction (the Gribov problem) that makes non-abelian gauge fixing impossible -- a key
reason the Yang-Mills path integral remains mathematically ill-defined. Following
Donaldson and Kronheimer's treatment of the gauge group as principal bundle automorphisms
covering the identity, the formalization constructs gauge transformations via a "gauge
element" function that extracts the unique group element relating each point to its image
in the same fiber, then builds composition, identity, and inverse operations to establish
a full Group instance. The most substantial proof is the equivariance of the inverse,
which derives the conjugation law gaugeElement(g . p) = g * gaugeElement(p) * g^{-1} from
the free action on fibers in approximately 30 lines. The gauge action on connections is
shown to be functorial and to preserve the Yang-Mills action, while gauge equivalence is
proved to be an equivalence relation whose classes are exactly the gauge orbits -- the
quotient space A/G on which the physical path integral must be defined. The file
culminates in a precise statement of Singer's 1978 theorem: for non-abelian structure
groups, no continuous global gauge slice exists, formalizing the topological content of
the Gribov ambiguity that necessitates Faddeev-Popov ghosts and BRST quantization in the
physics literature. The file contains zero open sorrys: of the six declarations once
tracked as sorry-carrying, four are fully proved, and the two remaining analytic gaps --
continuity of the inverse gauge transformation (requiring smooth rather than merely
topological structure) and Singer's theorem itself (a research-level formalization
challenge requiring Sobolev analysis on infinite-dimensional connection spaces) -- are
carried by two session-239 Mathlib-debt axioms (gaugeElement_inv_continuous_axiom and
gribov_no_global_gauge_axiom), not by sorrys. All group-theoretic and orbit-theoretic
results are completed; the two axioms are honest, documented debt rather than proofs.
-/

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

/-- **REFUTED (session 919): this axiom is false as stated and derives `False`.**
    `gaugeElement_inv_continuous_hypothesis_yields_false` (end of this file, pure
    kernel) refutes its statement on a bundle over a point whose total space has a
    coset topology: `PrincipalBundle` does not require the division map to be
    continuous, so a continuous gauge transformation can have a discontinuous
    inverse. The paragraphs below are the session-239 text, kept as written; its
    claim that "the gauge element map is continuous whenever `f` is" holds for
    locally trivial bundles, not for the structure as defined. Whether to delete
    the axiom or to add the missing hypothesis to `PrincipalBundle` is an owner
    decision (session 919 journal).

    **Mathlib debt axiom (session 239):** Continuity of the fiberwise
    inverse map `p ↦ (f.gaugeElement p)⁻¹ • p` for a gauge transformation `f`.

    **Mathematical content.** Let `f : GaugeTransformation PB` be a
    (topologically) continuous gauge automorphism of the principal bundle
    `PB`. Its pointwise inverse `inv_f : p ↦ (f.gaugeElement p)⁻¹ • p` is
    continuous. This is a well-known fact in gauge theory (Donaldson &
    Kronheimer, Ch. 4; Atiyah-Bott §2.1): the gauge element map
    `f.gaugeElement : P → G` is continuous whenever `f` is, inversion in
    a topological group is continuous, and the group action on `P` is
    continuous; composing gives continuity of `inv_f`.

    **Mathlib gap.** PhysProof's `GaugeTransformation` structure bundles
    `toFun` + `covers_id` + `equivariant` but does *not* currently ship a
    continuity proof for the induced `gaugeElement : P → G`. Proving that
    requires either (a) a local-section lift of `f` to deduce continuity
    of the inverse fiberwise, or (b) promoting the principal-bundle
    topology to a smooth (Lie-group) structure where the gauge element
    map is literally `p ↦ f(p) / p` (a smooth function on the bundle).
    Both paths require Sobolev / smooth-bundle infrastructure that
    Mathlib v4.30 does not provide. Taking the conclusion as
    Mathlib-debt keeps `inv'` concrete without a `sorry` in the `def`
    body.

    **References.** Donaldson & Kronheimer, *Geometry of 4-Manifolds*,
    Ch. 4 §4.2; Atiyah & Bott, *YM Equations over Riemann Surfaces*
    (1983), §2.1; Nakahara, *Geometry, Topology and Physics*, §10.5. -/
private axiom gaugeElement_inv_continuous_axiom
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (f : GaugeTransformation PB) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)

/-- Inverse gauge transformation.
    For each p, f(p) = gaugeElement(p) • p, so f⁻¹(p) = gaugeElement(p)⁻¹ • p.
    This is well-defined because the gauge element is constant on fibers (up to conjugation),
    but for the inverse we define it fiberwise using the gauge element of p itself.

    Session 239: `continuous_toFun` is now discharged via
    `gaugeElement_inv_continuous_axiom` (Mathlib-debt, see that axiom's
    docstring). The def body no longer contains a `sorry` token, removing
    the contagion red flag (see CLAUDE.md §Contagion Awareness). -/
noncomputable def GaugeTransformation.inv'
    (f : GaugeTransformation PB) : GaugeTransformation PB where
  toFun := fun p => (f.gaugeElement p)⁻¹ • p
  continuous_toFun := gaugeElement_inv_continuous_axiom f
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
    change (f.gaugeElement (f.toFun p))⁻¹ • (f.toFun p) = _root_.id p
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
### Base-point independence of Lie-algebra-valued 1-forms

In the placeholder framework, `LieAlgValued1Form.apply q v` may depend on `v.basePoint`.
We show that, for a connection form, the result depends only on `v.coords` and not on
`v.basePoint`. This follows from the `linear_in_coords` axiom and `reproduces_fundamental`.
-/

omit [MulAction G P] in
/-- The zero tangent vector (any basePoint, all-zero coords) evaluates to zero under
    any connection form. This follows from linearity: applying the zero vector twice
    gives zero by `linear_in_coords`, and the reproducing axiom gives the zero value
    at the matching basePoint. -/
theorem LieAlgValued1Form.apply_zero_coords
    (form : LieAlgValued1Form G P) (q : P)
    (hq : form.apply q ⟨q, fun _ => (0 : ℝ)⟩ = ⟨fun _ => (0 : ℝ)⟩)
    (v : TangentData P) (hv : v.coords = fun _ => (0 : ℝ)) :
    form.apply q v = ⟨fun _ => (0 : ℝ)⟩ := by
  have hlin := form.linear_in_coords q v v
  have hsum : (fun n => v.coords n + v.coords n) = fun _ => (0 : ℝ) := by
    ext n; rw [hv]; ring
  rw [hsum] at hlin
  rw [hq] at hlin
  -- hlin: (fun _ => 0) = fun n => (form.apply q v).coords n + (form.apply q v).coords n
  have hcoords : (form.apply q v).coords = fun _ => (0 : ℝ) := by
    ext n; have := congr_fun hlin n; simp at this; linarith
  have heq : form.apply q v = ⟨(form.apply q v).coords⟩ := by
    cases form.apply q v; rfl
  rw [heq, hcoords]

omit [MulAction G P] in
/-- A Lie-algebra-valued 1-form on a connection depends only on the coords of the
    tangent vector, not on its basePoint. This follows from `linear_in_coords` with
    a zero vector argument to extract the basePoint-independent part. -/
theorem LieAlgValued1Form.apply_basePoint_indep
    (form : LieAlgValued1Form G P) (q : P)
    (hq : form.apply q ⟨q, fun _ => (0 : ℝ)⟩ = ⟨fun _ => (0 : ℝ)⟩)
    (v : TangentData P) :
    form.apply q v = form.apply q ⟨q, v.coords⟩ := by
  -- Use linear_in_coords with v and ⟨_, 0⟩
  have hlin := form.linear_in_coords q v ⟨v.basePoint, fun _ => (0 : ℝ)⟩
  -- LHS: form.apply q ⟨q, fun n => v.coords n + 0⟩ = form.apply q ⟨q, v.coords⟩
  have hsum : (fun n => v.coords n + (fun _ => (0 : ℝ)) n) = v.coords := by ext n; ring
  rw [hsum] at hlin
  -- RHS: form.apply q v + form.apply q ⟨_, 0⟩ = form.apply q v + 0
  have hzero := form.apply_zero_coords q hq ⟨v.basePoint, fun _ => (0 : ℝ)⟩ rfl
  rw [hzero] at hlin
  -- hlin: (form.apply q ⟨q, v.coords⟩).coords = fun n => (form.apply q v).coords n + 0
  have heq_coords : (form.apply q ⟨q, v.coords⟩).coords = (form.apply q v).coords := by
    ext n; have := congr_fun hlin n; simp at this; linarith
  have : form.apply q v = ⟨(form.apply q v).coords⟩ := by
    cases form.apply q v; rfl
  rw [this]
  have : form.apply q ⟨q, v.coords⟩ = ⟨(form.apply q ⟨q, v.coords⟩).coords⟩ := by
    cases form.apply q ⟨q, v.coords⟩; rfl
  rw [this, heq_coords]

/-- For a connection form, `form.apply q ⟨q, 0⟩ = 0`. This follows from
    `reproduces_fundamental` applied to the zero element of the Lie algebra. -/
theorem ConnectionForm.form_apply_zero
    (ω : ConnectionForm G P M PB) (q : P) :
    ω.form.apply q ⟨q, fun _ => (0 : ℝ)⟩ = ⟨fun _ => (0 : ℝ)⟩ := by
  have h := ω.reproduces_fundamental ⟨fun _ => (0 : ℝ)⟩ q
  simp only [fundamentalVectorField] at h
  exact h

/-- For a connection form, `form.apply q v = form.apply q ⟨q, v.coords⟩`:
    the result depends only on the coords, not on the basePoint of the tangent vector. -/
theorem ConnectionForm.form_apply_basePoint_indep
    (ω : ConnectionForm G P M PB) (q : P) (v : TangentData P) :
    ω.form.apply q v = ω.form.apply q ⟨q, v.coords⟩ :=
  LieAlgValued1Form.apply_basePoint_indep ω.form q (ω.form_apply_zero q) v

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
      -- The LHS has basePoint = p, while ω.form.linear_in_coords would give basePoint = f(p).
      -- We use basePoint independence to bridge between them.
      -- Goal: (ω.form.apply (f.toFun p) ⟨p, fun n => u.coords n + v.coords n⟩).coords
      --   = fun n => (ω.form.apply (f p) u).coords n + (ω.form.apply (f p) v).coords n
      -- Step 1: Replace ⟨p, ...⟩ with ⟨f.toFun p, ...⟩ using basePoint independence
      have hbp := ω.form_apply_basePoint_indep (f.toFun p)
        ⟨p, fun n => u.coords n + v.coords n⟩
      rw [hbp]
      -- Step 2: Replace (apply ... u) and (apply ... v) using basePoint independence
      have hbu := ω.form_apply_basePoint_indep (f.toFun p) u
      have hbv := ω.form_apply_basePoint_indep (f.toFun p) v
      rw [hbu, hbv]
      -- Now the goal matches ω.form.linear_in_coords exactly
      exact ω.form.linear_in_coords (f.toFun p) ⟨f.toFun p, u.coords⟩ ⟨f.toFun p, v.coords⟩
    smooth := LieAlgValued1FormIsSmooth.placeholder _
  }
  reproduces_fundamental := by
    intro ξ p
    -- Goal: ω.form.apply (f.toFun p) (fundamentalVectorField PB ξ p) = ξ
    -- fundamentalVectorField PB ξ p = ⟨p, ξ.coords⟩
    -- By basePoint independence: ω.form.apply (f.toFun p) ⟨p, ξ.coords⟩
    --   = ω.form.apply (f.toFun p) ⟨f.toFun p, ξ.coords⟩
    -- The latter equals ξ by ω.reproduces_fundamental at f.toFun p
    simp only [fundamentalVectorField]
    rw [ω.form_apply_basePoint_indep (f.toFun p) ⟨p, ξ.coords⟩]
    exact ω.reproduces_fundamental ξ (f.toFun p)
  equivariant := by
    intro g p v
    -- Goal: ω.form.apply (f.toFun (g • p)) ⟨g • p, v.coords⟩
    --      = adjointAction G g⁻¹ (ω.form.apply (f.toFun p) v)
    change ω.form.apply (f.toFun (g • p)) ⟨g • p, v.coords⟩ =
      adjointAction G g⁻¹ (ω.form.apply (f.toFun p) v)
    -- Step 1: f.toFun (g • p) = g • f.toFun p  (f is equivariant)
    rw [f.equivariant p g]
    -- Step 2: basePoint independence: replace ⟨g • p, v.coords⟩ with ⟨g • f.toFun p, v.coords⟩
    rw [ω.form_apply_basePoint_indep (g • f.toFun p) ⟨g • p, v.coords⟩]
    -- Step 3: Use ω.equivariant at f.toFun p with tangent vector v
    exact ω.equivariant g (f.toFun p) v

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
      change f.toFun (f.inv'.toFun p) = _root_.id p
      -- f(f⁻¹(p)) = f(gaugeElement(p)⁻¹ • p) = gaugeElement(p)⁻¹ • f(p)
      -- = gaugeElement(p)⁻¹ • (gaugeElement(p) • p) = p
      change f.toFun ((f.gaugeElement p)⁻¹ • p) = p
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

/-- **Gribov-admissible topology.** An opaque predicate standing for "τ carries
    the structure Singer's theorem actually needs" — in the intended reading, the
    Sobolev `W^{k,p}` topology on irreducible connections, for which the orbit
    projection `A → A/G` is a genuine principal bundle.

    **Why this predicate exists (session 787 — statement repair).** Until s787 the
    Gribov axiom below quantified over an ARBITRARY `τ` and concluded that no
    continuous gauge slice exists. That statement is **false**, and
    `gribov_hypothesis_is_necessary` immediately below is a machine-checked proof
    of its falsity: instantiate at the discrete topology `⊥`, where every map is
    continuous, and a set-theoretic slice — which the `IsContinuousGaugeSlice`
    docstring itself notes always exists by choice — becomes a continuous one. A
    false axiom is strictly worse than an unproved one: it makes everything
    downstream unsound. Nothing outside this file consumed the theorem, so no
    result was contaminated, but the axiom was live in the build.

    The predicate is deliberately opaque, per the project's documented idiom for
    debt that cannot yet be stated (`memory/feedback_true_placeholder_fix_pattern`):
    it adds no content, and it removes the falsity by making the discrete topology
    simply fail to qualify. It becomes a real definition when Layer 5 (Sobolev
    spaces) and Layer 7 (gauge orbit space) of the construction charter land — at
    which point this predicate is *defined*, not axiomatized, and the axiom below
    becomes provable rather than assumed. -/
opaque GribovAdmissibleTopology
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (τ : TopologicalSpace (ConnectionForm G P M PB)) : Prop

/-- **Mathlib debt axiom (session 239; statement repaired session 787):**
    Singer's theorem on the non-existence of a continuous global gauge slice for
    non-abelian gauge theories.

    **Mathematical content.** For non-abelian gauge group G and any
    Gribov-admissible topology τ on the space of connections (in the intended
    reading, the Sobolev W^{k,p} topology), there is no set `S` that forms a
    continuous gauge slice in the sense of `IsContinuousGaugeSlice`. This
    is the Gribov ambiguity (Singer 1978): the orbit projection
    `A → A/G` is a non-trivial principal G-bundle, and a continuous
    global section would trivialize it — contradicting the non-trivial
    topology of `BG` that obstructs such a section.

    **Mathlib gap.** The proof requires:
      1. Sobolev W^{k,p} infrastructure on the infinite-dimensional
         connection space.
      2. Principal-bundle theory for infinite-dimensional fibers.
      3. Non-triviality of `π_i(BG)` for non-abelian compact simple G,
         reducing via obstruction theory.
    None of this is in Mathlib v4.30 (it requires research-level
    infinite-dimensional differential topology). The statement is
    rigorous; the proof lives in differential-topology papers
    (Singer 1978; Mitter-Viallet 1981).

    **References.**
    * Singer, I.M., "Some remarks on the Gribov ambiguity,"
      *Commun. Math. Phys.* 60 (1978), 7-12.
    * Mitter, P.K. & Viallet, C.M., "On the Bundle of Connections and
      the Gauge Orbit Manifold in Yang-Mills Theory," *Commun. Math.
      Phys.* 79 (1981), 457-472.
    * Donaldson & Kronheimer, *Geometry of 4-Manifolds*, §4.2.5. -/
private axiom gribov_no_global_gauge_axiom
    (τ : TopologicalSpace (ConnectionForm G P M PB))
    (hτ : GribovAdmissibleTopology τ)
    (hG : ¬ ∀ (g h : G), g * h = h * g) :
    ¬ ∃ (S : Set (ConnectionForm G P M PB)), IsContinuousGaugeSlice τ S

/-- **The `GribovAdmissibleTopology` hypothesis is necessary, not decorative.**

    Dropping it makes the Gribov statement FALSE, and this is the proof. Take the
    discrete topology `⊥`: every map out of it is continuous, so the
    continuity requirement in `IsContinuousGaugeSlice` costs nothing, and the
    set-theoretic slice built by choosing one representative per gauge orbit
    (`Quotient.out` on the setoid from `gaugeEquivalent_equiv`) is a *continuous*
    gauge slice. So the unrestricted claim "for every topology τ, no continuous
    gauge slice exists" fails at τ = ⊥ whenever the gauge group is non-abelian.

    This is why the axiom above carries `hτ`. Between sessions 239 and 787 it did
    not, and the unrestricted form was inconsistent — `False` was derivable from
    it together with any non-abelian `G`. No result was contaminated (nothing
    outside this file ever invoked `gribov_no_global_gauge`), but the defect was
    real and live. Session 787 found it while triaging the 18 axioms that the
    stratification script had silently defaulted to "physics-extended".

    Physically this is the right shape: the Gribov obstruction is a statement
    about the *topology* of the gauge orbit space, so it must depend on which
    topology the connection space carries. A theorem that held for every topology,
    including ones with no analytic content, was always suspicious on its face. -/
theorem gribov_hypothesis_is_necessary
    (hG : ¬ ∀ (g h : G), g * h = h * g) :
    ∃ (τ : TopologicalSpace (ConnectionForm G P M PB))
      (S : Set (ConnectionForm G P M PB)), IsContinuousGaugeSlice τ S := by
  classical
  letI inst : Setoid (ConnectionForm G P M PB) := ⟨GaugeEquivalent, gaugeEquivalent_equiv⟩
  refine ⟨⊥, Set.range (fun q : Quotient inst => q.out), ?_, ?_⟩
  · -- A choice of one representative per orbit is a set-theoretic gauge slice.
    intro ω
    refine ⟨(Quotient.mk inst ω).out, ⟨⟨Quotient.mk inst ω, rfl⟩, ?_⟩, ?_⟩
    · exact Quotient.exact (Quotient.out_eq (Quotient.mk inst ω)).symm
    · rintro ω'' ⟨⟨q, rfl⟩, hequiv⟩
      have hq : Quotient.mk inst ω = q := by
        rw [Quotient.eq_iff_equiv.mpr hequiv, Quotient.out_eq]
      rw [hq]
  · -- and in the discrete topology the selection map is continuous for free.
    refine ⟨fun ω => (Quotient.mk inst ω).out, fun ω => ⟨⟨Quotient.mk inst ω, rfl⟩, ?_⟩, ?_⟩
    · exact Quotient.exact (Quotient.out_eq (Quotient.mk inst ω)).symm
    · exact continuous_bot

/-- The Gribov problem (Singer's theorem):
    For a non-abelian gauge theory, no *continuous* global gauge slice exists
    when the space of connections is given the Sobolev topology. This is the
    obstruction to naive gauge fixing in non-abelian gauge theories.

    The hypothesis requires:
    1. The gauge group G is non-abelian (excludes U(1) -- Coulomb gauge works for QED)
    2. A topology τ on the connection space, AND `GribovAdmissibleTopology τ` --
       the s787 statement repair. Item 2 used to be "a topology τ (representing
       the Sobolev W^{k,p} topology)", with the parenthesis carrying the whole
       physical content and the TYPE carrying none of it. Over an arbitrary τ the
       statement is false; `gribov_hypothesis_is_necessary` proves it by
       exhibiting a continuous gauge slice in the discrete topology.

    Key mathematical point: a set-theoretic gauge slice always exists by AC,
    but the orbit projection A -> A/G has non-trivial topology for non-abelian G,
    preventing a continuous global section. Note this is precisely why the
    admissibility hypothesis cannot be dropped -- "non-trivial topology" is a
    premise about τ, so a τ-free statement could never have been right.

    Discharged in session 239 via `gribov_no_global_gauge_axiom`
    (Mathlib-debt; research-level, requires Sobolev / infinite-dim
    bundle infrastructure not in Mathlib).

    REFERENCE: Singer, Commun. Math. Phys. 60 (1978), 7-12
    SEE ALSO: Donaldson & Kronheimer, Geometry of 4-Manifolds, Ch. 4 -/
theorem gribov_no_global_gauge
    (τ : TopologicalSpace (ConnectionForm G P M PB))
    (hτ : GribovAdmissibleTopology τ)
    (hG : ¬ ∀ (g h : G), g * h = h * g) :
    ¬ ∃ (S : Set (ConnectionForm G P M PB)), IsContinuousGaugeSlice τ S :=
  gribov_no_global_gauge_axiom τ hτ hG


/-!
### `gaugeElement_inv_continuous_axiom` is false as stated (session 919)

`PrincipalBundle` asks for a continuous projection, a continuous action, freeness
and transitivity on fibres. It does not ask for the division map — the `g` with
`g • p = q` for `p, q` in one fibre — to depend continuously on `(p, q)`, and it has
no local triviality. Without that, a continuous gauge transformation can have a
discontinuous gauge element and a discontinuous inverse, and the axiom above,
which quantifies over every such bundle, derives `False`.

The counter-model is a bundle over a point.
* Structure group `CexG = Perm ℚ` with the discrete topology.
* Total space `CexP = Perm ℚ`, acted on by left multiplication. A set is open iff
  it is closed under right multiplication by the integer translations `x ↦ x + n`.
  Left translations preserve that, so the action is continuous.
* `σ x = 2 x`. Conjugating an integer translation by `σ` gives an integer
  translation (`x + n ↦ x + 2n`); conjugating by `σ⁻¹` does not (`x + 1 ↦ x + 1/2`).
* `cexGauge p = p σ⁻¹` is a gauge transformation (continuous by the first
  conjugation fact). Its gauge element at `p` is `p σ⁻¹ p⁻¹`, so the map the
  axiom calls continuous is `p ↦ p σ`, and that map is not continuous: the open set
  of integer translations pulls back to a set containing `σ⁻¹` but not `σ⁻¹ τ`.

`gaugeElement_inv_continuous_hypothesis_yields_false` takes the axiom's statement
as a hypothesis (at `Type`), so it stays checkable if the axiom is deleted;
`gaugeElement_inv_continuous_axiom_yields_false` is the live form. Textbook
statements of the axiom's content assume a locally trivial bundle (Kobayashi–Nomizu
I §I.5; Husemoller, *Fibre Bundles*, Ch. 4 §2), where the division map is continuous.
-/

namespace GaugeInvRefutation

/-- Counter-model structure group: permutations of `ℚ`, discrete topology. -/
def CexG : Type := Equiv.Perm ℚ
instance : Group CexG := inferInstanceAs (Group (Equiv.Perm ℚ))
instance : TopologicalSpace CexG := ⊥
instance : DiscreteTopology CexG := ⟨rfl⟩

/-- Counter-model total space: a second copy of `Perm ℚ`. -/
def CexP : Type := Equiv.Perm ℚ

/-- The integer translations `x ↦ x + n`. -/
def intTranslations : Set (Equiv.Perm ℚ) := {h | ∃ n : ℤ, ∀ x, h x = x + n}

/-- Right multiplication of a point of `CexP` by a permutation. -/
def rmul (p : CexP) (h : Equiv.Perm ℚ) : CexP := (show Equiv.Perm ℚ from p) * h

instance : MulAction CexG CexP where
  smul g p := (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p)
  one_smul p := one_mul (show Equiv.Perm ℚ from p)
  mul_smul g h p := mul_assoc (show Equiv.Perm ℚ from g) h p

/-- A set is open iff it is closed under right multiplication by `intTranslations`. -/
instance : TopologicalSpace CexP where
  IsOpen U := ∀ x ∈ U, ∀ h ∈ intTranslations, rmul x h ∈ U
  isOpen_univ := fun _ _ _ _ => Set.mem_univ _
  isOpen_inter := fun _ _ hU hV x hx h hh => ⟨hU x hx.1 h hh, hV x hx.2 h hh⟩
  isOpen_sUnion := fun S hS x hx h hh => by
    obtain ⟨U, hUS, hxU⟩ := hx
    exact ⟨U, hUS, hS U hUS x hxU h hh⟩

theorem isOpen_cexP {U : Set CexP} :
    IsOpen U ↔ ∀ x ∈ U, ∀ h ∈ intTranslations, rmul x h ∈ U := Iff.rfl

/-- Doubling, as a permutation of `ℚ`. -/
def doubling : Equiv.Perm ℚ where
  toFun x := 2 * x
  invFun x := x / 2
  left_inv x := by simp
  right_inv x := by simp only; ring

/-- The unit translation. -/
def unitShift : Equiv.Perm ℚ := Equiv.addRight 1

theorem doubling_apply (x : ℚ) : doubling x = 2 * x := rfl
theorem doubling_inv_apply (x : ℚ) : doubling⁻¹ x = x / 2 := rfl
theorem unitShift_apply (x : ℚ) : unitShift x = x + 1 := rfl

theorem unitShift_mem : unitShift ∈ intTranslations := ⟨1, fun x => by simp [unitShift_apply]⟩
theorem one_mem_intTranslations : (1 : Equiv.Perm ℚ) ∈ intTranslations :=
  ⟨0, fun x => by simp⟩

/-- Conjugation by `doubling` keeps integer translations: `x + n ↦ x + 2n`. -/
theorem doubling_conj_mem {h : Equiv.Perm ℚ} (hh : h ∈ intTranslations) :
    doubling * h * doubling⁻¹ ∈ intTranslations := by
  obtain ⟨n, hn⟩ := hh
  refine ⟨2 * n, fun x => ?_⟩
  simp only [Equiv.Perm.mul_apply, doubling_inv_apply, hn, doubling_apply]
  push_cast; ring

/-- Conjugation by `doubling⁻¹` does not: `doubling⁻¹ * unitShift * doubling` is `x ↦ x + 1/2`. -/
theorem doubling_inv_conj_not_mem : doubling⁻¹ * unitShift * doubling ∉ intTranslations := by
  rintro ⟨n, hn⟩
  have h0 := hn 0
  simp only [Equiv.Perm.mul_apply, doubling_apply, unitShift_apply, doubling_inv_apply] at h0
  norm_num at h0
  have h2 : ((2 * n : ℤ) : ℚ) = 1 := by push_cast; linarith
  have : 2 * n = 1 := by exact_mod_cast h2
  omega

/-- The counter-model bundle, over a point. -/
noncomputable def cexBundle : PrincipalBundle CexG CexP Unit where
  proj := fun _ => ()
  proj_continuous := continuous_const
  proj_surjective := fun _ => ⟨(1 : Equiv.Perm ℚ), rfl⟩
  action_continuous := by
    refine continuous_prod_of_discrete_left.mpr fun g => ?_
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_cexP] at hU ⊢
    intro x hx h hh
    have := hU _ hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    change (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from x) * h) ∈ U
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from x) * h ∈ U at this
    rwa [mul_assoc] at this
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g hg => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) = p at hg
    exact mul_eq_right.mp hg
  action_transitive := fun p q _ =>
    ⟨(show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹, by
      change (show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹ *
        (show Equiv.Perm ℚ from p) = q
      group⟩

/-- `p ↦ p σ⁻¹`: a continuous, fibre-preserving, equivariant automorphism. -/
noncomputable def cexGauge : GaugeTransformation cexBundle where
  toFun p := rmul p doubling⁻¹
  continuous_toFun := by
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_cexP] at hU ⊢
    intro x hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    have := hU _ hx _ (doubling_conj_mem hh)
    change (show Equiv.Perm ℚ from x) * doubling⁻¹ * (doubling * h * doubling⁻¹) ∈ U at this
    change (show Equiv.Perm ℚ from x) * h * doubling⁻¹ ∈ U
    convert this using 1
    group
  covers_id := fun _ => rfl
  equivariant := fun p g => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) * doubling⁻¹ =
      (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from p) * doubling⁻¹)
    exact mul_assoc _ _ _

/-- The gauge element of `cexGauge` at `p` is `p σ⁻¹ p⁻¹`. -/
theorem cexGauge_gaugeElement (p : CexP) :
    cexGauge.gaugeElement p =
      (show Equiv.Perm ℚ from p) * doubling⁻¹ * (show Equiv.Perm ℚ from p)⁻¹ := by
  symm
  apply GaugeTransformation.gaugeElement_unique
  change (show Equiv.Perm ℚ from p) * doubling⁻¹ * (show Equiv.Perm ℚ from p)⁻¹ *
    (show Equiv.Perm ℚ from p) = (show Equiv.Perm ℚ from p) * doubling⁻¹
  group

/-- The map the axiom calls continuous is `p ↦ p σ` on the counter-model. -/
theorem cexGauge_inv_map :
    (fun p : CexP => (cexGauge.gaugeElement p)⁻¹ • p) = fun p => rmul p doubling := by
  funext p
  rw [cexGauge_gaugeElement]
  change ((show Equiv.Perm ℚ from p) * doubling⁻¹ * (show Equiv.Perm ℚ from p)⁻¹)⁻¹ *
    (show Equiv.Perm ℚ from p) = (show Equiv.Perm ℚ from p) * doubling
  group

/-- `p ↦ p σ` is not continuous on the counter-model. -/
theorem rmul_doubling_not_continuous : ¬ Continuous (fun p : CexP => rmul p doubling) := by
  intro hc
  have hopen : IsOpen (show Set CexP from intTranslations) := by
    rw [isOpen_cexP]
    rintro x ⟨m, hm⟩ h ⟨n, hn⟩
    refine ⟨m + n, fun y => ?_⟩
    change (show Equiv.Perm ℚ from x) (h y) = y + ((m + n : ℤ) : ℚ)
    rw [hn, hm]; push_cast; ring
  have hpre := hc.isOpen_preimage _ hopen
  rw [isOpen_cexP] at hpre
  have hmem : (show CexP from (doubling⁻¹ : Equiv.Perm ℚ)) ∈
      (fun p : CexP => rmul p doubling) ⁻¹' (show Set CexP from intTranslations) := by
    simp only [Set.mem_preimage]
    change doubling⁻¹ * doubling ∈ intTranslations
    rw [inv_mul_cancel]; exact one_mem_intTranslations
  have := hpre _ hmem unitShift unitShift_mem
  simp only [Set.mem_preimage] at this
  exact doubling_inv_conj_not_mem this

end GaugeInvRefutation

/-- **The statement of `gaugeElement_inv_continuous_axiom` is false** (session 919).
    Taken as a hypothesis at `Type`, it derives `False` on the counter-model of
    `GaugeInvRefutation`. Pure kernel, and independent of the axiom, so it remains
    valid if the axiom is deleted. -/
theorem gaugeElement_inv_continuous_hypothesis_yields_false
    (h : ∀ (G : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
      (P M : Type) [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
      (PB : PrincipalBundle G P M) (f : GaugeTransformation PB),
      Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)) : False := by
  have hc := h GaugeInvRefutation.CexG GaugeInvRefutation.CexP Unit
    GaugeInvRefutation.cexBundle GaugeInvRefutation.cexGauge
  rw [GaugeInvRefutation.cexGauge_inv_map] at hc
  exact GaugeInvRefutation.rmul_doubling_not_continuous hc

/-- **`gaugeElement_inv_continuous_axiom` derives `False`** (session 919): the
    live form. Its closure is the kernel three plus that axiom. -/
theorem gaugeElement_inv_continuous_axiom_yields_false : False :=
  gaugeElement_inv_continuous_hypothesis_yields_false
    (fun _ _ _ _ _ _ _ _ _ _ f => gaugeElement_inv_continuous_axiom f)

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry gaugeActionOnConnection
assert_no_sorry gaugeEquivalent_equiv
assert_no_sorry yangMills_gauge_invariant_bundle
assert_no_sorry gribov_no_global_gauge
end PhysProof
-- ============================================================
