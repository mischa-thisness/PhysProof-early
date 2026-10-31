/- @dashboard
id: stones_thm
label: Stone's Theorem
phase: 1
difficulty: hard
blocks: schrodinger, ovd
blockedBy: spectral_thm
milestone: true
desc: Bijection between self-adjoint operators and strongly continuous unitary groups: U(t) = e^{-iHt}
relevance: Stone's theorem is the mathematical reason quantum mechanics works: self-adjoint Hamiltonians generate unitary time evolution. For Yang-Mills, the Hamiltonian generates the QFT dynamics, and the mass gap controls the decay rate of correlations.
diffRationale: Full Stone correspondence is pure kernel since s913, by two independent in-house routes kept side by side. Canonical route (s913, 2026-09-29, section StonePortB): the Borel-grade group BorelPVM.stoneGroupB (U(t) = ∫ e^{itλ} dE through the bounded calculus offDiagOpB), its generator identified with ∫ λ dE including the domain (BorelPVM.generator_stoneGroupB: dominated convergence one way, Fatou the other), group-from-generator uniqueness (StronglyContUnitaryGroup.eq_of_generator_eq, elementary: symmetry of the generator, no functional calculus), and the bijection stonesEquivB. Mac-seat route (2026-10-03/04, section StoneNativeBorelMac): BorelPVM.unitaryGroup (the same object as stoneGroupB: unitaryGroup_eq_stoneGroupB, rfl), generator equality by maximal self-adjointness (UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension, BorelPVM.unitaryGroup_generator), stones_theorem_forward_nativeBorel, and its own proofs of uniqueness and of the bijection kept as kernel-checked examples. The former axiom stones_theorem_bijection_nontrivial_axiom (s250) is a theorem with its original name and statement. Reverse direction (generator is self-adjoint) is sorry-free via symmetry + Ran(A±i)=H (Bochner integral). spectralGenerator_extends_borel and stones_theorem keep their s209 conditional-form hypotheses as reduction lemmas; the Stone-quotient hypothesis is discharged at the spectral group since s797 (stone_quotient_L2_convergence + stone_quotient_tendsto; corollaries spectralGenerator_extends_borel_unconditional / spectralGenerator_restriction_borel_unconditional / stones_theorem_forward_borel_unconditional). 0 sorry tokens, 0 axioms.
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-18
ref: Reed & Simon Vol. I, Thm VIII.7
url: https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups
links:
  - Stone's theorem on one-parameter unitary groups (Wikipedia) | https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups | wiki
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - C0-semigroup (Wikipedia) | https://en.wikipedia.org/wiki/C0-semigroup | wiki
  - Mathlib: ContinuousFunctionalCalculus | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/ContinuousFunction/FunctionalCalculus.html | mathlib
  - nLab: one-parameter semigroup | https://ncatlab.org/nlab/show/one-parameter+semigroup | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Hall, *Quantum Theory for Mathematicians* | https://link.springer.com/book/10.1007/978-1-4614-7116-5 | textbook
  - Stone 1932: On one-parameter unitary groups in Hilbert space | https://doi.org/10.2307/1968538 | paper
  - Diaz-Caro & Garcia-Perez 2002: On generalized Stone's Theorem | https://arxiv.org/abs/math/0205252 | paper
---
# Stone's Theorem: Self-Adjoint Operators and Unitary Groups

## Research by Gemini

**What it is:** It states that there is a strict 1-to-1 correspondence between strongly continuous one-parameter unitary groups $U(t)$ and self-adjoint operators $H$, specifically $U(t) = e^{-itH}$.

**Role in PhysProof:** This formally bridges continuous time evolution in quantum systems with the Hamiltonian (energy) operator. It guarantees that if you have a valid time evolution, you have an observable energy.

This file states Stone's theorem, which establishes a bijective
correspondence between self-adjoint operators on a Hilbert space and
strongly continuous one-parameter unitary groups.

## Main definitions

* `PhysProof.UnitaryOp` — a unitary operator preserving inner products.
* `PhysProof.StronglyContUnitaryGroup` — a strongly continuous
  one-parameter unitary group U(t) with U(0) = I, U(s+t) = U(s)U(t).
* `PhysProof.StronglyContUnitaryGroup.generator` — the infinitesimal
  generator A where Ax = lim_{t->0} (U(t)x - x)/(it).

## Main results

* `PhysProof.stones_theorem_unconditional` — the full bijective correspondence,
  pure kernel since s913.
* `PhysProof.stonesEquivB` — the bijection itself (s913, section `StonePortB`):
  `A ↦ ∫ e^{itλ} dE_A` (`PhysProof.BorelPVM.stoneGroupB`), inverse `G ↦ G.generator`;
  `PhysProof.BorelPVM.generator_stoneGroupB` identifies the generator with `∫ λ dE`,
  domain included.
* `PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq` — equal generators
  determine equal groups, proved without any functional calculus.
* `PhysProof.stones_theorem_bijection_nontrivial_axiom` — the nontrivial-case
  bijection; an axiom from s250 to s913, a theorem since (the name is historical).
* `PhysProof.stones_theorem_reverse` — every strongly continuous unitary
  group has a self-adjoint generator.
* `PhysProof.stones_theorem_forward_borel` — every self-adjoint A generates
  a unitary group U(t) = e^{itA} over the legacy all-sets `SpectralMeasure`
  (the measurable-grade `stones_theorem_forward` was deleted s905, road-001 step A).
* `PhysProof.stones_theorem` — the historical conditional-form reduction lemma.
* Mac-seat native-Borel route (2026-10-03/04, section `StoneNativeBorelMac`), an
  independent second proof under its own names: `PhysProof.BorelPVM.unitaryGroup`
  (identified with `stoneGroupB` by `PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB`),
  `PhysProof.BorelPVM.unitaryGroup_generator`,
  `PhysProof.stones_theorem_forward_nativeBorel`; its proofs of uniqueness and of the
  bijection are kept there as kernel-checked `example`s.

## Physics context

Stone's theorem is the mathematical foundation of quantum dynamics:
- The Hamiltonian H (energy observable) is a self-adjoint operator
- Time evolution is given by U(t) = e^{-iHt} (Schrodinger picture)
- Stone's theorem guarantees this is a valid unitary evolution
- Conversely, any unitary evolution comes from a Hamiltonian

The theorem also underlies:
- Symmetries in QM (e.g., translations <-> momentum, rotations <-> angular momentum)
- Noether's theorem in the quantum setting
- The relationship between observables and symmetry generators

-- gemini-suggest: use the uniqueness part of the `spectral_theorem` to prove that the generator of a unitary group is uniquely determined, which is essential for the bijective correspondence in Stone's theorem.
-- STATUS: ACCEPTED — correct strategy pointer.

## Connection to Yang-Mills

Stone's theorem connects the Yang-Mills Hamiltonian (a self-adjoint operator
whose spectrum encodes the mass gap) to unitary time evolution of the quantum
field theory. Real-time unitary evolution preserves norms, including the norm
of an excitation orthogonal to an invariant vacuum. Exponential suppression
belongs to imaginary-time evolution: if H is nonnegative, the vacuum has energy
zero, and the spectrum on its orthogonal complement lies in [Δ, ∞), then
e^{-tH} contracts that subspace by at most e^{-tΔ} for t ≥ 0. This module proves
the real-time Stone correspondence; it does not assert that imaginary-time bound.
-/

/- PLAIN
Imagine every smooth way of continuously turning a system so that nothing is ever lost or duplicated; this file proves that each such continuous turning-in-time has exactly one underlying **speed dial** — a single fixed rule that sets how fast and in what direction things rotate at every instant — and that the dial and the motion determine each other completely, both forward and backward in time. The **generator** is that speed dial: knowing it tells you the whole history of the motion in both directions.
confidence: 71
breaks: A finite dial has no counterpart to the unbounded generator and its subtle domain (it only exists where the difference-quotient limit converges) on an infinite-dimensional Hilbert space.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="20" cy="40" r="11" stroke="var(--green)"/>
  <line x1="20" y1="40" x2="26" y2="32" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="14.5" y1="30.5" x2="12.8" y2="28.5" stroke="var(--text2)"/>
  <line x1="25.5" y1="30.5" x2="27.2" y2="28.5" stroke="var(--text2)"/>
  <line x1="33" y1="40" x2="46" y2="40" stroke="var(--text2)"/>
  <polyline points="42,37 46,40 42,43" stroke="var(--text2)"/>
  <polyline points="37,37 33,40 37,43" stroke="var(--text2)"/>
  <circle cx="61" cy="40" r="12" stroke="var(--text2)"/>
  <circle cx="61" cy="28" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="69.8,38.5 73,42 76.2,38.5" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol I
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6
  "Section VIII.7, Stone's theorem connecting one-parameter unitary groups to self-adjoint generators"

PAPER: Stone, On one-parameter unitary groups in Hilbert space, Ann. Math. 33 (1932)
  url: https://doi.org/10.2307/1968538
  doi: 10.2307/1968538
  cited_by: 274
  "Original proof that every strongly continuous one-parameter unitary group has a self-adjoint generator"

PAPER: [Reed & Simon Vol I, Theorem VIII.8](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: Reed & Simon Vol. I, Thm VIII.8
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: Reed & Simon Vol. I, Thm VII.2 + VIII.8
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: [Reed & Simon, Methods of Modern Mathematical Physics Vol. I: Functional Analysis](https://scholar.google.com/scholar?q=Reed%20%26%20Simon%2C%20Methods%20of%20Modern%20Mathematical%20Physics%20Vol.%20I%3A%20Functional%20Analysis)
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: [Reed & Simon Vol I, Theorem VIII.7-8](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6
-/

/- NARRATIVE
Stone's theorem is the mathematical reason quantum mechanics has a Hamiltonian: it
establishes that every strongly continuous one-parameter unitary group on a Hilbert space
arises from a unique self-adjoint operator, and conversely, providing the rigorous bridge
between quantum observables and time evolution via U(t) = e^{iAt}. This formalization
follows Reed and Simon's treatment (Methods of Modern Mathematical Physics, Vol. I,
Theorem VIII.8) and formalizes both directions of the correspondence: the forward
direction constructs the unitary group from a self-adjoint operator's spectral measure by
integrating the bounded functions lambda to e^{i lambda t} against the projection-valued
measure, while the reverse direction proves the generator of any strongly continuous
unitary group is self-adjoint via a Bochner integral construction -- for any z in H, the
vector w = -i integral from 0 to infinity of e^{-s} U(s)z ds lies in the generator's
domain and witnesses surjectivity of Range(A plus or minus iI) = H, which combined with
symmetry forces D(A*) = D(A) through an orthogonality argument. In physics, this theorem
underlies every quantum system: the Hamiltonian H generates time evolution U(t) =
e^{-iHt}, and for Yang-Mills specifically, the mass gap Delta > 0 in the Hamiltonian's
spectrum governs imaginary-time suppression above the vacuum; real-time evolution
preserves norms. The file carries zero open sorrys and zero axioms: the reverse direction
(stones_theorem_reverse) is entirely sorry-free including the 200-line self-adjointness
proof, and inner-product continuity of the spectral unitary group is fully proved from
strong continuity. The full correspondence is pure kernel since 2026-09-29 (Linux seat,
working label s913, recorded as session 917). The
canonical route (section StonePortB) builds the group from a Borel PVM through the bounded
Borel calculus, identifies its generator with the integral of lambda against the PVM on
the full second-moment domain (dominated convergence one way, Fatou the other), proves
that a group is determined by its generator from symmetry alone, and packages the
bijection as stonesEquivB. The Mac seat reached the same theorem independently (2026-10-03
and 2026-10-04, section StoneNativeBorelMac), identifying the generator by maximal
self-adjointness instead of Fatou; that route is kept under its own names. The
compatibility name stones_theorem_bijection_nontrivial_axiom, an axiom from session 250,
now names a theorem. The session-209 conditional-form lemmas
(spectralGenerator_extends_borel, stones_theorem) remain as reduction interfaces, while
stones_theorem_unconditional proves the correspondence without those hypotheses.
-/

import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import Mathlib.MeasureTheory.Integral.ExpDecay
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate
open MeasureTheory intervalIntegral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A unitary operator on a Hilbert space: a bounded linear map U
satisfying U*U = I and UU* = I (equivalently, U preserves inner products
and is surjective). -/
structure UnitaryOp (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The unitary operator as a continuous linear map -/
  toClm : H →L[ℂ] H
  /-- U preserves inner products -/
  inner_preserving : ∀ (x y : H), @inner ℂ H _ (toClm x) (toClm y) = @inner ℂ H _ x y
  /-- U is surjective -/
  surjective : Function.Surjective toClm

/-- Two unitary operators with equal CLM components are equal.

Since `inner_preserving` and `surjective` are `Prop`-valued fields, they are
equal by proof irrelevance once the data field `toClm` matches. -/
@[ext]
theorem UnitaryOp.ext' {U V : UnitaryOp H} (h : U.toClm = V.toClm) : U = V := by
  cases U; cases V; simp only at h; subst h; rfl

namespace UnitaryOp

/-- The identity is unitary. -/
def one : UnitaryOp H where
  toClm := ContinuousLinearMap.id ℂ H
  inner_preserving := by intro x y; simp
  surjective := Function.surjective_id

/-- Composition of unitary operators is unitary. -/
def comp (U V : UnitaryOp H) : UnitaryOp H where
  toClm := U.toClm.comp V.toClm
  inner_preserving := by
    intro x y
    simp only [ContinuousLinearMap.comp_apply]
    rw [U.inner_preserving, V.inner_preserving]
  surjective := U.surjective.comp V.surjective

/-- A unitary operator preserves norms: ‖Ux‖ = ‖x‖.

This follows directly from inner product preservation: ‖Ux‖² = ⟨Ux, Ux⟩ = ⟨x, x⟩ = ‖x‖². -/
theorem norm_apply (U : UnitaryOp H) (x : H) : ‖U.toClm x‖ = ‖x‖ := by
  have h := U.inner_preserving x x
  rw [@inner_self_eq_norm_sq_to_K ℂ, @inner_self_eq_norm_sq_to_K ℂ] at h
  have h2 : (‖U.toClm x‖ : ℝ) ^ 2 = (‖x‖ : ℝ) ^ 2 := by exact_mod_cast h
  exact sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _) |>.mp h2

/-- A unitary operator is injective.

Since U preserves norms, if Ux = Uy then ‖x - y‖ = ‖U(x-y)‖ = ‖Ux - Uy‖ = 0,
so x = y. -/
theorem injective (U : UnitaryOp H) : Function.Injective U.toClm := by
  intro x y h
  have : ‖x - y‖ = 0 := by
    rw [← U.norm_apply (x - y), map_sub, h, sub_self, norm_zero]
  exact sub_eq_zero.mp (norm_eq_zero.mp this)

end UnitaryOp

/-- A strongly continuous one-parameter unitary group is a homomorphism
U : ℝ → U(H) from the additive group of reals to unitary operators,
which is continuous in the strong operator topology.

This means:
1. U(0) = I
2. U(s + t) = U(s) U(t) for all s, t ∈ ℝ
3. For each x ∈ H, the map t ↦ U(t)x is continuous ℝ → H -/
structure StronglyContUnitaryGroup (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The one-parameter family of unitary operators -/
  U : ℝ → UnitaryOp H
  /-- U(0) = I -/
  map_zero : U 0 = UnitaryOp.one
  /-- Group homomorphism property: U(s + t) = U(s) ∘ U(t) -/
  map_add : ∀ (s t : ℝ), (U (s + t)).toClm = ((U s).toClm).comp (U t).toClm
  /-- Strong continuity: for each x, t ↦ U(t)x is continuous -/
  strong_continuity : ∀ (x : H), Continuous (fun t => (U t).toClm x)

namespace StronglyContUnitaryGroup

variable (G : StronglyContUnitaryGroup H)

/-- The generator of a strongly continuous unitary group.

The generator A is defined by:
  D(A) = {x ∈ H | lim_{t→0} (U(t)x - x)/(it) exists}
  Ax = lim_{t→0} (U(t)x - x)/(it)

Stone's theorem shows that A is self-adjoint. -/
def generator : UnboundedOperator H where
  domain := {
    carrier := { x : H | ∃ (y : H), Filter.Tendsto
        (fun (t : ℝ) => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y) }
    add_mem' := by
      intro x₁ x₂ ⟨y₁, hy₁⟩ ⟨y₂, hy₂⟩
      refine ⟨y₁ + y₂, ?_⟩
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (x₁ + x₂) - (x₁ + x₂))
          = ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x₁ - x₁)
          + ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x₂ - x₂) := by
        intro t
        rw [(G.U t).toClm.map_add x₁ x₂,
            show (G.U t).toClm x₁ + (G.U t).toClm x₂ - (x₁ + x₂)
                = ((G.U t).toClm x₁ - x₁) + ((G.U t).toClm x₂ - x₂) from by abel,
            smul_add]
      simp_rw [heq]
      exact Filter.Tendsto.add hy₁ hy₂
    zero_mem' := by
      refine ⟨0, ?_⟩
      simp only [ContinuousLinearMap.map_zero, sub_zero, smul_zero]
      exact tendsto_const_nhds
    smul_mem' := by
      intro c x ⟨y, hy⟩
      refine ⟨c • y, ?_⟩
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (c • x) - c • x)
          = c • (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x)) := by
        intro t
        rw [(G.U t).toClm.map_smul c x, ← smul_sub, smul_comm]
      simp_rw [heq]
      exact Filter.Tendsto.const_smul hy c
  }
  domain_dense := by
    -- Density of the generator domain via approximate identities.
    -- For x ∈ H, x_ε = ε⁻¹ ∫₀^ε U(s)x ds lies in D(A) and x_ε → x as ε → 0⁺.
    -- The proof that x_ε ∈ D(A) uses:
    --   U(t)(∫₀^ε f ds) = ∫_t^{t+ε} f ds (by CLM commuting with integral + group law)
    -- so the difference quotient ((ti)⁻¹)(U(t)x_ε - x_ε) factors through
    -- real slopes of the antiderivative, which converge by FTC.
    -- REFERENCE: Reed & Simon Vol I, Theorem VIII.8; Pazy, Theorem 1.2.4
    rw [dense_iff_closure_eq]
    ext x
    simp only [Set.mem_univ, iff_true]
    rw [Metric.mem_closure_iff]
    intro ε hε
    -- Abbreviations
    set f : ℝ → H := fun s => (G.U s).toClm x with hf_def
    set F : ℝ → H := fun t => ∫ s in (0 : ℝ)..t, f s with hF_def
    have hf_cont : Continuous f := G.strong_continuity x
    have hf0 : f 0 = x := by
      simp only [hf_def, G.map_zero]
      exact ContinuousLinearMap.id_apply x
    have hF0 : F 0 = 0 := by
      simp [hF_def, intervalIntegral.integral_same]
    have hf_ii : ∀ a b, IntervalIntegrable f volume a b :=
      fun a b => hf_cont.intervalIntegrable a b
    -- FTC at 0: F has full derivative f(0) = x at 0
    have hF_deriv0 : HasDerivAt F x 0 := by
      rw [← hf0]
      exact intervalIntegral.integral_hasDerivAt_right
        (hf_ii 0 0)
        hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
        hf_cont.continuousAt
    -- Slope convergence: t⁻¹ F(t) → x as t → 0 in {0}ᶜ
    have hslope0 : Filter.Tendsto (slope F 0)
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds x) :=
      hasDerivAt_iff_tendsto_slope.mp hF_deriv0
    -- slope F 0 t = t⁻¹ • F(t) since F(0) = 0
    have hslope_eq : ∀ t : ℝ, slope F 0 t = (t⁻¹ : ℝ) • F t := by
      intro t; simp [slope, hF0]
    -- So t⁻¹ • F(t) → x as t → 0 in {0}ᶜ
    have hsmulF : Filter.Tendsto (fun t : ℝ => (t⁻¹ : ℝ) • F t)
        (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds x) :=
      hslope0.congr (fun t => hslope_eq t)
    -- Restrict to Ioi 0 (positive side) to pick a good δ
    have hsmulF_pos : Filter.Tendsto (fun t : ℝ => (t⁻¹ : ℝ) • F t)
        (nhdsWithin 0 (Set.Ioi 0)) (nhds x) :=
      hsmulF.mono_left (nhdsWithin_mono _ (fun t ht =>
        Set.mem_compl_singleton_iff.mpr (Set.mem_Ioi.mp ht).ne'))
    rw [Metric.tendsto_nhdsWithin_nhds] at hsmulF_pos
    obtain ⟨δ, hδ_pos, hδ⟩ := hsmulF_pos ε hε
    set δ' := δ / 2
    have hδ'_pos : (0 : ℝ) < δ' := half_pos hδ_pos
    set x_a := (δ'⁻¹ : ℝ) • F δ'
    have hclose : dist x_a x < ε :=
      hδ (Set.mem_Ioi.mpr hδ'_pos)
        (by rw [Real.dist_eq, sub_zero, abs_of_pos hδ'_pos]
            exact half_lt_self hδ_pos)
    -- FTC at δ': F has full derivative f(δ') at δ'
    have hF_deriv_δ' : HasDerivAt F (f δ') δ' :=
      intervalIntegral.integral_hasDerivAt_right
        (hf_ii 0 δ')
        hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
        hf_cont.continuousAt
    -- Slope convergence at δ'
    have hslope_δ' : Filter.Tendsto (slope F δ')
        (nhdsWithin δ' {δ'}ᶜ) (nhds (f δ')) :=
      hasDerivAt_iff_tendsto_slope.mp hF_deriv_δ'
    refine ⟨x_a, ?_, by rwa [dist_comm]⟩
    -- Show x_a ∈ generator domain
    change ∃ (y : H), Filter.Tendsto
        (fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ •
          ((G.U t).toClm x_a - x_a))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y)
    -- The limit will be δ'⁻¹ • (-I) • (U(δ')x - x)
    -- = δ'⁻¹ • (-I) • (f(δ') - f(0))
    -- Factor: ((ti)⁻¹) • v = (-I) • (t⁻¹ • v)
    -- So we need: Tendsto (fun t => t⁻¹ • (U(t)x_a - x_a)) ... (nhds z)
    -- for z = δ'⁻¹ (f(δ') - f(0))
    -- then y = (-I) • z
    -- Step 1: U(t)(F(δ')) = ∫_t^{t+δ'} f du for any t ∈ ℝ
    have hUF : ∀ t : ℝ,
        (G.U t).toClm (F δ') = ∫ u in t..t + δ', f u := by
      intro t
      -- CLM commutes with integral
      have step1 : (G.U t).toClm (F δ') =
          ∫ s in (0 : ℝ)..δ', (G.U t).toClm (f s) := by
        rw [hF_def]
        exact (ContinuousLinearMap.intervalIntegral_comp_comm
          (G.U t).toClm (hf_ii 0 δ')).symm
      -- Group law: U(t)(f(s)) = f(t+s)
      have step2 : ∫ s in (0 : ℝ)..δ', (G.U t).toClm (f s) =
          ∫ s in (0 : ℝ)..δ', f (t + s) := by
        apply intervalIntegral.integral_congr
        intro s _
        simp only [hf_def]
        rw [← ContinuousLinearMap.comp_apply, ← G.map_add t s]
      -- Change of variable: ∫₀^δ' f(t+s) ds = ∫_t^{t+δ'} f(u) du
      have step3 : ∫ s in (0 : ℝ)..δ', f (t + s) =
          ∫ u in t..t + δ', f u := by
        rw [intervalIntegral.integral_comp_add_left f t]
        simp [add_zero]
      rw [step1, step2, step3]
    -- Step 2: U(t)(F(δ')) - F(δ') = ∫_ε^{ε+t} f - ∫_0^t f
    -- (with ε = δ' here)
    have hUF_diff : ∀ t : ℝ,
        (G.U t).toClm (F δ') - F δ' =
        (∫ u in δ'..δ' + t, f u) - (∫ u in (0 : ℝ)..t, f u) := by
      intro t
      rw [hUF t]
      -- ∫_t^{t+δ'} = ∫_t^0 + ∫_0^δ' + ∫_δ'^{δ'+t}
      -- but simpler: ∫_t^{t+δ'} = ∫_t^δ' + ∫_δ'^{δ'+t}
      -- and F(δ') = ∫_0^δ' = ∫_0^t + ∫_t^δ'
      -- So: ∫_t^{t+δ'} - F(δ') = ∫_δ'^{δ'+t} - ∫_0^t
      have hsplit1 : ∫ u in t..t + δ', f u =
          (∫ u in t..δ', f u) + (∫ u in δ'..δ' + t, f u) := by
        rw [show t + δ' = δ' + t from by ring]
        exact (intervalIntegral.integral_add_adjacent_intervals
          (hf_ii t δ') (hf_ii δ' (δ' + t))).symm
      have hsplit2 : F δ' = (∫ u in (0 : ℝ)..t, f u) +
          (∫ u in t..δ', f u) := by
        rw [hF_def]
        exact (intervalIntegral.integral_add_adjacent_intervals
          (hf_ii 0 t) (hf_ii t δ')).symm
      rw [hsplit1, hsplit2]; abel
    -- Integral splitting: ∫_a^b f = F(b) - F(a)
    have hintegral_eq : ∀ a b : ℝ, ∫ u in a..b, f u = F b - F a := by
      intro a b
      have hsplit : (∫ u in (0 : ℝ)..a, f u) + (∫ u in a..b, f u) = F b :=
        intervalIntegral.integral_add_adjacent_intervals
          (hf_ii 0 a) (hf_ii a b)
      have hFa : (∫ u in (0 : ℝ)..a, f u) = F a := rfl
      rw [hFa] at hsplit
      -- hsplit : F a + ∫_a^b f = F b
      -- So ∫_a^b f = F b - F a
      have := congr_arg (· - F a) hsplit
      simp only [add_sub_cancel_left] at this
      exact this
    -- Step 3: Factor the Stone quotient through real slopes
    -- ((ti)⁻¹) • (U(t)x_a - x_a) = (-I) • (t⁻¹ • (U(t)x_a - x_a))
    -- and t⁻¹ • (U(t)x_a - x_a) = δ'⁻¹ • t⁻¹ • (U(t)(F(δ')) - F(δ'))
    -- = δ'⁻¹ • (slope F δ' (δ'+t) - slope F 0 t)
    -- → δ'⁻¹ • (f(δ') - f(0)) = δ'⁻¹ • (U(δ')x - x)
    -- Compute the real-valued difference quotient
    have hreal_quot : ∀ t : ℝ, t ≠ 0 →
        (t⁻¹ : ℝ) • ((G.U t).toClm x_a - x_a) =
        (δ'⁻¹ : ℝ) • ((slope F δ' (δ' + t)) -
                        (slope F 0 t)) := by
      intro t _
      -- x_a = δ'⁻¹ • F(δ')
      change (t⁻¹ : ℝ) • ((G.U t).toClm ((δ'⁻¹ : ℝ) • F δ') -
          (δ'⁻¹ : ℝ) • F δ') = _
      -- U(t) commutes with real scalars
      have hU_smul : (G.U t).toClm ((δ'⁻¹ : ℝ) • F δ') =
          (δ'⁻¹ : ℝ) • (G.U t).toClm (F δ') := by
        rw [show (δ'⁻¹ : ℝ) • F δ' = (↑(δ'⁻¹ : ℝ) : ℂ) • F δ' from
            (Complex.coe_smul δ'⁻¹ (F δ')).symm]
        rw [(G.U t).toClm.map_smul]
        exact Complex.coe_smul δ'⁻¹ _
      rw [hU_smul, ← smul_sub, smul_comm (t⁻¹ : ℝ) (δ'⁻¹ : ℝ)]
      rw [hUF_diff t]
      -- Rewrite integrals as differences of F
      rw [hintegral_eq δ' (δ' + t), hintegral_eq 0 t, hF0, sub_zero]
      -- Now goal: t⁻¹ • (F(δ'+t) - F(δ') - (F(t))) = slope F δ' (δ'+t) - slope F 0 t
      simp only [slope, vsub_eq_sub, hF0, sub_zero]
      rw [show δ' + t - δ' = t from by ring]
      rw [smul_sub]
    -- Step 4: The real slope converges
    -- slope F δ' (δ' + t) → f(δ') as t → 0 (by FTC at δ')
    -- slope F 0 t → f(0) = x as t → 0 (by FTC at 0)
    -- Slope of F at δ' via (δ'+t) as t → 0
    have hlim1 : Filter.Tendsto (fun t : ℝ => slope F δ' (δ' + t))
        (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds (f δ')) := by
      -- slope F δ' converges to f(δ') as the second argument → δ', in {δ'}ᶜ
      -- Compose with t ↦ δ' + t: nhdsWithin 0 {0}ᶜ → nhdsWithin δ' {δ'}ᶜ
      have hmap : Filter.Tendsto (fun t : ℝ => δ' + t)
          (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhdsWithin δ' {δ'}ᶜ) := by
        apply tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within
        · -- δ' + t → δ' as t → 0
          apply Filter.Tendsto.mono_left _ nhdsWithin_le_nhds
          change Filter.Tendsto (fun t : ℝ => δ' + t) (nhds 0) (nhds δ')
          have : Filter.Tendsto (fun t : ℝ => δ' + t) (nhds 0) (nhds (δ' + 0)) :=
            tendsto_const_nhds.add Filter.tendsto_id
          rwa [add_zero] at this
        · -- Eventually, δ' + t ∈ {δ'}ᶜ (i.e., t ≠ 0)
          apply eventually_nhdsWithin_of_forall
          intro t ht
          simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at ht ⊢
          intro h; exact ht (by linarith)
      exact hslope_δ'.comp hmap
    have hlim2 : Filter.Tendsto (fun t : ℝ => slope F 0 t)
        (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds x) :=
      hslope0
    -- Combined real slope limit
    have hlim_real : Filter.Tendsto
        (fun t : ℝ => (δ'⁻¹ : ℝ) • ((slope F δ' (δ' + t)) - (slope F 0 t)))
        (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds ((δ'⁻¹ : ℝ) • (f δ' - x))) :=
      (hlim1.sub hlim2).const_smul (δ'⁻¹ : ℝ)
    -- Transport to the actual difference quotient via eventual equality
    have hlim_t_inv : Filter.Tendsto
        (fun t : ℝ => (t⁻¹ : ℝ) • ((G.U t).toClm x_a - x_a))
        (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds ((δ'⁻¹ : ℝ) • (f δ' - x))) := by
      apply hlim_real.congr'
      apply Filter.EventuallyEq.symm
      apply eventually_nhdsWithin_of_forall
      intro t ht
      simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at ht
      exact hreal_quot t ht
    -- Step 5: Factor through (-I) to get the Stone generator quotient
    set z := (δ'⁻¹ : ℝ) • (f δ' - x) with hz_def
    refine ⟨(-Complex.I) • z, ?_⟩
    have hfactor : ∀ t : ℝ,
        ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x_a - x_a) =
        (-Complex.I) • ((t⁻¹ : ℝ) • ((G.U t).toClm x_a - x_a)) := by
      intro t
      rw [mul_inv_rev, Complex.inv_I, mul_smul]
      congr 1
      rw [show (↑t : ℂ)⁻¹ = ↑(t⁻¹ : ℝ) from (Complex.ofReal_inv t).symm]
      exact Complex.coe_smul t⁻¹ _
    simp_rw [hfactor]
    exact hlim_t_inv.const_smul (-Complex.I)
  toFun := {
    toFun := fun x => x.property.choose
    map_add' := fun x₁ x₂ => by
      have h1 := x₁.property.choose_spec
      have h2 := x₂.property.choose_spec
      have h12 := (x₁ + x₂).property.choose_spec
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑(x₁ + x₂) : H) - ↑(x₁ + x₂))
          = ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x₁ : H) - ↑x₁)
          + ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x₂ : H) - ↑x₂) := by
        intro t
        simp only [Submodule.coe_add]
        rw [(G.U t).toClm.map_add (↑x₁ : H) (↑x₂ : H),
            show (G.U t).toClm (↑x₁ : H) + (G.U t).toClm (↑x₂ : H) - (↑x₁ + ↑x₂)
                = ((G.U t).toClm (↑x₁ : H) - ↑x₁) + ((G.U t).toClm (↑x₂ : H) - ↑x₂)
                from by abel,
            smul_add]
      have hsum : Filter.Tendsto
          (fun t : ℝ => ((↑t : ℂ) * Complex.I)⁻¹ •
            ((G.U t).toClm (↑(x₁ + x₂) : H) - ↑(x₁ + x₂)))
          (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
          (nhds (x₁.property.choose + x₂.property.choose)) := by
        simp_rw [heq]
        exact Filter.Tendsto.add h1 h2
      exact tendsto_nhds_unique h12 hsum
    map_smul' := fun c x => by
      have hx := x.property.choose_spec
      have hcx := (c • x).property.choose_spec
      have heq : ∀ t : ℝ,
          ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑(c • x) : H) - ↑(c • x))
          = c • (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x : H) - ↑x)) := by
        intro t
        simp only [Submodule.coe_smul]
        rw [(G.U t).toClm.map_smul c (↑x : H), ← smul_sub, smul_comm]
      have hsmul : Filter.Tendsto
          (fun t : ℝ => ((↑t : ℂ) * Complex.I)⁻¹ •
            ((G.U t).toClm (↑(c • x) : H) - ↑(c • x)))
          (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
          (nhds (c • x.property.choose)) := by
        simp_rw [heq]
        exact Filter.Tendsto.const_smul hx c
      exact tendsto_nhds_unique hcx hsmul
  }

/-- For a unitary operator U, ⟨Ux, y⟩ = ⟨x, U⁻¹y⟩ where U⁻¹ is constructed
from surjectivity. More precisely, ⟨U(t)x, y⟩ = ⟨x, U(-t)y⟩ for a
unitary group, since U(-t) = U(t)⁻¹. -/
theorem inner_unitaryGroup_neg (G : StronglyContUnitaryGroup H)
    (t : ℝ) (x y : H) :
    @inner ℂ H _ ((G.U t).toClm x) y = @inner ℂ H _ x ((G.U (-t)).toClm y) := by
  -- ⟨U(t)x, y⟩ = ⟨U(t)x, U(t)(U(-t)y)⟩  (since U(t)∘U(-t) = U(0) = I)
  -- = ⟨x, U(-t)y⟩  (by inner_preserving)
  have hcomp : (G.U t).toClm ((G.U (-t)).toClm y) = y := by
    have h := G.map_add t (-t)
    rw [add_neg_cancel] at h
    have h0 : (G.U 0) = UnitaryOp.one := G.map_zero
    rw [h0] at h
    -- h : UnitaryOp.one.toClm = (G.U t).toClm.comp (G.U (-t)).toClm
    change ((G.U t).toClm).comp ((G.U (-t)).toClm) y = y
    rw [← h]
    simp [UnitaryOp.one]
  conv_lhs => rw [← hcomp]
  exact (G.U t).inner_preserving x ((G.U (-t)).toClm y)

/-- U(-t) is a left inverse of U(t): U(-t)(U(t)x) = x.

This follows from the group homomorphism property: U(-t) ∘ U(t) = U(-t+t) = U(0) = I. -/
theorem apply_neg_cancel (G : StronglyContUnitaryGroup H) (t : ℝ) (x : H) :
    (G.U (-t)).toClm ((G.U t).toClm x) = x := by
  have h := G.map_add (-t) t
  rw [neg_add_cancel] at h
  rw [G.map_zero] at h
  change ((G.U (-t)).toClm).comp ((G.U t).toClm) x = x
  rw [← h]
  simp [UnitaryOp.one]

/-- U(t) is a left inverse of U(-t): U(t)(U(-t)x) = x.

This follows from the group homomorphism property: U(t) ∘ U(-t) = U(t+(-t)) = U(0) = I. -/
theorem neg_apply_cancel (G : StronglyContUnitaryGroup H) (t : ℝ) (x : H) :
    (G.U t).toClm ((G.U (-t)).toClm x) = x := by
  have h := G.map_add t (-t)
  rw [add_neg_cancel] at h
  rw [G.map_zero] at h
  change ((G.U t).toClm).comp ((G.U (-t)).toClm) x = x
  rw [← h]
  simp [UnitaryOp.one]

/-- The domain of the generator is invariant under the unitary group:
if x ∈ D(A), then U(s)x ∈ D(A).

The key calculation: the difference quotient for U(s)x can be rewritten
using the group property U(t)U(s) = U(s)U(t) (commutativity of ℝ addition):
  (U(t)(U(s)x) - U(s)x)/(it) = U(s)((U(t)x - x)/(it))
Since U(s) is continuous and the RHS converges to U(s)(Ax), the limit
exists and equals U(s)(Ax), proving U(s)x ∈ D(A).

This is the key structural property that makes the generator well-behaved:
the domain D(A) is preserved by the flow, so the generator makes sense
along the trajectories of the group.

Reference: Reed & Simon Vol. I, Theorem VIII.7(a). -/
theorem generator_domain_invariant (G : StronglyContUnitaryGroup H) (s : ℝ) (x : H)
    (hx : x ∈ G.generator.domain) :
    (G.U s).toClm x ∈ G.generator.domain := by
  obtain ⟨y, hy⟩ := hx
  refine ⟨(G.U s).toClm y, ?_⟩
  have heq : ∀ t : ℝ, ((↑t : ℂ) * Complex.I)⁻¹ •
      ((G.U t).toClm ((G.U s).toClm x) - (G.U s).toClm x) =
    (G.U s).toClm (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x)) := by
    intro t
    have h1 : (G.U t).toClm ((G.U s).toClm x) = (G.U s).toClm ((G.U t).toClm x) := by
      rw [← ContinuousLinearMap.comp_apply, ← G.map_add t s,
          show t + s = s + t from add_comm t s,
          G.map_add s t, ContinuousLinearMap.comp_apply]
    rw [h1, ← map_sub, ← map_smul]
  simp_rw [heq]
  exact ((G.U s).toClm.continuous.tendsto _).comp hy

/-- The generator commutes with the group: A(U(s)x) = U(s)(Ax) for x ∈ D(A).

Combined with `generator_domain_invariant`, this says the generator and the
group satisfy the intertwining relation AU(s) = U(s)A on D(A). Physically,
this means the Hamiltonian is time-translation invariant: the energy of a
time-evolved state U(t)ψ equals the time-evolution of the energy Hψ.

The proof uses the same commutation of difference quotients as
`generator_domain_invariant`, combined with uniqueness of limits.

Reference: Reed & Simon Vol. I, Theorem VIII.7(a). -/
theorem generator_commutes_value (G : StronglyContUnitaryGroup H) (s : ℝ)
    (x : G.generator.domain) :
    G.generator.toFun ⟨(G.U s).toClm ↑x, G.generator_domain_invariant s ↑x x.property⟩ =
    (G.U s).toClm (G.generator.toFun x) := by
  have hx_spec := x.property.choose_spec
  have hUs := G.generator_domain_invariant s ↑x x.property
  -- The limit defining generator at U(s)x
  have h1 := (⟨(G.U s).toClm ↑x, hUs⟩ : G.generator.domain).property.choose_spec
  -- Commute the difference quotient via group commutativity
  have heq : ∀ t : ℝ, ((↑t : ℂ) * Complex.I)⁻¹ •
      ((G.U t).toClm ((G.U s).toClm ↑x) - (G.U s).toClm ↑x) =
    (G.U s).toClm (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm ↑x - ↑x)) := by
    intro t
    have h2 : (G.U t).toClm ((G.U s).toClm ↑x) = (G.U s).toClm ((G.U t).toClm ↑x) := by
      rw [← ContinuousLinearMap.comp_apply, ← G.map_add t s,
          show t + s = s + t from add_comm t s,
          G.map_add s t, ContinuousLinearMap.comp_apply]
    rw [h2, ← map_sub, ← map_smul]
  -- The commuted quotient converges to U(s)(Ax)
  have h3 : Filter.Tendsto
      (fun t : ℝ => ((↑t : ℂ) * Complex.I)⁻¹ •
        ((G.U t).toClm ((G.U s).toClm ↑x) - (G.U s).toClm ↑x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
      (nhds ((G.U s).toClm (G.generator.toFun x))) := by
    simp_rw [heq]
    exact ((G.U s).toClm.continuous.tendsto _).comp hx_spec
  exact tendsto_nhds_unique h1 h3

end StronglyContUnitaryGroup

-- ============================================================
-- Forward direction: constructing U(t) = ∫ e^{iλt} dE(λ)
-- ============================================================

variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

/-- The exponential function λ ↦ e^{iλt} used to define U(t) = ∫ e^{iλt} dE(λ).

For each t ∈ ℝ, this is a bounded function ℝ → ℂ with |e^{iλt}| = 1 for all λ.
The unitary group is defined as the PVM integral of this function. -/
def expFun (t : ℝ) : ℝ → ℂ :=
  fun s => Complex.exp (Complex.I * (t : ℂ) * (s : ℂ))

/-- The exponential function e^{iλt} is bounded by 1. -/
theorem expFun_bdd (t : ℝ) : ∃ (C : ℝ), ∀ (s : ℝ), ‖expFun t s‖ ≤ C :=
  ⟨1, fun s => by
    simp only [expFun, Complex.norm_exp]
    rw [Complex.mul_re, Complex.mul_re, Complex.I_re, Complex.I_im,
        Complex.ofReal_re, Complex.ofReal_im, Complex.ofReal_re,
        Complex.ofReal_im]
    simp⟩

/-- The exponential function e^{iλt} is measurable. -/
theorem expFun_measurable (t : ℝ) : Measurable (expFun t) := by
  unfold expFun
  exact Complex.continuous_exp.comp
    ((continuous_const).mul (Complex.continuous_ofReal)) |>.measurable

/-- The exponential function e^{iλt} is continuous (s729, ST-A7 path-b Stage 1).

Feeds the axiom-free continuous calculus `integralBoundedContinuous`: with this
witness, `spectralUnitaryOp` and the unitary-group algebra ride the Heine-Cantor
convergence route instead of the axiom-backed measurable one. -/
theorem expFun_continuous (t : ℝ) : Continuous (expFun t) := by
  unfold expFun
  exact Complex.continuous_exp.comp ((continuous_const).mul Complex.continuous_ofReal)

/-- The product of two exponential functions: e^{iλs} · e^{iλt} = e^{iλ(s+t)}. -/
theorem expFun_mul (s t : ℝ) : expFun s * expFun t = expFun (s + t) := by
  ext u
  simp only [expFun, Pi.mul_apply, ← Complex.exp_add]
  congr 1
  push_cast
  ring

/-- At t = 0, the exponential function is constantly 1: e^{iλ·0} = 1. -/
theorem expFun_zero : expFun (0 : ℝ) = fun _ => 1 := by
  ext u
  simp only [expFun, Complex.ofReal_zero, mul_zero, zero_mul, Complex.exp_zero]

/-- The conjugate of e^{iλt} is e^{-iλt}: conj(expFun t) = expFun (-t). -/
theorem expFun_conj (t : ℝ) : starRingEnd ℂ ∘ expFun t = expFun (-t) := by
  funext u
  change (starRingEnd ℂ) (Complex.exp (Complex.I * (↑t : ℂ) * (↑u : ℂ))) =
    Complex.exp (Complex.I * (↑(-t) : ℂ) * (↑u : ℂ))
  rw [← Complex.exp_conj]
  congr 1
  simp only [map_mul, Complex.conj_I, Complex.conj_ofReal, Complex.ofReal_neg]
  ring

/-- The product of conjugate: conj(e^{iλt}) · e^{iλt} = 1. -/
theorem expFun_conj_mul (t : ℝ) :
    (starRingEnd ℂ ∘ expFun t) * expFun t = fun _ => 1 := by
  rw [expFun_conj]
  have h := expFun_mul (-t) t
  rw [neg_add_cancel] at h
  rw [h, expFun_zero]

-- PVM integral infrastructure (integralBounded_one [deleted s905], integralBounded_comp,
-- integralBounded_adjoint, mul_bdd, const_one_bdd, conj_bdd) is now in
-- SpectralMeasure.lean in the ProjectionValuedMeasure namespace.

/-- The operator U(t) = ∫ e^{iλt} dE(λ) defined via the PVM integral of a bounded
function. Since |e^{iλt}| = 1, U(t) is a bounded operator on H.

This is the operator that becomes part of the strongly continuous unitary group
generated by the self-adjoint operator A with spectral measure E.

**Axiom-free calculus (s729, Stage 1 of META/st-a7-path-b-program-2026-07-23.md).**
Constructed via the CONTINUOUS calculus `integralBoundedContinuous` (Heine-Cantor
convergence, `expFun_continuous` witness) since s729: U(t)'s calculus no longer
rides the `weighted_stepFun_L2_convergence` axiom. The generator half of Stone's
theorem statement-inherited it via `Represents` until s905, when the `Represents`-
quantified sites were deleted (road-001 step A); the `_borel` twins are pure kernel.
Certificate pins live in `PVMIntegrationAxiomAudit.lean`. -/
def spectralUnitaryOp (E : SpectralMeasure A hsa) (t : ℝ) :
    H →L[ℂ] H :=
  E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t) (expFun_continuous t)

/-- `U(t)` IS the bounded Borel calculus `pvmBorelOp` of `e^{iλt}`: the continuous calculus
it is built from agrees with `pvmBorelOp` on continuous symbols
(`pvmBorelOp_eq_integralBoundedContinuous`). The s913 identification sweep found this
spelling of `∫ e^{iλt} dE` un-named (finding STONE-01). Its Borel-grade half, equality with
`offDiagOpB` of the restriction, is `spectralUnitaryOp_eq_offDiagOpB` below (this file
imports `BorelGradeUnbounded.lean` since s913). -/
theorem spectralUnitaryOp_eq_pvmBorelOp (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = ProjectionValuedMeasure.pvmBorelOp E.pvm (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  unfold spectralUnitaryOp
  rw [ProjectionValuedMeasure.pvmBorelOp_eq_integralBoundedContinuous E.pvm (expFun t)
    (le_trans (norm_nonneg _) ((expFun_bdd t).choose_spec 0)) (expFun_bdd t).choose_spec
    (expFun_continuous t) (expFun_bdd t)]

/-- **STONE-01, Borel half (s913):** `U(t)` IS the Borel-grade bounded calculus `offDiagOpB`
of the restriction `E.pvm.toBorelPVM` at `e^{iλt}`, through `spectralUnitaryOp_eq_pvmBorelOp`
and the grade bridge `pvmBorelOp_eq_offDiagOpB` (`BorelGradeUnbounded.lean` §7). -/
theorem spectralUnitaryOp_eq_offDiagOpB (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = BorelPVM.offDiagOpB E.pvm.toBorelPVM (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  rw [spectralUnitaryOp_eq_pvmBorelOp, ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB]

/-- U(t) = ∫ e^{iλt} dE(λ) preserves inner products: ⟨U(t)x, U(t)y⟩ = ⟨x, y⟩.

This is the key unitarity property. It follows from:
1. ⟨U(t)x, U(t)y⟩ = ∫ |e^{iλt}|² d⟨x, E(λ)y⟩ (by multiplicativity of PVM integral)
2. |e^{iλt}|² = 1 for all λ (since e^{iλt} lies on the unit circle)
3. ∫ 1 d⟨x, E(λ)y⟩ = ⟨x, E(ℝ)y⟩ = ⟨x, y⟩ (by E(ℝ) = I)

Reference: Reed & Simon Vol. I, Thm VIII.8. -/
theorem spectralUnitaryOp_inner_preserving (E : SpectralMeasure A hsa)
    (t : ℝ) (x y : H) :
    @inner ℂ H _ (spectralUnitaryOp E t x) (spectralUnitaryOp E t y) =
    @inner ℂ H _ x y := by
  -- ⟨U(t)x, U(t)y⟩ = ⟨x, (∫ conj(f)·f dE) y⟩ = ⟨x, (∫ 1 dE) y⟩ = ⟨x, y⟩
  change @inner ℂ H _ (E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t)
      (expFun_continuous t) x)
    (E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t)
      (expFun_continuous t) y) = _
  -- Step 1: Use adjoint identity to move one U(t)
  rw [E.pvm.integralBoundedContinuous_adjoint (expFun t) (expFun_bdd t)
      (expFun_continuous t) x
      (E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t)
        (expFun_continuous t) y)]
  -- Step 2: Combine via multiplicativity
  have h_apply : E.pvm.integralBoundedContinuous (fun t_1 => starRingEnd ℂ (expFun t t_1))
      (ProjectionValuedMeasure.conj_bdd (expFun_bdd t))
      (continuous_star.comp (expFun_continuous t))
      (E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t)
        (expFun_continuous t) y)
    = ((E.pvm.integralBoundedContinuous (fun t_1 => starRingEnd ℂ (expFun t t_1))
        (ProjectionValuedMeasure.conj_bdd (expFun_bdd t))
        (continuous_star.comp (expFun_continuous t))).comp
       (E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t)
        (expFun_continuous t))) y := rfl
  rw [h_apply, E.pvm.integralBoundedContinuous_comp]
  -- Step 3: conj(expFun t) * expFun t = 1
  have hone : (fun s => starRingEnd ℂ (expFun t s)) * expFun t = fun _ => (1 : ℂ) :=
    expFun_conj_mul t
  simp only [hone]
  rw [E.pvm.integralBoundedContinuous_one]; simp

/-- U(t) = ∫ e^{iλt} dE(λ) is surjective.

Since U(t) preserves inner products, it is an isometry. The operator U(-t)
is its inverse: U(t)U(-t) = ∫ e^{iλt}e^{-iλt} dE = ∫ 1 dE = I.
Hence U(t) is surjective.

Reference: Reed & Simon Vol. I, Thm VIII.8. -/
theorem spectralUnitaryOp_surjective (E : SpectralMeasure A hsa)
    (t : ℝ) :
    Function.Surjective (spectralUnitaryOp E t) := by
  -- U(-t) is a right inverse: U(t)(U(-t)y) = (∫ e^{iλt}·e^{-iλt} dE)y = (∫ 1 dE)y = y
  intro y
  refine ⟨spectralUnitaryOp E (-t) y, ?_⟩
  have hcomp : (spectralUnitaryOp E t).comp (spectralUnitaryOp E (-t)) =
      ContinuousLinearMap.id ℂ H := by
    simp only [spectralUnitaryOp]
    rw [E.pvm.integralBoundedContinuous_comp (expFun t) (expFun (-t))
        (expFun_bdd t) (expFun_bdd (-t))
        (expFun_continuous t) (expFun_continuous (-t))]
    have hfg : expFun t * expFun (-t) = fun _ => (1 : ℂ) := by
      rw [expFun_mul, add_neg_cancel, expFun_zero]
    -- congr 1 handles dependent Prop args via proof irrelevance
    have : E.pvm.integralBoundedContinuous (expFun t * expFun (-t))
        (ProjectionValuedMeasure.mul_bdd (expFun_bdd t) (expFun_bdd (-t)))
        ((expFun_continuous t).mul (expFun_continuous (-t))) =
        E.pvm.integralBoundedContinuous (fun _ => (1 : ℂ))
        ProjectionValuedMeasure.const_one_bdd continuous_const := by
      congr 1
    rw [this, E.pvm.integralBoundedContinuous_one]
  have := ContinuousLinearMap.ext_iff.mp hcomp y
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.id_apply] at this
  exact this

/-- U(t) = ∫ e^{iλt} dE(λ) as a UnitaryOp structure. -/
def spectralUnitaryGroup (E : SpectralMeasure A hsa) (t : ℝ) :
    UnitaryOp H where
  toClm := spectralUnitaryOp E t
  inner_preserving := spectralUnitaryOp_inner_preserving E t
  surjective := spectralUnitaryOp_surjective E t

/-- The group homomorphism property: U(s+t) = U(s) ∘ U(t).

This follows from multiplicativity of the PVM integral:
∫ e^{iλ(s+t)} dE = (∫ e^{iλs} dE) ∘ (∫ e^{iλt} dE)
since e^{iλ(s+t)} = e^{iλs} · e^{iλt} and the PVM integral is multiplicative
for bounded functions.

Reference: Reed & Simon Vol. I, Thm VIII.8. -/
theorem spectralUnitaryGroup_map_add (E : SpectralMeasure A hsa)
    (s t : ℝ) :
    (spectralUnitaryGroup E (s + t)).toClm =
    ((spectralUnitaryGroup E s).toClm).comp
      (spectralUnitaryGroup E t).toClm := by
  -- U(s+t) = ∫ e^{iλ(s+t)} dE and U(s) ∘ U(t) = (∫ e^{iλs} dE) ∘ (∫ e^{iλt} dE)
  -- By PVM integral multiplicativity: (∫ f dE) ∘ (∫ g dE) = ∫ (f·g) dE
  -- And expFun s * expFun t = expFun (s+t), so U(s) ∘ U(t) = ∫ expFun(s+t) dE = U(s+t)
  change spectralUnitaryOp E (s + t) =
    (spectralUnitaryOp E s).comp (spectralUnitaryOp E t)
  unfold spectralUnitaryOp
  -- Use multiplicativity: (∫ f dE) ∘ (∫ g dE) = ∫ (f * g) dE
  rw [E.pvm.integralBoundedContinuous_comp (expFun s) (expFun t)
      (expFun_bdd s) (expFun_bdd t)
      (expFun_continuous s) (expFun_continuous t)]
  -- integralBoundedContinuous (expFun (s+t)) _ = integralBoundedContinuous (expFun s * expFun t) _
  congr 1
  exact (expFun_mul s t).symm

/-- U(0) = I: the identity property.

This follows from e^{iλ·0} = 1 for all λ, so U(0) = ∫ 1 dE = E(ℝ) = I.

Reference: Reed & Simon Vol. I, Thm VIII.8. -/
theorem spectralUnitaryGroup_map_zero (E : SpectralMeasure A hsa) :
    spectralUnitaryGroup E 0 = UnitaryOp.one := by
  -- UnitaryOp equality is determined by toClm equality (other fields are Props)
  -- First prove the CLM components are equal
  have hclm : (spectralUnitaryGroup E 0).toClm = UnitaryOp.one.toClm := by
    -- spectralUnitaryOp E 0 = integralBoundedContinuous E.pvm (expFun 0) (expFun_bdd 0)
    -- Since expFun 0 = fun _ => 1, this equals ∫ 1 dE = id
    change spectralUnitaryOp E 0 = ContinuousLinearMap.id ℂ H
    unfold spectralUnitaryOp
    -- expFun 0 = fun _ => 1, so integralBoundedContinuous(expFun 0) = integralBoundedContinuous(1) = id
    -- The bdd/continuity proofs differ but integralBoundedContinuous is proof-irrelevant in Props
    have : E.pvm.integralBoundedContinuous (expFun 0) (expFun_bdd 0) (expFun_continuous 0) =
        E.pvm.integralBoundedContinuous (fun _ => (1 : ℂ))
          ProjectionValuedMeasure.const_one_bdd continuous_const := by
      congr 1; exact expFun_zero
    rw [this, E.pvm.integralBoundedContinuous_one]
  -- Lift CLM equality to UnitaryOp equality
  exact UnitaryOp.ext' hclm

/-- For unitary operators, the norm squared of the difference is controlled by
the real part of the inner product:
  ‖U(h)x - x‖² = 2‖x‖² - 2Re⟨x, U(h)x⟩

This follows from expanding the norm squared using inner product linearity
and the unitarity property ‖U(h)x‖ = ‖x‖.

Physics: The rate of departure from the initial state is governed by the
"overlap" ⟨x, U(h)x⟩ between the initial and evolved states. For short
times, ⟨x, U(h)x⟩ ≈ 1 - (Δx)²h²/2 where Δx is the energy uncertainty. -/
private theorem norm_sq_unitaryOp_sub
    (E : SpectralMeasure A hsa) (h : ℝ) (x : H) :
    ‖(spectralUnitaryGroup E h).toClm x - x‖ ^ 2 =
    2 * ‖x‖ ^ 2 - 2 * RCLike.re (@inner ℂ H _ x ((spectralUnitaryGroup E h).toClm x)) := by
  have hpres := spectralUnitaryOp_inner_preserving E h x x
  -- ‖U(h)x‖² = ‖x‖²
  have hnorm_eq : ‖(spectralUnitaryGroup E h).toClm x‖ = ‖x‖ :=
    (spectralUnitaryGroup E h).norm_apply x
  -- Expand ‖U(h)x - x‖² = ⟨U(h)x - x, U(h)x - x⟩
  -- = ‖U(h)x‖² - ⟨U(h)x, x⟩ - ⟨x, U(h)x⟩ + ‖x‖²
  -- = ‖x‖² - ⟨U(h)x, x⟩ - ⟨x, U(h)x⟩ + ‖x‖²
  -- = 2‖x‖² - 2Re⟨x, U(h)x⟩
  rw [show ‖(spectralUnitaryGroup E h).toClm x - x‖ ^ 2 =
    ‖(spectralUnitaryGroup E h).toClm x - x‖ *
    ‖(spectralUnitaryGroup E h).toClm x - x‖ from sq _]
  rw [← @inner_self_eq_norm_mul_norm ℂ]
  simp only [inner_sub_left, inner_sub_right]
  rw [show @inner ℂ H _ ((spectralUnitaryGroup E h).toClm x) ((spectralUnitaryGroup E h).toClm x) =
    @inner ℂ H _ x x from hpres]
  -- Re⟨U(h)x, x⟩ = Re⟨x, U(h)x⟩ (since ⟨a,b⟩ = conj ⟨b,a⟩ and Re(conj z) = Re z)
  have hre_conj : RCLike.re (@inner ℂ H _ ((spectralUnitaryGroup E h).toClm x) x) =
      RCLike.re (@inner ℂ H _ x ((spectralUnitaryGroup E h).toClm x)) := by
    have : @inner ℂ H _ ((spectralUnitaryGroup E h).toClm x) x =
        starRingEnd ℂ (@inner ℂ H _ x ((spectralUnitaryGroup E h).toClm x)) :=
      (inner_conj_symm ((spectralUnitaryGroup E h).toClm x) x).symm
    rw [this, RCLike.conj_re]
  -- The goal after expanding inner_sub is:
  -- re(⟨x,x⟩ - ⟨U(h)x, x⟩ - ⟨x, U(h)x⟩ + ⟨x,x⟩) = 2‖x‖² - 2 re⟨x,U(h)x⟩
  -- Use linearity of re and hre_conj
  simp only [map_sub]
  rw [hre_conj, @inner_self_eq_norm_mul_norm ℂ]
  ring

theorem spectralUnitaryGroup_strong_continuity
    (E : SpectralMeasure A hsa) (x : H) :
    Continuous (fun t => (spectralUnitaryGroup E t).toClm x) := by
  -- Strong continuity at 0: ‖U(h)x - x‖² = 2‖x‖² - 2Re⟨x, U(h)x⟩
  -- We prove Re⟨x, U(h)x⟩ → ‖x‖² directly using the spectral decomposition.
  -- For each n, the step approximation gives:
  --   Re⟨x, step(h,n)x⟩ = Σ_k cos(λ_k h) ‖E(I_k)x‖²
  -- The cos bound 1 - cos(u) ≤ u²/2 controls the inner terms,
  -- and tendsto_proj_Ico_to_id controls the spectral tail.
  -- This avoids needing a uniform Cauchy rate across expFun t.
  --
  -- Re⟨x, U(h)x⟩ → ‖x‖² as h → 0
  -- Step 1: ‖U(h)x - x‖ → 0 as h → 0 (strong continuity at 0)
  -- Proved via spectral decomposition: decompose x = E_N x + (x - E_N x),
  -- control the tail by tendsto_proj_Ico_to_id and the inner part by |e^{iht}-1| ≤ |ht|.
  have h_norm_conv : Filter.Tendsto
      (fun h => ‖(spectralUnitaryGroup E h).toClm x - x‖)
      (nhds 0) (nhds 0) := by
    -- Suffices to show: ∀ ε > 0, ∃ δ > 0, |h| < δ → ‖U(h)x - x‖ < ε
    rw [Metric.tendsto_nhds]
    intro ε hε
    rw [Filter.eventually_iff_exists_mem]
    -- Choose N so ‖x - E([-N,N))x‖ < ε/4
    have h_proj_conv := ProjectionValuedMeasure.tendsto_proj_Ico_to_id E.pvm x
    rw [Metric.tendsto_atTop] at h_proj_conv
    obtain ⟨N₀, hN₀⟩ := h_proj_conv (ε / 4) (by linarith)
    -- Set N = max N₀ 1 to ensure N ≥ 1
    set N := max N₀ 1 with hN_def
    have hN_ge : N₀ ≤ N := le_max_left _ _
    have hN_pos : (0 : ℝ) < N := by positivity
    -- ‖x - E_N x‖ < ε/4
    have h_tail : ‖x - (E.pvm.proj (Set.Ico (-(N : ℝ)) N)).toClm x‖ < ε / 4 := by
      have := hN₀ N hN_ge
      rwa [dist_comm, dist_eq_norm] at this
    -- For each n, stepApprox(expFun h, n) x converges to U(h)x
    -- and stepApprox(1, n) x converges to x (for continuous 1 and expFun h)
    -- Their difference stepApprox(expFun h - 1, n) x converges to U(h)x - x
    -- We bound ‖U(h)x - x‖ via triangle:
    --   ‖U(h)x - x‖ ≤ ‖U(h)(x - E_N x)‖ + ‖U(h)(E_N x) - E_N x‖ + ‖E_N x - x‖
    --   = ‖x - E_N x‖ + ‖U(h)(E_N x) - E_N x‖ + ‖x - E_N x‖  (unitarity)
    --   ≤ 2 · ε/4 + ‖U(h)(E_N x) - E_N x‖
    -- For the middle term: ‖U(h)(E_N x) - E_N x‖ ≤ ‖U(h)(E_N x) - E_N x‖
    -- The step approx at level n of (expFun h - 1) applied to E_N x:
    -- For n ≥ N, all sample points val_k ∈ [-n,n), and for those with I_k ∩ [-N,N) = ∅,
    -- E(I_k)(E_N x) = 0. So effectively only terms with |val_k| ≤ N+1 contribute.
    -- For those, |e^{ih·val_k} - 1| ≤ |h|·(N+1).
    -- Passing to limit: ‖U(h)(E_N x) - E_N x‖ ≤ 2·|h|·(N+1)·‖x‖
    -- (the factor 2 accounts for boundary effects)
    --
    -- Choose δ = ε / (4·(N+1)·(‖x‖+1))
    set δ := ε / (4 * ((N : ℝ) + 1) * (‖x‖ + 1)) with hδ_def
    have hδ_pos : 0 < δ := by positivity
    -- For the ‖U(h)(E_N x) - E_N x‖ bound, we use:
    -- stepApprox(expFun h, n)(E_N x) → U(h)(E_N x)
    -- For n ≥ N, the expFun h restricted to [-N,N) has |e^{ihs}-1| ≤ |h|(N+1)
    -- And E_N is idempotent, so stepApprox on E_N x only uses the [-N,N) part
    --
    -- By norm_stepApprox_le and the convergence to the limit:
    -- ‖integralBounded(g_h)(E_N x)‖ ≤ lim_n ‖stepApprox(g_h, n)(E_N x)‖ ≤ C·‖E_N x‖
    -- where C = sup |g_h| = 2 (not useful directly)
    --
    -- For the Metric proof, we use a direct bound:
    -- |h| < δ implies ‖U(h)x - x‖ < ε
    refine ⟨Metric.ball 0 δ, Metric.ball_mem_nhds 0 hδ_pos, fun h hh => ?_⟩
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (norm_nonneg _)]
    rw [Metric.mem_ball, Real.dist_eq, sub_zero] at hh
    -- Triangle inequality: ‖U(h)x - x‖ ≤ 2‖x - E_N x‖ + ‖U(h)(E_N x) - E_N x‖
    set E_N := (E.pvm.proj (Set.Ico (-(N : ℝ)) N)).toClm with hEN_def
    set y := E_N x with hy_def
    -- U(h)x - x = U(h)(x - y) + (U(h)y - y) + (y - x) - (y - x)
    -- Actually: U(h)x - x = (U(h)x - U(h)y) + (U(h)y - y) + (y - x)
    --                      = U(h)(x - y) + (U(h)y - y) + (y - x)
    have htri : ‖(spectralUnitaryGroup E h).toClm x - x‖ ≤
        ‖(spectralUnitaryGroup E h).toClm (x - y)‖ +
        ‖(spectralUnitaryGroup E h).toClm y - y‖ +
        ‖y - x‖ := by
      calc ‖(spectralUnitaryGroup E h).toClm x - x‖
          = ‖((spectralUnitaryGroup E h).toClm x - (spectralUnitaryGroup E h).toClm y) +
              ((spectralUnitaryGroup E h).toClm y - y) + (y - x)‖ := by
            congr 1; abel
        _ ≤ ‖(spectralUnitaryGroup E h).toClm x - (spectralUnitaryGroup E h).toClm y‖ +
            ‖(spectralUnitaryGroup E h).toClm y - y‖ + ‖y - x‖ := by
            calc _ ≤ ‖(spectralUnitaryGroup E h).toClm x - (spectralUnitaryGroup E h).toClm y +
                      ((spectralUnitaryGroup E h).toClm y - y)‖ + ‖y - x‖ := norm_add_le _ _
              _ ≤ _ := by gcongr; exact norm_add_le _ _
        _ = _ := by rw [map_sub]
    -- Bound each term:
    -- Term 1: ‖U(h)(x-y)‖ = ‖x-y‖ (unitarity)
    have hterm1 : ‖(spectralUnitaryGroup E h).toClm (x - y)‖ = ‖x - y‖ :=
      (spectralUnitaryGroup E h).norm_apply (x - y)
    -- Term 3: ‖y - x‖ = ‖x - y‖
    have hterm3 : ‖y - x‖ = ‖x - y‖ := norm_sub_rev y x
    -- Combine terms 1 and 3
    have hterms13 : ‖(spectralUnitaryGroup E h).toClm (x - y)‖ + ‖y - x‖ =
        2 * ‖x - y‖ := by rw [hterm1, hterm3]; ring
    -- Terms 1+3 < ε/2
    have h13_bound : 2 * ‖x - y‖ < ε / 2 := by linarith
    -- Term 2: ‖U(h)(E_N x) - E_N x‖ ≤ |h|*(N+1)*‖x‖
    -- Strategy: define g_h(t) = (e^{iht}-1)*1_{|t|≤N+1} with |g_h| ≤ |h|*(N+1),
    -- show stepApprox(g_h,n)(y) = stepApprox(expFun h - 1,n)(y) for n ≥ N+1
    -- (dyadic intervals outside [-N,N) give zero on y = E_N x by proj_inter),
    -- then norm_stepApprox_le + limit passage gives the bound.
    -- REFERENCE: Reed & Simon Vol. I, Thm VIII.8 (spectral tail control)
    -- expFun h is continuous
    have hexpFun_cont : Continuous (expFun h) := expFun_continuous h
    -- stepApprox E (expFun h) n y → U(h) y (axiom-free continuous route, s729)
    have hstep_conv := ProjectionValuedMeasure.integralBoundedContinuous_tendsto_stepApprox
      E.pvm (expFun h) (expFun_bdd h) hexpFun_cont y
    -- For n ≥ N, E([-n,n))(y) = y by proj_inter
    have hy_stable : ∀ n : ℕ, N ≤ n →
        (E.pvm.proj (Set.Ico (-(n : ℝ)) n)).toClm y = y := by
      intro n hn
      have hsubset : Set.Ico (-(N : ℝ)) (N : ℝ) ⊆ Set.Ico (-(n : ℝ)) (n : ℝ) :=
        Set.Ico_subset_Ico (neg_le_neg (Nat.cast_le.mpr hn)) (Nat.cast_le.mpr hn)
      have hinter := E.pvm.proj_inter (Set.Ico (-(n : ℝ)) n) (Set.Ico (-(N : ℝ)) N)
      rw [Set.inter_eq_right.mpr hsubset] at hinter
      change (E.pvm.proj (Set.Ico (-(n : ℝ)) n)).toClm (E_N x) = E_N x
      rw [show E_N x = (E.pvm.proj (Set.Ico (-(N : ℝ)) N)).toClm x from rfl,
          ← ContinuousLinearMap.comp_apply, hinter.symm]
    -- For n ≥ N, stepApprox(1,n)(y) = y
    have hstep_one_y : ∀ n : ℕ, N ≤ n →
        (E.pvm.stepApprox (fun _ => (1 : ℂ)) n) y = y := by
      intro n hn; rw [ProjectionValuedMeasure.stepApprox_one]; exact hy_stable n hn
    -- ‖y‖ ≤ ‖x‖ (projection contractivity)
    have hy_le : ‖y‖ ≤ ‖x‖ := by
      show ‖E_N x‖ ≤ ‖x‖
      exact (E.pvm.proj (Set.Ico (-(N : ℝ)) N)).norm_apply_le x
    -- Truncated difference function: g_h(t) = (e^{iht}-1) when |t| ≤ N+1, else 0
    set g_h : ℝ → ℂ := fun t =>
      if |t| ≤ (N : ℝ) + 1 then expFun h t - 1 else 0 with hg_h_def
    have hg_nn : (0 : ℝ) ≤ |h| * ((N : ℝ) + 1) := by positivity
    have hg_bound : ∀ t, ‖g_h t‖ ≤ |h| * ((N : ℝ) + 1) := by
      intro t; simp only [g_h]; split_ifs with ht
      · have hrewrite : Complex.I * (h : ℂ) * (t : ℂ) =
            Complex.I * ((h * t : ℝ) : ℂ) := by push_cast; ring
        calc ‖expFun h t - 1‖
            = ‖Complex.exp (Complex.I * ↑(h * t)) - 1‖ := by simp only [expFun, hrewrite]
          _ ≤ ‖(h * t : ℝ)‖ := Real.norm_exp_I_mul_ofReal_sub_one_le
          _ = |h| * |t| := by rw [Real.norm_eq_abs, abs_mul]
          _ ≤ |h| * ((N : ℝ) + 1) := mul_le_mul_of_nonneg_left ht (abs_nonneg _)
      · simp [hg_nn]
    -- Projections onto sets disjoint from [-N,N) kill y = E_N x
    have h_proj_zero : ∀ (S : Set ℝ), Disjoint S (Set.Ico (-(N : ℝ)) N) →
        (E.pvm.proj S).toClm y = 0 := by
      intro S hdS
      change (E.pvm.proj S).toClm ((E.pvm.proj (Set.Ico (-(N : ℝ)) N)).toClm x) = 0
      rw [← ContinuousLinearMap.comp_apply, ← E.pvm.proj_inter,
          Set.disjoint_iff_inter_eq_empty.mp hdS, E.pvm.proj_empty]
      simp [OrthogonalProjection.zero]
    -- Step equality: stepApprox(g_h,n)(y) = stepApprox(expFun h - 1,n)(y) for n ≥ N+1
    set_option maxHeartbeats 800000 in
    have hstep_eq : ∀ n : ℕ, N + 1 ≤ n →
        (E.pvm.stepApprox g_h n) y =
        (E.pvm.stepApprox (fun t => expFun h t - 1) n) y := by
      intro n hn
      simp only [ProjectionValuedMeasure.stepApprox,
                  ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
      apply Finset.sum_congr rfl
      intro k hk; rw [Finset.mem_range] at hk
      simp only [hg_h_def]; split_ifs with hval
      · rfl
      · simp only [zero_smul, abs_le, not_and_or, not_le] at hval ⊢
        push_cast at hval
        have h2n_pos : (0 : ℝ) < (2 : ℝ) ^ n := pow_pos two_pos n
        have h_inv_le : 1 / (2:ℝ)^n ≤ 1 := by
          rw [div_le_one h2n_pos]; exact_mod_cast Nat.one_le_two_pow (n := n)
        have h_proj_Ik := h_proj_zero
          (Set.Ico (↑(-(n:ℤ) * (2:ℤ)^n + (k:ℤ)) / (2:ℝ)^n)
            (↑(-(n:ℤ) * (2:ℤ)^n + (k:ℤ)) / (2:ℝ)^n + 1 / (2:ℝ)^n))
          (by rcases hval with hval | hval
              · rw [Set.disjoint_iff]; intro t ⟨h1, h2⟩
                simp only [Set.mem_Ico] at h1 h2; push_cast at h1; linarith [h1.2, h2.1]
              · rw [Set.disjoint_iff]; intro t ⟨h1, h2⟩
                simp only [Set.mem_Ico] at h1 h2; push_cast at h1; linarith [h1.1, h2.2])
        symm; rw [show (E.pvm.proj (Set.Ico _ _)).toClm y = 0 from
          by exact_mod_cast h_proj_Ik]; simp
    -- Diff equality: stepApprox(expFun h,n)(y) - y = stepApprox(g_h,n)(y) for n ≥ N+1
    have hstep_diff_eq : ∀ n : ℕ, N + 1 ≤ n →
        (E.pvm.stepApprox (expFun h) n) y - y =
        (E.pvm.stepApprox g_h n) y := by
      intro n hn
      have hclm_eq : E.pvm.stepApprox (expFun h) n -
          E.pvm.stepApprox (fun _ => (1 : ℂ)) n =
          E.pvm.stepApprox (fun t => expFun h t - 1) n := by
        ext v; simp only [ProjectionValuedMeasure.stepApprox,
          ContinuousLinearMap.sub_apply, ContinuousLinearMap.sum_apply,
          ContinuousLinearMap.smul_apply, ← Finset.sum_sub_distrib]
        congr 1; ext k; rw [sub_smul, one_smul]
      rw [hstep_eq n hn,
          show (E.pvm.stepApprox (expFun h) n) y - y =
            (E.pvm.stepApprox (expFun h) n) y -
            (E.pvm.stepApprox (fun _ => (1 : ℂ)) n) y from by
              rw [hstep_one_y n (Nat.le_of_succ_le hn)],
          ← ContinuousLinearMap.sub_apply, hclm_eq]
    -- Norm bound at step level + limit passage
    have hterm2_bound : ‖(spectralUnitaryGroup E h).toClm y - y‖ ≤
        |h| * ((N : ℝ) + 1) * ‖x‖ := by
      have hstep_diff_bound : ∀ n, N + 1 ≤ n →
          ‖(E.pvm.stepApprox (expFun h) n) y - y‖ ≤
          |h| * ((N : ℝ) + 1) * ‖x‖ := by
        intro n hn; rw [hstep_diff_eq n hn]
        exact (ProjectionValuedMeasure.norm_stepApprox_le E.pvm g_h _ hg_nn hg_bound n y).trans
          (mul_le_mul_of_nonneg_left hy_le (by positivity))
      have hstep_conv' : Filter.Tendsto (fun n => (E.pvm.stepApprox (expFun h) n) y)
          Filter.atTop (nhds ((spectralUnitaryGroup E h).toClm y)) := hstep_conv
      exact le_of_tendsto (hstep_conv'.sub tendsto_const_nhds).norm
        (Filter.eventually_atTop.mpr ⟨N + 1, fun n hn => hstep_diff_bound n hn⟩)
    -- Combine: ‖U(h)x - x‖ ≤ 2‖x-y‖ + ‖U(h)y - y‖ < ε/2 + ε/2 = ε
    have h_Npos : (0 : ℝ) < (N : ℝ) + 1 := by positivity
    have h_xpos : (0 : ℝ) < ‖x‖ + 1 := by positivity
    have hterm2_lt : |h| * ((N : ℝ) + 1) * ‖x‖ < ε / 2 := by
      rcases eq_or_lt_of_le (norm_nonneg x) with hx0 | hxp
      · rw [← hx0]; simp; linarith
      · have step1 : |h| * ((N : ℝ) + 1) * ‖x‖ <
            δ * ((N : ℝ) + 1) * ‖x‖ :=
          mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_right hh h_Npos) hxp
        have step2 : δ * ((N : ℝ) + 1) * ‖x‖ ≤ ε / 4 := by
          simp only [hδ_def]
          rw [div_mul_eq_mul_div, div_mul_eq_mul_div]
          rw [div_le_div_iff₀ (by positivity) (by norm_num)]
          nlinarith [norm_nonneg x]
        linarith
    linarith [htri, hterms13, hterm2_bound]
  -- Step 2: Use ‖U(h)x - x‖ → 0 to prove continuity at every point s.
  rw [Metric.continuous_iff]
  intro s ε hε
  have h_ev : ∀ᶠ h in nhds (0 : ℝ),
      ‖(spectralUnitaryGroup E h).toClm x - x‖ < ε := by
    have := (Metric.tendsto_nhds.mp h_norm_conv) ε hε
    exact this.mono (fun h hh => by
      rwa [Real.dist_eq, sub_zero, abs_of_nonneg (norm_nonneg _)] at hh)
  rw [Metric.eventually_nhds_iff] at h_ev
  obtain ⟨δ, hδ_pos, hδ⟩ := h_ev
  refine ⟨δ, hδ_pos, fun t ht => ?_⟩
  -- ‖U(t)x - U(s)x‖ = ‖U(s)(U(t-s)x - x)‖ = ‖U(t-s)x - x‖
  rw [dist_eq_norm]
  have hcomp : (spectralUnitaryGroup E t).toClm x -
      (spectralUnitaryGroup E s).toClm x =
      (spectralUnitaryGroup E s).toClm
        ((spectralUnitaryGroup E (t - s)).toClm x - x) := by
    rw [map_sub]; congr 1
    rw [← ContinuousLinearMap.comp_apply,
        ← spectralUnitaryGroup_map_add E s (t - s)]
    congr 1; ring
  rw [hcomp, (spectralUnitaryGroup E s).norm_apply]
  apply hδ
  rwa [dist_zero_right, Real.norm_eq_abs]

/-- Weak continuity of the spectral unitary group: for fixed x, y ∈ H, the map
t ↦ ⟨y, U(t)x⟩ is continuous.

This is the characteristic function of the cross-spectral measure μ_{y,x}:
  ⟨y, U(t)x⟩ = ⟨y, (∫ e^{iλt} dE) x⟩ = ∫ e^{iλt} dμ_{y,x}(λ)

Derived from strong continuity: since t ↦ U(t)x is norm-continuous (proved
directly via spectral decomposition and cosine bounds), and inner product
is continuous, the composition t ↦ ⟨y, U(t)x⟩ is continuous.

Reference: Reed & Simon Vol. I, Thm VIII.8. -/
private theorem spectralUnitaryGroup_inner_continuous
    (E : SpectralMeasure A hsa) (x y : H) :
    Continuous (fun t => @inner ℂ H _ y ((spectralUnitaryGroup E t).toClm x)) := by
  exact continuous_const.inner (spectralUnitaryGroup_strong_continuity E x)

-- ============================================================
-- Generator symmetry (moved here to enable algebraic proof of
-- spectralGenerator_restriction_borel)
-- ============================================================

/-- The generator of a strongly continuous unitary group is symmetric:
⟨Ax, y⟩ = ⟨x, Ay⟩ for all x, y in the domain of the generator.

This follows from unitarity: ⟨U(t)x, y⟩ = ⟨x, U(-t)y⟩, which gives
⟨(U(t)x - x)/(it), y⟩ = ⟨x, (U(-t)y - y)/(it)⟩ (after conjugation
of the scalar). Taking t → 0 through nonzero values, the LHS tends to
⟨Ax, y⟩ and the RHS tends to ⟨x, Ay⟩ (using a substitution s = -t). -/
theorem StronglyContUnitaryGroup.generator_isSymmetric
    (G : StronglyContUnitaryGroup H) :
    (StronglyContUnitaryGroup.generator G).IsSymmetric := by
  set A := G.generator
  intro x y
  have hx_spec := x.property.choose_spec
  have hy_spec := y.property.choose_spec
  have hkey : ∀ (t : ℝ),
      @inner ℂ H _ (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x : H) - (↑x : H))) (↑y : H) =
      @inner ℂ H _ (↑x : H)
        (((↑(-t) : ℂ) * Complex.I)⁻¹ •
          ((G.U (-t)).toClm (↑y : H) - (↑y : H))) := by
    intro t
    simp only [inner_smul_left, inner_smul_right]
    have hinner : @inner ℂ H _ ((G.U t).toClm (↑x : H) - (↑x : H)) (↑y : H) =
        @inner ℂ H _ (↑x : H) ((G.U (-t)).toClm (↑y : H) - (↑y : H)) := by
      rw [inner_sub_left, inner_sub_right]
      rw [G.inner_unitaryGroup_neg t (↑x : H) (↑y : H)]
    rw [hinner]
    congr 1
    rw [map_inv₀, map_mul, Complex.conj_ofReal, Complex.conj_I]
    simp only [neg_mul, Complex.ofReal_neg]
    ring
  have h1 : Filter.Tendsto
      (fun t : ℝ => @inner ℂ H _
        (((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (↑x : H) - (↑x : H))) (↑y : H))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
      (nhds (@inner ℂ H _ (A.toFun x) (↑y : H))) :=
    Filter.Tendsto.inner hx_spec tendsto_const_nhds
  have h2 : Filter.Tendsto
      (fun t : ℝ => @inner ℂ H _ (↑x : H)
        (((↑(-t) : ℂ) * Complex.I)⁻¹ • ((G.U (-t)).toClm (↑y : H) - (↑y : H))))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
      (nhds (@inner ℂ H _ (↑x : H) (A.toFun y))) := by
    have hcomp : Filter.Tendsto (fun t : ℝ =>
        ((↑(-t) : ℂ) * Complex.I)⁻¹ • ((G.U (-t)).toClm (↑y : H) - (↑y : H)))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
        (nhds (A.toFun y)) := by
      have hneg : Filter.Tendsto (fun t : ℝ => -t) (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
          (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) := by
        apply tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within
        · show Filter.Tendsto (fun t : ℝ => -t) (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds (0 : ℝ))
          have : Filter.Tendsto (fun t : ℝ => -t) (nhds (0 : ℝ)) (nhds (0 : ℝ)) := by
            have := continuous_neg.tendsto (0 : ℝ)
            simpa [neg_zero] using this
          exact this.mono_left nhdsWithin_le_nhds
        · exact eventually_nhdsWithin_of_forall fun t ht => by
            simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at ht ⊢
            exact neg_ne_zero.mpr ht
      exact hy_spec.comp hneg
    exact Filter.Tendsto.inner tendsto_const_nhds hcomp
  simp_rw [hkey] at h1
  exact tendsto_nhds_unique h1 h2

/-- The exponential difference quotient (e^{iαt} - 1)/(it) converges to α as t → 0.

This is the key pointwise convergence underlying Stone's theorem: the spectral
integrand (e^{iλt}-1)/(it) converges to λ for each λ. Combined with the
dominated bound |(e^{iλt}-1)/(it)| ≤ |λ|, this gives PVM convergence.

The proof uses the derivative of t ↦ exp(iαt) at t=0, which is iα. -/
private theorem exp_diff_quot_tendsto (α : ℝ) :
    Filter.Tendsto (fun t : ℝ => (Complex.exp (Complex.I * (t : ℂ) * (α : ℂ)) - 1) /
      (Complex.I * (t : ℂ)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (α : ℂ)) := by
  -- The derivative of f(t) = exp(iαt) at t=0 is iα
  -- So the slope (f(t) - f(0))/t → iα, and dividing by i gives → α
  set f : ℝ → ℂ := fun t => Complex.exp (Complex.I * (t : ℂ) * (α : ℂ))
  have hf0 : f 0 = 1 := by simp [f, Complex.exp_zero]
  -- Derivative: f'(t) = iα · exp(iαt), so f'(0) = iα · 1 = iα
  have hderiv : HasDerivAt f (Complex.I * (α : ℂ)) 0 := by
    -- g(t) = I * t * α has derivative I * α at any point
    have h1 : HasDerivAt (fun t : ℝ => Complex.I * (t : ℂ) * (α : ℂ))
        (Complex.I * 1 * (α : ℂ)) 0 := by
      apply HasDerivAt.mul_const
      exact (hasDerivAt_id (0 : ℝ)).ofReal_comp.const_mul Complex.I
    rw [mul_one] at h1
    -- exp(g(t)) has derivative exp(g(0)) * g'(0) = exp(0) * (I*α) = I*α
    have h2 := (Complex.hasDerivAt_exp (Complex.I * (0 : ℝ) * (α : ℂ))).comp 0 h1
    simp only [Complex.ofReal_zero, mul_zero, zero_mul, Complex.exp_zero, one_mul] at h2
    exact h2
  -- slope f 0 t = (f(t) - f(0))/(t - 0) = (f(t) - 1)/t → iα
  have hslope : Filter.Tendsto (fun t : ℝ => (f t - 1) / ((t : ℂ)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (Complex.I * (α : ℂ))) := by
    have h := hasDerivAt_iff_tendsto_slope.mp hderiv
    apply h.congr
    intro t
    simp only [slope, vsub_eq_sub, sub_zero, hf0]
    -- Goal: t⁻¹ • (f t - 1) = (f t - 1) / ↑t
    -- The LHS is ℝ-scalar action: (t⁻¹ : ℝ) • (v : ℂ)
    -- The RHS is ℂ-division: (v : ℂ) / (↑t : ℂ)
    change (t⁻¹ : ℝ) • (f t - 1) = (f t - 1) / ((t : ℝ) : ℂ)
    simp only [Complex.real_smul, div_eq_mul_inv, Complex.ofReal_inv, mul_comm]
  -- (f(t)-1)/(it) = (-I) · (f(t)-1)/t
  -- So multiply hslope by (-I) to get Tendsto of (-I)·(f(t)-1)/t,
  -- then use congr to switch to (f(t)-1)/(it).
  have hfactor : ∀ t : ℝ, t ≠ 0 →
      (f t - 1) / (Complex.I * (t : ℂ)) =
      (-Complex.I) * ((f t - 1) / ((t : ℂ))) := by
    intro t ht
    rw [div_eq_mul_inv, mul_inv_rev, ← mul_assoc, Complex.inv_I, div_eq_mul_inv]
    ring
  -- Step 1: (-I) · hslope → (-I)(I·α) = α
  have hscaled : Filter.Tendsto (fun t : ℝ => (-Complex.I) * ((f t - 1) / ((t : ℂ))))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((-Complex.I) * (Complex.I * (α : ℂ)))) :=
    hslope.const_mul (-Complex.I)
  -- Step 2: (-I)(I·α) = α
  rw [show (-Complex.I) * (Complex.I * (α : ℂ)) = (α : ℂ) from by
    rw [← mul_assoc]; simp [Complex.I_mul_I]] at hscaled
  -- Step 3: Use congr' to switch from (-I)·(f(t)-1)/t to (f(t)-1)/(it)
  exact hscaled.congr' (eventually_nhdsWithin_of_forall fun t ht =>
    (hfactor t ht).symm)

/-- The exponential difference quotient is bounded: |(e^{iαt}-1)/(it)| ≤ |α|.

This is the domination bound for PVM convergence: each spectral integrand
(e^{iλt}-1)/(it) is bounded by |λ|, uniformly in t. Together with
pointwise convergence to λ, this gives dominated convergence for the
PVM integral. -/
private theorem exp_diff_quot_norm_le (α : ℝ) (t : ℝ) (ht : t ≠ 0) :
    ‖(Complex.exp (Complex.I * (t : ℂ) * (α : ℂ)) - 1) /
      (Complex.I * (t : ℂ))‖ ≤ |α| := by
  -- |(e^{iαt}-1)/(it)| = |e^{iαt}-1|/|t| ≤ |αt|/|t| = |α|.
  -- The key bound is |e^{iθ}-1| ≤ |θ| from |sin(θ/2)| ≤ |θ/2|.
  rw [norm_div]
  have h_denom : ‖Complex.I * (t : ℂ)‖ = |t| := by
    rw [Complex.norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  rw [h_denom]
  have h_abs_t : (0 : ℝ) < |t| := abs_pos.mpr ht
  rw [div_le_iff₀ h_abs_t]
  -- Rewrite I * ↑t * ↑α to I * ↑(t * α) to match Mathlib's norm bound
  have h_eq : Complex.I * (t : ℂ) * (α : ℂ) = Complex.I * ((t * α : ℝ) : ℂ) := by
    push_cast; ring
  rw [h_eq]
  -- Apply |e^{iθ} - 1| ≤ |θ| (Mathlib: 2|sin(θ/2)| ≤ |θ|) then |t*α| = |α|*|t|
  calc ‖Complex.exp (Complex.I * ↑(t * α)) - 1‖
      ≤ ‖(t * α : ℝ)‖ := Real.norm_exp_I_mul_ofReal_sub_one_le
    _ = |t * α| := Real.norm_eq_abs _
    _ = |α| * |t| := by rw [abs_mul]; ring

-- ============================================================
-- The Stone-quotient dominated-convergence layer (s797)
-- ============================================================

/-! ### Discharging the Stone-quotient hypothesis

The s209 conditional forms `spectralGenerator_extends_borel` /
`spectralGenerator_restriction_borel` / `stones_theorem_forward_borel` below (the
measurable-grade originals were deleted s905, road-001 step A) defer ONE
piece of analysis: for `x ∈ D(A)` the difference quotient
`(it)⁻¹·(U(t)x − x)` of the spectral group converges in `H` to `A x`.
The 2026-08-06 audit priced this at exactly one dominated-convergence
lemma: `(e^{iλt} − 1)/(it) → λ` in `L²(μ_x)` as `t → 0`, where
`μ_x = ⟪x, E(·)x⟫` is the scalar spectral measure, dominated by `|λ|`
via `|e^{iθ} − 1| ≤ |θ|`, with `λ² ∈ L¹(μ_x)` exactly because
`x ∈ D(A)`. This section builds that lemma and the bridge from `L²(μ_x)`
to `H`-norm, entirely in the consumers' own vocabulary and with zero new
axioms:

* `stoneQuotFun` — the quotient symbol `q_t(s) = (it)⁻¹·(e^{ist} − 1)`,
  with its pointwise limit (`stoneQuotFun_tendsto`) and `t`-uniform
  domination `‖q_t(s)‖ ≤ |s|` (`stoneQuotFun_norm_le_abs`);
* `inner_integralBoundedContinuous_self_eq_integral` — diagonal matrix
  elements of the axiom-free continuous calculus are integrals against
  the Borel-grade scalar spectral measure;
* `norm_sq_integralBoundedContinuous_eq_integral` — the isometry
  `‖(∫ f dE) v‖² = ∫ ‖f‖² dμ_v` for bounded continuous symbols;
* `integrable_sq_of_bddAbove_clampIntegrals` — finite second moment on
  the clamp domain (which, through the s771 `SpectralMeasure.represents`
  field, IS `D(A)`);
* `stone_quotient_L2_convergence` — the audit's headline lemma;
* `stone_quotient_tendsto` — the strong (`H`-norm) convergence, via the
  clamp decomposition `D_t x − Ax = (D_t x − C_N x) + (C_N x − Ax)`;
* (after the reduction lemmas below) `spectral_stone_quot_conv` and the
  three `*_unconditional` consumers with the hypothesis removed. -/

section StoneQuotientConvergence

open ProjectionValuedMeasure

/-- The Stone difference-quotient symbol `q_t(s) = (it)⁻¹·(e^{ist} − 1)`,
in the multiplicative normal form the difference quotient of the unitary
group produces. Pointwise it converges to the identity symbol
(`stoneQuotFun_tendsto`) and is dominated by `|s|` uniformly in `t`
(`stoneQuotFun_norm_le_abs`) — the two legs of the dominated-convergence
discharge. -/
def stoneQuotFun (t : ℝ) : ℝ → ℂ :=
  fun s => ((t : ℂ) * Complex.I)⁻¹ * (expFun t s - 1)

theorem stoneQuotFun_continuous (t : ℝ) : Continuous (stoneQuotFun t) :=
  continuous_const.mul ((expFun_continuous t).sub continuous_const)

/-- Boundedness of the quotient symbol at FIXED `t` (the constant depends
on `t`; the `t`-uniform bound is `stoneQuotFun_norm_le_abs`, whose bound
`|s|` is not a constant). -/
theorem stoneQuotFun_bdd (t : ℝ) :
    ∃ (C : ℝ), ∀ (s : ℝ), ‖stoneQuotFun t s‖ ≤ C := by
  refine ⟨‖((t : ℂ) * Complex.I)⁻¹‖ * 2, fun s => ?_⟩
  unfold stoneQuotFun
  rw [norm_mul]
  refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
  have h1 : ‖expFun t s‖ ≤ 1 := by
    simp only [expFun, Complex.norm_exp]
    rw [Complex.mul_re, Complex.mul_re, Complex.I_re, Complex.I_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.ofReal_re,
      Complex.ofReal_im]
    simp
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ ≤ 1 + 1 := by rw [norm_one]; linarith
    _ = 2 := by norm_num

/-- The quotient symbol in division form: `q_t(s) = (e^{ist} − 1)/(it)`.
Aligns the smul normal form with the shape of `exp_diff_quot_tendsto` /
`exp_diff_quot_norm_le`. -/
private theorem stoneQuotFun_eq_div (t s : ℝ) :
    stoneQuotFun t s
      = (Complex.exp (Complex.I * (t : ℂ) * (s : ℂ)) - 1) /
          (Complex.I * (t : ℂ)) := by
  unfold stoneQuotFun expFun
  rw [div_eq_mul_inv, mul_comm Complex.I ((t : ℂ))]
  exact mul_comm _ _

/-- **The domination bound, uniformly in `t`**: `‖q_t(s)‖ ≤ |s|`. At
`t = 0` the symbol vanishes identically; otherwise this is
`exp_diff_quot_norm_le`, i.e. `|e^{iθ} − 1| ≤ |θ|`. -/
theorem stoneQuotFun_norm_le_abs (t s : ℝ) : ‖stoneQuotFun t s‖ ≤ |s| := by
  rcases eq_or_ne t 0 with rfl | ht
  · simp [stoneQuotFun, expFun, abs_nonneg]
  · rw [stoneQuotFun_eq_div]
    exact exp_diff_quot_norm_le s t ht

/-- **The pointwise limit**: for each `s`, `q_t(s) → s` as `t → 0` through
nonzero times. Wraps `exp_diff_quot_tendsto` in the smul normal form. -/
theorem stoneQuotFun_tendsto (s : ℝ) :
    Filter.Tendsto (fun t : ℝ => stoneQuotFun t s)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (s : ℂ)) :=
  (exp_diff_quot_tendsto s).congr fun t => (stoneQuotFun_eq_div t s).symm

/-- Proof-irrelevant symbol congruence for the continuous calculus: equal
symbols give equal integrals, regardless of which boundedness/continuity
witnesses the two sides carry.

**Unprivatised s829, and the reason is a recorded lesson.** This is the
axiom-free twin of `ProjectionValuedMeasure.integralBounded_congr_fun`
(`AntiunitaryFunctionalCalculus.lean`), which carries the REFUTED
`weighted_stepFun_L2_convergence` and has sat in the two-sided carrier gate
since s801. The replacement existed the whole time and was unreachable
because of a keyword. That is the third sighting of the shape — s150 lost an
agent to a private lemma being inaccessible cross-file, s821 lost an arc to
a private Bessel bound, and `PROTOCOLS.md`'s own Private Lemma Convention
already says *default to public for lemmas that may help other files*. It is
`private` no longer. -/
theorem integralBoundedContinuous_congr_symbol
    (E : ProjectionValuedMeasure H) {f g : ℝ → ℂ} (hfg : f = g)
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C)
    (hfc : Continuous f) (hgc : Continuous g) :
    E.integralBoundedContinuous f hf hfc
      = E.integralBoundedContinuous g hg hgc := by
  subst hfg
  rfl

/-- **Diagonal matrix elements of the continuous calculus are integrals
against the Borel-grade scalar spectral measure**:
`⟪v, (∫ f dE) v⟫ = ∫ f dμ_v` with `μ_v = ⟪v, E(·)v⟫`
(`BorelPVM.scalarPVMMeasureB` of the Borel restriction `toBorelPVM`).
Chain: the calculus is the strong limit of its dyadic step approximations
(`integralBoundedContinuous_tendsto_stepApprox`, axiom-free); the step
matrix elements ARE the sampled Riemann sums
(`BorelPVM.inner_stepApprox_eq_pvmSumB`; the all-sets and Borel-grade
step approximations agree definitionally); and the sampled sums converge
to the genuine integral
(`BorelPVM.tendsto_pvmSumB_self_integral_of_continuous`, s797). -/
theorem inner_integralBoundedContinuous_self_eq_integral
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hfc : Continuous f)
    (v : H) :
    @inner ℂ H _ v (E.integralBoundedContinuous f hf_bdd hfc v)
      = ∫ s, f s ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM v) := by
  obtain ⟨C, hfC⟩ := id hf_bdd
  have hC' : (0 : ℝ) ≤ max C 0 := le_max_right _ _
  have hfC' : ∀ s, ‖f s‖ ≤ max C 0 := fun s =>
    le_trans (hfC s) (le_max_left _ _)
  have h1 : Filter.Tendsto
      (fun n => @inner ℂ H _ v ((E.stepApprox f n) v)) Filter.atTop
      (nhds (@inner ℂ H _ v (E.integralBoundedContinuous f hf_bdd hfc v))) :=
    Filter.Tendsto.inner tendsto_const_nhds
      (integralBoundedContinuous_tendsto_stepApprox E f hf_bdd hfc v)
  have h2 : ∀ n, @inner ℂ H _ v ((E.stepApprox f n) v)
      = BorelPVM.pvmSumB E.toBorelPVM f n v v := fun n =>
    BorelPVM.inner_stepApprox_eq_pvmSumB E.toBorelPVM f n v v
  have h3 := BorelPVM.tendsto_pvmSumB_self_integral_of_continuous
    E.toBorelPVM f (max C 0) hC' hfC' hfc v
  exact tendsto_nhds_unique (h1.congr h2) h3

/-- **The isometry of the continuous calculus**: for a bounded continuous
symbol, `‖(∫ f dE) v‖² = ∫ ‖f‖² dμ_v`. The adjoint law moves one factor
across the inner product, the composition law fuses `conj f · f`, and the
diagonal identity evaluates the product symbol against the scalar
spectral measure. This is the bridge from `L²(μ_v)` statements to
`H`-norm statements that the Stone-quotient discharge walks. -/
theorem norm_sq_integralBoundedContinuous_eq_integral
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hfc : Continuous f)
    (v : H) :
    ‖E.integralBoundedContinuous f hf_bdd hfc v‖ ^ 2
      = ∫ s, ‖f s‖ ^ 2 ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM v) := by
  have hconj_bdd := conj_bdd hf_bdd
  have hconj_c : Continuous (fun s => starRingEnd ℂ (f s)) :=
    continuous_star.comp hfc
  have hcomp := integralBoundedContinuous_comp E
    (fun s => starRingEnd ℂ (f s)) f hconj_bdd hf_bdd hconj_c hfc
  have happly : (E.integralBoundedContinuous (fun s => starRingEnd ℂ (f s))
        hconj_bdd hconj_c) ((E.integralBoundedContinuous f hf_bdd hfc) v)
      = (E.integralBoundedContinuous ((fun s => starRingEnd ℂ (f s)) * f)
          (mul_bdd hconj_bdd hf_bdd) (hconj_c.mul hfc)) v := by
    have h := congrArg (fun (T : H →L[ℂ] H) => T v) hcomp
    simpa using h
  have hdiag := inner_integralBoundedContinuous_self_eq_integral E
    ((fun s => starRingEnd ℂ (f s)) * f)
    (mul_bdd hconj_bdd hf_bdd) (hconj_c.mul hfc) v
  have key : ((‖E.integralBoundedContinuous f hf_bdd hfc v‖ ^ 2 : ℝ) : ℂ)
      = ((∫ s, ‖f s‖ ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM v) : ℝ) : ℂ) := by
    calc ((‖E.integralBoundedContinuous f hf_bdd hfc v‖ ^ 2 : ℝ) : ℂ)
        = @inner ℂ H _ (E.integralBoundedContinuous f hf_bdd hfc v)
            (E.integralBoundedContinuous f hf_bdd hfc v) := by
          rw [inner_self_eq_norm_sq_to_K]
          norm_cast
      _ = @inner ℂ H _ v
            ((E.integralBoundedContinuous (fun s => starRingEnd ℂ (f s))
              hconj_bdd hconj_c)
              ((E.integralBoundedContinuous f hf_bdd hfc) v)) :=
          integralBoundedContinuous_adjoint E f hf_bdd hfc v _
      _ = @inner ℂ H _ v
            ((E.integralBoundedContinuous ((fun s => starRingEnd ℂ (f s)) * f)
              (mul_bdd hconj_bdd hf_bdd) (hconj_c.mul hfc)) v) := by
          rw [happly]
      _ = ∫ s, ((fun s => starRingEnd ℂ (f s)) * f) s
            ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM v) := hdiag
      _ = ∫ s, ((‖f s‖ ^ 2 : ℝ) : ℂ)
            ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM v) := by
          refine integral_congr_ae (Filter.Eventually.of_forall fun s => ?_)
          simp only [Pi.mul_apply]
          rw [RCLike.conj_mul]
          norm_cast
      _ = ((∫ s, ‖f s‖ ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM v) : ℝ) : ℂ) :=
          integral_complex_ofReal
  exact_mod_cast key

/-- **Second-moment integrability on the clamp domain**: if the clamped
integrals stay norm-bounded at `x` — i.e. `x` lies in the domain of the
clamp calculus, which through the s771 `SpectralMeasure.represents` field
IS `D(A)` — then `s ↦ s²` is integrable against the scalar spectral
measure `μ_x`. The clamped energies
`∫ ‖clampId N‖² dμ_x = ‖(∫ clampId N dE) x‖²` are uniformly bounded
(isometry + hypothesis) and `‖clampId N s‖² → s²` pointwise, so Fatou
bounds the second moment. -/
theorem integrable_sq_of_bddAbove_clampIntegrals
    (E : ProjectionValuedMeasure H) (x : H)
    (hx : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
    Integrable (fun s : ℝ => s ^ 2)
      (BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
  obtain ⟨B, hB⟩ := hx
  have henergy : ∀ N : ℕ,
      ∫ s, ‖clampId N s‖ ^ 2 ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
        ≤ B ^ 2 := by
    intro N
    rw [← norm_sq_integralBoundedContinuous_eq_integral E (clampId N)
      (clampId_bdd N) (clampId_continuous N) x]
    exact pow_le_pow_left₀ (norm_nonneg _) (hB ⟨N, rfl⟩) 2
  have hclamp_int : ∀ N : ℕ,
      Integrable (fun s : ℝ => ‖clampId N s‖ ^ 2)
        (BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
    intro N
    refine (integrable_const ((N : ℝ) ^ 2)).mono'
      (((clampId_continuous N).norm.pow 2).aestronglyMeasurable) ?_
    refine Filter.Eventually.of_forall fun s => ?_
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le N s) 2
  have hlin : ∀ N : ℕ,
      ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
          ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
        ≤ ENNReal.ofReal (B ^ 2) := by
    intro N
    rw [← ofReal_integral_eq_lintegral_ofReal (hclamp_int N)
      (Filter.Eventually.of_forall fun s => by positivity)]
    exact ENNReal.ofReal_le_ofReal (henergy N)
  have hpt : ∀ s : ℝ, Filter.Tendsto
      (fun N : ℕ => ENNReal.ofReal (‖clampId N s‖ ^ 2)) Filter.atTop
      (nhds (ENNReal.ofReal (s ^ 2))) := by
    intro s
    apply tendsto_atTop_of_eventually_const (i₀ := ⌈|s|⌉₊)
    intro N hN
    have habs : |s| ≤ (N : ℝ) :=
      le_trans (Nat.le_ceil _) (Nat.cast_le.mpr hN)
    rw [clampId_of_abs_le N habs, Complex.norm_real, Real.norm_eq_abs,
      sq_abs]
  have hmeas : ∀ N : ℕ, Measurable
      (fun s : ℝ => ENNReal.ofReal (‖clampId N s‖ ^ 2)) := fun N =>
    (((clampId_continuous N).norm.pow 2).measurable).ennreal_ofReal
  have hfatou := MeasureTheory.lintegral_liminf_le (u := Filter.atTop)
    (μ := BorelPVM.scalarPVMMeasureB E.toBorelPVM x) hmeas
  have hliminf_pt : (fun s : ℝ => Filter.liminf
      (fun N : ℕ => ENNReal.ofReal (‖clampId N s‖ ^ 2)) Filter.atTop)
      = fun s : ℝ => ENNReal.ofReal (s ^ 2) := by
    funext s
    exact (hpt s).liminf_eq
  have hbnd : Filter.liminf (fun N : ℕ =>
      ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
        ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) Filter.atTop
      ≤ ENNReal.ofReal (B ^ 2) := by
    calc Filter.liminf (fun N : ℕ =>
        ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
          ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) Filter.atTop
        ≤ Filter.liminf (fun _ : ℕ => ENNReal.ofReal (B ^ 2))
            Filter.atTop :=
          Filter.liminf_le_liminf (Filter.Eventually.of_forall hlin)
      _ = ENNReal.ofReal (B ^ 2) := Filter.liminf_const _
  have hfin : ∫⁻ s, ENNReal.ofReal (s ^ 2)
      ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x) < ⊤ := by
    calc ∫⁻ s, ENNReal.ofReal (s ^ 2)
        ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
        = ∫⁻ s, Filter.liminf
            (fun N : ℕ => ENNReal.ofReal (‖clampId N s‖ ^ 2))
            Filter.atTop
            ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
          rw [hliminf_pt]
      _ ≤ Filter.liminf (fun N : ℕ =>
            ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
              ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x))
            Filter.atTop := hfatou
      _ ≤ ENNReal.ofReal (B ^ 2) := hbnd
      _ < ⊤ := ENNReal.ofReal_lt_top
  refine ⟨(continuous_pow 2).aestronglyMeasurable, ?_⟩
  rw [MeasureTheory.hasFiniteIntegral_iff_ofReal
    (Filter.Eventually.of_forall fun s => by positivity)]
  exact hfin

/-- **The clamp-tail second moments vanish**:
`∫ ‖s − clampId N s‖² dμ_x → 0` as `N → ∞`, for any state with finite
second moment. Dominated convergence: the clamp deficit is `≤ |s|`
(`norm_sub_clampId_le_abs`), vanishes once `|s| ≤ N`, and `s²`
dominates. -/
theorem tendsto_integral_sq_sub_clampId
    (E : ProjectionValuedMeasure H) (x : H)
    (hint : Integrable (fun s : ℝ => s ^ 2)
      (BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) :
    Filter.Tendsto (fun N : ℕ =>
      ∫ s, ‖(s : ℂ) - clampId N s‖ ^ 2
        ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x))
      Filter.atTop (nhds 0) := by
  have h := MeasureTheory.tendsto_integral_of_dominated_convergence
    (μ := BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
    (F := fun (N : ℕ) (s : ℝ) => ‖(s : ℂ) - clampId N s‖ ^ 2)
    (f := fun _ : ℝ => (0 : ℝ))
    (bound := fun s : ℝ => s ^ 2)
    (fun N => (((Complex.continuous_ofReal.sub
      (clampId_continuous N)).norm.pow 2).aestronglyMeasurable))
    hint
    (fun N => Filter.Eventually.of_forall fun s => by
      show ‖‖(s : ℂ) - clampId N s‖ ^ 2‖ ≤ s ^ 2
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), ← sq_abs s]
      exact pow_le_pow_left₀ (norm_nonneg _)
        (norm_sub_clampId_le_abs N s) 2)
    (Filter.Eventually.of_forall fun s => by
      apply tendsto_atTop_of_eventually_const (i₀ := ⌈|s|⌉₊)
      intro N hN
      have habs : |s| ≤ (N : ℝ) :=
        le_trans (Nat.le_ceil _) (Nat.cast_le.mpr hN)
      show ‖(s : ℂ) - clampId N s‖ ^ 2 = (0 : ℝ)
      rw [clampId_of_abs_le N habs, sub_self, norm_zero]
      norm_num)
  simpa using h

/-- **The Stone-quotient `L²(μ_x)` dominated convergence** — the lemma the
2026-08-06 audit priced the analysis side of the Stone bridge at
(`prop-2026-06-15-002`): for a state `x` with finite second moment
against its scalar spectral measure `μ_x = ⟪x, E(·)x⟫`, the
difference-quotient symbols `q_t(λ) = (e^{iλt} − 1)/(it)` converge to
the identity symbol `λ ↦ λ` in `L²(μ_x)` as `t → 0`. Dominated
convergence over the countably-generated punctured filter: pointwise
`q_t(λ) → λ` (`exp_diff_quot_tendsto`), dominated by `(2|λ|)²` via
`‖q_t(λ)‖ ≤ |λ|` (`exp_diff_quot_norm_le`, i.e. `|e^{iθ} − 1| ≤ |θ|`),
and `λ² ∈ L¹(μ_x)` is exactly the second-moment hypothesis — supplied on
`D(A)` by `integrable_sq_of_bddAbove_clampIntegrals`. -/
theorem stone_quotient_L2_convergence
    (E : ProjectionValuedMeasure H) (x : H)
    (hint : Integrable (fun s : ℝ => s ^ 2)
      (BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) :
    Filter.Tendsto (fun t : ℝ =>
      ∫ s, ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
        ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb : ∀ (t s : ℝ), ‖stoneQuotFun t s - (s : ℂ)‖ ≤ 2 * |s| := by
    intro t s
    calc ‖stoneQuotFun t s - (s : ℂ)‖
        ≤ ‖stoneQuotFun t s‖ + ‖(s : ℂ)‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
          refine add_le_add (stoneQuotFun_norm_le_abs t s) ?_
          rw [Complex.norm_real, Real.norm_eq_abs]
      _ = 2 * |s| := by ring
  have h := MeasureTheory.tendsto_integral_filter_of_dominated_convergence
    (μ := BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
    (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun (t : ℝ) (s : ℝ) => ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2)
    (f := fun _ : ℝ => (0 : ℝ))
    (bound := fun s : ℝ => (2 * |s|) ^ 2)
    (Filter.Eventually.of_forall fun t =>
      ((((stoneQuotFun_continuous t).sub
        Complex.continuous_ofReal).norm.pow 2).aestronglyMeasurable))
    (Filter.Eventually.of_forall fun t =>
      Filter.Eventually.of_forall fun s => by
        show ‖‖stoneQuotFun t s - (s : ℂ)‖ ^ 2‖ ≤ (2 * |s|) ^ 2
        rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
        exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    (by
      have heq : (fun s : ℝ => (2 * |s|) ^ 2) = fun s : ℝ => 4 * s ^ 2 := by
        funext s
        rw [mul_pow, sq_abs]
        norm_num
      rw [heq]
      exact hint.const_mul 4)
    (Filter.Eventually.of_forall fun s => by
      have hg : Continuous (fun z : ℂ => ‖z - (s : ℂ)‖ ^ 2) :=
        ((continuous_id.sub continuous_const).norm.pow 2)
      have h3 := (hg.tendsto ((s : ℂ))).comp (stoneQuotFun_tendsto s)
      simpa [Function.comp_def] using h3)
  simpa using h

/-- **The difference quotient of the spectral group is the calculus of the
quotient symbol**: `(it)⁻¹·(U(t)x − x) = (∫ q_t dE) x`. Pure algebra of
the axiom-free continuous calculus: `U(t) = ∫ e^{i·t} dE`, `1 = ∫ 1 dE`,
subtraction and scalar multiplication pass through the integral. -/
theorem stone_quotient_eq_integral (E : SpectralMeasure A hsa) (t : ℝ)
    (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • ((spectralUnitaryGroup E t).toClm x - x)
      = E.pvm.integralBoundedContinuous (stoneQuotFun t)
          (stoneQuotFun_bdd t) (stoneQuotFun_continuous t) x := by
  have hone := integralBoundedContinuous_one E.pvm
  have hsub := integralBoundedContinuous_sub E.pvm (expFun t)
    (fun _ => (1 : ℂ)) (expFun_bdd t) const_one_bdd (expFun_continuous t)
    continuous_const
  have hsmul := integralBoundedContinuous_smul E.pvm
    (((t : ℂ) * Complex.I)⁻¹) (expFun t - fun _ => (1 : ℂ))
    (sub_bdd (expFun_bdd t) const_one_bdd)
    ((expFun_continuous t).sub continuous_const)
  have hfun : ((((t : ℂ) * Complex.I)⁻¹) • (expFun t - fun _ => (1 : ℂ)))
      = stoneQuotFun t := by
    funext s
    simp [stoneQuotFun, Pi.smul_apply, Pi.sub_apply, smul_eq_mul]
  -- the smul'd calculus IS the calculus of the quotient symbol
  have hCLM : (((t : ℂ) * Complex.I)⁻¹) •
        (E.pvm.integralBoundedContinuous (expFun t - fun _ => (1 : ℂ))
          (sub_bdd (expFun_bdd t) const_one_bdd)
          ((expFun_continuous t).sub continuous_const))
      = E.pvm.integralBoundedContinuous (stoneQuotFun t)
          (stoneQuotFun_bdd t) (stoneQuotFun_continuous t) := by
    rw [← hsmul]
    exact integralBoundedContinuous_congr_symbol E.pvm hfun _ _ _ _
  calc ((t : ℂ) * Complex.I)⁻¹ • ((spectralUnitaryGroup E t).toClm x - x)
      = ((t : ℂ) * Complex.I)⁻¹ •
          ((E.pvm.integralBoundedContinuous (expFun t) (expFun_bdd t)
              (expFun_continuous t)) x
            - (E.pvm.integralBoundedContinuous (fun _ => (1 : ℂ))
                const_one_bdd continuous_const) x) := by
        rw [hone]
        rfl
    _ = ((t : ℂ) * Complex.I)⁻¹ •
          ((E.pvm.integralBoundedContinuous (expFun t - fun _ => (1 : ℂ))
              (sub_bdd (expFun_bdd t) const_one_bdd)
              ((expFun_continuous t).sub continuous_const)) x) := by
        rw [hsub]
        simp [ContinuousLinearMap.sub_apply]
    _ = ((((t : ℂ) * Complex.I)⁻¹) •
          (E.pvm.integralBoundedContinuous (expFun t - fun _ => (1 : ℂ))
            (sub_bdd (expFun_bdd t) const_one_bdd)
            ((expFun_continuous t).sub continuous_const))) x := rfl
    _ = E.pvm.integralBoundedContinuous (stoneQuotFun t)
          (stoneQuotFun_bdd t) (stoneQuotFun_continuous t) x := by
        rw [hCLM]

set_option maxHeartbeats 6400000 in
/-- **Strong convergence of the Stone difference quotient** — the theorem
the s209 conditional forms deferred: for the spectral unitary group of a
`SpectralMeasure` and any `x ∈ D(A)`, the difference quotient
`(it)⁻¹·(U(t)x − x)` converges in `H` to `A x` as `t → 0`.

Route: `x ∈ D(A)` IS the clamp domain (the s771
`SpectralMeasure.represents` field), so the clamped integrals `C_N x`
converge to `A x` (Cauchy leg + weak agreement + `ext_inner_right`); the
quotient minus a clamp is the calculus of `q_t − clampId N`, whose
`H`-norm the isometry evaluates in `L²(μ_x)`; and the `L²` distance
splits into the `t`-piece (`stone_quotient_L2_convergence` → 0) and the
clamp-tail piece (`tendsto_integral_sq_sub_clampId` → 0). Zero new
axioms; no sorry. -/
theorem stone_quotient_tendsto (E : SpectralMeasure A hsa) (x : H)
    (hx : x ∈ A.domain) :
    Filter.Tendsto (fun t : ℝ =>
      ((t : ℂ) * Complex.I)⁻¹ • ((spectralUnitaryGroup E t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
      (nhds (A.toFun ⟨x, hx⟩)) := by
  -- D(A) is the clamp domain, by the structure's own tie
  have hdom : x ∈ (clampedIntegralUnbounded E.pvm).domain := by
    have h := E.represents.1
    have hx' : x ∈ (A.domain : Set H) := hx
    rw [h] at hx'
    exact hx'
  have hBdd : BddAbove
      (Set.range (fun N : ℕ => ‖clampIntegral E.pvm N x‖)) :=
    (mem_clampDomain_iff E.pvm x).mp hdom
  -- the clamped integrals converge to A x
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete
    (cauchySeq_clampIntegrals E.pvm x hBdd)
  have hAeq : A.toFun ⟨x, hx⟩ = l := by
    rw [← clampedIntegralUnbounded_apply_eq_of_tendsto E.pvm x hdom hl]
    exact ext_inner_right ℂ fun y => E.represents.2 x hx hdom y
  have hclamp : Filter.Tendsto (fun N : ℕ => clampIntegral E.pvm N x)
      Filter.atTop (nhds (A.toFun ⟨x, hx⟩)) := by
    rw [hAeq]
    exact hl
  -- the second moment is finite, so both scalar limits apply
  have hint : Integrable (fun s : ℝ => s ^ 2)
      (BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) :=
    integrable_sq_of_bddAbove_clampIntegrals E.pvm x hBdd
  have hQ := stone_quotient_L2_convergence E.pvm x hint
  have hT := tendsto_integral_sq_sub_clampId E.pvm x hint
  -- integrability of dominated square-integrands (shared helper)
  have hdom_int : ∀ (g : ℝ → ℂ), Continuous g →
      (∀ s, ‖g s‖ ≤ 2 * |s|) →
      Integrable (fun s : ℝ => ‖g s‖ ^ 2)
        (BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) := by
    intro g hgc hgb
    refine (hint.const_mul 4).mono'
      ((hgc.norm.pow 2).aestronglyMeasurable) ?_
    refine Filter.Eventually.of_forall fun s => ?_
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    calc ‖g s‖ ^ 2 ≤ (2 * |s|) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) (hgb s) 2
      _ = 4 * s ^ 2 := by rw [mul_pow, sq_abs]; norm_num
  rw [Metric.tendsto_nhds]
  intro ε hε
  have hε32 : (0 : ℝ) < ε ^ 2 / 32 := by positivity
  -- choose the clamp level N
  obtain ⟨N₁, hN₁⟩ := (Metric.tendsto_atTop.mp hclamp) (ε / 2)
    (by positivity)
  obtain ⟨N₂, hN₂⟩ := (Metric.tendsto_atTop.mp hT) (ε ^ 2 / 32) hε32
  set N := max N₁ N₂ with hN_def
  have hclose : ‖clampIntegral E.pvm N x - A.toFun ⟨x, hx⟩‖ < ε / 2 := by
    have h := hN₁ N (le_max_left _ _)
    rwa [dist_eq_norm] at h
  have htail : ∫ s, ‖(s : ℂ) - clampId N s‖ ^ 2
      ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) < ε ^ 2 / 32 := by
    have h := hN₂ N (le_max_right _ _)
    rw [Real.dist_eq, sub_zero] at h
    exact lt_of_le_of_lt (le_abs_self _) h
  -- eventually in t, the quotient-vs-identity L² distance is small
  have hQ_ev : ∀ᶠ t in nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ,
      ∫ s, ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
        ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)
        < ε ^ 2 / 32 := by
    have h := (Metric.tendsto_nhds.mp hQ) (ε ^ 2 / 32) hε32
    refine h.mono fun t ht => ?_
    rw [Real.dist_eq, sub_zero] at ht
    exact lt_of_le_of_lt (le_abs_self _) ht
  filter_upwards [hQ_ev] with t hQt
  rw [dist_eq_norm]
  -- the quotient-minus-clamp vector is the calculus of q_t − clampId N
  have hvec : ((t : ℂ) * Complex.I)⁻¹ •
        ((spectralUnitaryGroup E t).toClm x - x)
        - clampIntegral E.pvm N x
      = (E.pvm.integralBoundedContinuous (stoneQuotFun t - clampId N)
          (sub_bdd (stoneQuotFun_bdd t) (clampId_bdd N))
          ((stoneQuotFun_continuous t).sub (clampId_continuous N))) x := by
    rw [stone_quotient_eq_integral E t x,
      integralBoundedContinuous_sub E.pvm (stoneQuotFun t) (clampId N)
        (stoneQuotFun_bdd t) (clampId_bdd N) (stoneQuotFun_continuous t)
        (clampId_continuous N)]
    simp [clampIntegral, ContinuousLinearMap.sub_apply]
  -- its H-norm, in L²(μ_x)
  have hnorm : ‖((t : ℂ) * Complex.I)⁻¹ •
        ((spectralUnitaryGroup E t).toClm x - x)
        - clampIntegral E.pvm N x‖ ^ 2
      = ∫ s, ‖stoneQuotFun t s - clampId N s‖ ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) := by
    rw [hvec, norm_sq_integralBoundedContinuous_eq_integral]
    simp only [Pi.sub_apply]
  -- split the L² distance through the identity symbol
  have hI1 : Integrable (fun s : ℝ => ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2)
      (BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) :=
    hdom_int (fun s => stoneQuotFun t s - (s : ℂ))
      ((stoneQuotFun_continuous t).sub Complex.continuous_ofReal)
      (fun s => by
        calc ‖stoneQuotFun t s - (s : ℂ)‖
            ≤ ‖stoneQuotFun t s‖ + ‖(s : ℂ)‖ := norm_sub_le _ _
          _ ≤ |s| + |s| := by
              refine add_le_add (stoneQuotFun_norm_le_abs t s) ?_
              rw [Complex.norm_real, Real.norm_eq_abs]
          _ = 2 * |s| := by ring)
  have hI2 : Integrable (fun s : ℝ => ‖(s : ℂ) - clampId N s‖ ^ 2)
      (BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) :=
    hdom_int (fun s => (s : ℂ) - clampId N s)
      (Complex.continuous_ofReal.sub (clampId_continuous N))
      (fun s => by
        calc ‖(s : ℂ) - clampId N s‖ ≤ |s| := norm_sub_clampId_le_abs N s
          _ ≤ 2 * |s| := by linarith [abs_nonneg s])
  have hIL : Integrable (fun s : ℝ => ‖stoneQuotFun t s - clampId N s‖ ^ 2)
      (BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) :=
    hdom_int (fun s => stoneQuotFun t s - clampId N s)
      ((stoneQuotFun_continuous t).sub (clampId_continuous N))
      (fun s => by
        calc ‖stoneQuotFun t s - clampId N s‖
            ≤ ‖stoneQuotFun t s‖ + ‖clampId N s‖ := norm_sub_le _ _
          _ ≤ |s| + |s| := add_le_add (stoneQuotFun_norm_le_abs t s)
              (norm_clampId_le_abs N s)
          _ = 2 * |s| := by ring)
  have hsplit : ∫ s, ‖stoneQuotFun t s - clampId N s‖ ^ 2
        ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)
      ≤ 2 * (∫ s, ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x))
        + 2 * (∫ s, ‖(s : ℂ) - clampId N s‖ ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)) := by
    have hpt : ∀ s : ℝ, ‖stoneQuotFun t s - clampId N s‖ ^ 2
        ≤ 2 * ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
          + 2 * ‖(s : ℂ) - clampId N s‖ ^ 2 := by
      intro s
      have h3 : ‖stoneQuotFun t s - clampId N s‖
          ≤ ‖stoneQuotFun t s - (s : ℂ)‖ + ‖(s : ℂ) - clampId N s‖ := by
        have h4 := dist_triangle (stoneQuotFun t s) ((s : ℂ))
          (clampId N s)
        simpa [dist_eq_norm] using h4
      nlinarith [norm_nonneg (stoneQuotFun t s - clampId N s),
        norm_nonneg (stoneQuotFun t s - (s : ℂ)),
        norm_nonneg ((s : ℂ) - clampId N s),
        sq_nonneg (‖stoneQuotFun t s - (s : ℂ)‖
          - ‖(s : ℂ) - clampId N s‖)]
    calc ∫ s, ‖stoneQuotFun t s - clampId N s‖ ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)
        ≤ ∫ s, (2 * ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
            + 2 * ‖(s : ℂ) - clampId N s‖ ^ 2)
            ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) :=
          integral_mono hIL ((hI1.const_mul 2).add (hI2.const_mul 2)) hpt
      _ = 2 * (∫ s, ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x))
          + 2 * (∫ s, ‖(s : ℂ) - clampId N s‖ ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)) := by
          rw [integral_add (hI1.const_mul 2) (hI2.const_mul 2),
            MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul]
  -- numeric assembly
  have hL2 : ∫ s, ‖stoneQuotFun t s - clampId N s‖ ^ 2
      ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x) < ε ^ 2 / 8 := by
    calc ∫ s, ‖stoneQuotFun t s - clampId N s‖ ^ 2
        ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)
        ≤ 2 * (∫ s, ‖stoneQuotFun t s - (s : ℂ)‖ ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x))
          + 2 * (∫ s, ‖(s : ℂ) - clampId N s‖ ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)) := hsplit
      _ < 2 * (ε ^ 2 / 32) + 2 * (ε ^ 2 / 32) := by
          have h5 : (0 : ℝ) < 2 := two_pos
          exact add_lt_add (by linarith [hQt]) (by linarith [htail])
      _ = ε ^ 2 / 8 := by ring
  have hnormlt : ‖((t : ℂ) * Complex.I)⁻¹ •
      ((spectralUnitaryGroup E t).toClm x - x)
      - clampIntegral E.pvm N x‖ < ε / 2 := by
    have h1 : ‖((t : ℂ) * Complex.I)⁻¹ •
        ((spectralUnitaryGroup E t).toClm x - x)
        - clampIntegral E.pvm N x‖ ^ 2 < (ε / 2) ^ 2 := by
      rw [hnorm]
      calc ∫ s, ‖stoneQuotFun t s - clampId N s‖ ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E.pvm.toBorelPVM x)
          < ε ^ 2 / 8 := hL2
        _ < (ε / 2) ^ 2 := by nlinarith
    exact lt_of_pow_lt_pow_left₀ 2 (by positivity) h1
  calc ‖((t : ℂ) * Complex.I)⁻¹ •
      ((spectralUnitaryGroup E t).toClm x - x) - A.toFun ⟨x, hx⟩‖
      ≤ ‖((t : ℂ) * Complex.I)⁻¹ •
          ((spectralUnitaryGroup E t).toClm x - x)
          - clampIntegral E.pvm N x‖
        + ‖clampIntegral E.pvm N x - A.toFun ⟨x, hx⟩‖ := by
        have h6 := dist_triangle
          (((t : ℂ) * Complex.I)⁻¹ •
            ((spectralUnitaryGroup E t).toClm x - x))
          (clampIntegral E.pvm N x) (A.toFun ⟨x, hx⟩)
        simpa [dist_eq_norm] using h6
    _ < ε / 2 + ε / 2 := add_lt_add hnormlt hclose
    _ = ε := by ring

end StoneQuotientConvergence

/-- The adjoint domain is contravariant under operator extension.

If B extends A (graph(A) ⊆ graph(B)), then D(B*) ⊆ D(A*). This is because
membership in D(B*) requires the inner product identity to hold for ALL
x ∈ D(B), which is a stronger condition than for all x ∈ D(A) ⊆ D(B).

This is a standard fact in unbounded operator theory. See Reed & Simon Vol. I,
the discussion after Definition VIII.1. -/
theorem adjointDomain_antitone_of_extension {S T : UnboundedOperator H}
    (hext : T.IsExtensionOf S) :
    (T.adjointDomain : Set H) ⊆ (S.adjointDomain : Set H) := by
  intro y hy
  -- hy : y ∈ T.adjointDomain, i.e., ∃ z, ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩
  obtain ⟨z, hz⟩ := hy
  -- Show y ∈ S.adjointDomain: ∃ z, ∀ x ∈ D(S), ⟨y, Sx⟩ = ⟨z, x⟩
  refine ⟨z, fun x => ?_⟩
  -- x ∈ D(S), so (↑x, S.toFun x) ∈ graph(S) ⊆ graph(T) by hext
  have hx_in_T : (↑x, S.toFun x) ∈ (T.graph : Set (H × H)) :=
    hext ⟨x, rfl⟩
  obtain ⟨⟨x', hx'⟩, hpair⟩ := hx_in_T
  -- hpair : (↑⟨x', hx'⟩, T.toFun ⟨x', hx'⟩) = (↑x, S.toFun x)
  have hx_eq : x' = (↑x : H) := congr_arg Prod.fst hpair
  have hval_eq : T.toFun ⟨x', hx'⟩ = S.toFun x := congr_arg Prod.snd hpair
  -- ⟨y, Sx⟩ = ⟨y, Tx'⟩ = ⟨z, x'⟩ = ⟨z, x⟩
  rw [← hval_eq]
  have h := hz ⟨x', hx'⟩
  -- h : ⟨y, T(x')⟩ = ⟨z, x'⟩  (where x' = ↑⟨x', hx'⟩)
  -- goal: ⟨y, T(x')⟩ = ⟨z, ↑x⟩  (where ↑x is coercion of S.domain element)
  -- Since hx_eq : x' = ↑x, subst to unify
  subst hx_eq
  exact h

-- ============================================================
-- The s209 conditional hypotheses, discharged (s797)
-- ============================================================

/-- **The Stone-quotient hypothesis of `spectralGenerator_extends_borel` /
`spectralGenerator_restriction_borel`, DISCHARGED** for any group equal to the
spectral unitary group: the exact existential-with-value shape those
consumers take as `h_stone_quot_conv`, now a theorem. The convergence is
`stone_quotient_tendsto`; the tie to `A` runs through the s771
`SpectralMeasure.represents` field, so no representation hypothesis is
needed here. -/
theorem spectral_stone_quot_conv (E : SpectralMeasure A hsa)
    (G : StronglyContUnitaryGroup H)
    (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    ∀ (x : H) (hx : x ∈ A.domain),
      ∃ (y : H), Filter.Tendsto
        (fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ •
          ((G.U t).toClm x - x))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y) ∧
        y = A.toFun ⟨x, hx⟩ := by
  intro x hx
  refine ⟨A.toFun ⟨x, hx⟩, ?_, rfl⟩
  refine (stone_quotient_tendsto E x hx).congr fun t => ?_
  rw [hG t]

#check @stone_quotient_L2_convergence
#check @stone_quotient_tendsto
#check @spectral_stone_quot_conv

-- Guards: the s797 discharge layer is sorry-free at birth.
assert_no_sorry stone_quotient_L2_convergence
assert_no_sorry stone_quotient_tendsto
assert_no_sorry spectral_stone_quot_conv

-- ============================================================
-- road-001 U4c (s904): the six sites restated over the Borel-grade tie
-- ============================================================

/-! ### Why a second copy of each theorem existed (road-001 U4c, s904; originals deleted s905)

The six measurable-grade theorems that used to sit above (`spectralGenerator_extends`,
`spectralGenerator_restriction`, `stones_theorem_forward` and their `_unconditional`
companions — deleted s905, road-001 step A) quantified over `hE : E.Represents A hsa`,
and that predicate's TYPE carried both kernel-refuted PVM axioms
(`weighted_stepFun_L2_convergence`,
`integralBounded_indicatorBdd_tendsto_axiom`): a Prop-valued definition that
mentioned `integralUnbounded` (deleted s905) injected its closure into every theorem quantifying
over it (the s901 finding). Their PROOFS consume `hE` only through `hE.1`, the
domain equality, and even that value is unused — every other ingredient
(`spectralUnitaryGroup`, `stone_quotient_tendsto`, `generator_isSymmetric`,
`adjointDomain_antitone_of_extension`) measured pure kernel in s904. So the
contamination is in the binder, and the repair is a predicate swap: the same
statements over `SpectralMeasure.RepresentsBorel` (`SpectralTheorem.lean`),
which is stated over `pvmUnbOperator` and is pure kernel.

The originals were deleted at s905 (road-001 step A): they were terminal results
with no code consumers by design (s902), so their deletion broke nothing outside
the contaminated bloc. Each `_borel` twin carries `assert_not_axiom` pins against BOTH refuted
axioms (the s800 refute-in-hypothesis-form discipline — a migration without
the pin is a claim, not a landing) and `assert_pure_kernel`. -/

/-- `spectralGenerator_extends` (deleted s905, road-001 step A), restated over the
Borel-grade tie `SpectralMeasure.RepresentsBorel` (road-001 U4c, s904). Same conclusion,
same non-`hE` hypotheses; the proof is the original one with the domain step
read off `hE.1` at the Borel grade. As in the original (s749 honesty note),
`hE` supplies only that domain step and `hG` is not consumed. -/
theorem spectralGenerator_extends_borel (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H)
    (hG : ∀ t, G.U t = spectralUnitaryGroup E t)
    (h_stone_quot_conv : ∀ (x : H) (hx : x ∈ A.domain),
      ∃ (y : H), Filter.Tendsto
        (fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ •
          ((G.U t).toClm x - x))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y) ∧
        y = A.toFun ⟨x, hx⟩) :
    G.generator.IsExtensionOf A := by
  intro p hp
  obtain ⟨⟨x, hx⟩, hpx⟩ := hp
  rw [← hpx]
  -- Step 1: x ∈ D(∫ λ dE) at the Borel grade (from RepresentsBorel: D(A) = D(∫ λ dE))
  have _hxE : x ∈ (E.pvm.pvmUnbOperator idℂ idℂ_measurable).domain := by
    have h := hE.1
    change x ∈ (E.pvm.pvmUnbOperator idℂ idℂ_measurable).domain
    rw [show (x ∈ (E.pvm.pvmUnbOperator idℂ idℂ_measurable).domain) ↔
      (x ∈ (↑(E.pvm.pvmUnbOperator idℂ idℂ_measurable).domain : Set H)) from Iff.rfl]
    rw [← h]
    exact hx
  -- Step 2: the quotient-convergence hypothesis
  obtain ⟨y, hy_conv, hy_eq⟩ := h_stone_quot_conv x hx
  -- Step 3: x ∈ D(generator) and generator(x) = y = Ax
  have hx_gen : x ∈ G.generator.domain := ⟨y, hy_conv⟩
  have hgen_spec : Filter.Tendsto
      (fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ •
        ((G.U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds hx_gen.choose) :=
    hx_gen.choose_spec
  have h_unique : hx_gen.choose = y :=
    tendsto_nhds_unique hgen_spec hy_conv
  have h_gen_val : G.generator.toFun ⟨x, hx_gen⟩ = A.toFun ⟨x, hx⟩ := by
    change hx_gen.choose = A.toFun ⟨x, hx⟩
    rw [h_unique, hy_eq]
  exact ⟨⟨x, hx_gen⟩, Prod.ext rfl h_gen_val⟩

/-- `spectralGenerator_extends_unconditional` (deleted s905, road-001 step A) over
the Borel-grade tie (road-001 U4c, s904): the generator of the spectral unitary group extends `A`,
outright, with the quotient hypothesis discharged by
`spectral_stone_quot_conv`. -/
theorem spectralGenerator_extends_borel_unconditional (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa) (G : StronglyContUnitaryGroup H)
    (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G.generator.IsExtensionOf A :=
  spectralGenerator_extends_borel E hE G hG (spectral_stone_quot_conv E G hG)

/-- `spectralGenerator_restriction` (deleted s905, road-001 step A), restated over
the Borel-grade tie (road-001 U4c, s904). Same strategy: generator ⊆ generator* ⊆ A* = A, via
`generator_isSymmetric`, `adjointDomain_antitone_of_extension` and
self-adjointness of `A`; `hE` enters only through
`spectralGenerator_extends_borel`. -/
theorem spectralGenerator_restriction_borel (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H)
    (hG : ∀ t, G.U t = spectralUnitaryGroup E t)
    (h_stone_quot_conv : ∀ (x : H) (hx : x ∈ A.domain),
      ∃ (y : H), Filter.Tendsto
        (fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ •
          ((G.U t).toClm x - x))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y) ∧
        y = A.toFun ⟨x, hx⟩) :
    A.IsExtensionOf G.generator := by
  have hA_sub_gen : G.generator.IsExtensionOf A :=
    spectralGenerator_extends_borel E hE G hG h_stone_quot_conv
  have hgen_sym : G.generator.IsSymmetric := StronglyContUnitaryGroup.generator_isSymmetric G
  intro p hp
  obtain ⟨⟨x, hx_gen⟩, hpx⟩ := hp
  rw [← hpx]
  have hx_in_gen_adj : (x : H) ∈ G.generator.adjointDomain := by
    refine ⟨G.generator.toFun ⟨x, hx_gen⟩, fun u => ?_⟩
    exact (hgen_sym ⟨x, hx_gen⟩ u).symm
  have hx_in_A_adj : (x : H) ∈ A.adjointDomain :=
    adjointDomain_antitone_of_extension hA_sub_gen hx_in_gen_adj
  have hx_in_A : x ∈ A.domain := by
    change x ∈ (A.domain : Set H)
    rw [hsa.1]; exact hx_in_A_adj
  have hval_eq : A.toFun ⟨x, hx_in_A⟩ = G.generator.toFun ⟨x, hx_gen⟩ := by
    have hsa_val := hsa.2 ⟨x, hx_in_A⟩ hx_in_A_adj
    rw [← hsa_val]
    have h_choose_spec := (⟨x, hx_in_A_adj⟩ : A.adjointDomain).property.choose_spec
    symm
    apply A.domain_dense.eq_of_inner_left ℂ
    intro v hv
    have h1 := h_choose_spec ⟨v, hv⟩
    have hv_gen : v ∈ G.generator.domain := by
      have hmem : (v, A.toFun ⟨v, hv⟩) ∈ (G.generator.graph : Set (H × H)) :=
        hA_sub_gen ⟨⟨v, hv⟩, rfl⟩
      obtain ⟨⟨v', hv'⟩, hpair⟩ := hmem
      have hveq : v' = v := congr_arg Prod.fst hpair
      rw [← hveq]; exact hv'
    have hgen_v_eq : G.generator.toFun ⟨v, hv_gen⟩ = A.toFun ⟨v, hv⟩ := by
      have hmem : (v, A.toFun ⟨v, hv⟩) ∈ (G.generator.graph : Set (H × H)) :=
        hA_sub_gen ⟨⟨v, hv⟩, rfl⟩
      obtain ⟨⟨v', hv'⟩, hpair⟩ := hmem
      have hveq : v' = v := congr_arg Prod.fst hpair
      have hval : G.generator.toFun ⟨v', hv'⟩ = A.toFun ⟨v, hv⟩ :=
        congr_arg Prod.snd hpair
      subst hveq
      exact hval
    have h2 : @inner ℂ H _ (G.generator.toFun ⟨x, hx_gen⟩) (v : H) =
        @inner ℂ H _ (x : H) (A.toFun ⟨v, hv⟩) := by
      rw [← hgen_v_eq]
      exact hgen_sym ⟨x, hx_gen⟩ ⟨v, hv_gen⟩
    exact h2.trans h1
  exact ⟨⟨x, hx_in_A⟩, Prod.ext rfl hval_eq⟩

/-- `spectralGenerator_restriction_unconditional` (deleted s905, road-001 step A)
over the Borel-grade tie (road-001 U4c, s904). With `spectralGenerator_extends_borel_unconditional`
this gives `A = generator(U)` for the spectral group, both inclusions
genuine and both axiom-free. -/
theorem spectralGenerator_restriction_borel_unconditional
    (E : SpectralMeasure A hsa) (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H)
    (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    A.IsExtensionOf G.generator :=
  spectralGenerator_restriction_borel E hE G hG (spectral_stone_quot_conv E G hG)

/-- **Stone's theorem (forward direction), over the Borel-grade tie**
(road-001 U4c, s904): the statement of `stones_theorem_forward` (deleted s905,
road-001 step A) with `hE : E.RepresentsBorel A hsa` in place of
`hE : E.Represents A hsa`. The
group is the same `spectralUnitaryGroup E` (pure kernel); only the binder
changed. -/
theorem stones_theorem_forward_borel (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint)
    (E : SpectralMeasure A hsa) (hE : E.RepresentsBorel A hsa)
    (h_stone_quot_conv : ∀ (G : StronglyContUnitaryGroup H),
      (∀ t, G.U t = spectralUnitaryGroup E t) →
      ∀ (x : H) (hx : x ∈ A.domain),
        ∃ (y : H), Filter.Tendsto
          (fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ •
            ((G.U t).toClm x - x))
          (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y) ∧
          y = A.toFun ⟨x, hx⟩) :
    ∃ (G : StronglyContUnitaryGroup H),
      G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator := by
  set G : StronglyContUnitaryGroup H := {
    U := spectralUnitaryGroup E
    map_zero := spectralUnitaryGroup_map_zero E
    map_add := spectralUnitaryGroup_map_add E
    strong_continuity := spectralUnitaryGroup_strong_continuity E
  }
  have hG : ∀ t, G.U t = spectralUnitaryGroup E t := fun _ => rfl
  exact ⟨G,
    spectralGenerator_extends_borel E hE G hG (h_stone_quot_conv G hG),
    spectralGenerator_restriction_borel E hE G hG (h_stone_quot_conv G hG)⟩

/-- **Stone's theorem, forward direction, Borel-grade and unconditional**
(road-001 U4c, s904): every self-adjoint operator with a Borel-grade-represented
spectral measure generates a strongly continuous unitary group whose generator
is exactly `A`. This is `stones_theorem_forward_unconditional` (deleted s905,
road-001 step A) with the contaminated binder replaced; its axiom closure is the kernel set. -/
theorem stones_theorem_forward_borel_unconditional (A : UnboundedOperator H)
    (hsa : A.IsSelfAdjoint) (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa) :
    ∃ (G : StronglyContUnitaryGroup H),
      G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator :=
  stones_theorem_forward_borel A hsa E hE fun G hG =>
    spectral_stone_quot_conv E G hG

#check @spectralGenerator_extends_borel
#check @spectralGenerator_restriction_borel
#check @stones_theorem_forward_borel
#check @stones_theorem_forward_borel_unconditional

-- Guards: the s904 Borel-grade layer is sorry-free at birth.
assert_no_sorry spectralGenerator_extends_borel
assert_no_sorry spectralGenerator_extends_borel_unconditional
assert_no_sorry spectralGenerator_restriction_borel
assert_no_sorry spectralGenerator_restriction_borel_unconditional
assert_no_sorry stones_theorem_forward_borel
assert_no_sorry stones_theorem_forward_borel_unconditional

-- Pins against the FIRST refuted axiom (public: ident form).

-- Pins against the SECOND refuted axiom (private in PVMIntegration: string form).
-- The positive control that sat here (`spectralGenerator_extends`) was deleted
-- with its subject at s905 (road-001 step A); the surviving positive controls
-- for this string live in `SpectralGeneralCaseAudit.lean` and
-- `PVMIntegrationAxiomAudit.lean` (`assert_uses_axiom_matching … uses`).
assert_not_axiom_matching spectralGenerator_extends_borel uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching spectralGenerator_extends_borel_unconditional uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching spectralGenerator_restriction_borel uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching spectralGenerator_restriction_borel_unconditional uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching stones_theorem_forward_borel uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching stones_theorem_forward_borel_unconditional uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The whole layer is pure kernel (propext, Classical.choice, Quot.sound only).
assert_pure_kernel PhysProof.spectralGenerator_extends_borel
assert_pure_kernel PhysProof.spectralGenerator_extends_borel_unconditional
assert_pure_kernel PhysProof.spectralGenerator_restriction_borel
assert_pure_kernel PhysProof.spectralGenerator_restriction_borel_unconditional
assert_pure_kernel PhysProof.stones_theorem_forward_borel
assert_pure_kernel PhysProof.stones_theorem_forward_borel_unconditional

/-- **Range(A + iI) = H for the generator of a unitary group.**

For any z ∈ H, the vector w = -i ∫₀^∞ e^{-s} U(s)z ds lies in D(A)
and satisfies (A - (-i))w = z, i.e., (A + i)w = z.

The construction uses the Bochner integral of the exponentially decaying
orbit t ↦ e^{-t} U(t)z. The key calculations:
- Integrability: ‖e^{-t} U(t)z‖ = e^{-t}‖z‖ (unitarity), so integrable on (0,∞)
- Domain membership: U(h)w - w = e^h ∫_h^∞ e^{-s}U(s)z ds - ∫_0^∞ = (e^h-1)∫_h^∞ - ∫_0^h
  The difference quotient (U(h)w - w)/(ih) converges by FTC
- Value: Aw = iw - z, so (A + i)w = z

Reference: Reed & Simon Vol. I, Thm VIII.8 (reverse direction). -/
theorem StronglyContUnitaryGroup.generator_shiftByScalarI_surjective
    (G : StronglyContUnitaryGroup H) :
    Function.Surjective ((G.generator).shiftByScalar (-Complex.I)) := by
  -- For each z, construct w₀ via interval integral limit, show (-I)•w₀ is preimage.
  -- Reference: Reed & Simon Vol. I, Thm VIII.8 (reverse direction).
  intro z
  -- === SETUP ===
  set f : ℝ → H := fun s => Real.exp (-s) • (G.U s).toClm z with hf_def
  set F : ℝ → H := fun T => ∫ s in (0 : ℝ)..T, f s with hF_def
  have hf_cont : Continuous f :=
    (Real.continuous_exp.comp (continuous_neg.comp continuous_id)).smul (G.strong_continuity z)
  have hf_ii : ∀ a b, IntervalIntegrable f volume a b :=
    fun a b => hf_cont.intervalIntegrable a b
  have hf0 : f 0 = z := by simp [hf_def, G.map_zero, UnitaryOp.one]
  have hF0 : F 0 = 0 := by simp [hF_def, intervalIntegral.integral_same]
  have hF_deriv : ∀ T : ℝ, HasDerivAt F (f T) T :=
    fun T => intervalIntegral.integral_hasDerivAt_right (hf_ii 0 T)
      hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter hf_cont.continuousAt
  -- === STEP 1: U(t)(F(T)) = e^t(F(t+T) - F(t)) ===
  -- Proved via: CLM commutes with integral, group law, substitution, exponential factoring
  -- Integral identity: ∫_a^b f = F(b) - F(a)
  have hintegral_eq : ∀ a b : ℝ, ∫ u in a..b, f u = F b - F a := by
    intro a b
    have hsplit := intervalIntegral.integral_add_adjacent_intervals (hf_ii 0 a) (hf_ii a b)
    have hFa : (∫ u in (0 : ℝ)..a, f u) = F a := rfl
    rw [hFa] at hsplit
    -- hsplit : F a + ∫_a^b f = F b. Need: ∫_a^b f = F b - F a
    have := congr_arg (· - F a) hsplit
    simp only [add_sub_cancel_left] at this
    exact this
  have hUF : ∀ T t : ℝ, (G.U t).toClm (F T) =
      Real.exp t • (F (t + T) - F t) := by
    intro T t
    -- CLM commutes with interval integral
    rw [hF_def,
      ← ContinuousLinearMap.intervalIntegral_comp_comm (G.U t).toClm (hf_ii 0 T)]
    -- Group law: U(t)(f(s)) = e^{-s} U(t+s) z
    have h_group : ∀ s : ℝ, (G.U t).toClm (f s) =
        Real.exp (-s) • (G.U (t + s)).toClm z := by
      intro s
      show (G.U t).toClm (Real.exp (-s) • (G.U s).toClm z) =
          Real.exp (-s) • (G.U (t + s)).toClm z
      -- U(t) is ℂ-linear, and ℝ-scalar embeds into ℂ-scalar
      rw [show (Real.exp (-s) : ℝ) • (G.U s).toClm z =
          ((Real.exp (-s) : ℝ) : ℂ) • (G.U s).toClm z from
        (Complex.coe_smul (Real.exp (-s)) _).symm,
        ContinuousLinearMap.map_smul, Complex.coe_smul]
      congr 1
      change (G.U t).toClm ((G.U s).toClm z) = (G.U (t + s)).toClm z
      rw [← ContinuousLinearMap.comp_apply, ← G.map_add t s]
    -- Combined: CLM + group law + substitution + exponential factoring
    have h_int : ∫ s in (0 : ℝ)..T, (G.U t).toClm (f s) =
        Real.exp t • (F (t + T) - F t) := by
      simp_rw [h_group]
      -- ∫₀ᵀ e^{-s} U(t+s) z ds. Substitution u = t+s.
      -- integral_comp_add_left: ∫_a^b g(c+x) dx = ∫_{c+a}^{c+b} g(x) dx
      have hsub : ∫ s in (0 : ℝ)..T, Real.exp (-s) • (G.U (t + s)).toClm z =
          ∫ u in t..t + T, Real.exp (-(u - t)) • (G.U u).toClm z := by
        set g : ℝ → H := fun u => Real.exp (-(u - t)) • (G.U u).toClm z
        -- integral_comp_add_left: ∫_a^b g(c+x) dx = ∫_{c+a}^{c+b} g(x) dx
        have h : ∫ s in (0 : ℝ)..T, g (t + s) = ∫ u in (t + 0)..t + T, g u :=
          intervalIntegral.integral_comp_add_left g t
        simp only [add_zero] at h
        rw [← h]
        apply intervalIntegral.integral_congr; intro s _
        show Real.exp (-s) • (G.U (t + s)).toClm z = g (t + s)
        simp only [g]; congr 1; congr 1; ring
      rw [hsub]
      -- Factor: e^{-(u-t)} = e^t · e^{-u}, so integral = e^t · ∫ f
      have hfactor : ∫ u in t..t + T, Real.exp (-(u - t)) • (G.U u).toClm z =
          Real.exp t • ∫ u in t..t + T, f u := by
        rw [← intervalIntegral.integral_smul (Real.exp t) f]
        apply intervalIntegral.integral_congr; intro u _
        simp only [hf_def]; rw [smul_smul, ← Real.exp_add]; congr 1; ring
      rw [hfactor, hintegral_eq t (t + T)]
    exact h_int
  -- === STEP 2: F(T) → w₀ as T → ∞ ===
  have hF_lim : ∃ w₀ : H, Filter.Tendsto F Filter.atTop (nhds w₀) := by
    -- Strategy: show f is IntegrableOn (Ioi 0), then apply
    -- intervalIntegral_tendsto_integral_Ioi to get F(T) → ∫_{Ioi 0} f.
    -- The norm bound ‖f(s)‖ = e^{-s}‖z‖ (by unitarity of U(s)) gives integrability
    -- since e^{-s} is integrable on (0,∞).
    have hf_norm : ∀ s : ℝ, ‖f s‖ = Real.exp (-s) * ‖z‖ := by
      intro s
      simp only [hf_def, norm_smul, Real.norm_of_nonneg (Real.exp_pos _).le]
      rw [(G.U s).norm_apply z]
    -- Integrability of f on (0, ∞) via norm bound
    have hf_integrableOn : MeasureTheory.IntegrableOn f (Set.Ioi 0) := by
      apply MeasureTheory.Integrable.mono'
        ((exp_neg_integrableOn_Ioi 0 one_pos).mul_const ‖z‖)
        hf_cont.aestronglyMeasurable.restrict
      filter_upwards with s
      rw [hf_norm]
      simp only [neg_mul, one_mul, le_refl]
    exact ⟨∫ x in Set.Ioi 0, f x, MeasureTheory.intervalIntegral_tendsto_integral_Ioi
      0 hf_integrableOn Filter.tendsto_id⟩
  obtain ⟨w₀, hw₀⟩ := hF_lim
  -- === STEP 3: Domain membership and generator value ===
  -- U(t)w₀ = e^t w₀ - e^t F(t) (take T→∞ in hUF)
  have hU_w0 : ∀ t : ℝ, (G.U t).toClm w₀ =
      Real.exp t • w₀ - Real.exp t • F t := by
    intro t
    have hU_lim : Filter.Tendsto (fun T => (G.U t).toClm (F T))
        Filter.atTop (nhds ((G.U t).toClm w₀)) :=
      ((G.U t).toClm.continuous.tendsto w₀).comp hw₀
    have hU_eq : ∀ T : ℝ, (G.U t).toClm (F T) =
        Real.exp t • F (t + T) - Real.exp t • F t := by
      intro T; rw [hUF T t, smul_sub]
    have hFshift : Filter.Tendsto (fun T => F (t + T)) Filter.atTop (nhds w₀) :=
      hw₀.comp (Filter.tendsto_atTop_add_const_left Filter.atTop t Filter.tendsto_id)
    have hlim2 : Filter.Tendsto (fun T => Real.exp t • F (t + T) - Real.exp t • F t)
        Filter.atTop (nhds (Real.exp t • w₀ - Real.exp t • F t)) :=
      (hFshift.const_smul (Real.exp t)).sub tendsto_const_nhds
    exact tendsto_nhds_unique (hU_lim.congr'
      (Filter.eventually_atTop.mpr ⟨0, fun T _ => hU_eq T⟩)) hlim2
  -- t⁻¹(U(t)w₀ - w₀) = ((e^t-1)/t)w₀ - (e^t/t)F(t)
  have hquot : ∀ t : ℝ, t ≠ 0 →
      (t⁻¹ : ℝ) • ((G.U t).toClm w₀ - w₀) =
      ((Real.exp t - 1) / t) • w₀ - (Real.exp t / t) • F t := by
    intro t ht
    rw [hU_w0 t]
    -- Goal: t⁻¹ • (exp t • w₀ - exp t • F t - w₀) = ((exp t-1)/t) • w₀ - (exp t/t) • F t
    -- Rewrite LHS: t⁻¹ • (exp t • w₀ - exp t • F t - w₀)
    -- = t⁻¹ • ((exp t - 1) • w₀ - exp t • F t)  [since exp t • w₀ - w₀ = (exp t - 1) • w₀]
    -- = (exp t - 1) * t⁻¹ • w₀ - exp t * t⁻¹ • F t
    -- = ((exp t - 1)/t) • w₀ - (exp t/t) • F t
    have h1 : Real.exp t • w₀ - Real.exp t • F t - w₀ =
        (Real.exp t - 1) • w₀ - Real.exp t • F t := by
      rw [sub_smul, one_smul]; abel
    rw [h1, smul_sub, smul_smul, smul_smul]
    simp only [div_eq_mul_inv, mul_comm]
  -- FTC at 0: t⁻¹ F(t) → f(0) = z
  have hinvF : Filter.Tendsto (fun t : ℝ => (t⁻¹ : ℝ) • F t)
      (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds z) := by
    have hslope : Filter.Tendsto (slope F 0)
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds z) := by
      rw [← hf0]; exact hasDerivAt_iff_tendsto_slope.mp (hF_deriv 0)
    exact hslope.congr (fun t => by simp [slope, hF0])
  -- (e^t-1)/t → 1
  have hexp_deriv : Filter.Tendsto (fun t : ℝ => (Real.exp t - 1) / t)
      (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds 1) := by
    have h := hasDerivAt_iff_tendsto_slope.mp (Real.hasDerivAt_exp 0)
    simp only [Real.exp_zero] at h
    exact h.congr (fun t => by
      simp [slope, vsub_eq_sub, Real.exp_zero, div_eq_mul_inv, mul_comm])
  -- e^t → 1
  have hexp1 : Filter.Tendsto (fun t : ℝ => Real.exp t)
      (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds 1) := by
    have : Filter.Tendsto Real.exp (nhds 0) (nhds (Real.exp 0)) :=
      Real.continuous_exp.tendsto 0
    rw [Real.exp_zero] at this
    exact this.mono_left nhdsWithin_le_nhds
  -- (e^t/t)F(t) = e^t · (t⁻¹ F(t)) → z
  have hexpF : Filter.Tendsto (fun t : ℝ => (Real.exp t / t) • F t)
      (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds z) := by
    have h1 := hexp1.smul hinvF
    rw [one_smul] at h1
    refine h1.congr (fun t => ?_)
    show Real.exp t • (t⁻¹ • F t) = (Real.exp t / t) • F t
    rw [smul_smul, div_eq_mul_inv]
  -- Combined: t⁻¹(U(t)w₀ - w₀) → w₀ - z
  have hlim_real : Filter.Tendsto
      (fun t : ℝ => (t⁻¹ : ℝ) • ((G.U t).toClm w₀ - w₀))
      (nhdsWithin 0 {(0 : ℝ)}ᶜ) (nhds (w₀ - z)) := by
    have := ((hexp_deriv.smul (tendsto_const_nhds (x := w₀))).sub hexpF).congr'
      (Filter.Eventually.of_forall fun t => by
        show ((Real.exp t - 1) / t) • w₀ - (Real.exp t / t) • F t =
            (t⁻¹ : ℝ) • ((G.U t).toClm w₀ - w₀)
        by_cases ht : t = 0
        · simp [ht, hF0, hU_w0]
        · exact (hquot t ht).symm)
    rwa [show (1 : ℝ) • w₀ = w₀ from one_smul _ _] at this
  -- Factor: ((ti)⁻¹) • v = (-I) • (t⁻¹ • v)
  have hfactor : ∀ t : ℝ,
      ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm w₀ - w₀) =
      (-Complex.I) • ((t⁻¹ : ℝ) • ((G.U t).toClm w₀ - w₀)) := by
    intro t
    rw [mul_inv_rev, Complex.inv_I, mul_smul]
    congr 1
    rw [show (↑t : ℂ)⁻¹ = ↑(t⁻¹ : ℝ) from (Complex.ofReal_inv t).symm]
    exact Complex.coe_smul t⁻¹ _
  -- w₀ ∈ D(G) with generator value (-I)(w₀ - z)
  have hw0_domain : w₀ ∈ G.generator.domain :=
    ⟨(-Complex.I) • (w₀ - z), by simp_rw [hfactor]; exact hlim_real.const_smul (-Complex.I)⟩
  have hgen_val : G.generator.toFun ⟨w₀, hw0_domain⟩ = (-Complex.I) • (w₀ - z) :=
    tendsto_nhds_unique hw0_domain.choose_spec
      (by simp_rw [hfactor]; exact hlim_real.const_smul (-Complex.I))
  -- === STEP 4: w = (-I)•w₀ is the preimage of z ===
  have hw_domain : (-Complex.I) • w₀ ∈ G.generator.domain :=
    G.generator.domain.smul_mem (-Complex.I) hw0_domain
  refine ⟨⟨(-Complex.I) • w₀, hw_domain⟩, ?_⟩
  -- Goal: shiftByScalar (-I) ⟨(-I)w₀, _⟩ = z
  -- shiftByScalar z x = T.toFun x - z • ↑x
  -- = (-I)G(w₀) - (-I)((-I)w₀) = (-I)(-I)(w₀-z) - (-I)²w₀ = -(w₀-z)+w₀ = z
  have hval : G.generator.toFun ⟨(-Complex.I) • w₀, hw_domain⟩ =
      (-Complex.I) • G.generator.toFun ⟨w₀, hw0_domain⟩ :=
    G.generator.toFun.map_smul (-Complex.I) ⟨w₀, hw0_domain⟩
  -- The goal is: toFun ⟨-I•w₀, _⟩ - (-I) • (-I•w₀) = z
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk,
    Submodule.coe_mk]
  rw [hval, hgen_val]
  -- Need: (-I)((-I)(w₀-z)) - (-I)((-I)w₀) = z
  -- = (-I)²(w₀-z) - (-I)²w₀ = (since (-I)² = I² = -1)
  -- = -1(w₀-z) - (-1)w₀ = -(w₀-z)+w₀ = z
  simp only [smul_sub, smul_smul]
  -- Now have products of (-I)*(-I) = I*I and (-I)*(-I) = I*I
  have hII : (-Complex.I) * (-Complex.I) = -1 := by
    simp [neg_mul, mul_neg, Complex.I_mul_I]
  rw [hII]
  simp only [neg_one_smul, neg_sub, neg_neg]
  abel

/-- **Range(A - iI) = H for the generator of a unitary group.**

Symmetric to `generator_shiftByScalarI_surjective`: for any z ∈ H,
w = i ∫₀^∞ e^{-s} U(-s)z ds lies in D(A) and satisfies (A - i)w = z.

Reference: Reed & Simon Vol. I, Thm VIII.8 (reverse direction). -/
theorem StronglyContUnitaryGroup.generator_shiftByScalarNegI_surjective
    (G : StronglyContUnitaryGroup H) :
    Function.Surjective ((G.generator).shiftByScalar Complex.I) := by
  -- Use the symmetric proof: apply generator_shiftByScalarI_surjective to the
  -- time-reversed group G'(t) = G(-t), whose generator is -G.generator.
  -- Then Range(-G+iI)=H implies Range(G-iI)=H.
  -- We construct the time-reversed group and relate generators.
  set G' : StronglyContUnitaryGroup H := {
    U := fun t => G.U (-t)
    map_zero := by rw [neg_zero]; exact G.map_zero
    map_add := by
      intro s t
      rw [show -(s + t) = (-s) + (-t) from neg_add s t, G.map_add]
    strong_continuity := by
      intro x; exact (G.strong_continuity x).comp continuous_neg
  }
  -- Step 1: G'.gen.shiftByScalar(-I) is surjective
  have hG'_surj := G'.generator_shiftByScalarI_surjective
  -- Step 2: Negation maps the punctured neighborhood of 0 to itself
  -- Neg.neg : ℝ → ℝ is continuous at 0, Neg.neg 0 = 0, and it maps {0}ᶜ into {0}ᶜ.
  have hneg_tendsto : Filter.Tendsto (Neg.neg : ℝ → ℝ)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) := by
    refine tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within _ ?_ ?_
    · have h := (continuous_neg.tendsto (0 : ℝ)).mono_left
          (nhdsWithin_le_nhds (α := ℝ) (a := 0) (s := {0}ᶜ))
      simp only [neg_zero] at h
      exact h
    · exact eventually_nhdsWithin_of_forall fun t ht => by
        simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at ht ⊢
        exact neg_ne_zero.mpr ht
  -- Step 3: Domain transfer: D(G'.gen) → D(G.gen) with value negation
  have hdom_transfer : ∀ (w : G'.generator.domain),
      ∃ (hw_G : (↑w : H) ∈ G.generator.domain),
      G.generator.toFun ⟨↑w, hw_G⟩ = -G'.generator.toFun w := by
    intro ⟨w, hw⟩
    obtain ⟨y', hy'⟩ := hw
    have hy'_eq : G'.generator.toFun ⟨w, ⟨y', hy'⟩⟩ = y' :=
      tendsto_nhds_unique (⟨y', hy'⟩ : w ∈ G'.generator.domain).choose_spec hy'
    -- Key pointwise identity: G quotient at s = -(G' quotient at (-s))
    -- because (sI)⁻¹ = -((-s)I)⁻¹ and G.U s = G'.U (-s)
    set Q := fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm w - w)
    set Q' := fun (t : ℝ) => ((↑t : ℂ) * Complex.I)⁻¹ • ((G'.U t).toClm w - w)
    -- G'.U (-s) = G.U s by definition of G'
    have hGG' : ∀ s : ℝ, (G'.U (-s)).toClm w = (G.U s).toClm w := by
      intro s; show (G.U (- -s)).toClm w = (G.U s).toClm w; rw [neg_neg]
    have hpointwise : ∀ s : ℝ, Q s = -(Q' (-s)) := by
      intro s
      show ((↑s : ℂ) * Complex.I)⁻¹ • ((G.U s).toClm w - w) =
        -(((↑(-s) : ℂ) * Complex.I)⁻¹ • ((G'.U (-s)).toClm w - w))
      rw [hGG' s]
      -- Now: ((sI)⁻¹) • v = -((-sI)⁻¹ • v)  where v = (G.U s).toClm w - w
      -- Chain: ↑(-s) = -(↑s), then -(↑s)*I = -(↑s*I), then (-(↑s*I))⁻¹ = -((↑s*I)⁻¹),
      -- then (-c)•v = -(c•v), so RHS = -(-(c•v)) = c•v = LHS.
      rw [show (↑(-s) : ℂ) = -(↑s : ℂ) from Complex.ofReal_neg s]
      rw [show -(↑s : ℂ) * Complex.I = -((↑s : ℂ) * Complex.I) from neg_mul _ _]
      rw [show (-(((↑s : ℂ) * Complex.I)))⁻¹ = -(((↑s : ℂ) * Complex.I)⁻¹) from neg_inv.symm]
      rw [show (-(((↑s : ℂ) * Complex.I)⁻¹)) • ((G.U s).toClm w - w) =
          -(((↑s : ℂ) * Complex.I)⁻¹ • ((G.U s).toClm w - w)) from neg_smul _ _]
      rw [neg_neg]
    -- G' quotient at (-s) → y' (composing G' quotient with s ↦ -s)
    have h1 : Filter.Tendsto (Q' ∘ Neg.neg)
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds y') :=
      hy'.comp hneg_tendsto
    -- So -(G' quotient at (-s)) → -y'
    have h2 : Filter.Tendsto (fun s => -(Q' (-s)))
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (-y')) :=
      (continuous_neg.tendsto y').comp h1
    -- By the pointwise identity, the G quotient converges to -y'
    have hG_conv : Filter.Tendsto Q
        (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (-y')) :=
      h2.congr (fun s => (hpointwise s).symm)
    refine ⟨⟨-y', hG_conv⟩, ?_⟩
    have hG_dom : w ∈ G.generator.domain := ⟨-y', hG_conv⟩
    exact (tendsto_nhds_unique hG_dom.choose_spec hG_conv).trans (by rw [hy'_eq])
  -- Step 4: Transfer surjectivity
  intro z
  obtain ⟨⟨w, hw'⟩, hpre⟩ := hG'_surj (-z)
  obtain ⟨hw_G, hval_neg⟩ := hdom_transfer ⟨w, hw'⟩
  refine ⟨⟨w, hw_G⟩, ?_⟩
  simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hpre ⊢
  rw [hval_neg]
  -- hpre : G'.gen(w) - (-I) • w = -z
  -- Goal: -G'.gen(w) - I • w = z
  -- Negate both sides of hpre and rearrange
  have h1 : -(G'.generator.toFun ⟨w, hw'⟩ - (-Complex.I) • w) = -(-z) := congr_arg Neg.neg hpre
  simp only [neg_sub, neg_neg, neg_smul] at h1
  -- h1 should be: (-Complex.I) • w + -(G'.gen(w)) = z ... or similar
  -- Let's try: -(a - b) = b - a, so -(-I•w) - (-G'.gen(w)) = z, i.e. I•w - G'.gen(w)
  -- Actually, let me just use abel after establishing the right form
  -- From hpre: G'.gen(w) = (-I) • w + (-z), so -G'.gen(w) = -(-I)•w + z = I•w + z
  -- Then -G'.gen(w) - I•w = z. QED.
  -- More directly:
  have h2 : G'.generator.toFun ⟨w, hw'⟩ = (-Complex.I) • w + (-z) := by
    have := sub_eq_iff_eq_add.mp hpre; rw [add_comm] at this; exact this
  rw [h2]
  simp only [neg_add, neg_neg, neg_smul]
  abel

/-- **Stone's Theorem (Reverse Direction).**

Every strongly continuous one-parameter unitary group has a self-adjoint
generator. The proof structure follows Reed & Simon Vol I, Theorem VIII.8:

1. The generator A is symmetric (proved in `generator_isSymmetric`).
2. For symmetric A, self-adjointness is equivalent to showing that
   Range(A + iI) = H and Range(A - iI) = H.
3. The preimage of z under (A ∓ iI) is constructed as ∓i ∫₀^∞ e^{∓t} U(t)z dt,
   using the Bochner integral against the decaying exponential.

The algebraic core: given Ran(A±i) = H and symmetry, for z ∈ D(A*) we find
x₀ ∈ D(A) with (A+i)x₀ = A*z + iz, then show z - x₀ ⊥ Ran(A-i) = H,
forcing z = x₀ ∈ D(A). -/
theorem stones_theorem_reverse (G : StronglyContUnitaryGroup H) :
    (StronglyContUnitaryGroup.generator G).IsSelfAdjoint := by
  set A := G.generator
  -- Self-adjointness = domain equality + value agreement
  constructor
  · -- Part 1: Domain equality (A.domain : Set H) = (A.adjointDomain : Set H)
    ext z
    constructor
    · -- D(A) ⊆ D(A*): follows from symmetry
      intro hz
      -- z ∈ D(A), so Az exists. For any x ∈ D(A), ⟨z, Ax⟩ = ⟨Az, x⟩ by symmetry
      refine ⟨A.toFun ⟨z, hz⟩, fun x => ?_⟩
      exact (G.generator_isSymmetric ⟨z, hz⟩ x).symm
    · -- D(A*) ⊆ D(A): requires Range(A ± i) = H (Reed & Simon VIII.3)
      intro hz
      -- hz : z ∈ A.adjointDomain, i.e., ∃ z*, ∀ x ∈ D(A), ⟨z, Ax⟩ = ⟨z*, x⟩
      -- Extract the adjoint witness z* = A*z
      obtain ⟨z_star, hz_star⟩ := hz
      -- Step 1: Surjectivity of (A + iI) on D(A) → H
      -- (Bochner integral construction: y = -i ∫₀^∞ e^{-s} U(s)x ds ∈ D(A), (A+i)y = x)
      have hplus_surj : Function.Surjective (A.shiftByScalar (-Complex.I)) :=
        G.generator_shiftByScalarI_surjective
      -- Step 2: Surjectivity of (A - iI) on D(A) → H
      have hminus_surj : Function.Surjective (A.shiftByScalar Complex.I) :=
        G.generator_shiftByScalarNegI_surjective
      -- Step 3: Since Ran(A + i) = H, find x₀ ∈ D(A) with (A + i)x₀ = z* + i·z
      -- i.e., (A - (-i))x₀ = z* + i·z
      obtain ⟨x₀, hx₀⟩ := hplus_surj (z_star + Complex.I • z)
      -- (A - (-i))x₀ = A(x₀) - (-i)·x₀ = A(x₀) + i·x₀ = z* + iz
      -- Step 4: Show z - x₀ ⊥ Ran(A - i), hence z = x₀ ∈ D(A)
      -- Set v = z - ↑x₀
      set v := z - (↑x₀ : H) with hv_def
      -- Claim: v ⊥ Ran(A - iI), i.e., ⟨v, (A - i)w⟩ = 0 for all w ∈ D(A)
      -- Since Ran(A - i) = H and v ⊥ Ran(A - i), v = 0, so z = ↑x₀ ∈ D(A).
      suffices hv_zero : v = 0 by
        rw [hv_def, sub_eq_zero] at hv_zero
        rw [hv_zero]
        exact x₀.property
      -- Show v ⊥ Ran(A - iI) by computing ⟨v, (A - i)w⟩ for w ∈ D(A)
      -- v = z - x₀, and:
      -- ⟨v, (A - i)w⟩ = ⟨v, Aw⟩ - i⟨v, w⟩
      -- ⟨z, Aw⟩ = ⟨z*, w⟩  (z ∈ D(A*), adjoint relation)
      -- ⟨x₀, Aw⟩ = ⟨Ax₀, w⟩  (symmetry, since x₀ ∈ D(A))
      -- So ⟨v, Aw⟩ = ⟨z*, w⟩ - ⟨Ax₀, w⟩
      -- And (A + i)x₀ = z* + iz, so Ax₀ = z* + iz - ix₀ = z* + i(z - x₀) = z* + iv
      -- Therefore ⟨Ax₀, w⟩ = ⟨z* + iv, w⟩ = ⟨z*, w⟩ + ⟨iv, w⟩
      -- ⟨v, Aw⟩ = ⟨z*, w⟩ - ⟨z*, w⟩ - ⟨iv, w⟩ = -⟨iv, w⟩
      -- In Mathlib convention (conj-linear in 1st): ⟨iv, w⟩ = conj(i)·⟨v, w⟩ = -i·⟨v, w⟩
      -- So ⟨v, Aw⟩ = -(-i·⟨v, w⟩) = i·⟨v, w⟩
      -- Therefore ⟨v, (A - i)w⟩ = i·⟨v, w⟩ - i·⟨v, w⟩ = 0. ✓
      have hv_orth : ∀ w : A.domain, @inner ℂ H _ v (A.shiftByScalar Complex.I w) = 0 := by
        intro w
        -- Expand shiftByScalar: (A - i)w = Aw - i·w
        have hshift : A.shiftByScalar Complex.I w = A.toFun w - Complex.I • (↑w : H) := rfl
        rw [hshift]
        -- ⟨v, Aw - iw⟩ = ⟨v, Aw⟩ - ⟨v, iw⟩
        rw [inner_sub_right]
        -- Compute ⟨v, Aw⟩ = ⟨z, Aw⟩ - ⟨↑x₀, Aw⟩
        have hv_inner_Aw : @inner ℂ H _ v (A.toFun w) =
            @inner ℂ H _ z (A.toFun w) - @inner ℂ H _ (↑x₀ : H) (A.toFun w) := by
          rw [hv_def, inner_sub_left]
        -- ⟨z, Aw⟩ = ⟨z*, ↑w⟩ (adjoint relation)
        have hz_Aw := hz_star w
        -- ⟨↑x₀, Aw⟩ = ⟨A(x₀), ↑w⟩ (symmetry)
        have hx₀_Aw : @inner ℂ H _ (↑x₀ : H) (A.toFun w) =
            @inner ℂ H _ (A.toFun x₀) (↑w : H) :=
          (G.generator_isSymmetric x₀ w).symm
        -- From (A + i)x₀ = z* + iz, i.e., A(x₀) + i·x₀ = z* + iz
        -- A(x₀) - (-i)·x₀ = z* + iz
        -- shiftByScalar (-i) x₀ = A(x₀) - (-i)·x₀ = A(x₀) + i·x₀
        have hAx₀ : A.toFun x₀ = z_star + Complex.I • v := by
          have hshift_eq : A.shiftByScalar (-Complex.I) x₀ = z_star + Complex.I • z := hx₀
          simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hshift_eq
          -- hshift_eq : A.toFun x₀ - (-I) • ↑x₀ = z* + I•z
          -- i.e., A.toFun x₀ + I • ↑x₀ = z* + I • z  (since -(-I) = I)
          -- So A.toFun x₀ = z* + I•z - I•↑x₀ = z* + I•(z - ↑x₀) = z* + I•v
          have h1 : A.toFun x₀ = z_star + Complex.I • z - Complex.I • (↑x₀ : H) := by
            have : A.toFun x₀ = (z_star + Complex.I • z) + (-Complex.I) • (↑x₀ : H) := by
              rwa [sub_eq_iff_eq_add] at hshift_eq
            rw [this]; simp only [neg_smul]; abel
          rw [h1, hv_def]; simp only [smul_sub]; abel
        rw [hv_inner_Aw, hz_Aw, hx₀_Aw, hAx₀]
        -- Goal: ⟨z*, ↑w⟩ - ⟨z* + I•v, ↑w⟩ - ⟨v, I•↑w⟩ = 0
        -- Expand: ⟨z* + I•v, ↑w⟩ = ⟨z*, ↑w⟩ + ⟨I•v, ↑w⟩
        rw [inner_add_left, inner_smul_left, inner_smul_right]
        simp only [Complex.conj_I]
        ring
      -- v ⊥ all of Ran(A - i), and Ran(A - i) = H, so v = 0
      have hv_orth_all : ∀ y : H, @inner ℂ H _ v y = 0 := by
        intro y
        obtain ⟨w, hw⟩ := hminus_surj y
        rw [← hw, hv_orth w]
      exact inner_self_eq_zero.mp (hv_orth_all v)
  · -- Part 2: Value agreement
    intro x hmem
    -- x ∈ D(A), hmem : ↑x ∈ A.adjointDomain
    -- Need: (⟨↑x, hmem⟩ : A.adjointDomain).property.choose = A.toFun x
    -- The choose witness satisfies: ∀ u ∈ D(A), ⟨↑x, Au⟩ = ⟨choose, ↑u⟩
    -- By symmetry: ⟨Ax, ↑u⟩ = ⟨↑x, Au⟩ = ⟨choose, ↑u⟩
    -- By density of D(A): Ax = choose
    apply A.domain_dense.eq_of_inner_left ℂ
    intro v hv
    have spec := (⟨↑x, hmem⟩ : A.adjointDomain).property.choose_spec (⟨v, hv⟩ : A.domain)
    -- spec : ⟨↑x, A.toFun ⟨v, hv⟩⟩ = ⟨choose, v⟩
    -- symmetry gives: ⟨A.toFun x, v⟩ = ⟨↑x, A.toFun ⟨v, hv⟩⟩ = ⟨choose, v⟩
    rw [← spec]
    exact (G.generator_isSymmetric x ⟨v, hv⟩).symm

/-- **Stone's Theorem (Full Bijection) — conditional form (specification, not proof).**

    The equivalence `Φ` and both of its properties are hypotheses, and the
    proof returns them (`⟨Φ, h_reverse_sa, h_forward_gen⟩`); nothing about
    self-adjoint operators or unitary groups is proved here. The statement
    records the shape of the bijection: an equivalence between self-adjoint
    operators and strongly continuous one-parameter unitary groups whose
    reverse map yields self-adjoint operators and whose forward map's
    generator is the original operator.

    Intended content (background): forward, `A` maps to the group it
    generates (via the spectral theorem, U(t) = e^{itA}); reverse, a unitary
    group maps to its generator, which is self-adjoint (proved separately in
    `stones_theorem_reverse`). The same conclusion without hypotheses is
    `stones_theorem_unconditional` (pure kernel). -/
theorem stones_theorem
    /- Conditional form (session 209): axiomatize the full bijection as an
       explicit equivalence witness. The substantive spectral-calculus
       construction (forward: A → e^{itA}; reverse: stones_theorem_reverse;
       generator agreement) is deferred. -/
    (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
           StronglyContUnitaryGroup H)
    (h_reverse_sa : ∀ (G : StronglyContUnitaryGroup H),
      (Φ.symm G).val.IsSelfAdjoint)
    (h_forward_gen : ∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
      (Φ A).generator = A.val) :
    ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
           StronglyContUnitaryGroup H),
      -- The reverse map produces a self-adjoint generator
      (∀ (G : StronglyContUnitaryGroup H),
        (Φ.symm G).val.IsSelfAdjoint) ∧
      -- The forward map's generator agrees with the original operator
      (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
        (Φ A).generator = A.val) :=
  ⟨Φ, h_reverse_sa, h_forward_gen⟩
  -- SORRY STATUS: conditional form — equivalence Φ is a hypothesis.
  --   REFERENCE: Reed & Simon Vol I, Theorem VIII.8

/-! ### The nontrivial-case Stone bijection (axiom s250, theorem s913) and case-split helpers

The theorem `stones_theorem_unconditional` is closed via a case split on
whether the ambient Hilbert space `H` is a subsingleton.

* **Trivial case (`Subsingleton H`):** proved honestly below as
  `stones_theorem_unconditional_of_subsingleton`. When `H = {0}`, both
  `{A // A.IsSelfAdjoint}` and `StronglyContUnitaryGroup H` collapse to
  singleton types; the equivalence is constructed via
  `Equiv.equivOfSubsingletonOfSubsingleton`.

* **Nontrivial case:** dispatched to `stones_theorem_bijection_nontrivial_axiom`,
  a Mathlib-debt axiom from session 250 to session 913 and a THEOREM since s913 (the
  `_axiom` suffix of the name is historical): the Borel-grade Stone bijection `stonesEquivB`
  of section `StonePortB` below. An independent second proof of the same statement, by the
  Mac seat (2026-10-04), is kept as a kernel-checked `example` at the end of section
  `StoneNativeBorelMac`.
-/

/-- **Structural property: Stone's theorem bijection in the nontrivial
    case** (session 346 iter 12, mirroring CPTTheorem.lean's iter-6
    treatment of `WightmanReconstructionAntiunitaryProperty` and
    Reconstruction.lean's iter-11 treatment of
    `OSReconstructionWithMassGapProperty`).

    Given a complete complex Hilbert space `H` that is **not** a
    subsingleton, the property asserts the existence of a natural
    bijection `Φ` between self-adjoint unbounded operators on `H` and
    strongly continuous one-parameter unitary groups on `H`, satisfying
    two operational properties:

    * **Reverse-direction self-adjointness.** For every strongly
      continuous unitary group `G`, the operator `(Φ.symm G).val` is
      self-adjoint. (This is the easy direction; PhysProof proves it
      sorry-free in `stones_theorem_reverse`.)
    * **Forward-direction generator agreement.** For every self-adjoint
      operator `A`, the generator of the unitary group `Φ A` agrees
      with `A` itself. (This is the hard direction, encoding the
      forward content of Stone's theorem; provable from a Borel
      functional calculus for unbounded self-adjoint operators.)

    **Why a named def.** Pre-iter-12 the axiom's conclusion was a bare
    existential
    `∃ Φ, (∀ G, (Φ.symm G).val.IsSelfAdjoint) ∧ (∀ A, (Φ A).generator = A.val)`.
    The iter-12 upgrade names this conclusion as
    `StonesBijectionNontrivialProperty`, mirroring iter-6/iter-7/iter-11
    structural-typing patterns in CPTTheorem.lean and Reconstruction.lean.
    Logically equivalent to the previous existential — but structurally
    typed via the named def. Path β projection theorems (extract `Φ`,
    extract the reverse-direction self-adjointness, extract the
    forward-direction generator agreement, plus several derived
    consequences such as norm preservation and bijectivity of `Φ`)
    become a stable surface for downstream consumers and survive any
    eventual axiom retirement.

    **References.** Stone, *Ann. Math.* 33 (1932), 643-648; Reed &
    Simon Vol. I, Theorem VIII.8; Schmüdgen, *Unbounded Self-adjoint
    Operators on Hilbert Space* (Springer 2012), Theorem 6.1. -/
def StonesBijectionNontrivialProperty
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) : Prop :=
  ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
         StronglyContUnitaryGroup H),
    (∀ (G : StronglyContUnitaryGroup H),
      (Φ.symm G).val.IsSelfAdjoint) ∧
    (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
      (Φ A).generator = A.val)

/-! ## Stone's theorem at Borel grade (s913): the port, uniqueness, and the bijection

The three s913 units that retire `stones_theorem_bijection_nontrivial_axiom` below, built as
lock-free probes (`META/s913-stone-port/`) and landed here, in the axiom's own file, so the
retirement keeps the name and the statement. `BorelGradeUnbounded.lean` is imported for the
unbounded Borel calculus; its closure does not reach this file.

* **The group** (a)-(e). For every `E : BorelPVM H`, `U_E(t) = ∫ e^{itλ} dE(λ)` through the
  Borel-grade bounded calculus (`BorelPVM.stoneOpB`), with the group law from
  `offDiagOpB_mul`, unitarity from `offDiagOpB_adjoint`, and strong continuity by dominated
  convergence in `‖U(t)x − U(s)x‖² = ∫ ‖e^{itλ} − e^{isλ}‖² dμ_x`
  (`BorelPVM.stoneGroupB`). The symbol-level norm identity
  `‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x` (`BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`) is the tool.
* **The generator** (f). `(stoneGroupB E).generator = ∫ λ dE` as unbounded operators
  (`BorelPVM.generator_stoneGroupB`): on `D_id` the Stone quotient converges by dominated
  convergence (dominator `4λ²`); conversely a convergent quotient has bounded norms along
  `t_n = 1/(n+1)`, and Fatou puts `λ²` in `L¹(μ_x)`.
* **Uniqueness.** Two strongly continuous unitary groups with the same generator are equal
  (`StronglyContUnitaryGroup.eq_of_generator_eq`): for `x ∈ D(A)`,
  `w(s) = U₁(s)x − U₂(s)x` has `w' = iAw`, so `⟪w, w⟫' = i⟪w, Aw⟫ − i⟪Aw, w⟫ = 0` by symmetry
  of `A`; `w(0) = 0` and density of `D(A)` finish. No functional calculus, no Hille–Yosida:
  the s336 postmortem's "uniqueness is Stone's theorem in disguise" was wrong.
* **The bijection** (g). `A ↦ stoneGroupB E_A` with `E_A` the Borel PVM of `A`
  (`BoundedTransformLift.spectralBorelPVMUnbounded`), inverse `G ↦ generator G`
  (self-adjoint by `stones_theorem_reverse`); `left_inv` is the generator identification with
  `A = ∫ λ dE_A` (`eq_unbOperatorB_of_representsBW`), `right_inv` is uniqueness
  (`stonesEquivB`).

Mutation controls, each with the mutated statement refuted in the kernel (probe files under
`META/s913-stone-port/`): the group-from-generator statement without its hypothesis (the phase
group `e^{it}` and the trivial group on `ℂ` differ), the generator identity at the symbol
`iλ` (not self-adjoint), and the bijection's generator clause with `A` replaced by an arbitrary
`B`. -/

section StonePortB

open Filter Topology

namespace BorelPVM

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_tendsto
  norm_symTrunc_le)

/-! ## (a) The symbol-level norm identity -/

/-- `‖a − b‖² ≤ 2‖a‖² + 2‖b‖²` in any normed group. -/
theorem norm_sub_sq_le_two_mul {V : Type*} [NormedAddCommGroup V] (a b : V) :
    ‖a - b‖ ^ 2 ≤ 2 * ‖a‖ ^ 2 + 2 * ‖b‖ ^ 2 := by
  have h1 : ‖a - b‖ ≤ ‖a‖ + ‖b‖ := norm_sub_le a b
  have h0 : 0 ≤ ‖a - b‖ := norm_nonneg _
  nlinarith [sq_nonneg (‖a‖ - ‖b‖), norm_nonneg a, norm_nonneg b]

/-- **The symbol-level norm identity.** For a measurable `f`, a state `x ∈ D_f`, and a
bounded measurable `g`, the distance between the bounded calculus at `g` and the
unbounded calculus at `f` is the `L²(μ_x)` distance of the symbols:
`‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x`.

Proof: `T_g x − T_{f_n} x = T_{g − f_n} x` where `f_n = symTrunc f n`, whose norm² is
`∫ ‖g − f_n‖² dμ_x` (`norm_offDiagOpB_apply_sq`); let `n → ∞` with `tendsto_unbOpB` on
the left and dominated convergence on the right, with dominator `2C² + 2‖f‖²`
(integrable because `x ∈ D_f` and `‖g‖ ≤ C`). -/
theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (f g : ℝ → ℂ)
    (hf : Measurable f) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2
      = ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  -- the left-hand limit
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    (tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm.pow 2
  refine tendsto_nhds_unique hL ?_
  -- each term is the isometry identity at `g − f_n`
  have hterm : ∀ n : ℕ, ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2
      = ∫ t, ‖g t - symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    intro n
    have hms : Measurable fun t => g t - symTrunc f n t := hg.sub (symTrunc_measurable hf n)
    have hbs : ∀ t, ‖g t - symTrunc f n t‖ ≤ C + n := fun t =>
      (norm_sub_le _ _).trans (add_le_add (hgb t) (symTrunc_norm_le f n t))
    rw [← ContinuousLinearMap.sub_apply,
      ← offDiagOpB_sub E g (symTrunc f n) hg hgb (symTrunc_measurable hf n)
        (symTrunc_norm_le f n) hms hbs,
      norm_offDiagOpB_apply_sq]
  simp only [hterm]
  -- dominated convergence on the right
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  have hdom : Integrable (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
    (integrable_const (2 * C ^ 2)).add (hsq.const_mul 2)
  refine tendsto_integral_of_dominated_convergence (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2)
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hdom (fun n => Eventually.of_forall fun t => ?_)
    (Eventually.of_forall fun t => ?_)
  · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    have h1 := norm_sub_sq_le_two_mul (g t) (symTrunc f n t)
    have h2 : ‖g t‖ ^ 2 ≤ C ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    have h3 : ‖symTrunc f n t‖ ^ 2 ≤ ‖f t‖ ^ 2 :=
      pow_le_pow_left₀ (norm_nonneg _) (norm_symTrunc_le f n t) 2
    linarith
  · exact (tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm.pow 2

/-! ## Symbol facts about `expFun` -/

/-- `|e^{itλ}| = 1`. -/
theorem expFun_norm_one (t s : ℝ) : ‖expFun t s‖ = 1 := by
  simp only [expFun, Complex.norm_exp]
  rw [Complex.mul_re, Complex.mul_re, Complex.I_re, Complex.I_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.ofReal_re, Complex.ofReal_im]
  simp

/-- The concrete bound `1` for the symbol `e^{itλ}` (the tree's `expFun_bdd` is existential). -/
theorem expFun_bdd_one (t : ℝ) : ∀ s, ‖expFun t s‖ ≤ 1 := fun s => (expFun_norm_one t s).le

/-- Pointwise product of the symbols, in the argument order `offDiagOpB_mul` produces. -/
theorem expFun_mul_apply (s t u : ℝ) : expFun t u * expFun s u = expFun (s + t) u := by
  have h := congrFun (expFun_mul t s) u
  simp only [Pi.mul_apply] at h
  rw [h, add_comm]

/-- Continuity of `t ↦ e^{itλ}` in the group parameter, at fixed `λ`. -/
theorem tendsto_expFun_param (u s : ℝ) :
    Tendsto (fun t : ℝ => expFun t u) (nhds s) (nhds (expFun s u)) := by
  have hc : Continuous fun t : ℝ => expFun t u := by
    unfold expFun
    exact Complex.continuous_exp.comp
      ((continuous_const.mul Complex.continuous_ofReal).mul continuous_const)
  exact hc.tendsto s

/-! ## (b) The operator `U_E(t) = ∫ e^{itλ} dE`, its algebra, and the unitary -/

/-- `U_E(t) := ∫ e^{itλ} dE(λ)` through the Borel-grade bounded calculus. -/
noncomputable def stoneOpB (E : BorelPVM H) (t : ℝ) : H →L[ℂ] H :=
  offDiagOpB E (expFun t) (expFun_measurable t) (expFun_bdd_one t)

theorem stoneOpB_def (E : BorelPVM H) (t : ℝ) :
    stoneOpB E t = offDiagOpB E (expFun t) (expFun_measurable t) (expFun_bdd_one t) := rfl

/-- `U_E(t)` is `offDiagOpB` of `e^{itλ}` for any measurability/bound witnesses. -/
theorem stoneOpB_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) {C : ℝ}
    (hm : Measurable (expFun t)) (hb : ∀ s, ‖expFun t s‖ ≤ C) :
    stoneOpB E t = offDiagOpB E (expFun t) hm hb :=
  offDiagOpB_bound_irrel E (expFun t) (expFun_measurable t) hm (expFun_bdd_one t) hb

/-- `U_E(0) = 1`, from `e^{i0λ} = 1` and `∫ 1 dE = 1`. -/
theorem stoneOpB_zero (E : BorelPVM H) : stoneOpB E 0 = 1 := by
  rw [stoneOpB, offDiagOpB_congr E expFun_zero (expFun_measurable 0) (expFun_bdd_one 0)
    measurable_const (C₂ := 1) (fun _ => by simp), offDiagOpB_one]

/-- The group law at the operator level: `U_E(s) ∘ U_E(t) = U_E(s + t)`, from
multiplicativity `T_f ∘ T_g = T_{g·f}` and `e^{itλ} e^{isλ} = e^{i(s+t)λ}`. -/
theorem stoneOpB_comp (E : BorelPVM H) (s t : ℝ) :
    (stoneOpB E s).comp (stoneOpB E t) = stoneOpB E (s + t) := by
  have hmp : Measurable fun u => expFun t u * expFun s u :=
    (expFun_measurable t).mul (expFun_measurable s)
  have hbp : ∀ u, ‖expFun t u * expFun s u‖ ≤ 1 := fun u => by
    rw [norm_mul, expFun_norm_one, expFun_norm_one, mul_one]
  rw [stoneOpB, stoneOpB, offDiagOpB_mul E (expFun s) (expFun t) (expFun_measurable s)
    (expFun_bdd_one s) (expFun_measurable t) (expFun_bdd_one t) hmp hbp, stoneOpB]
  exact offDiagOpB_congr E (funext fun u => expFun_mul_apply s t u) _ _ _ _

/-- The adjoint is the operator at `−t`: `U_E(t)† = U_E(−t)`, from the adjoint law
`T_f† = T_{conj f}` and `conj e^{itλ} = e^{−itλ}`. -/
theorem stoneOpB_adjoint (E : BorelPVM H) (t : ℝ) :
    ContinuousLinearMap.adjoint (stoneOpB E t) = stoneOpB E (-t) := by
  rw [stoneOpB, offDiagOpB_adjoint, stoneOpB]
  exact offDiagOpB_congr E (funext fun u => congrFun (expFun_conj t) u) _ _ _ _

/-- `U_E(t)` preserves inner products: `⟪U x, U y⟫ = ⟪x, U† U y⟫ = ⟪x, U(−t)U(t) y⟫ = ⟪x, y⟫`. -/
theorem stoneOpB_inner_preserving (E : BorelPVM H) (t : ℝ) (x y : H) :
    @inner ℂ H _ (stoneOpB E t x) (stoneOpB E t y) = @inner ℂ H _ x y := by
  rw [← ContinuousLinearMap.adjoint_inner_right, stoneOpB_adjoint]
  change @inner ℂ H _ x (((stoneOpB E (-t)).comp (stoneOpB E t)) y) = _
  rw [stoneOpB_comp, neg_add_cancel, stoneOpB_zero, ContinuousLinearMap.one_apply]

/-- `U_E(t)` is surjective: `y = U_E(t) (U_E(−t) y)`. -/
theorem stoneOpB_surjective (E : BorelPVM H) (t : ℝ) : Function.Surjective (stoneOpB E t) := by
  intro y
  refine ⟨stoneOpB E (-t) y, ?_⟩
  change ((stoneOpB E t).comp (stoneOpB E (-t))) y = y
  rw [stoneOpB_comp, add_neg_cancel, stoneOpB_zero, ContinuousLinearMap.one_apply]

/-- `U_E(t)` packaged as a `UnitaryOp`. -/
noncomputable def stoneUnitaryB (E : BorelPVM H) (t : ℝ) : UnitaryOp H where
  toClm := stoneOpB E t
  inner_preserving := stoneOpB_inner_preserving E t
  surjective := stoneOpB_surjective E t

theorem stoneUnitaryB_toClm (E : BorelPVM H) (t : ℝ) :
    (stoneUnitaryB E t).toClm = stoneOpB E t := rfl

/-! ## (d) Strong continuity -/

/-- `‖U_E(t)x − U_E(s)x‖² = ∫ ‖e^{itλ} − e^{isλ}‖² dμ_x`. -/
theorem norm_stoneOpB_sub_sq (E : BorelPVM H) (s t : ℝ) (x : H) :
    ‖stoneOpB E t x - stoneOpB E s x‖ ^ 2
      = ∫ u, ‖expFun t u - expFun s u‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hms : Measurable fun u => expFun t u - expFun s u :=
    (expFun_measurable t).sub (expFun_measurable s)
  have hbs : ∀ u, ‖expFun t u - expFun s u‖ ≤ 2 := fun u => by
    calc ‖expFun t u - expFun s u‖ ≤ ‖expFun t u‖ + ‖expFun s u‖ := norm_sub_le _ _
      _ = 2 := by rw [expFun_norm_one, expFun_norm_one]; norm_num
  rw [stoneOpB, stoneOpB, ← ContinuousLinearMap.sub_apply,
    ← offDiagOpB_sub E (expFun t) (expFun s) (expFun_measurable t) (expFun_bdd_one t)
      (expFun_measurable s) (expFun_bdd_one s) hms hbs,
    norm_offDiagOpB_apply_sq]

/-- Strong continuity of `t ↦ U_E(t)x`: dominated convergence (dominator `4`, `μ_x` finite)
in the norm identity, then a square root. -/
theorem stoneOpB_strong_continuity (E : BorelPVM H) (x : H) :
    Continuous (fun t => stoneOpB E t x) := by
  rw [continuous_iff_continuousAt]
  intro s
  rw [ContinuousAt, tendsto_iff_norm_sub_tendsto_zero]
  -- the squared norm tends to 0
  have hsq : Tendsto (fun t => ‖stoneOpB E t x - stoneOpB E s x‖ ^ 2) (nhds s) (nhds 0) := by
    simp only [norm_stoneOpB_sub_sq]
    have h0 : (0 : ℝ) = ∫ u, ‖expFun s u - expFun s u‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
      simp
    rw [h0]
    refine tendsto_integral_filter_of_dominated_convergence (fun _ => (4 : ℝ))
      (Eventually.of_forall fun t =>
        (((expFun_measurable t).sub (expFun_measurable s)).norm.pow_const 2).aestronglyMeasurable)
      (Eventually.of_forall fun t => Eventually.of_forall fun u => ?_)
      (integrable_const 4)
      (Eventually.of_forall fun u => ?_)
    · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      have hle : ‖expFun t u - expFun s u‖ ≤ 2 := by
        calc ‖expFun t u - expFun s u‖ ≤ ‖expFun t u‖ + ‖expFun s u‖ := norm_sub_le _ _
          _ = 2 := by rw [expFun_norm_one, expFun_norm_one]; norm_num
      nlinarith [norm_nonneg (expFun t u - expFun s u)]
    · exact ((tendsto_expFun_param u s).sub tendsto_const_nhds).norm.pow 2
  -- take the square root
  have hsqrt := hsq.sqrt
  rw [Real.sqrt_zero] at hsqrt
  refine hsqrt.congr fun t => ?_
  exact Real.sqrt_sq (norm_nonneg _)

/-! ## (e) The packaged group -/

/-- **The Borel-grade Stone group** `t ↦ ∫ e^{itλ} dE(λ)` as a strongly continuous
one-parameter unitary group, for an arbitrary Borel PVM `E`. The group laws are
`stoneOpB_zero` (`e^{i0λ} = 1`) and `stoneOpB_comp` (`offDiagOpB_mul` + `expFun_mul`);
strong continuity is `stoneOpB_strong_continuity`. -/
noncomputable def stoneGroupB (E : BorelPVM H) : StronglyContUnitaryGroup H where
  U := stoneUnitaryB E
  map_zero := UnitaryOp.ext' (by
    change stoneOpB E 0 = ContinuousLinearMap.id ℂ H
    rw [stoneOpB_zero]
    rfl)
  map_add := fun s t => (stoneOpB_comp E s t).symm
  strong_continuity := stoneOpB_strong_continuity E

theorem stoneGroupB_U (E : BorelPVM H) (t : ℝ) : (stoneGroupB E).U t = stoneUnitaryB E t := rfl

theorem stoneGroupB_U_toClm (E : BorelPVM H) (t : ℝ) :
    ((stoneGroupB E).U t).toClm = stoneOpB E t := rfl

/-- The group's operator IS the Borel-grade bounded calculus at `e^{itλ}`, with the
canonical witnesses. -/
theorem stoneGroupB_U_toClm_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) :
    ((stoneGroupB E).U t).toClm
      = offDiagOpB E (expFun t) (expFun_measurable t) (expFun_bdd_one t) := rfl

/-- Same, with arbitrary measurability/bound witnesses. -/
theorem stoneGroupB_U_toClm_eq_offDiagOpB' (E : BorelPVM H) (t : ℝ) {C : ℝ}
    (hm : Measurable (expFun t)) (hb : ∀ s, ‖expFun t s‖ ≤ C) :
    ((stoneGroupB E).U t).toClm = offDiagOpB E (expFun t) hm hb :=
  stoneOpB_eq_offDiagOpB E t hm hb

/-- (a) instantiated at the group: `‖U_E(t)x − T_f x‖² = ∫ ‖e^{itλ} − f λ‖² dμ_x` on `D_f`.
This is the shape the generator identification (next unit) consumes, at
`g := stoneQuotFun t` after dividing by `it`. -/
theorem norm_stoneGroupB_apply_sub_unbOpB_sq (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (t : ℝ) {x : H} (hx : x ∈ unbDomainB E f) :
    ‖((stoneGroupB E).U t).toClm x - unbOpB E f hf x‖ ^ 2
      = ∫ u, ‖expFun t u - f u‖ ^ 2 ∂(scalarPVMMeasureB E x) :=
  norm_offDiagOpB_sub_unbOpB_sq E f (expFun t) hf (expFun_measurable t) (expFun_bdd_one t) hx

/-! ## Inline checks -/

example (E : BorelPVM H) : (stoneGroupB E).U 0 = UnitaryOp.one := (stoneGroupB E).map_zero

example (E : BorelPVM H) (s t : ℝ) :
    ((stoneGroupB E).U (s + t)).toClm
      = ((stoneGroupB E).U s).toClm.comp ((stoneGroupB E).U t).toClm :=
  (stoneGroupB E).map_add s t

example (E : BorelPVM H) (t : ℝ) (x : H) : ‖((stoneGroupB E).U t).toClm x‖ = ‖x‖ :=
  ((stoneGroupB E).U t).norm_apply x

/-- The unitary-group norm identity at the bounded symbol `f = e^{isλ}` recovers
`norm_stoneOpB_sub_sq`: the two routes to `‖U(t)x − U(s)x‖²` agree. -/
example (E : BorelPVM H) (s t : ℝ) (x : H) :
    ‖((stoneGroupB E).U t).toClm x - ((stoneGroupB E).U s).toClm x‖ ^ 2
      = ∫ u, ‖expFun t u - expFun s u‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have h := norm_stoneGroupB_apply_sub_unbOpB_sq E (expFun s) (expFun_measurable s) t
    (mem_unbDomainB_of_bounded E (expFun_measurable s) (expFun_bdd_one s) x)
  rwa [unbOpB_eq_offDiagOpB E (expFun s) (expFun_measurable s) (expFun_bdd_one s) x] at h

/-! ## (f) The generator of the Borel-grade Stone group (unit "generator")

The generator of `stoneGroupB E` is the Borel unbounded calculus at the identity symbol:
`(stoneGroupB E).generator = unbOperatorB E idℂ`. Route:

* the difference quotient `(it)⁻¹ (U(t)x − x)` IS the bounded calculus at the Stone
  quotient symbol `q_t = (it)⁻¹ (e^{itλ} − 1)` (`stoneGroupB_diffQuot_eq_offDiagOpB`,
  pure symbol linearity);
* **(⊇)** on `D_id = {x | ∫ λ² dμ_x < ∞}` the quotient converges to `T_id x`, because
  `‖T_{q_t} x − T_id x‖² = ∫ ‖q_t − λ‖² dμ_x` (unit "group", (a)) and the right side
  `→ 0` by dominated convergence with dominator `4λ²` (`stoneQuotFun_L2_tendsto`);
* **(⊆)** if the quotient converges at `x`, its norms are eventually bounded along
  `t_n = 1/(n+1)`, so `∫ ‖q_{t_n}‖² dμ_x` is bounded while `‖q_{t_n}(λ)‖² → λ²`
  pointwise; Fatou (`integrable_of_tendsto`) puts `λ²` in `L¹(μ_x)`;
* values agree by uniqueness of limits; graph equality via `UnboundedOperator.ext`.
-/

/-- The Stone quotient symbol in the `smul` form that `offDiagOpB_const_smul` produces. -/
theorem stoneQuotFun_eq_smul_sub (t s : ℝ) :
    stoneQuotFun t s = ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1) := by
  simp only [stoneQuotFun, smul_eq_mul]

theorem stoneQuotFun_measurable (t : ℝ) : Measurable (stoneQuotFun t) :=
  (stoneQuotFun_continuous t).measurable

/-- A concrete (`t`-dependent) bound for the quotient symbol: `‖q_t(s)‖ ≤ 2‖(it)⁻¹‖`
(the tree's `stoneQuotFun_bdd` is existential). -/
theorem stoneQuotFun_norm_le_two_mul (t s : ℝ) :
    ‖stoneQuotFun t s‖ ≤ 2 * ‖((t : ℂ) * Complex.I)⁻¹‖ := by
  unfold stoneQuotFun
  rw [norm_mul, mul_comm]
  refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ = 2 := by rw [expFun_norm_one, norm_one]; norm_num

/-- `‖e^{itλ} − 1‖ ≤ 2`. -/
theorem expFun_sub_one_norm_le (t s : ℝ) : ‖expFun t s - 1‖ ≤ 2 := by
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ = 2 := by rw [expFun_norm_one, norm_one]; norm_num

/-- **The difference quotient of the group is the bounded calculus at the quotient
symbol**: `(it)⁻¹ (U_E(t) x − x) = (∫ q_t dE) x`. Symbol linearity only
(`offDiagOpB_sub`, `offDiagOpB_one`, `offDiagOpB_const_smul`). -/
theorem stoneGroupB_diffQuot_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
      = offDiagOpB E (stoneQuotFun t) (stoneQuotFun_measurable t)
          (stoneQuotFun_norm_le_two_mul t) x := by
  have hms : Measurable fun s => expFun t s - 1 := (expFun_measurable t).sub measurable_const
  have hbs : ∀ s, ‖expFun t s - 1‖ ≤ 2 := expFun_sub_one_norm_le t
  have hmc : Measurable fun s => ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1) := by
    simpa only [smul_eq_mul] using measurable_const.fun_mul hms
  have hbc : ∀ s, ‖((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1)‖
      ≤ 2 * ‖((t : ℂ) * Complex.I)⁻¹‖ := fun s => by
    rw [norm_smul, mul_comm]
    exact mul_le_mul_of_nonneg_right (hbs s) (norm_nonneg _)
  have h1 : ((stoneGroupB E).U t).toClm x - x = offDiagOpB E (fun s => expFun t s - 1) hms hbs x := by
    rw [stoneGroupB_U_toClm_eq_offDiagOpB,
      offDiagOpB_sub E (expFun t) (fun _ => (1 : ℂ)) (expFun_measurable t) (expFun_bdd_one t)
        measurable_const (Cg := 1) (fun _ => norm_one.le) hms hbs,
      offDiagOpB_one, ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply]
  rw [h1, ← ContinuousLinearMap.smul_apply,
    ← offDiagOpB_const_smul E (((t : ℂ) * Complex.I)⁻¹) (fun s => expFun t s - 1) hms hbs hmc hbc]
  exact congrArg (fun T : H →L[ℂ] H => T x)
    (offDiagOpB_congr E (funext fun s => (stoneQuotFun_eq_smul_sub t s).symm) hmc hbc
      (stoneQuotFun_measurable t) (stoneQuotFun_norm_le_two_mul t))

/-- **`L²(μ)` convergence of the quotient symbol, for any measure with finite second
moment**: `∫ ‖q_t − λ‖² dμ → 0` as `t → 0` through nonzero times. Dominated convergence
along the countably generated punctured filter; dominator `(2|λ|)² = 4λ²`, from
`stoneQuotFun_norm_le_abs`; pointwise limit `stoneQuotFun_tendsto`. This is the
measure-generic form of the tree's `stone_quotient_L2_convergence`. -/
theorem stoneQuotFun_L2_tendsto (μ : Measure ℝ)
    (hint : Integrable (fun s : ℝ => s ^ 2) μ) :
    Tendsto (fun t : ℝ => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂μ)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb : ∀ (t s : ℝ), ‖stoneQuotFun t s - idℂ s‖ ≤ 2 * |s| := by
    intro t s
    calc ‖stoneQuotFun t s - idℂ s‖
        ≤ ‖stoneQuotFun t s‖ + ‖idℂ s‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
          refine add_le_add (stoneQuotFun_norm_le_abs t s) ?_
          simp only [idℂ, Complex.norm_real, Real.norm_eq_abs, le_refl]
      _ = 2 * |s| := by ring
  have h := MeasureTheory.tendsto_integral_filter_of_dominated_convergence
    (μ := μ) (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun (t : ℝ) (s : ℝ) => ‖stoneQuotFun t s - idℂ s‖ ^ 2)
    (f := fun _ : ℝ => (0 : ℝ))
    (bound := fun s : ℝ => (2 * |s|) ^ 2)
    (Eventually.of_forall fun t =>
      ((((stoneQuotFun_measurable t).sub idℂ_measurable).norm.pow_const 2).aestronglyMeasurable))
    (Eventually.of_forall fun t => Eventually.of_forall fun s => by
      show ‖‖stoneQuotFun t s - idℂ s‖ ^ 2‖ ≤ (2 * |s|) ^ 2
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    (by
      have heq : (fun s : ℝ => (2 * |s|) ^ 2) = fun s : ℝ => 4 * s ^ 2 := by
        funext s
        rw [mul_pow, sq_abs]
        norm_num
      rw [heq]
      exact hint.const_mul 4)
    (Eventually.of_forall fun s => by
      have hg : Continuous (fun z : ℂ => ‖z - idℂ s‖ ^ 2) :=
        ((continuous_id.sub continuous_const).norm.pow 2)
      have h3 := (hg.tendsto (idℂ s)).comp (stoneQuotFun_tendsto s)
      simpa [Function.comp_def, idℂ] using h3)
  simpa using h

/-- The second moment of `μ_x` is finite exactly on `D_id`. -/
theorem mem_unbDomainB_idℂ_iff (E : BorelPVM H) (x : H) :
    x ∈ unbDomainB E idℂ ↔ Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
  rw [mem_unbDomainB]
  simp only [norm_idℂ_sq]

/-- **The quotient converges on `D_id`** to `T_id x = (∫ λ dE) x`. -/
theorem tendsto_stoneGroupB_diffQuot (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hsq : Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
        - unbOpB E idℂ idℂ_measurable x‖ ^ 2)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
    have heq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
        - unbOpB E idℂ idℂ_measurable x‖ ^ 2
        = ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x) := fun t => by
      rw [stoneGroupB_diffQuot_eq_offDiagOpB,
        norm_offDiagOpB_sub_unbOpB_sq E idℂ (stoneQuotFun t) idℂ_measurable
          (stoneQuotFun_measurable t) (stoneQuotFun_norm_le_two_mul t) hx]
    simp only [heq]
    exact stoneQuotFun_L2_tendsto _ ((mem_unbDomainB_idℂ_iff E x).mp hx)
  have hsqrt := hsq.sqrt
  rw [Real.sqrt_zero] at hsqrt
  refine hsqrt.congr fun t => ?_
  exact Real.sqrt_sq (norm_nonneg _)

/-- **(⊇)** `D_id ⊆ D(A)`. -/
theorem mem_generator_domain_of_mem_unbDomainB (E : BorelPVM H) {x : H}
    (hx : x ∈ unbDomainB E idℂ) : x ∈ (stoneGroupB E).generator.domain :=
  ⟨unbOpB E idℂ idℂ_measurable x, tendsto_stoneGroupB_diffQuot E hx⟩

/-- On `D_id` the generator's value is the calculus value (uniqueness of limits). -/
theorem generator_stoneGroupB_apply (E : BorelPVM H) {x : H}
    (hx : x ∈ (stoneGroupB E).generator.domain) (hx' : x ∈ unbDomainB E idℂ) :
    (stoneGroupB E).generator.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x :=
  tendsto_nhds_unique hx.choose_spec (tendsto_stoneGroupB_diffQuot E hx')

/-- The sequence `t_n = 1/(n+1)` tends to `0` through nonzero times. -/
theorem tendsto_one_div_add_one_nhdsWithin :
    Tendsto (fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) atTop (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) :=
  tendsto_nhdsWithin_iff.mpr ⟨tendsto_one_div_add_atTop_nhds_zero_nat,
    Eventually.of_forall fun n => by
      simp only [Set.mem_compl_iff, Set.mem_singleton_iff]
      positivity⟩

/-- **(⊆)** `D(A) ⊆ D_id`: Fatou along `t_n = 1/(n+1)`. If the quotient converges to
`y`, then `‖q_{t_n} x‖² = ∫ ‖q_{t_n}‖² dμ_x → ‖y‖²`, so these integrals are eventually
`≤ ‖y‖² + 1`, while `‖q_{t_n}(λ)‖² → λ²` pointwise; `integrable_of_tendsto` gives
`λ² ∈ L¹(μ_x)`. -/
theorem mem_unbDomainB_idℂ_of_mem_generator_domain (E : BorelPVM H) {x : H}
    (hx : x ∈ (stoneGroupB E).generator.domain) : x ∈ unbDomainB E idℂ := by
  obtain ⟨y, hy⟩ := hx
  set tn : ℕ → ℝ := fun n => (1 : ℝ) / ((n : ℝ) + 1) with htn_def
  have htn : Tendsto tn atTop (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) :=
    tendsto_one_div_add_one_nhdsWithin
  -- the quotient along the sequence converges to `y`, so its squared norms converge
  have hyn : Tendsto (fun n : ℕ =>
      ‖((tn n : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U (tn n)).toClm x - x)‖ ^ 2)
      atTop (nhds (‖y‖ ^ 2)) :=
    ((hy.comp htn).norm).pow 2
  -- the squared norms are the integrals of the squared symbols
  have hnorm : ∀ n : ℕ,
      ‖((tn n : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U (tn n)).toClm x - x)‖ ^ 2
        = ∫ s, ‖stoneQuotFun (tn n) s‖ ^ 2 ∂(scalarPVMMeasureB E x) := fun n => by
    rw [stoneGroupB_diffQuot_eq_offDiagOpB, norm_offDiagOpB_apply_sq]
  simp only [hnorm] at hyn
  -- integrability of each squared symbol (bounded symbol, finite measure)
  have hGint : ∀ n : ℕ,
      Integrable (fun s => ‖stoneQuotFun (tn n) s‖ ^ 2) (scalarPVMMeasureB E x) :=
    fun n => mem_unbDomainB_of_bounded E (stoneQuotFun_measurable (tn n))
      (stoneQuotFun_norm_le_two_mul (tn n)) x
  -- eventually bounded by `‖y‖² + 1`
  have hev : ∀ᶠ n : ℕ in atTop,
      ∫ s, ‖stoneQuotFun (tn n) s‖ ^ 2 ∂(scalarPVMMeasureB E x) ≤ ‖y‖ ^ 2 + 1 :=
    hyn.eventually (eventually_le_nhds (lt_add_one _))
  rw [mem_unbDomainB_idℂ_iff]
  refine integrable_of_tendsto (G := fun n s => ‖stoneQuotFun (tn n) s‖ ^ 2) ?_
    (fun n => (hGint n).aestronglyMeasurable) ?_
  · exact Eventually.of_forall fun s => by
      have h := ((stoneQuotFun_tendsto s).comp htn).norm.pow 2
      simpa [Complex.norm_real, Real.norm_eq_abs, sq_abs] using h
  · have hle : ∀ᶠ n : ℕ in atTop,
        ∫⁻ s, ‖‖stoneQuotFun (tn n) s‖ ^ 2‖ₑ ∂(scalarPVMMeasureB E x)
          ≤ ENNReal.ofReal (‖y‖ ^ 2 + 1) := by
      filter_upwards [hev] with n hn
      rw [← ofReal_integral_norm_eq_lintegral_enorm (hGint n)]
      refine ENNReal.ofReal_le_ofReal ?_
      have : (fun s => ‖‖stoneQuotFun (tn n) s‖ ^ 2‖)
          = fun s => ‖stoneQuotFun (tn n) s‖ ^ 2 := by
        funext s; rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [this]
      exact hn
    exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top
      (Filter.liminf_le_of_frequently_le' hle.frequently)

/-- **The generator of the Borel-grade Stone group is the Borel unbounded calculus at
the identity symbol**: `(stoneGroupB E).generator = ∫ λ dE(λ)`, as unbounded operators
(graph equality). Domains: `mem_generator_domain_of_mem_unbDomainB` (⊇, dominated
convergence) and `mem_unbDomainB_idℂ_of_mem_generator_domain` (⊆, Fatou); values:
`generator_stoneGroupB_apply` (uniqueness of limits). -/
theorem generator_stoneGroupB (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E idℂ idℂ_measurable := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_idℂ_of_mem_generator_domain E hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, (stoneGroupB E).generator.toFun ⟨x, hx⟩)
    rw [generator_stoneGroupB_apply E hx (mem_unbDomainB_idℂ_of_mem_generator_domain E hx)]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩, ?_⟩
    rw [← hxy]
    show (x, (stoneGroupB E).generator.toFun ⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩)
      = (x, unbOpB E idℂ idℂ_measurable x)
    rw [generator_stoneGroupB_apply E _ hx]

/-- The generator's domain is exactly the finite-second-moment states. -/
theorem generator_stoneGroupB_domain (E : BorelPVM H) (x : H) :
    x ∈ (stoneGroupB E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) :=
  ⟨fun hx => (mem_unbDomainB_idℂ_iff E x).mp (mem_unbDomainB_idℂ_of_mem_generator_domain E hx),
   fun hx => mem_generator_domain_of_mem_unbDomainB E ((mem_unbDomainB_idℂ_iff E x).mpr hx)⟩

/-- The generator of the Borel-grade Stone group is self-adjoint (via the identification
and `unbOperatorB_isSelfAdjoint` at the real symbol `idℂ`). -/
theorem generator_stoneGroupB_isSelfAdjoint (E : BorelPVM H) :
    (stoneGroupB E).generator.IsSelfAdjoint := by
  rw [generator_stoneGroupB]
  exact unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real

/-! ## Inline checks for (f) -/

/-- The domains coincide as submodules, read off the identification. -/
example (E : BorelPVM H) : (stoneGroupB E).generator.domain = unbDomainB E idℂ := by
  rw [generator_stoneGroupB]; rfl

/-- The generator commutes with the group (tree lemma) — consistent with the
identification: at the group's own generator the tree's intertwining law applies. -/
example (E : BorelPVM H) (s : ℝ) (x : (stoneGroupB E).generator.domain) :
    (stoneGroupB E).generator.toFun
        ⟨((stoneGroupB E).U s).toClm ↑x, (stoneGroupB E).generator_domain_invariant s ↑x x.property⟩
      = ((stoneGroupB E).U s).toClm ((stoneGroupB E).generator.toFun x) :=
  (stoneGroupB E).generator_commutes_value s x

end BorelPVM

namespace StronglyContUnitaryGroup

/-- Two strongly continuous unitary groups with the same family `U` are equal. -/
theorem ext_of_U {G₁ G₂ : StronglyContUnitaryGroup H} (h : G₁.U = G₂.U) : G₁ = G₂ := by
  cases G₁; cases G₂; simp only at h; subst h; rfl

/-- The real difference quotient of the orbit `s ↦ U(s)x` at `t` factors through
`U(t)` applied to the complex generator quotient at `0`:
`h⁻¹ (U(t+h)x − U(t)x) = i · U(t) ((ih)⁻¹ (U(h)x − x))`. -/
theorem orbit_slope_eq (G : StronglyContUnitaryGroup H) (x : H) (t h : ℝ) :
    h⁻¹ • ((G.U (t + h)).toClm x - (G.U t).toClm x) =
      Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)) := by
  rw [G.map_add t h, ContinuousLinearMap.comp_apply, ← map_sub, map_smul, smul_smul,
    ← Complex.coe_smul, Complex.ofReal_inv, mul_inv, Complex.inv_I]
  congr 1
  linear_combination (h : ℂ)⁻¹ * Complex.I_sq

/-- The orbit `s ↦ U(s)x` of a vector `x ∈ D(A)` is differentiable at every `t`, with
derivative `i · U(t)(Ax)`. -/
theorem hasDerivAt_orbit (G : StronglyContUnitaryGroup H) (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := by
  rw [hasDerivAt_iff_tendsto_slope_zero]
  have hx_spec := x.property.choose_spec
  have hlim : Tendsto
      (fun h : ℝ => Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)))
      (𝓝[≠] 0) (𝓝 (Complex.I • (G.U t).toClm (G.generator.toFun x))) :=
    (((G.U t).toClm.continuous.tendsto _).comp hx_spec).const_smul Complex.I
  refine hlim.congr ?_
  intro h
  exact (G.orbit_slope_eq x t h).symm

/-! ### Transport along `G.generator = A`

The three lemmas below restate `generator_domain_invariant`, `generator_commutes_value` and
`hasDerivAt_orbit` for an operator `A` equal to the generator, so that two groups sharing one
generator can be handled with a single `A` and no dependent rewriting. -/

/-- `U(t)x ∈ D(A)` when `A` is the generator and `x ∈ D(A)`. -/
theorem orbit_mem_domain (G : StronglyContUnitaryGroup H) (A : UnboundedOperator H)
    (hA : G.generator = A) (x : A.domain) (t : ℝ) : (G.U t).toClm x ∈ A.domain := by
  subst hA; exact G.generator_domain_invariant t x x.property

/-- `A (U(t)x) = U(t) (Ax)` when `A` is the generator and `x ∈ D(A)`. -/
theorem toFun_orbit (G : StronglyContUnitaryGroup H) (A : UnboundedOperator H)
    (hA : G.generator = A) (x : A.domain) (t : ℝ) :
    A.toFun ⟨(G.U t).toClm x, G.orbit_mem_domain A hA x t⟩ = (G.U t).toClm (A.toFun x) := by
  subst hA; exact G.generator_commutes_value t x

/-- `hasDerivAt_orbit` transported along `G.generator = A`. -/
theorem hasDerivAt_orbit_of_generator_eq (G : StronglyContUnitaryGroup H)
    (A : UnboundedOperator H) (hA : G.generator = A) (x : A.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H)) (Complex.I • (G.U t).toClm (A.toFun x)) t := by
  subst hA; exact G.hasDerivAt_orbit x t

/-- **Group-from-generator uniqueness, pointwise form.** Two strongly continuous unitary
groups with the same generator agree on every vector.

Proof. Let `A` be the common generator. For `y ∈ D(A)`, `w(s) = U₁(s)y − U₂(s)y` stays in
`D(A)`, satisfies `w' = i·A w`, and `φ(s) = ⟪w(s), w(s)⟫` has derivative
`⟪w, i·Aw⟫ + ⟪i·Aw, w⟫ = i⟪w, Aw⟫ − i⟪Aw, w⟫ = 0` because `A` is symmetric. So `φ` is
constant, `φ(0) = 0`, hence `w ≡ 0`. Both `U₁(t)`, `U₂(t)` are continuous linear and agree on
the dense `D(A)`, hence everywhere. No functional calculus, no Hille–Yosida. -/
theorem toClm_apply_eq_of_generator_eq (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator = G₂.generator) (t : ℝ) (x : H) :
    (G₁.U t).toClm x = (G₂.U t).toClm x := by
  set A := G₁.generator with hA_def
  have hA₁ : G₁.generator = A := rfl
  have hA₂ : G₂.generator = A := h.symm
  have hsymA : A.IsSymmetric := G₁.generator_isSymmetric
  -- Step 1: agreement on D(A)
  have hdom : ∀ (y : A.domain) (s : ℝ), (G₁.U s).toClm y = (G₂.U s).toClm y := by
    intro y
    let w : ℝ → H := fun s => (G₁.U s).toClm y - (G₂.U s).toClm y
    have hw_mem : ∀ s, w s ∈ A.domain := fun s =>
      A.domain.sub_mem (G₁.orbit_mem_domain A hA₁ y s) (G₂.orbit_mem_domain A hA₂ y s)
    have hAw : ∀ s, A.toFun ⟨w s, hw_mem s⟩ =
        (G₁.U s).toClm (A.toFun y) - (G₂.U s).toClm (A.toFun y) := by
      intro s
      have hsplit : (⟨w s, hw_mem s⟩ : A.domain) =
          ⟨(G₁.U s).toClm y, G₁.orbit_mem_domain A hA₁ y s⟩ -
            ⟨(G₂.U s).toClm y, G₂.orbit_mem_domain A hA₂ y s⟩ := rfl
      rw [hsplit, map_sub, G₁.toFun_orbit A hA₁ y s, G₂.toFun_orbit A hA₂ y s]
    have hw_deriv : ∀ s, HasDerivAt w (Complex.I • A.toFun ⟨w s, hw_mem s⟩) s := by
      intro s
      rw [hAw s, smul_sub]
      exact (G₁.hasDerivAt_orbit_of_generator_eq A hA₁ y s).sub
        (G₂.hasDerivAt_orbit_of_generator_eq A hA₂ y s)
    have hφ_deriv : ∀ s, HasDerivAt (fun s => @inner ℂ H _ (w s) (w s)) 0 s := by
      intro s
      refine ((hw_deriv s).inner ℂ (hw_deriv s)).congr_deriv ?_
      rw [inner_smul_right, inner_smul_left, Complex.conj_I]
      have hsym : @inner ℂ H _ (A.toFun ⟨w s, hw_mem s⟩) (w s) =
          @inner ℂ H _ (w s) (A.toFun ⟨w s, hw_mem s⟩) :=
        hsymA ⟨w s, hw_mem s⟩ ⟨w s, hw_mem s⟩
      rw [hsym]; ring
    have hφ_const : ∀ s, @inner ℂ H _ (w s) (w s) = @inner ℂ H _ (w 0) (w 0) := fun s =>
      is_const_of_deriv_eq_zero (fun s => (hφ_deriv s).differentiableAt)
        (fun s => (hφ_deriv s).deriv) s 0
    have hw0 : w 0 = 0 := by
      show (G₁.U 0).toClm y - (G₂.U 0).toClm y = 0
      rw [G₁.map_zero, G₂.map_zero, sub_self]
    intro s
    have hφs : @inner ℂ H _ (w s) (w s) = 0 := by rw [hφ_const s, hw0, inner_zero_left]
    have hws : (G₁.U s).toClm y - (G₂.U s).toClm y = 0 := inner_self_eq_zero.mp hφs
    exact sub_eq_zero.mp hws
  -- Step 2: density
  have hclm : (G₁.U t).toClm = (G₂.U t).toClm := by
    apply ContinuousLinearMap.ext_on (s := (A.domain : Set H))
    · rw [Submodule.span_eq]; exact A.domain_dense
    · intro y hy; exact hdom ⟨y, hy⟩ t
  rw [hclm]

/-- **Group-from-generator uniqueness.** Two strongly continuous unitary groups with the same
generator are equal. -/
theorem eq_of_generator_eq (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator = G₂.generator) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

/-- The generator map `G ↦ G.generator` is injective. -/
theorem generator_injective :
    Function.Injective (StronglyContUnitaryGroup.generator : StronglyContUnitaryGroup H → _) :=
  fun G₁ G₂ h => eq_of_generator_eq G₁ G₂ h

/-! ### Non-degeneracy witness

Two distinct strongly continuous unitary groups on `ℂ`, so the uniqueness theorem above is a
statement about a type with at least two inhabitants. -/

/-- The trivial unitary group on `ℂ`: `U(t) = 1` for every `t`. -/
def trivialGroup : StronglyContUnitaryGroup ℂ where
  U _ := UnitaryOp.one
  map_zero := rfl
  map_add _ _ := by ext; simp [UnitaryOp.one]
  strong_continuity _ := continuous_const

/-- The phase `e^{it}` as a unitary operator on `ℂ`. -/
noncomputable def phaseUnitary (t : ℝ) : UnitaryOp ℂ where
  toClm := Complex.exp ((t : ℂ) * Complex.I) • ContinuousLinearMap.id ℂ ℂ
  inner_preserving x y := by
    have hn : ‖Complex.exp ((t : ℂ) * Complex.I)‖ = 1 := Complex.norm_exp_ofReal_mul_I t
    have hz : Complex.exp ((t : ℂ) * Complex.I) *
        (starRingEnd ℂ) (Complex.exp ((t : ℂ) * Complex.I)) = 1 := by
      rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, hn]; norm_num
    simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply,
      inner_smul_left, inner_smul_right, ← mul_assoc, hz, one_mul]
  surjective y := ⟨Complex.exp (-(t : ℂ) * Complex.I) • y, by
    simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply, smul_smul,
      ← Complex.exp_add]
    rw [show (t : ℂ) * Complex.I + -(t : ℂ) * Complex.I = 0 by ring, Complex.exp_zero, one_smul]⟩

/-- The phase group `U(t) = e^{it}` on `ℂ`. -/
noncomputable def phaseGroup : StronglyContUnitaryGroup ℂ where
  U := phaseUnitary
  map_zero := by
    apply UnitaryOp.ext'
    simp [phaseUnitary, UnitaryOp.one]
  map_add s t := by
    ext
    simp only [phaseUnitary, ContinuousLinearMap.comp_apply, ContinuousLinearMap.smul_apply,
      ContinuousLinearMap.id_apply, smul_smul, ← Complex.exp_add]
    congr 2
    push_cast
    ring
  strong_continuity x := by
    simp only [phaseUnitary, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply]
    exact (Complex.continuous_exp.comp (Complex.continuous_ofReal.mul continuous_const)).smul
      continuous_const

/-- The phase group and the trivial group differ: at `t = π` they send `1` to `-1` and `1`. -/
theorem phaseGroup_ne_trivialGroup : phaseGroup ≠ trivialGroup := by
  intro heq
  have h := congrArg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) heq
  norm_num [phaseGroup, phaseUnitary, trivialGroup, UnitaryOp.one, Complex.exp_pi_mul_I] at h

/-- Non-degeneracy witness for the uniqueness theorem: the type of groups has two distinct
inhabitants, so `eq_of_generator_eq` is not vacuous. -/
theorem exists_distinct_pair : ∃ G₁ G₂ : StronglyContUnitaryGroup ℂ, G₁ ≠ G₂ :=
  ⟨phaseGroup, trivialGroup, phaseGroup_ne_trivialGroup⟩

end StronglyContUnitaryGroup

/-- The Borel PVM of a self-adjoint operator, as produced by the bounded-transform lift. -/
noncomputable abbrev stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) : BorelPVM H :=
  BoundedTransformLift.spectralBorelPVMUnbounded A.val A.property

/-- **`A = ∫ λ dE_A`** for the lifted Borel PVM of a self-adjoint `A`. -/
theorem val_eq_unbOperatorB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    A.val = BorelPVM.unbOperatorB (stoneSpectralPVMB A) idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW A.val A.property _
    (BoundedTransformLift.representsBW_lift A.val A.property)

/-- **The generator of the Borel-grade Stone group of `E_A` is `A`.** -/
theorem generator_stoneGroupB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (BorelPVM.stoneGroupB (stoneSpectralPVMB A)).generator = A.val := by
  rw [BorelPVM.generator_stoneGroupB]
  exact (val_eq_unbOperatorB_stoneSpectralPVMB A).symm

/-- **The Stone bijection at Borel grade**: self-adjoint operators `≃` strongly continuous
one-parameter unitary groups, `A ↦ e^{itA} := ∫ e^{itλ} dE_A(λ)`, inverse `G ↦ generator G`. -/
noncomputable def stonesEquivB [Nontrivial H] :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H where
  toFun A := BorelPVM.stoneGroupB (stoneSpectralPVMB A)
  invFun G := ⟨G.generator, stones_theorem_reverse G⟩
  left_inv A := Subtype.ext (generator_stoneGroupB_stoneSpectralPVMB A)
  right_inv G := StronglyContUnitaryGroup.eq_of_generator_eq _ G
    (generator_stoneGroupB_stoneSpectralPVMB ⟨G.generator, stones_theorem_reverse G⟩)

theorem stonesEquivB_apply [Nontrivial H] (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    stonesEquivB A = BorelPVM.stoneGroupB (stoneSpectralPVMB A) := rfl

theorem stonesEquivB_symm_apply [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    (stonesEquivB.symm G).val = G.generator := rfl

/-- The generator of `stonesEquivB A` is `A`. -/
theorem stonesEquivB_generator [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (stonesEquivB A).generator = A.val :=
  generator_stoneGroupB_stoneSpectralPVMB A

/-- **The all-sets spectral unitary group IS the Borel-grade Stone group of its
restriction** (STONE-01, both halves; born identified): for every legacy `SpectralMeasure`,
`spectralUnitaryGroup E t = stoneUnitaryB E.pvm.toBorelPVM t`. -/
theorem spectralUnitaryGroup_eq_stoneUnitaryB (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryGroup E t = BorelPVM.stoneUnitaryB E.pvm.toBorelPVM t := by
  apply UnitaryOp.ext'
  show spectralUnitaryOp E t = BorelPVM.stoneOpB E.pvm.toBorelPVM t
  rw [spectralUnitaryOp_eq_offDiagOpB,
    BorelPVM.stoneOpB_eq_offDiagOpB E.pvm.toBorelPVM t (expFun_measurable t)
      (expFun_bdd t).choose_spec]

end StonePortB

/-- **PROVED (session 913) — formerly a Mathlib-debt axiom (session 250; iter-12
    restated 2026-04-28):** Stone's theorem bijection in the nontrivial case.

    **Statement (unchanged).** `¬ Subsingleton H → StonesBijectionNontrivialProperty H _hH`,
    character for character the axiom's: the retirement replaces `axiom X : T` by
    `theorem X : T := …`, as `docs/AXIOM-DISCHARGE-PROTOCOL.md`:79 prescribes. The `_axiom`
    suffix of the name is historical.

    For a complete complex Hilbert space `H` that is **not** a subsingleton, there is a
    bijection `Φ : {A : UnboundedOperator H // A.IsSelfAdjoint} ≃ StronglyContUnitaryGroup H`
    whose inverse lands in self-adjoint operators and whose forward image of `A` has
    generator `A`. Classical result of M. H. Stone, *Ann. Math.* 33 (1932) 643-648;
    cf. Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I (1980), Thm VIII.8.

    **Proof (s913, charter Layer 1).** `Φ := stonesEquivB` (section `StonePortB` above):
    `A ↦ ∫ e^{itλ} dE_A(λ)` with `E_A` the Borel PVM of `A`, inverse `G ↦ G.generator`.
    Reverse-direction self-adjointness is `stones_theorem_reverse` (the subtype property of
    `Φ.symm G`); forward generator agreement is `BorelPVM.generator_stoneGroupB` composed with
    `A = ∫ λ dE_A`; bijectivity uses group-from-generator uniqueness
    (`StronglyContUnitaryGroup.eq_of_generator_eq`). The `¬ Subsingleton H` gate becomes the
    `[Nontrivial H]` of the bounded-transform lift (`not_subsingleton_iff_nontrivial`).
    `#print axioms` is the kernel three; `assert_axiom_retired` and `assert_pure_kernel` in
    `PhysProof.lean` pin both facts from the root, where they cannot pass vacuously.

    **History.** Session 250 introduced the axiom to close the nontrivial branch of
    `stones_theorem_unconditional`. Iter-12 (2026-04-28) retyped its conclusion as the named
    property `StonesBijectionNontrivialProperty`. Session 336 tried to decompose it into a
    quotient-convergence axiom and a uniqueness axiom and kept it bundled (postmortem below,
    corrected). The s397 charter made its retirement an in-house build item. From s904 the
    forward direction was proved over the legacy all-sets `SpectralMeasure`
    (`stones_theorem_forward_borel_unconditional`), which could not take the Borel PVM of
    `spectral_theoremB_operator` (no Borel→all-sets constructor exists); what the axiom still
    stood for was a Borel-grade Stone port and uniqueness from the generator, both proved
    in section `StonePortB` (s913).

    References:
    - Stone, *Ann. Math.* 33 (1932), 643-648.
    - Reed & Simon Vol. I, Theorem VIII.8.
    - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*
      (Springer 2012), Theorem 6.1. -/
theorem stones_theorem_bijection_nontrivial_axiom
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A => stonesEquivB_generator A⟩

/-! ### Inline checks for the Stone bijection (s913) -/

section StoneChecksB

/-- The proved statement has the axiom's type, definitionally. -/
example (hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H hH :=
  stones_theorem_bijection_nontrivial_axiom hH

/-- The round trip on the group side is the identity. -/
example [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    stonesEquivB (stonesEquivB.symm G) = G := stonesEquivB.apply_symm_apply G

/-- The round trip on the operator side is the identity. -/
example [Nontrivial H] (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    stonesEquivB.symm (stonesEquivB A) = A := stonesEquivB.symm_apply_apply A

/-- Non-degeneracy on `ℂ`: the two distinct groups of the "uniq" unit have distinct
generators, so the operator side of the bijection has at least two inhabitants. -/
example : StronglyContUnitaryGroup.phaseGroup.generator ≠
    StronglyContUnitaryGroup.trivialGroup.generator := fun h =>
  StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    (StronglyContUnitaryGroup.eq_of_generator_eq _ _ h)

end StoneChecksB

/-! ## The Mac line's Borel-grade Stone construction (Mac seat, 2026-10-03 and 2026-10-04)

Two sessions of the Mac seat, 2026-10-03 and 2026-10-04 (commits `68b72f3cb`, `3af4a3c40` on the
sourcehut line),
retired `stones_theorem_bijection_nontrivial_axiom` independently of section `StonePortB` above.
The two lines were merged with main's declarations canonical. This section carries every
declaration of the Mac line that main lacked, under the Mac line's names and with its proofs, and
ties each object to main's.

* **The same objects.** `BorelPVM.expOp` and `BorelPVM.unitaryGroup` ARE `BorelPVM.stoneOpB` and
  `BorelPVM.stoneGroupB` (`expOp_eq_stoneOpB`, `unitaryGroup_eq_stoneGroupB`, both `rfl`), so the
  `expOp_*` lemmas, `unitaryGroup_quotient_tendsto` and `mem_unitaryGroup_generator_domain` have
  the statements of main's `stoneOpB_*`, `tendsto_stoneGroupB_diffQuot` and
  `generator_stoneGroupB_domain`. `stoneQuotFun_L2` is main's measure-generic
  `stoneQuotFun_L2_tendsto` at the scalar spectral measure; `unitaryGroup_quotient_eq` is main's
  `stoneGroupB_diffQuot_eq_offDiagOpB` with another proof of the symbol bound;
  `StronglyContUnitaryGroup.hasDerivAt_apply` has the statement of `hasDerivAt_orbit`;
  `stones_theorem_forward_nativeBorel` is the existential form of `stonesEquivB_generator`.
  Each identification other than the `expOp_*` lemmas (immediate from `expOp_eq_stoneOpB`) is
  checked below.
* **Content main lacked.** `BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` (scalar `L²` convergence of
  the symbols gives strong convergence of the bounded calculus to the unbounded one);
  `UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension` (a self-adjoint operator has no
  proper symmetric extension), and through it a second proof of the generator identification:
  `BorelPVM.unitaryGroup_generator` obtains the inclusion of the generator's domain in the
  second-moment domain from maximality, where `BorelPVM.generator_stoneGroupB` uses Fatou;
  `StronglyContUnitaryGroup.hasDerivAt_apply_generator` (the orbit equation with derivative
  `i A (U(t) x)`).
* **Controls.** On the private scalar phase groups `scalarPhaseGroup a` (`U(t) = e^{iat}` on `ℂ`):
  `StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne` (equal generator DOMAINS do not
  determine the group) and `exists_full_domain_nonzero_generator` (the generator of `e^{it}` sends
  `1` to `1`: sign convention). `scalarPhaseGroup 0` and `scalarPhaseGroup 1` are main's
  `trivialGroup` and `phaseGroup`.

Both lines declared `StronglyContUnitaryGroup.eq_of_generator_eq`, `generator_injective` and
`BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` with the same statement; main's declarations stand. The
last has main's argument order, which is the one edit to a Mac proof in this section (inside
`offDiagOpB_tendsto_unbOpB_of_L2`, which the Mac line kept in `BorelGradeUnbounded.lean` and which
lives here because main's `norm_offDiagOpB_sub_unbOpB_sq` does). The Mac line's proofs of
uniqueness and of the bijection are kept as kernel-checked `example`s at the end. The Mac
line's guard `assert_not_axiom stones_theorem_unconditional uses
stones_theorem_bijection_nontrivial_axiom` is not carried: its second argument is a theorem on
both lines and `assert_not_axiom` reads axiom closures only, so it could not fail;
`assert_axiom_retired` and `assert_pure_kernel` on the same names (root module) can. -/

section StoneNativeBorelMac

/-! ### The orbit equation on the generator domain (Mac seat, 2026-10-03) -/

namespace StronglyContUnitaryGroup

/-- A state in the generator domain has a differentiable orbit, with velocity
`i U(t) A x`. The factor `i` comes from the defining quotient `(U(h)x - x)/(ih)`.
Only the group law, strong continuity, and that quotient limit are used.

This is the time-evolution equation on the domain of the Hamiltonian; no
boundedness of the generator is assumed. Reference: Reed & Simon I, VIII.8. -/
theorem hasDerivAt_apply (G : StronglyContUnitaryGroup H)
    (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := by
  apply hasDerivAt_iff_tendsto_slope_zero.mpr
  have hlim := ((G.U t).toClm.continuous.tendsto _).comp
    (x.property.choose_spec.const_smul Complex.I)
  have heq : ∀ s : ℝ,
      s⁻¹ • ((G.U (t + s)).toClm (x : H) - (G.U t).toClm (x : H)) =
      (G.U t).toClm (Complex.I • (((s : ℂ) * Complex.I)⁻¹ •
        ((G.U s).toClm (x : H) - (x : H)))) := by
    intro s
    rw [G.map_add, ContinuousLinearMap.comp_apply, ← map_sub]
    rw [← (G.U t).toClm.map_smul_of_tower]
    congr 1
    rw [smul_smul, mul_inv_rev, ← mul_assoc, mul_inv_cancel₀ Complex.I_ne_zero, one_mul]
    rw [← Complex.ofReal_inv, Complex.coe_smul]
  simp_rw [heq]
  change Filter.Tendsto _ _
    (nhds ((G.U t).toClm (Complex.I • G.generator.toFun x))) at hlim
  simpa only [Function.comp_def, map_smul] using hlim

/-- The orbit derivative is `i A (U(t)x)`, with domain invariance providing the
domain witness. This form of the evolution equation permits comparison of
different groups with the same generator. Reference: Reed & Simon I, VIII.8. -/
theorem hasDerivAt_apply_generator (G : StronglyContUnitaryGroup H)
    (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • G.generator.toFun
        ⟨(G.U t).toClm (x : H), G.generator_domain_invariant t x x.property⟩) t := by
  rw [G.generator_commutes_value]
  exact G.hasDerivAt_apply x t

#check @hasDerivAt_apply
#check @hasDerivAt_apply_generator
#check @eq_of_generator_eq
#check @generator_injective

end StronglyContUnitaryGroup

/-! ### Concrete controls for generator uniqueness

The scalar phase motions on the nontrivial Hilbert space `ℂ` certify that the
hypotheses are inhabited, check the generator sign, and refute the weakened
claim that equal domains alone determine the group. These controls are local
constructions; they do not use the full Stone bijection.
-/

private def scalarPhaseGroup (a : ℝ) : StronglyContUnitaryGroup ℂ where
  U t := {
    toClm := expFun t a • ContinuousLinearMap.id ℂ ℂ
    inner_preserving := by
      intro x y
      change inner ℂ (expFun t a • x) (expFun t a • y) = inner ℂ x y
      rw [inner_smul_left, inner_smul_right, ← mul_assoc]
      have h := congr_fun (expFun_conj_mul t) a
      change starRingEnd ℂ (expFun t a) * expFun t a = 1 at h
      rw [h, one_mul]
    surjective := by
      intro y
      refine ⟨expFun (-t) a • y, ?_⟩
      change expFun t a • (expFun (-t) a • y) = y
      rw [smul_smul]
      have h := congr_fun (expFun_mul t (-t)) a
      change expFun t a * expFun (-t) a = expFun (t + -t) a at h
      rw [h, add_neg_cancel, expFun_zero, one_smul]
  }
  map_zero := by
    apply UnitaryOp.ext'
    change expFun 0 a • ContinuousLinearMap.id ℂ ℂ = ContinuousLinearMap.id ℂ ℂ
    rw [expFun_zero, one_smul]
  map_add s t := by
    apply ContinuousLinearMap.ext
    intro z
    change expFun (s + t) a • z = expFun s a • (expFun t a • z)
    rw [smul_smul]
    have h := congr_fun (expFun_mul s t) a
    change expFun s a * expFun t a = expFun (s + t) a at h
    rw [h]
  strong_continuity := by
    intro z
    change Continuous (fun t : ℝ => Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) • z)
    exact (Complex.continuous_exp.comp
      ((continuous_const.mul Complex.continuous_ofReal).mul_const (a : ℂ))).smul continuous_const

private theorem scalarPhaseGroup_quotient (a : ℝ) (z : ℂ) :
    Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
        (((scalarPhaseGroup a).U t).toClm z - z))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((a : ℂ) * z)) := by
  apply ((exp_diff_quot_tendsto a).mul_const z).congr
  intro t
  change (Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) - 1) /
      (Complex.I * (t : ℂ)) * z =
    ((t : ℂ) * Complex.I)⁻¹ *
      (Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) * z - z)
  rw [div_eq_mul_inv, mul_comm (t : ℂ) Complex.I]
  ring

private theorem scalarPhaseGroup_mem_domain (a : ℝ) (z : ℂ) :
    z ∈ (scalarPhaseGroup a).generator.domain :=
  ⟨(a : ℂ) * z, scalarPhaseGroup_quotient a z⟩

private theorem scalarPhaseGroup_generator_apply (a : ℝ) (z : ℂ) :
    (scalarPhaseGroup a).generator.toFun ⟨z, scalarPhaseGroup_mem_domain a z⟩ =
      (a : ℂ) * z := by
  exact tendsto_nhds_unique (scalarPhaseGroup_mem_domain a z).choose_spec
    (scalarPhaseGroup_quotient a z)

private theorem scalarPhaseGroup_domain (a : ℝ) :
    (scalarPhaseGroup a).generator.domain = ⊤ := by
  apply top_unique
  intro z _
  exact scalarPhaseGroup_mem_domain a z

private theorem scalarPhaseGroup_zero_ne_one : scalarPhaseGroup 0 ≠ scalarPhaseGroup 1 := by
  intro h
  have h' := congr_arg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) h
  have hexp : Complex.exp (Complex.I * (Real.pi : ℂ)) = -1 := by
    rw [mul_comm]
    exact Complex.exp_pi_mul_I
  norm_num [scalarPhaseGroup, expFun, hexp] at h'

/-- Equal generator domains alone do not determine the motion: the stationary
and unit-speed scalar phase groups both have domain `ℂ`, but differ at `t = π`.
This is a concrete control for the value-agreement hypothesis in uniqueness. -/
theorem StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne :
    ∃ G K : StronglyContUnitaryGroup ℂ,
      G.generator.domain = K.generator.domain ∧ G ≠ K := by
  exact ⟨scalarPhaseGroup 0, scalarPhaseGroup 1,
    (scalarPhaseGroup_domain 0).trans (scalarPhaseGroup_domain 1).symm,
    scalarPhaseGroup_zero_ne_one⟩

/-- A nontrivial instance of the uniqueness hypotheses: scalar phase evolution
on `ℂ` has full generator domain, and its generator sends the vector `1` to `1`.
The generator sign convention and the nonzero carrier are checked concretely. -/
theorem StronglyContUnitaryGroup.exists_full_domain_nonzero_generator :
    ∃ (G : StronglyContUnitaryGroup ℂ) (hx : (1 : ℂ) ∈ G.generator.domain),
      G.generator.domain = ⊤ ∧ G.generator.toFun ⟨1, hx⟩ = 1 := by
  refine ⟨scalarPhaseGroup 1, scalarPhaseGroup_mem_domain 1 1, scalarPhaseGroup_domain 1, ?_⟩
  simpa using scalarPhaseGroup_generator_apply 1 1

example : (scalarPhaseGroup 1).generator.toFun ⟨(1 : ℂ), scalarPhaseGroup_mem_domain 1 1⟩ = 1 := by
  simpa using scalarPhaseGroup_generator_apply 1 1

-- Positive control: identify an arbitrary evolution from its scalar generator.
-- This invokes uniqueness on concrete operator data, rather than self-equality.
example (G : StronglyContUnitaryGroup ℂ) (a : ℝ)
    (hdom : G.generator.domain = ⊤)
    (hval : ∀ x : G.generator.domain, G.generator.toFun x = (a : ℂ) * (x : ℂ))
    (t : ℝ) (z : ℂ) :
    (G.U t).toClm z = expFun t a * z := by
  have hgen : G.generator = (scalarPhaseGroup a).generator := by
    apply UnboundedOperator.ext
    ext p
    constructor
    · rintro ⟨x, rfl⟩
      refine ⟨⟨(x : ℂ), scalarPhaseGroup_mem_domain a x⟩, ?_⟩
      simp only [hval, scalarPhaseGroup_generator_apply]
    · rintro ⟨x, rfl⟩
      have hx : (x : ℂ) ∈ G.generator.domain := by rw [hdom]; trivial
      refine ⟨⟨(x : ℂ), hx⟩, ?_⟩
      congr 1
      rw [hval]
      exact (scalarPhaseGroup_generator_apply a x).symm
  rw [G.eq_of_generator_eq (scalarPhaseGroup a) hgen]
  rfl

/-! ### Scalar `L²` convergence gives strong convergence (Mac seat, 2026-10-04)

In the Mac line this lemma sat in `BorelGradeUnbounded.lean`, next to its own copy of
`norm_offDiagOpB_sub_unbOpB_sq`; here it follows main's copy (section `StonePortB`). -/

namespace BorelPVM

open Filter

/-- Scalar `L²` convergence to a possibly unbounded symbol gives strong
convergence of the bounded spectral integrals on the symbol's domain. -/
theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
    {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
    (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
      l (nhds 0)) :
    Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
      (nhds (unbOpB E f hf x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have h := (Real.continuous_sqrt.tendsto 0).comp hL2
  simp only [Real.sqrt_zero] at h
  convert h using 1
  funext i
  dsimp only [Function.comp_apply]
  rw [← norm_offDiagOpB_sub_unbOpB_sq E f (g i) hf (hg i) (hgb i) hx,
    Real.sqrt_sq (norm_nonneg _)]

#check @offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2

end BorelPVM

/-! ### Stone's construction directly from a Borel PVM

Only Borel sets are used. The bounded calculus supplies the exponential group;
its scalar isometry and dominated convergence identify the generator on the
entire square-integrability domain. Symmetry and self-adjointness give the
reverse inclusion, so the result is equality of operators, including domains.
Reference: Stone's theorem, Theorem 1.1 in Linares's spectral theory notes,
https://w3.impa.br/~linares/teoria-espectral-2020/notes-2020/stone%20theorem.pdf.
-/

namespace BorelPVM

open Filter

/-- The spectral exponential has modulus one at every real spectral value. -/
theorem expFun_norm (t s : ℝ) : ‖expFun t s‖ = 1 := by
  simp [expFun, Complex.norm_exp, Complex.mul_re, Complex.mul_im]

/-- `exp(itA)` constructed from a genuine Borel PVM, with no all-sets extension. -/
noncomputable def expOp (E : BorelPVM H) (t : ℝ) : H →L[ℂ] H :=
  offDiagOpB E (expFun t) (expFun_measurable t) (fun s => (expFun_norm t s).le)

theorem expOp_zero (E : BorelPVM H) : expOp E 0 = 1 := by
  unfold expOp
  rw [offDiagOpB_congr E expFun_zero _ _ measurable_const (fun _ => le_rfl),
    offDiagOpB_one]

theorem expOp_comp (E : BorelPVM H) (s t : ℝ) :
    (expOp E s).comp (expOp E t) = expOp E (s + t) := by
  have hp : ∀ r, ‖expFun t r * expFun s r‖ ≤ 1 := fun r => by
    rw [norm_mul, expFun_norm, expFun_norm, one_mul]
  unfold expOp
  rw [offDiagOpB_mul E _ _ _ _ _ _ ((expFun_measurable t).mul (expFun_measurable s)) hp]
  apply offDiagOpB_congr
  exact (expFun_mul t s).trans (congrArg expFun (add_comm t s))

theorem expOp_adjoint (E : BorelPVM H) (t : ℝ) :
    ContinuousLinearMap.adjoint (expOp E t) = expOp E (-t) := by
  unfold expOp
  rw [offDiagOpB_adjoint]
  exact offDiagOpB_congr E (expFun_conj t) _ _ _ _

theorem expOp_inner_preserving (E : BorelPVM H) (t : ℝ) (x y : H) :
    @inner ℂ H _ (expOp E t x) (expOp E t y) = @inner ℂ H _ x y := by
  rw [← ContinuousLinearMap.adjoint_inner_right, expOp_adjoint]
  change @inner ℂ H _ x (((expOp E (-t)).comp (expOp E t)) y) = _
  rw [expOp_comp, neg_add_cancel, expOp_zero]
  rfl

theorem expOp_surjective (E : BorelPVM H) (t : ℝ) : Function.Surjective (expOp E t) := by
  intro y
  refine ⟨expOp E (-t) y, ?_⟩
  change ((expOp E t).comp (expOp E (-t))) y = y
  rw [expOp_comp, add_neg_cancel, expOp_zero]
  rfl

/-- Strong continuity follows from the scalar spectral isometry and the bound
`|exp(itλ) - exp(isλ)|² ≤ 4`, valid on every vector's finite scalar measure. -/
theorem expOp_strong_continuity (E : BorelPVM H) (x : H) :
    Continuous (fun t => expOp E t x) := by
  rw [continuous_iff_continuousAt]
  intro a
  have hL2 : Tendsto (fun t => ∫ r, ‖expFun t r - expFun a r‖ ^ 2
      ∂(scalarPVMMeasureB E x)) (nhds a) (nhds 0) := by
    have h := tendsto_integral_filter_of_dominated_convergence
      (μ := scalarPVMMeasureB E x) (l := nhds a)
      (F := fun t r => ‖expFun t r - expFun a r‖ ^ 2)
      (f := fun _ => (0 : ℝ)) (bound := fun _ => (4 : ℝ))
      (Eventually.of_forall fun t =>
        (((expFun_measurable t).sub (expFun_measurable a)).norm.pow_const 2).aestronglyMeasurable)
      (Eventually.of_forall fun t => Eventually.of_forall fun r => by
        rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
        have hb : ‖expFun t r - expFun a r‖ ≤ 2 := by
          simpa only [expFun_norm, one_add_one_eq_two] using norm_sub_le (expFun t r) (expFun a r)
        nlinarith [norm_nonneg (expFun t r - expFun a r)])
      (integrable_const 4)
      (Eventually.of_forall fun r => by
        have hc : Continuous (fun t : ℝ => expFun t r) := by unfold expFun; fun_prop
        simpa using (((hc.tendsto a).sub_const (expFun a r)).norm).pow 2)
    simpa using h
  have h := offDiagOpB_tendsto_unbOpB_of_L2 E expFun (fun _ => 1)
    expFun_measurable (fun t r => (expFun_norm t r).le)
    (expFun a) (expFun_measurable a)
    (mem_unbDomainB_of_bounded E (expFun_measurable a) (fun r => (expFun_norm a r).le) x) hL2
  rw [unbOpB_eq_offDiagOpB E (expFun a) (expFun_measurable a)
    (fun r => (expFun_norm a r).le)] at h
  exact h

/-- The strongly continuous spectral evolution of a Borel PVM. -/
noncomputable def unitaryGroup (E : BorelPVM H) : StronglyContUnitaryGroup H where
  U t := ⟨expOp E t, expOp_inner_preserving E t, expOp_surjective E t⟩
  map_zero := UnitaryOp.ext' (expOp_zero E)
  map_add s t := (expOp_comp E s t).symm
  strong_continuity := expOp_strong_continuity E

#check @unitaryGroup

/-- Scalar dominated convergence for the Stone quotient at Borel grade.
The majorant is `4λ²`; its integrability is precisely the operator domain. -/
theorem stoneQuotFun_L2 (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb (t s : ℝ) : ‖stoneQuotFun t s - idℂ s‖ ≤ 2 * |s| := by
    calc ‖stoneQuotFun t s - idℂ s‖ ≤ ‖stoneQuotFun t s‖ + ‖idℂ s‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
        simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using
          add_le_add (stoneQuotFun_norm_le_abs t s) (le_refl ‖idℂ s‖)
      _ = 2 * |s| := by ring
  have hint : Integrable (fun s : ℝ => (2 * |s|) ^ 2) (scalarPVMMeasureB E x) := by
    have hi : Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
      simpa only [mem_unbDomainB, norm_idℂ_sq] using hx
    convert hi.const_mul 4 using 1
    ext s
    rw [mul_pow, sq_abs]
    norm_num
  have h := tendsto_integral_filter_of_dominated_convergence
    (μ := scalarPVMMeasureB E x) (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun t s => ‖stoneQuotFun t s - idℂ s‖ ^ 2)
    (f := fun _ => (0 : ℝ)) (bound := fun s => (2 * |s|) ^ 2)
    (Eventually.of_forall fun t =>
      ((((stoneQuotFun_continuous t).sub Complex.continuous_ofReal).norm.pow 2).aestronglyMeasurable))
    (Eventually.of_forall fun t => Eventually.of_forall fun s => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    hint (Eventually.of_forall fun s => by
      simpa [idℂ] using (((stoneQuotFun_tendsto s).sub_const (s : ℂ)).norm).pow 2)
  simpa using h

theorem unitaryGroup_quotient_eq (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x) =
      offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
        (stoneQuotFun_bdd t).choose_spec x := by
  have hd : ∀ s, ‖expFun t s - (1 : ℂ)‖ ≤ 2 := fun s => by
    simpa only [expFun_norm, norm_one, one_add_one_eq_two] using norm_sub_le (expFun t s) (1 : ℂ)
  have hq : offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
      (stoneQuotFun_bdd t).choose_spec = ((t : ℂ) * Complex.I)⁻¹ • (expOp E t - 1) := by
    calc
      _ = ((t : ℂ) * Complex.I)⁻¹ •
          offDiagOpB E (fun s => expFun t s - 1)
            ((expFun_measurable t).fun_sub measurable_const) hd :=
        offDiagOpB_const_smul E (((t : ℂ) * Complex.I)⁻¹) (fun s => expFun t s - 1)
          ((expFun_measurable t).fun_sub measurable_const) hd
          (stoneQuotFun_continuous t).measurable (stoneQuotFun_bdd t).choose_spec
      _ = _ := by
        rw [offDiagOpB_sub E _ _ (expFun_measurable t) (fun s => (expFun_norm t s).le)
          measurable_const (fun _ => le_rfl) _ hd, offDiagOpB_one]
        rfl
  rw [hq]
  rfl

/-- Difference quotients converge strongly on the full second-moment domain. -/
theorem unitaryGroup_quotient_tendsto (E : BorelPVM H) {x : H}
    (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) := by
  have h := offDiagOpB_tendsto_unbOpB_of_L2 E stoneQuotFun
    (fun t => (stoneQuotFun_bdd t).choose) (fun t => (stoneQuotFun_continuous t).measurable)
    (fun t => (stoneQuotFun_bdd t).choose_spec) idℂ idℂ_measurable hx (stoneQuotFun_L2 E hx)
  exact h.congr fun t => (unitaryGroup_quotient_eq E t x).symm

end BorelPVM

/-- A self-adjoint operator has no proper symmetric extension. The graph
argument preserves the entire domain, not just the action on a dense core. -/
theorem UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
    {A B : UnboundedOperator H} (hA : A.IsSelfAdjoint) (hB : B.IsSymmetric)
    (hext : B.IsExtensionOf A) : B = A := by
  have hv : ∀ u : A.domain, ∃ hu : (u : H) ∈ B.domain, B.toFun ⟨u, hu⟩ = A.toFun u := by
    intro u
    obtain ⟨v, h⟩ := hext ⟨u, rfl⟩
    have hfst := congrArg Prod.fst h
    have hsnd := congrArg Prod.snd h
    rcases v with ⟨v, hv⟩
    dsimp at hfst hsnd
    subst v
    exact ⟨hv, hsnd⟩
  apply UnboundedOperator.ext
  apply Set.Subset.antisymm _ hext
  rintro _ ⟨x, rfl⟩
  have hxadj : (x : H) ∈ A.adjointDomain := by
    refine ⟨B.toFun x, fun u => ?_⟩
    obtain ⟨hu, hval⟩ := hv u
    rw [← hval]
    exact (hB x ⟨u, hu⟩).symm
  have hxA : (x : H) ∈ A.domain := by
    change (x : H) ∈ (A.domain : Set H)
    rw [hA.1]
    exact hxadj
  refine ⟨⟨x, hxA⟩, Prod.ext rfl ?_⟩
  apply A.domain_dense.eq_of_inner_left ℂ
  intro v hvA
  obtain ⟨hvB, hval⟩ := hv ⟨v, hvA⟩
  rw [hA.isSymmetric ⟨x, hxA⟩ ⟨v, hvA⟩, ← hval]
  exact (hB x ⟨v, hvB⟩).symm

namespace BorelPVM

/-- The generator of `∫ exp(itλ) dE` is exactly `∫ λ dE`, including its full
square-integrability domain. The inclusion from quotient convergence and the
reverse inclusion from maximal self-adjointness are both proved. -/
theorem unitaryGroup_generator (E : BorelPVM H) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable := by
  apply (unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real).eq_of_symmetric_extension
    (unitaryGroup E).generator_isSymmetric
  rintro _ ⟨x, rfl⟩
  have hlim := unitaryGroup_quotient_tendsto E x.property
  have hx : (x : H) ∈ (unitaryGroup E).generator.domain := ⟨_, hlim⟩
  refine ⟨⟨x, hx⟩, Prod.ext rfl ?_⟩
  exact tendsto_nhds_unique hx.choose_spec hlim

/-- The generator domain is the genuine finite second-moment domain. -/
theorem mem_unitaryGroup_generator_domain (E : BorelPVM H) (x : H) :
    x ∈ (unitaryGroup E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
  rw [unitaryGroup_generator]
  change x ∈ unbDomainB E idℂ ↔ _
  simp only [mem_unbDomainB, norm_idℂ_sq]

-- Positive control: the Dirac mass at 1 generates the identity operator.
example : (unitaryGroup (dirac 1 : BorelPVM ℂ)).generator = UnboundedOperator.idOp := by
  rw [unitaryGroup_generator, ← idOp_eq_unbOperatorB_dirac_one]

-- Negative control: reversing the spectral sign really changes the evolution.
example : unitaryGroup (dirac 1 : BorelPVM ℂ) ≠ unitaryGroup (dirac (-1)) := by
  intro h
  have hg := congrArg StronglyContUnitaryGroup.generator h
  rw [unitaryGroup_generator, unitaryGroup_generator, ← idOp_eq_unbOperatorB_dirac_one] at hg
  exact idOp_ne_unbOperatorB_dirac_neg hg

#check @unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.mem_unitaryGroup_generator_domain

end BorelPVM

/-- Every self-adjoint operator on a nontrivial Hilbert space is the exact
generator of its native Borel spectral evolution. -/
theorem stones_theorem_forward_nativeBorel [Nontrivial H]
    (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint) :
    ∃ G : StronglyContUnitaryGroup H, G.generator = A := by
  obtain ⟨E, ⟨_, hE⟩, _⟩ := BorelPVM.spectral_theoremB_operator A hsa
  exact ⟨BorelPVM.unitaryGroup E, (BorelPVM.unitaryGroup_generator E).trans hE.symm⟩

assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel


/-! ### The Mac line's objects are main's (identification) -/

namespace BorelPVM

/-- The Mac line's operator `expOp` IS main's `stoneOpB`: both are `offDiagOpB` at `e^{itλ}` with
bound `1`, and differ only in the proof term of the bound. -/
theorem expOp_eq_stoneOpB (E : BorelPVM H) (t : ℝ) : expOp E t = stoneOpB E t := rfl

/-- The Mac line's group `unitaryGroup` IS main's `stoneGroupB`. -/
theorem unitaryGroup_eq_stoneGroupB (E : BorelPVM H) : unitaryGroup E = stoneGroupB E := rfl

-- Each generator theorem proves the other's statement.
example (E : BorelPVM H) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable := generator_stoneGroupB E
example (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E idℂ idℂ_measurable := unitaryGroup_generator E
example (E : BorelPVM H) (x : H) :
    x ∈ (unitaryGroup E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := generator_stoneGroupB_domain E x
example (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Filter.Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) :=
  tendsto_stoneGroupB_diffQuot E hx
example (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Filter.Tendsto (fun t => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) :=
  stoneQuotFun_L2_tendsto _ ((mem_unbDomainB_idℂ_iff E x).mp hx)
example (t s : ℝ) : ‖expFun t s‖ = 1 := expFun_norm_one t s
example (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x) =
      offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
        (stoneQuotFun_bdd t).choose_spec x := by
  rw [unitaryGroup_eq_stoneGroupB, stoneGroupB_diffQuot_eq_offDiagOpB]
  exact congrArg (fun T : H →L[ℂ] H => T x)
    (offDiagOpB_bound_irrel E (stoneQuotFun t) _ _ _ _)

#check @expOp_eq_stoneOpB
#check @unitaryGroup_eq_stoneGroupB

end BorelPVM

-- `hasDerivAt_apply` has the statement of main's `hasDerivAt_orbit`.
example (G : StronglyContUnitaryGroup H) (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := G.hasDerivAt_orbit x t

-- The Mac line's scalar phase controls are main's `trivialGroup` and `phaseGroup`.
example : scalarPhaseGroup 0 = StronglyContUnitaryGroup.trivialGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  ext
  simp [scalarPhaseGroup, StronglyContUnitaryGroup.trivialGroup, UnitaryOp.one, expFun]
example : scalarPhaseGroup 1 = StronglyContUnitaryGroup.phaseGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  ext
  simp [scalarPhaseGroup, StronglyContUnitaryGroup.phaseGroup,
    StronglyContUnitaryGroup.phaseUnitary, expFun, mul_comm]

-- Any group with generator `A` is the value of main's bijection at `A`; in particular the
-- witness of `stones_theorem_forward_nativeBorel` is.
example [Nontrivial H] (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint)
    (G : StronglyContUnitaryGroup H) (hG : G.generator = A) : G = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _ (hG.trans (stonesEquivB_generator ⟨A, hsa⟩).symm)

-- An equivalence with the generator-agreement clause is `stonesEquivB`: the `Φ` of
-- `StonesBijectionNontrivialProperty` is unique, so both lines' proofs build the same map.
example [Nontrivial H]
    (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H)
    (hΦ : ∀ A, (Φ A).generator = A.val) : Φ = stonesEquivB :=
  Equiv.ext fun A => StronglyContUnitaryGroup.eq_of_generator_eq _ _
    ((hΦ A).trans (stonesEquivB_generator A).symm)

/-! ### The Mac line's proofs of the two statements both lines proved

Kept as `example`s: main's `StronglyContUnitaryGroup.eq_of_generator_eq` and
`stones_theorem_bijection_nontrivial_axiom` are the declarations; these are the Mac line's
derivations of the same statements (uniqueness through the cross overlap `⟪G(t)x, K(t)x⟫`; the
bijection through `Equiv.ofBijective` on the generator map). -/

namespace StronglyContUnitaryGroup


example (G K : StronglyContUnitaryGroup H)
    (hgen : G.generator = K.generator) : G = K := by
  have hvalue {A B : UnboundedOperator H} (h : A = B) (z : H)
      (hzA : z ∈ A.domain) (hzB : z ∈ B.domain) :
      A.toFun ⟨z, hzA⟩ = B.toFun ⟨z, hzB⟩ := by
    subst B
    rfl
  have hdom : G.generator.domain = K.generator.domain := congrArg UnboundedOperator.domain hgen
  have hOnDomain (x : G.generator.domain) (t : ℝ) :
      (G.U t).toClm (x : H) = (K.U t).toClm (x : H) := by
    have hxK : (x : H) ∈ K.generator.domain := hdom ▸ x.property
    have hderiv : ∀ s : ℝ, HasDerivAt
        (fun r : ℝ => @inner ℂ H _ ((G.U r).toClm (x : H)) ((K.U r).toClm (x : H)))
        0 s := by
      intro s
      have hKmem := K.generator_domain_invariant s x hxK
      have hGmem : (K.U s).toClm (x : H) ∈ G.generator.domain :=
        le_of_eq hdom.symm hKmem
      have hsym := G.generator_isSymmetric
        ⟨(G.U s).toClm (x : H), G.generator_domain_invariant s x x.property⟩
        ⟨(K.U s).toClm (x : H), hGmem⟩
      have hU := G.hasDerivAt_apply_generator x s
      have hV := K.hasDerivAt_apply_generator ⟨(x : H), hxK⟩ s
      convert hU.inner ℂ hV using 1
      rw [inner_smul_right, inner_smul_left, Complex.conj_I, ← hvalue hgen _ hGmem hKmem,
        hsym]
      ring
    have hinner := is_const_of_deriv_eq_zero (fun s => (hderiv s).differentiableAt)
      (fun s => (hderiv s).deriv) t 0
    simp only [G.map_zero, K.map_zero, UnitaryOp.one, ContinuousLinearMap.id_apply] at hinner
    have hnorm : ‖(G.U t).toClm (x : H) - (K.U t).toClm (x : H)‖ ^ 2 = 0 := by
      rw [norm_sub_sq (𝕜 := ℂ), hinner, (G.U t).norm_apply, (K.U t).norm_apply,
        inner_self_eq_norm_sq]
      ring
    exact sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hnorm))
  have hU : G.U = K.U := by
    funext t
    apply UnitaryOp.ext'
    ext x
    exact G.generator.domain_dense.induction
      (fun z hz => hOnDomain ⟨z, hz⟩ t)
      (isClosed_eq (G.U t).toClm.continuous (K.U t).toClm.continuous) x
  cases G
  cases K
  cases hU
  rfl


end StronglyContUnitaryGroup

example
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH := by
  classical
  letI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  let F : StronglyContUnitaryGroup H → {A : UnboundedOperator H // A.IsSelfAdjoint} :=
    fun G => ⟨G.generator, stones_theorem_reverse G⟩
  have hF : Function.Bijective F := by
    constructor
    · intro G K h
      exact StronglyContUnitaryGroup.generator_injective (congrArg Subtype.val h)
    · intro A
      obtain ⟨G, hG⟩ := stones_theorem_forward_nativeBorel A.val A.property
      exact ⟨G, Subtype.ext hG⟩
  let Ψ := Equiv.ofBijective F hF
  refine ⟨Ψ.symm, fun G => (Ψ G).property, ?_⟩
  intro A
  exact congrArg Subtype.val (Ψ.apply_symm_apply A)


/-! ### Guards for the Mac line's declarations -/

assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.generator_injective
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
#check @StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
#check @StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
assert_pure_kernel PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
assert_pure_kernel PhysProof.BorelPVM.expOp_eq_stoneOpB
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB

end StoneNativeBorelMac

/-! ### Session 336 decomposition attempt — POSTMORTEM

An attempt was made to decompose `stones_theorem_bijection_nontrivial_axiom`
into smaller, more localized axioms. The intended decomposition was:

* Use existing `spectral_theorem` axiom (gives unique spectral measure
  `E` for any self-adjoint `A`).
* Use existing `stones_theorem_reverse` (sorry-free) for the
  generator-is-self-adjoint direction.
* Introduce a new smaller axiom `stones_quotient_convergence_axiom` for
  the dominated-convergence step blocking `stones_theorem_forward_borel`.
* Introduce a new smaller axiom `stones_unitary_uniqueness_axiom` for
  the fact that two strongly continuous unitary groups with equal
  generators are equal.
* Compose into a real `theorem` for the bijection.

**Why this was abandoned (session 336).** The decomposed form has
*more axiomatic surface area* than the bundled form, not less:

1. The s336 postmortem held that `stones_unitary_uniqueness_axiom` (never
   declared) is essentially Stone's theorem in disguise: that showing
   `G₁.generator = G₂.generator → G₁ = G₂` requires either (i) the full
   spectral / Borel functional calculus or (ii) Stone-Hille-Yosida
   semigroup uniqueness. **Correction (s913).** That verdict is contested
   (audit 2026-09-03 U14__audit-003; `META/s912-unbounded-scope/PLAN.md`
   §3): uniqueness is elementary. For `x ∈ D(A)`, `w(t) = U₁(t)x − U₂(t)x`
   stays in `D(A)` (`generator_domain_invariant`) and satisfies
   `w' = iAw` (`generator_commutes_value` and the group law), so
   `d/dt‖w(t)‖² = 2 Re⟪w, iAw⟫ = 0` by symmetry of `A`; with `w(0) = 0` the
   groups agree on the dense `D(A)`, hence everywhere. No functional
   calculus and no Hille–Yosida. Kernel-checked since s913:
   `StronglyContUnitaryGroup.eq_of_generator_eq` (section `StonePortB`); the Mac
   seat proved the same statement independently through the constancy of the
   overlap `⟪U₁(t)x, U₂(t)x⟫` (kept as an `example` in section
   `StoneNativeBorelMac`).

2. The `stones_quotient_convergence_axiom` is the dominated-convergence
   step that `stones_theorem_forward_borel` already passes through as a
   conditional-form hypothesis. Lifting it to an axiom does not shrink
   the trust-level depth.

3. The bundled axiom `stones_theorem_bijection_nontrivial_axiom` covers
   exactly the spectral-theoretic content. Splitting it adds bridge
   plumbing without reducing what remains to be built. (This sentence said
   "the upstream Mathlib gap" until s913; there is no upstream gap on this
   road under the s397 charter.)

**Verdict (s336, superseded by the charter s397 and by s913):** the single
bundled axiom stayed until the in-house Borel-grade Stone port and generator
uniqueness landed; both did in s913 (section `StonePortB`), and
`stones_theorem_bijection_nontrivial_axiom` is a theorem. The
unbounded calculus it was waiting for is `BorelGradeUnbounded.lean` (s913),
not a Mathlib module; the s336 text named
`Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Unbounded` as the
upstream referent.

Estimated LOC for full retirement (s336 estimate, in-house since s397):
* ~80 LOC for the forward direction wiring (`spectralUnitaryGroup` +
  `spectralGenerator_extends_borel`/`_restriction` composed via
  `spectral_theorem`'s `∃!` witness).
* ~40 LOC for the `Equiv` plumbing (`Equiv.ofBijective` after proving
  injectivity from generator-uniqueness and surjectivity from forward
  existence).
-/

/-! ### Path β — sub-statements provable from any
`StonesBijectionNontrivialProperty` witness

The iter-12 upgrade of `StonesBijectionNontrivialProperty` enables several
pure-kernel theorems on the data extracted from any
`StonesBijectionNontrivialProperty H _hH` witness via existential projection.
The witness itself is now constructed by the theorem above. None of these
introduce new axioms.

These mirror the iter-6 / iter-11 Path β blocks for the Wightman
reconstruction and OS reconstruction properties: a stable property surface
that survives any eventual axiom retirement (the unbounded Borel functional
calculus is in-house since s913, `BorelGradeUnbounded.lean`; the Borel-grade
Stone port retired the axiom in s913, and the projections remain valid without
modification, now instantiated by a theorem).
-/

/-- **Path β: extract the Stone-bijection equivalence** from a
    `StonesBijectionNontrivialProperty` witness. Pure structural
    projection. -/
noncomputable def StonesBijectionNontrivialProperty.equiv
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH) :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
      StronglyContUnitaryGroup H :=
  h.choose

/-- **Path β: reverse-direction self-adjointness** of the extracted
    bijection. For every strongly continuous unitary group `G`, the
    operator `(equiv.symm G).val` is self-adjoint. -/
theorem StonesBijectionNontrivialProperty.equiv_symm_isSelfAdjoint
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (G : StronglyContUnitaryGroup H) :
    (h.equiv.symm G).val.IsSelfAdjoint :=
  h.choose_spec.1 G

/-- **Path β: forward-direction generator agreement** of the extracted
    bijection. For every self-adjoint operator `A`, the generator of the
    unitary group `equiv A` is `A.val` itself. -/
theorem StonesBijectionNontrivialProperty.equiv_generator
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (h.equiv A).generator = A.val :=
  h.choose_spec.2 A

/-- **Path β: the Stone bijection is bijective** as a function on the
    self-adjoint subtype. Pure structural consequence of the
    `Equiv` projection — `Equiv.bijective` ships in Mathlib. No
    additional axioms. -/
theorem StonesBijectionNontrivialProperty.equiv_bijective
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH) :
    Function.Bijective h.equiv :=
  h.equiv.bijective

/-- **Path β: the Stone bijection is injective.** Pure structural
    consequence of `Equiv.injective`. No additional axioms. -/
theorem StonesBijectionNontrivialProperty.equiv_injective
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH) :
    Function.Injective h.equiv :=
  h.equiv.injective

/-- **Path β: the Stone bijection is surjective.** Pure structural
    consequence of `Equiv.surjective`. No additional axioms. -/
theorem StonesBijectionNontrivialProperty.equiv_surjective
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH) :
    Function.Surjective h.equiv :=
  h.equiv.surjective

/-- **Path β: round-trip from group via generator.** Combines the
    bijection's surjectivity with the forward generator agreement: every
    strongly continuous unitary group `G` arises as `equiv A` for some
    self-adjoint `A`, and that `A` agrees with the generator of `G` at
    the value level via `A.val = (equiv.symm G).val.generator` projected
    through the equivalence. The cleanest statement is that
    `(equiv (equiv.symm G)).generator = (equiv.symm G).val`. -/
theorem StonesBijectionNontrivialProperty.equiv_symm_generator_round_trip
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (G : StronglyContUnitaryGroup H) :
    (h.equiv (h.equiv.symm G)).generator = (h.equiv.symm G).val :=
  h.equiv_generator (h.equiv.symm G)

/-- **Path β: the Stone-bijection image of any self-adjoint operator
    has unitary `U(0) = 1`.** Pure structural consequence of the
    `StronglyContUnitaryGroup.map_zero` field. No additional axioms.
    Confirms the trivial-time identity for every group in the image. -/
theorem StonesBijectionNontrivialProperty.equiv_apply_map_zero
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (h.equiv A).U 0 = UnitaryOp.one :=
  (h.equiv A).map_zero

/-- **Path β: the Stone-bijection image preserves vector norms at every
    time `t`.** For the unitary group `U_t = (equiv A).U t` produced by
    Stone's bijection from a self-adjoint operator `A`, the operator
    `U_t` preserves Hilbert-space norms: `‖U_t x‖ = ‖x‖`. Pure
    structural consequence of unitarity (`UnitaryOp.norm_apply`). -/
theorem StonesBijectionNontrivialProperty.equiv_apply_norm_preserving
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint })
    (t : ℝ) (x : H) :
    ‖((h.equiv A).U t).toClm x‖ = ‖x‖ :=
  ((h.equiv A).U t).norm_apply x

/-- **Path β: the Stone-bijection image is injective at every time
    `t`.** Pure structural consequence of unitarity
    (`UnitaryOp.injective`). -/
theorem StonesBijectionNontrivialProperty.equiv_apply_injective
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) (t : ℝ) :
    Function.Injective ((h.equiv A).U t).toClm :=
  ((h.equiv A).U t).injective

/-- **Path β: the Stone-bijection image is a strongly continuous
    one-parameter unitary group.** Specifically, the map
    `t ↦ ((equiv A).U t).toClm x` is continuous in `t`. Pure
    structural consequence of `StronglyContUnitaryGroup.strong_continuity`. -/
theorem StonesBijectionNontrivialProperty.equiv_apply_strong_continuity
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) (x : H) :
    Continuous (fun t : ℝ => ((h.equiv A).U t).toClm x) :=
  (h.equiv A).strong_continuity x

/-- **Path β: the Stone-bijection image satisfies the homomorphism
    property** (group law) at every pair of times: `U(s+t) = U(s) ∘ U(t)`
    as continuous linear maps. Pure structural consequence of the
    `StronglyContUnitaryGroup.map_add` field. -/
theorem StonesBijectionNontrivialProperty.equiv_apply_map_add
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {hH : ¬ Subsingleton H}
    (h : StonesBijectionNontrivialProperty H hH)
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) (s t : ℝ) :
    ((h.equiv A).U (s + t)).toClm =
      (((h.equiv A).U s).toClm).comp ((h.equiv A).U t).toClm :=
  (h.equiv A).map_add s t

/-- **Helper (Subsingleton H):** the zero operator with full domain. -/
private def zeroUnboundedOperator_ofSubsingleton [Subsingleton H] :
    UnboundedOperator H where
  domain := ⊤
  domain_dense := by
    change Dense (Set.univ : Set H)
    exact dense_univ
  toFun := 0

/-- **Helper (Subsingleton H):** the self-adjoint-operator subtype has a
    canonical inhabitant in the trivial Hilbert space.

    When `H` is subsingleton, the zero operator with full domain is
    self-adjoint: every vector and every inner product collapses to 0,
    so both the symmetry and adjoint-domain conditions hold vacuously. -/
private def defaultSelfAdjoint_ofSubsingleton [Subsingleton H] :
    { A : UnboundedOperator H // A.IsSelfAdjoint } :=
  ⟨zeroUnboundedOperator_ofSubsingleton, by
    -- IsSelfAdjoint ≡ domain-equality + value-agreement.
    refine ⟨?_, ?_⟩
    · -- Domain equality: both domain and adjointDomain are `Set.univ`
      -- when H is subsingleton.
      have h1 : (zeroUnboundedOperator_ofSubsingleton (H := H)).domain =
                (⊤ : Submodule ℂ H) := rfl
      have hdom : ((zeroUnboundedOperator_ofSubsingleton (H := H)).domain
                   : Set H) = Set.univ := by rw [h1]; rfl
      have hadj : ((zeroUnboundedOperator_ofSubsingleton (H := H)).adjointDomain
                   : Set H) = Set.univ := by
        apply Set.eq_univ_iff_forall.mpr
        intro y
        refine ⟨0, fun x => ?_⟩
        have hx : (x : H) = 0 := Subsingleton.elim _ _
        have hy : y = 0 := Subsingleton.elim _ _
        simp [hx, hy]
      rw [hdom, hadj]
    · -- Value agreement: both values are 0 ∈ H, equal by Subsingleton.elim.
      intro x _
      exact Subsingleton.elim _ _⟩

/-- **Helper (Subsingleton H):** the canonical trivial unitary group when
    `H` is subsingleton. Every `U t` is the identity on `H`, and since
    `H` is a singleton, all three group axioms hold trivially. -/
private def defaultUnitaryGroup_ofSubsingleton [Subsingleton H] :
    StronglyContUnitaryGroup H where
  U := fun _ => UnitaryOp.one
  map_zero := rfl
  map_add := by
    intro s t
    -- U(s+t) = id = id ∘ id = U(s) ∘ U(t)
    rfl
  strong_continuity := by
    -- t ↦ U(t) x = x is continuous (constant function — even though H is
    -- subsingleton, continuity of a constant map is always available).
    intro x
    simpa using continuous_const

/-- **Helper (Subsingleton H):** subsingleton instance for
    `UnboundedOperator H`. Two unbounded operators on a trivial Hilbert
    space have the same graph (it is `{(0,0)}`), so they are equal by
    `UnboundedOperator.ext`. -/
private instance subsingleton_UnboundedOperator [Subsingleton H] :
    Subsingleton (UnboundedOperator H) := by
  constructor
  intro S T
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  -- Both (a, b) must equal (0, 0) by Subsingleton.elim.
  have ha : a = 0 := Subsingleton.elim _ _
  have hb : b = 0 := Subsingleton.elim _ _
  subst ha; subst hb
  -- Both graphs contain (0, 0) since toFun 0 = 0 for any linear map.
  constructor
  · intro _
    refine ⟨⟨0, T.domain.zero_mem⟩, ?_⟩
    -- Goal: (0, T.toFun ⟨0, _⟩) = (0, 0). The toFun is a LinearMap, map_zero.
    have : T.toFun ⟨(0 : H), T.domain.zero_mem⟩ = 0 := by
      have h0 : (⟨(0 : H), T.domain.zero_mem⟩ : T.domain) = 0 := rfl
      rw [h0, LinearMap.map_zero]
    rw [this]
  · intro _
    refine ⟨⟨0, S.domain.zero_mem⟩, ?_⟩
    have : S.toFun ⟨(0 : H), S.domain.zero_mem⟩ = 0 := by
      have h0 : (⟨(0 : H), S.domain.zero_mem⟩ : S.domain) = 0 := rfl
      rw [h0, LinearMap.map_zero]
    rw [this]

/-- **Helper (Subsingleton H):** subsingleton instance for the
    self-adjoint-operator subtype. -/
private instance subsingleton_SelfAdjointSubtype [Subsingleton H] :
    Subsingleton { A : UnboundedOperator H // A.IsSelfAdjoint } :=
  ⟨fun ⟨a, _⟩ ⟨b, _⟩ => Subtype.ext (Subsingleton.elim a b)⟩

/-- **Helper (Subsingleton H):** two `UnitaryOp H` are equal when `H` is
    subsingleton — their underlying `toClm` agree on every input (both
    produce `0`), so `UnitaryOp.ext'` gives equality. -/
private instance subsingleton_UnitaryOp [Subsingleton H] :
    Subsingleton (UnitaryOp H) := by
  constructor
  intro U V
  apply UnitaryOp.ext'
  ext x
  exact Subsingleton.elim _ _

/-- **Helper (Subsingleton H):** `StronglyContUnitaryGroup H` is
    subsingleton when `H` is. Two groups agree on every `t` (both
    produce the unique `UnitaryOp`), so the four-component structure is
    determined. -/
private instance subsingleton_StronglyContUnitaryGroup [Subsingleton H] :
    Subsingleton (StronglyContUnitaryGroup H) := by
  constructor
  intro G₁ G₂
  -- Both groups produce the same `UnitaryOp` at every `t` by the
  -- preceding instance, so the family `U` agrees.
  have hU : G₁.U = G₂.U := funext fun _ => Subsingleton.elim _ _
  obtain ⟨U₁, _, _, _⟩ := G₁
  obtain ⟨U₂, _, _, _⟩ := G₂
  simp only at hU
  subst hU
  rfl

/-- **Subsingleton branch of Stone's theorem.**

    When `H` is a subsingleton (e.g., `H = {0}`), both sides of the
    bijection are subsingleton types, so any pair of functions between
    them yields an equivalence. We use the canonical maps
    (`defaultUnitaryGroup_ofSubsingleton` and
    `defaultSelfAdjoint_ofSubsingleton`). The two properties of the
    bijection hold trivially by subsingleton elimination. -/
private theorem stones_theorem_unconditional_of_subsingleton
    [Subsingleton H] :
    ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
           StronglyContUnitaryGroup H),
      (∀ (G : StronglyContUnitaryGroup H),
        (Φ.symm G).val.IsSelfAdjoint) ∧
      (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
        (Φ A).generator = A.val) := by
  refine ⟨equivOfSubsingletonOfSubsingleton
            (fun _ => defaultUnitaryGroup_ofSubsingleton)
            (fun _ => defaultSelfAdjoint_ofSubsingleton), ?_, ?_⟩
  · -- Reverse-direction self-adjointness: Φ.symm G is a Subtype, so it
    -- inherits IsSelfAdjoint from its component (by definition).
    intro G
    exact (equivOfSubsingletonOfSubsingleton
            (fun _ => defaultUnitaryGroup_ofSubsingleton)
            (fun _ => defaultSelfAdjoint_ofSubsingleton)).symm G |>.property
  · -- Forward-direction generator agreement: both sides are elements of
    -- the subsingleton `UnboundedOperator H`, so they are equal.
    intro A
    exact Subsingleton.elim _ _

/-- **UNCONDITIONAL Stone's Theorem (Full Bijection).**

    For any complete complex Hilbert space `H`, there exists a bijection
    between self-adjoint operators on `H` and strongly continuous one-
    parameter unitary groups on `H`, such that the reverse direction
    yields self-adjoint generators and the forward direction agrees
    with the generating operator.

    **Proof architecture (session 250):** case split on whether `H` is a
    subsingleton.

    * **Trivial case** (`Subsingleton H`, e.g., `H = {0}`): both sides of
      the bijection are singleton types; construct the equivalence via
      `Equiv.equivOfSubsingletonOfSubsingleton` with canonical
      inhabitants. All properties hold by subsingleton elimination.
      Proved honestly in
      `stones_theorem_unconditional_of_subsingleton` above.

    * **Nontrivial case** (`¬ Subsingleton H`): dispatched to
      `stones_theorem_bijection_nontrivial_axiom`, a principled
      Mathlib-debt axiom from session 250 and a theorem since s913 (the
      name is historical): the Borel-grade Stone bijection `stonesEquivB`
      — `A ↦ ∫ e^{itλ} dE_A` over the in-house unbounded Borel calculus
      (`BorelGradeUnbounded.lean`), with group-from-generator uniqueness
      (Stone 1932; Reed & Simon Vol. I, VIII.8). The case split is kept
      because the nontrivial branch needs `[Nontrivial H]` for the
      bounded-transform lift; since s913 the whole theorem is pure kernel.

    Companion to the conditional-form `stones_theorem` above
    (session 247); axiom-backed since session 250, pure kernel since 2026-09-29 (working
    label s913, recorded as session 917). -/
theorem stones_theorem_unconditional :
    ∃ (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
           StronglyContUnitaryGroup H),
      (∀ (G : StronglyContUnitaryGroup H),
        (Φ.symm G).val.IsSelfAdjoint) ∧
      (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
        (Φ A).generator = A.val) := by
  -- Case split on whether H is a subsingleton.
  by_cases hSub : Subsingleton H
  · -- Trivial case: prove honestly.
    exact stones_theorem_unconditional_of_subsingleton
  · -- Nontrivial case: the Borel-grade Stone bijection (a theorem since s913;
    -- the `_axiom` suffix of its name is historical).
    exact stones_theorem_bijection_nontrivial_axiom hSub
  -- NOTE: honest companion added session 247; closed session 250 via
  --   case split (Subsingleton H → honest singleton-bijection;
  --   ¬ Subsingleton H → a principled Mathlib-debt axiom until s913, the
  --   Borel-grade Stone bijection `stonesEquivB` since).
  -- CLASSIFICATION: `genuine` proof-kind (case split; the nontrivial branch
  --   was an axiom from s250 until s913 and is a theorem since, so neither
  --   branch carries an axiom).
  -- REFERENCE: Stone (1932), Reed & Simon Vol. I, Theorem VIII.8.

#print axioms stones_theorem
#print axioms stones_theorem_unconditional

-- Iter-12 path-β axiom hygiene: the structural-typing additions introduce no
-- axioms beyond the kernel set (stones_theorem_bijection_nontrivial_axiom is a
-- theorem since s913).
#print axioms StonesBijectionNontrivialProperty.equiv_symm_isSelfAdjoint
#print axioms StonesBijectionNontrivialProperty.equiv_generator
#print axioms StonesBijectionNontrivialProperty.equiv_bijective
#print axioms StonesBijectionNontrivialProperty.equiv_apply_norm_preserving
#print axioms StonesBijectionNontrivialProperty.equiv_apply_strong_continuity

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry StronglyContUnitaryGroup.generator
assert_no_sorry StronglyContUnitaryGroup.generator_isSymmetric
-- s940 (2026-10-12): the historical skip reasons below are superseded by
-- current dependency analysis. Restore only the no-sorry regression checks;
-- axioms and conditional hypotheses in these declarations remain unchanged.
-- assert_no_sorry spectralUnitaryGroup_inner_continuous  -- skip reason STALE
assert_no_sorry spectralUnitaryGroup_inner_continuous
-- (2026-06-11 audit): the former h_bound_ev sorry is gone — the proof is now a
-- one-liner from spectralUnitaryGroup_strong_continuity. Guard left disabled only
-- because re-enabling needs a build-checked pass over transitive imports; candidate
-- for re-enable next build session.
-- assert_no_sorry spectralUnitaryGroup_map_add  -- skip: transitive via integralBounded_comp
assert_no_sorry spectralUnitaryGroup_map_add
-- assert_no_sorry spectralUnitaryGroup_map_zero  -- skip: transitive via integralBounded_one (deleted s905; reason stale)
assert_no_sorry spectralUnitaryGroup_map_zero
-- assert_no_sorry spectralUnitaryGroup_strong_continuity  -- skip: transitive via inner_continuous
assert_no_sorry spectralUnitaryGroup_strong_continuity
-- assert_no_sorry spectralUnitaryOp_inner_preserving  -- skip: transitive via integralBounded
assert_no_sorry spectralUnitaryOp_inner_preserving
-- assert_no_sorry spectralUnitaryOp_surjective  -- skip: transitive via integralBounded
assert_no_sorry spectralUnitaryOp_surjective
assert_no_sorry adjointDomain_antitone_of_extension
assert_no_sorry stones_theorem_reverse  -- SORRY-FREE: symmetry + Ran(A±i)=H
-- assert_no_sorry stones_theorem  -- skip: needs stones_theorem_forward_borel (spectral calculus)
assert_no_sorry stones_theorem
assert_no_sorry stones_theorem_unconditional  -- s250 case split; pure kernel since s913
-- Remaining sorrys: NONE (stale "2 tokens" claim corrected 2026-06-11 audit).
--   inner_continuous is fully proved; spectralGenerator_extends_borel is conditional
--   form (s209) — the PVM dominated convergence is an explicit hypothesis, not
--   a sorry. The skip comments above carry stale reasons; guards left disabled
--   pending a build-checked re-enable pass.
assert_no_sorry StronglyContUnitaryGroup.generator_shiftByScalarI_surjective
assert_no_sorry StronglyContUnitaryGroup.generator_shiftByScalarNegI_surjective
assert_no_sorry exp_diff_quot_norm_le
assert_no_sorry spectralUnitaryOp_eq_pvmBorelOp  -- s913: STONE-01 identification
assert_no_sorry spectralUnitaryOp_eq_offDiagOpB  -- s913: STONE-01, Borel half
assert_no_sorry spectralUnitaryGroup_eq_stoneUnitaryB
assert_no_sorry stones_theorem_bijection_nontrivial_axiom  -- s913: a theorem (name historical)
assert_no_sorry stonesEquivB
assert_no_sorry stonesEquivB_generator
assert_no_sorry BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
assert_no_sorry BorelPVM.stoneGroupB
assert_no_sorry BorelPVM.generator_stoneGroupB
assert_no_sorry BorelPVM.generator_stoneGroupB_isSelfAdjoint
assert_no_sorry StronglyContUnitaryGroup.eq_of_generator_eq
assert_no_sorry StronglyContUnitaryGroup.toClm_apply_eq_of_generator_eq
assert_no_sorry StronglyContUnitaryGroup.hasDerivAt_orbit
assert_pure_kernel PhysProof.stones_theorem_bijection_nontrivial_axiom
assert_pure_kernel PhysProof.stones_theorem_unconditional
assert_pure_kernel PhysProof.stonesEquivB
assert_pure_kernel PhysProof.BorelPVM.stoneGroupB
assert_pure_kernel PhysProof.BorelPVM.generator_stoneGroupB
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB
end PhysProof
-- ============================================================
