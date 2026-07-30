/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Unitary conjugation of unbounded operators: `e T e⁻¹` and spectral transport (s646)

The missing general lever between the position operator (`PositionOperatorSpectrum.lean`,
`σ(Q) = ℝ` purely continuous) and the momentum operator: **conjugation of an
`UnboundedOperator` by a linear isometry equivalence**, with every spectral invariant
carried across.

Given a unitary `e : H ≃ₗᵢ[ℂ] K` and `T : UnboundedOperator H`, the conjugated operator
`conjugate e T = e ∘ T ∘ e⁻¹` lives on `K` with domain `e(D(T))` (implemented as the
*comap* of `D(T)` along `e⁻¹`, which makes domain membership definitional). The transport
theorems — all proved here, no axiom, no sorry:

* `conjugate_pointSpectrum`     — `σₚ(eTe⁻¹) = σₚ(T)` (eigenvectors transport),
* `conjugate_resolventSet`      — `ρ(eTe⁻¹) = ρ(T)` (bounded resolvents conjugate),
* `conjugate_spectrum`          — `σ(eTe⁻¹) = σ(T)`,
* `conjugate_continuousSpectrum`/`conjugate_residualSpectrum` — the full decomposition
  transports component-by-component (dense range and surjectivity are unitary-invariant),
* `conjugate_isClosed_iff`      — closedness transports (the graph maps by the product
  homeomorphism `e × e`),
* `conjugate_isSelfAdjoint`     — self-adjointness transports (the Riesz-witness
  `adjointDomain` maps by `e`, and the adjoint action is pinned by density),
* `conjugate_conjugate_symm`    — conjugation by `e` then `e⁻¹` is the identity
  (the construction is an equivalence on operators, certified at the graph level).

This is the unbounded sibling of the bounded conjugation lever
`DiagonalSpectrumOnHilbertBasis.lean` built for CLMs (s606, `σ(e⁻¹Ae) = σ(A)`); Mathlib
carries `LinearEquiv.conj` only on bare `Module.End` and nothing for unbounded
`LinearPMap`-style operators, so the transport is in-house mathematics.

Physics: unitary conjugation is *the* equivalence of quantum observables — two operators
unitarily equivalent are the same observable in different representations, and every
spectral question (values, multiplicities, spectral type) is invariant. The intended
consumer is `MomentumOperatorSpectrum.lean`: `P = F⁻¹ Q F` with `F` the `L²` Fourier
transform (`Mathlib.Analysis.Fourier.LpSpace.fourierTransformₗᵢ`), giving `σ(P) = ℝ`
purely continuous by pure transport from `σ(Q) = ℝ`.

Charter Layer 1 — unbounded-operator spectral theory.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 — unitary equivalence
  of unbounded operators; the momentum operator as the Fourier conjugate of position.
-/

/- @dashboard
id: unitary_conjugation
label: Unitary conjugation and spectral transport (UnitaryConjugation)
phase: 1
difficulty: medium
blocks:
blockedBy: adjoint, spectrum, unbounded_basic
desc: Defines conjugation eTe⁻¹ of an UnboundedOperator by a linear isometry equivalence and proves every spectral invariant transports — point spectrum, resolvent set, spectrum, continuous and residual spectrum, closedness, symmetry, and self-adjointness — plus the graph-level involution conjugate_conjugate_symm.
relevance: Unitary conjugation is THE equivalence of quantum observables; Mathlib carries LinearEquiv.conj only on bare Module.End and nothing for unbounded operators, so the transport is in-house mathematics (s646). The intended consumer is the momentum operator: P = F⁻¹ Q F with F the L² Fourier transform gives σ(P) = ℝ purely continuous by pure transport from the position operator's σ(Q) = ℝ. Self-adjointness transport pins the adjoint action by density against the conjugated symmetry, the ofLinearPMap_isSelfAdjoint mechanism.
ref: PhysProof/Analysis/UnboundedOperator/Basic.lean, PhysProof/Analysis/UnboundedOperator/Adjoint.lean, PhysProof/Analysis/UnboundedOperator/Spectrum.lean, PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean, PhysProof/Analysis/UnboundedOperator/MomentumOperatorSpectrum.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
---
# Unitary conjugation of unbounded operators

`conjugate e T = e ∘ T ∘ e⁻¹` on the domain `e(D(T))`, with the full spectral decomposition
carried across: `σₚ`, `ρ`, `σ`, `σ_c`, `σ_r`, closedness, and self-adjointness are all
unitary invariants (s646). The unbounded sibling of the bounded CLM conjugation lever,
built as the general bridge from the position operator's spectrum to the momentum
operator's. Sorry-free, zero axioms.
-/
/- PLAIN
Rewrite a symphony from one notation system into another using a perfect, lossless dictionary: nothing about the music itself — its chords, tensions, and resolutions — can change, only the ink. This file proves the operator version: when a quantum observable is transcribed into a different representation by a **lossless** (unitary) dictionary, every spectral fingerprint — eigenvalues, spectrum, its continuous and residual parts, closedness, self-adjointness — reads exactly the same, and translating back returns the original untouched.
confidence: 82
breaks: the dictionary must preserve lengths and angles (inner products), not merely be invertible, and the bookkeeping of where the operator is even defined has no notational counterpart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="30" width="18" height="14" rx="3" stroke="var(--text2)"/>
  <text x="16" y="40" font-size="7" fill="var(--text2)" stroke="none">T</text>
  <path d="M32 34 C 38 28, 44 28, 50 34" stroke="var(--amber)"/>
  <path d="M47 31 L51 34 L47 37" stroke="var(--amber)"/>
  <rect x="52" y="30" width="18" height="14" rx="3" stroke="var(--green)"/>
  <text x="54" y="40" font-size="7" fill="var(--green)" stroke="none">UTU*</text>
  <path d="M50 52 C 44 58, 38 58, 32 52" stroke="var(--amber)"/>
  <path d="M35 55 L31 52 L35 49" stroke="var(--amber)"/>
  <text x="10" y="68" font-size="7" fill="var(--text3)" stroke="none">same machine, rotated coordinates -</text>
  <text x="10" y="77" font-size="7" fill="var(--text3)" stroke="none">same spectrum, same gap</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.Basic
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Analysis.UnboundedOperator.Spectrum

namespace PhysProof

namespace UnboundedOperator

open scoped InnerProductSpace ComplexConjugate

variable {H K : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
  [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

/-! ### The conjugated operator -/

/-- **Unitary conjugation `e T e⁻¹` of an unbounded operator.** Given
`e : H ≃ₗᵢ[ℂ] K` and `T : UnboundedOperator H`, the operator on `K` with domain
`e(D(T))` and action `x ↦ e (T (e⁻¹ x))`. The domain is implemented as
`D(T).comap e⁻¹`, so membership `x ∈ D(eTe⁻¹) ↔ e⁻¹ x ∈ D(T)` is definitional. -/
def conjugate (e : H ≃ₗᵢ[ℂ] K) (T : UnboundedOperator H) : UnboundedOperator K where
  domain := T.domain.comap (e.symm.toLinearEquiv : K →ₗ[ℂ] H)
  domain_dense := by
    have himg : ((T.domain.comap (e.symm.toLinearEquiv : K →ₗ[ℂ] H)) : Set K)
        = (e : H → K) '' (T.domain : Set H) := by
      ext y
      constructor
      · intro hy
        exact ⟨e.symm y, hy, e.apply_symm_apply y⟩
      · rintro ⟨x, hx, rfl⟩
        change e.symm (e x) ∈ T.domain
        rwa [e.symm_apply_apply]
    change Dense ((T.domain.comap (e.symm.toLinearEquiv : K →ₗ[ℂ] H)) : Set K)
    rw [himg]
    exact e.surjective.denseRange.dense_image e.continuous T.domain_dense
  toFun :=
    { toFun := fun x => e (T.toFun ⟨e.symm ↑x, x.2⟩)
      map_add' := by
        intro x y
        have hsub : (⟨e.symm ↑(x + y), (x + y).2⟩ : T.domain)
            = ⟨e.symm ↑x, x.2⟩ + ⟨e.symm ↑y, y.2⟩ :=
          Subtype.ext (map_add e.symm (↑x : K) (↑y : K))
        rw [hsub, map_add, map_add]
      map_smul' := by
        intro c x
        have hsub : (⟨e.symm ↑(c • x), (c • x).2⟩ : T.domain)
            = c • (⟨e.symm ↑x, x.2⟩ : T.domain) :=
          Subtype.ext (map_smul e.symm c (↑x : K))
        rw [hsub, map_smul, map_smul]
        rfl }

variable (e : H ≃ₗᵢ[ℂ] K) (T : UnboundedOperator H)

/-- Domain membership in the conjugate is definitional: `y ∈ D(eTe⁻¹) ↔ e⁻¹ y ∈ D(T)`. -/
lemma mem_conjugate_domain {y : K} :
    y ∈ (conjugate e T).domain ↔ e.symm y ∈ T.domain := Iff.rfl

/-- Pack `e x` as an element of the conjugated domain. -/
def conjugateMk (x : T.domain) : (conjugate e T).domain :=
  ⟨e ↑x, by change e.symm (e ↑x) ∈ T.domain; rw [e.symm_apply_apply]; exact x.2⟩

@[simp] lemma conjugateMk_coe (x : T.domain) :
    ((conjugateMk e T x : (conjugate e T).domain) : K) = e ↑x := rfl

/-- `conjugateMk` is surjective: every element of `D(eTe⁻¹)` is `e x` for some `x ∈ D(T)`. -/
lemma conjugateMk_surjective : Function.Surjective (conjugateMk e T) := by
  rintro ⟨y, hy⟩
  exact ⟨⟨e.symm y, hy⟩, Subtype.ext (e.apply_symm_apply y)⟩

@[simp] lemma conjugate_apply (x : (conjugate e T).domain) :
    (conjugate e T).toFun x = e (T.toFun ⟨e.symm ↑x, x.2⟩) := rfl

/-- The conjugate's action through `conjugateMk`: `(eTe⁻¹)(e x) = e (T x)`. -/
lemma conjugate_apply_mk (x : T.domain) :
    (conjugate e T).toFun (conjugateMk e T x) = e (T.toFun x) :=
  congrArg e (congrArg T.toFun (Subtype.ext (e.symm_apply_apply (↑x : H))))

/-! ### Graph transport and the conjugation involution -/

/-- **The graph of the conjugate is the image of the graph under `e × e`.** -/
lemma conjugate_graph :
    ((conjugate e T).graph : Set (K × K))
      = (fun p : H × H => ((e p.1 : K), (e p.2 : K))) '' (T.graph : Set (H × H)) := by
  ext p
  constructor
  · rintro ⟨x, rfl⟩
    refine ⟨(e.symm ↑x, T.toFun ⟨e.symm ↑x, x.2⟩), ⟨⟨e.symm ↑x, x.2⟩, rfl⟩, ?_⟩
    change ((e (e.symm ↑x) : K), (e (T.toFun ⟨e.symm ↑x, x.2⟩) : K))
        = ((↑x : K), (conjugate e T).toFun x)
    rw [e.apply_symm_apply]
    rfl
  · rintro ⟨q, ⟨y, rfl⟩, rfl⟩
    exact ⟨conjugateMk e T y, Prod.ext rfl (conjugate_apply_mk e T y)⟩

/-- **Conjugating by `e` and then `e⁻¹` is the identity** — the construction is an
equivalence on unbounded operators, certified at the graph level via `ext`. -/
lemma conjugate_conjugate_symm : conjugate e.symm (conjugate e T) = T := by
  apply UnboundedOperator.ext
  rw [conjugate_graph, conjugate_graph, ← Set.image_comp]
  have hcomp : ((fun p : K × K => ((e.symm p.1 : H), (e.symm p.2 : H)))
      ∘ (fun p : H × H => ((e p.1 : K), (e p.2 : K)))) = id := by
    funext p
    change ((e.symm (e p.1) : H), (e.symm (e p.2) : H)) = p
    rw [e.symm_apply_apply, e.symm_apply_apply]
  rw [hcomp, Set.image_id]

/-! ### Shift transport -/

/-- The shifted operator transports: `(eTe⁻¹ - z) x = e ((T - z)(e⁻¹ x))`. -/
lemma conjugate_shiftByScalar (z : ℂ) (x : (conjugate e T).domain) :
    (conjugate e T).shiftByScalar z x = e (T.shiftByScalar z ⟨e.symm ↑x, x.2⟩) := by
  change (conjugate e T).toFun x - z • (↑x : K)
      = e (T.toFun ⟨e.symm ↑x, x.2⟩ - z • (e.symm ↑x))
  rw [map_sub, LinearIsometryEquiv.map_smul, e.apply_symm_apply, conjugate_apply]

/-- Shift transport through `conjugateMk`: `(eTe⁻¹ - z)(e x) = e ((T - z) x)`. -/
lemma conjugate_shiftByScalar_mk (z : ℂ) (x : T.domain) :
    (conjugate e T).shiftByScalar z (conjugateMk e T x) = e (T.shiftByScalar z x) := by
  rw [conjugate_shiftByScalar]
  exact congrArg e (congrArg (T.shiftByScalar z) (Subtype.ext (e.symm_apply_apply (↑x : H))))

/-! ### Point spectrum transport -/

/-- **Eigenvalues are unitary invariants**: `σₚ(eTe⁻¹) = σₚ(T)`. Eigenvectors transport
by `e` (and back by `e⁻¹`); `e` maps nonzero vectors to nonzero vectors. -/
theorem conjugate_pointSpectrum :
    (conjugate e T).pointSpectrum = T.pointSpectrum := by
  ext z
  constructor
  · rintro ⟨x, hx0, hshift⟩
    refine ⟨⟨e.symm ↑x, x.2⟩, ?_, ?_⟩
    · intro h0
      apply hx0
      have hval : e.symm (↑x : K) = 0 := congrArg Subtype.val h0
      have hzero : (↑x : K) = 0 := by
        rw [← e.apply_symm_apply (↑x : K), hval, map_zero]
      exact Subtype.ext hzero
    · have htrans := conjugate_shiftByScalar e T z x
      rw [hshift] at htrans
      exact e.injective (htrans.symm.trans (map_zero e).symm)
  · rintro ⟨x, hx0, hshift⟩
    refine ⟨conjugateMk e T x, ?_, ?_⟩
    · intro h0
      apply hx0
      apply Subtype.ext
      have hval : e (↑x : H) = 0 := congrArg Subtype.val h0
      have := congrArg e.symm hval
      rwa [e.symm_apply_apply, map_zero] at this
    · rw [conjugate_shiftByScalar_mk, hshift, map_zero]

/-! ### Resolvent set and spectrum transport -/

/-- One inclusion of the resolvent transport: `ρ(T) ⊆ ρ(eTe⁻¹)`. The bijectivity of
`(T - z)` transports through the domain equivalence, and the bounded resolvent
conjugates to `e ∘ R ∘ e⁻¹` (a composition of continuous linear maps). The reverse
inclusion follows by applying this lemma to `e⁻¹` via `conjugate_conjugate_symm`. -/
lemma resolventSet_subset_conjugate :
    T.resolventSet ⊆ (conjugate e T).resolventSet := by
  rintro z ⟨⟨hinj, hsurj⟩, R, hR⟩
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · -- injectivity transports
    intro x₁ x₂ h12
    rw [conjugate_shiftByScalar, conjugate_shiftByScalar] at h12
    have h := hinj (e.injective h12)
    have hval : e.symm (↑x₁ : K) = e.symm ↑x₂ := congrArg Subtype.val h
    exact Subtype.ext (e.symm.injective hval)
  · -- surjectivity transports
    intro y
    obtain ⟨x, hx⟩ := hsurj (e.symm y)
    refine ⟨conjugateMk e T x, ?_⟩
    rw [conjugate_shiftByScalar_mk, hx, e.apply_symm_apply]
  · -- the bounded resolvent conjugates
    refine ⟨((e.toContinuousLinearEquiv : H →L[ℂ] K).comp
      (R.comp ((e.symm.toContinuousLinearEquiv : K →L[ℂ] H)))), fun y => ?_⟩
    obtain ⟨x, hx1, hx2⟩ := hR (e.symm y)
    refine ⟨conjugateMk e T x, ?_, ?_⟩
    · rw [conjugate_shiftByScalar_mk, hx1, e.apply_symm_apply]
    · change e.toContinuousLinearEquiv (R (e.symm.toContinuousLinearEquiv y))
        = ((conjugateMk e T x : (conjugate e T).domain) : K)
      rw [conjugateMk_coe]
      change e.toContinuousLinearEquiv (R (e.symm y)) = e ↑x
      rw [hx2]
      rfl

/-- **The resolvent set is a unitary invariant**: `ρ(eTe⁻¹) = ρ(T)`. -/
theorem conjugate_resolventSet :
    (conjugate e T).resolventSet = T.resolventSet := by
  apply Set.Subset.antisymm
  · intro z hz
    have h := resolventSet_subset_conjugate e.symm (conjugate e T) hz
    rwa [conjugate_conjugate_symm] at h
  · exact resolventSet_subset_conjugate e T

/-- **The spectrum is a unitary invariant**: `σ(eTe⁻¹) = σ(T)`. -/
theorem conjugate_spectrum :
    (conjugate e T).spectrum = T.spectrum := by
  rw [spectrum, spectrum, conjugate_resolventSet]

/-! ### Range, density, and surjectivity transport -/

/-- The range of the shifted conjugate is the `e`-image of the range of the shift. -/
lemma conjugate_range_shiftByScalar (z : ℂ) :
    Set.range ((conjugate e T).shiftByScalar z)
      = (e : H → K) '' Set.range (T.shiftByScalar z) := by
  ext y
  constructor
  · rintro ⟨x, rfl⟩
    exact ⟨T.shiftByScalar z ⟨e.symm ↑x, x.2⟩, ⟨_, rfl⟩,
      (conjugate_shiftByScalar e T z x).symm⟩
  · rintro ⟨w, ⟨x, rfl⟩, rfl⟩
    exact ⟨conjugateMk e T x, conjugate_shiftByScalar_mk e T z x⟩

omit T [CompleteSpace H] [CompleteSpace K] in
/-- Density of a set transports through a linear isometry equivalence (in both
directions): `Dense (e '' s) ↔ Dense s`. -/
lemma dense_image_iff {s : Set H} :
    Dense ((e : H → K) '' s) ↔ Dense s := by
  constructor
  · intro h
    have himg : (e.symm : K → H) '' ((e : H → K) '' s) = s := by
      rw [← Set.image_comp]
      have hcomp : ((e.symm : K → H) ∘ (e : H → K)) = id :=
        funext fun x => e.symm_apply_apply x
      rw [hcomp, Set.image_id]
    rw [← himg]
    exact e.symm.surjective.denseRange.dense_image e.symm.continuous h
  · exact fun h => e.surjective.denseRange.dense_image e.continuous h

/-- Dense range of the shifted operator is a unitary invariant. -/
lemma conjugate_dense_range_shiftByScalar_iff (z : ℂ) :
    Dense (Set.range ((conjugate e T).shiftByScalar z))
      ↔ Dense (Set.range (T.shiftByScalar z)) := by
  rw [conjugate_range_shiftByScalar, dense_image_iff]

/-- Surjectivity of the shifted operator is a unitary invariant. -/
lemma conjugate_surjective_shiftByScalar_iff (z : ℂ) :
    Function.Surjective ((conjugate e T).shiftByScalar z)
      ↔ Function.Surjective (T.shiftByScalar z) := by
  constructor
  · intro hs y
    obtain ⟨x, hx⟩ := hs (e y)
    refine ⟨⟨e.symm ↑x, x.2⟩, ?_⟩
    have htrans := conjugate_shiftByScalar e T z x
    rw [hx] at htrans
    exact (e.injective htrans).symm
  · intro hs y
    obtain ⟨x, hx⟩ := hs (e.symm y)
    refine ⟨conjugateMk e T x, ?_⟩
    rw [conjugate_shiftByScalar_mk, hx, e.apply_symm_apply]

/-! ### The full spectral decomposition transports -/

/-- **The continuous spectrum is a unitary invariant**: `σ_c(eTe⁻¹) = σ_c(T)`.
All three defining conditions (not an eigenvalue, dense range, not surjective)
transport component-by-component. -/
theorem conjugate_continuousSpectrum :
    (conjugate e T).continuousSpectrum = T.continuousSpectrum := by
  ext z
  simp only [continuousSpectrum, Set.mem_setOf_eq, conjugate_pointSpectrum,
    conjugate_dense_range_shiftByScalar_iff, conjugate_surjective_shiftByScalar_iff]

/-- **The residual spectrum is a unitary invariant**: `σ_r(eTe⁻¹) = σ_r(T)`. -/
theorem conjugate_residualSpectrum :
    (conjugate e T).residualSpectrum = T.residualSpectrum := by
  ext z
  simp only [residualSpectrum, Set.mem_setOf_eq, conjugate_pointSpectrum,
    conjugate_dense_range_shiftByScalar_iff]

/-! ### Closedness transport -/

/-- **Closedness is a unitary invariant**: `eTe⁻¹` is closed iff `T` is. The graph
maps by the product homeomorphism `e × e`, and homeomorphisms preserve closed sets. -/
theorem conjugate_isClosed_iff :
    (conjugate e T).IsClosed ↔ T.IsClosed := by
  rw [UnboundedOperator.IsClosed, UnboundedOperator.IsClosed, conjugate_graph]
  have hmap : (fun p : H × H => ((e p.1 : K), (e p.2 : K)))
      = ⇑(e.toHomeomorph.prodCongr e.toHomeomorph) := by
    funext p
    cases p
    rfl
  rw [hmap]
  exact Homeomorph.isClosed_image _

/-! ### Symmetry and self-adjointness transport -/

/-- Symmetry transports: if `T` is symmetric then so is `eTe⁻¹` (the inner product
is preserved by `e`, `LinearIsometryEquiv.inner_map_map`). -/
lemma conjugate_isSymmetric (hsym : T.IsSymmetric) :
    (conjugate e T).IsSymmetric := by
  intro x y
  rw [conjugate_apply, conjugate_apply]
  calc @inner ℂ K _ (e (T.toFun ⟨e.symm ↑x, x.2⟩)) (↑y : K)
      = @inner ℂ K _ (e (T.toFun ⟨e.symm ↑x, x.2⟩)) (e (e.symm ↑y)) := by
        rw [e.apply_symm_apply]
    _ = @inner ℂ H _ (T.toFun ⟨e.symm ↑x, x.2⟩) (e.symm ↑y) := e.inner_map_map _ _
    _ = @inner ℂ H _ (e.symm ↑x) (T.toFun ⟨e.symm ↑y, y.2⟩) :=
        hsym ⟨e.symm ↑x, x.2⟩ ⟨e.symm ↑y, y.2⟩
    _ = @inner ℂ K _ (e (e.symm ↑x)) (e (T.toFun ⟨e.symm ↑y, y.2⟩)) :=
        (e.inner_map_map _ _).symm
    _ = @inner ℂ K _ (↑x : K) (e (T.toFun ⟨e.symm ↑y, y.2⟩)) := by
        rw [e.apply_symm_apply]

/-- **The Riesz-witness adjoint domain transports**: `y ∈ D((eTe⁻¹)†) ↔ e⁻¹ y ∈ D(T†)`.
The witness `z` for `y` corresponds to the witness `e⁻¹ z` for `e⁻¹ y` (and back),
via the inner-product invariance of `e`. -/
lemma conjugate_mem_adjointDomain_iff {y : K} :
    y ∈ (conjugate e T).adjointDomain ↔ e.symm y ∈ T.adjointDomain := by
  constructor
  · rintro ⟨z, hz⟩
    refine ⟨e.symm z, fun x => ?_⟩
    have h := hz (conjugateMk e T x)
    rw [conjugate_apply_mk] at h
    calc @inner ℂ H _ (e.symm y) (T.toFun x)
        = @inner ℂ K _ (e (e.symm y)) (e (T.toFun x)) := (e.inner_map_map _ _).symm
      _ = @inner ℂ K _ y (e (T.toFun x)) := by rw [e.apply_symm_apply]
      _ = @inner ℂ K _ z ((conjugateMk e T x : (conjugate e T).domain) : K) := h
      _ = @inner ℂ K _ (e (e.symm z)) (e ↑x) := by rw [e.apply_symm_apply, conjugateMk_coe]
      _ = @inner ℂ H _ (e.symm z) (↑x : H) := e.inner_map_map _ _
  · rintro ⟨z, hz⟩
    refine ⟨e z, fun x => ?_⟩
    rw [conjugate_apply]
    calc @inner ℂ K _ y (e (T.toFun ⟨e.symm ↑x, x.2⟩))
        = @inner ℂ K _ (e (e.symm y)) (e (T.toFun ⟨e.symm ↑x, x.2⟩)) := by
          rw [e.apply_symm_apply]
      _ = @inner ℂ H _ (e.symm y) (T.toFun ⟨e.symm ↑x, x.2⟩) := e.inner_map_map _ _
      _ = @inner ℂ H _ z (e.symm ↑x) := hz ⟨e.symm ↑x, x.2⟩
      _ = @inner ℂ K _ (e z) (e (e.symm ↑x)) := (e.inner_map_map _ _).symm
      _ = @inner ℂ K _ (e z) (↑x : K) := by rw [e.apply_symm_apply]

/-- **Self-adjointness is a unitary invariant**: if `T = T†` then `eTe⁻¹ = (eTe⁻¹)†`.
The domain equality maps through `conjugate_mem_adjointDomain_iff`; the adjoint-action
agreement (a `Classical.choose` value) is pinned against the conjugated symmetry by
density, the same mechanism as `ofLinearPMap_isSelfAdjoint` (s644). -/
theorem conjugate_isSelfAdjoint (hsa : T.IsSelfAdjoint) :
    (conjugate e T).IsSelfAdjoint := by
  refine ⟨?_, ?_⟩
  · -- Domain set-equality: D(eTe⁻¹) = D((eTe⁻¹)†), mapped from D(T) = D(T†).
    ext y
    simp only [SetLike.mem_coe]
    rw [mem_conjugate_domain, conjugate_mem_adjointDomain_iff]
    have hdom := Set.ext_iff.mp hsa.1 (e.symm y)
    simp only [SetLike.mem_coe] at hdom
    exact hdom
  · -- Adjoint-action agreement, pinned by density against the conjugated symmetry.
    intro x hmem
    apply (conjugate e T).domain_dense.eq_of_inner_left ℂ
    intro v hv
    have hspec := (⟨↑x, hmem⟩ : (conjugate e T).adjointDomain).property.choose_spec
      (⟨v, hv⟩ : (conjugate e T).domain)
    rw [← hspec]
    exact (conjugate_isSymmetric e T hsa.isSymmetric x ⟨v, hv⟩).symm

#check @conjugate
#check @conjugate_pointSpectrum
#check @conjugate_resolventSet
#check @conjugate_spectrum
#check @conjugate_continuousSpectrum
#check @conjugate_residualSpectrum
#check @conjugate_isClosed_iff
#check @conjugate_isSelfAdjoint
#check @conjugate_conjugate_symm

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s646): unitary conjugation + full spectral transport,
-- entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.conjugate
assert_no_sorry UnboundedOperator.conjugate_graph
assert_no_sorry UnboundedOperator.conjugate_conjugate_symm
assert_no_sorry UnboundedOperator.conjugate_pointSpectrum
assert_no_sorry UnboundedOperator.resolventSet_subset_conjugate
assert_no_sorry UnboundedOperator.conjugate_resolventSet
assert_no_sorry UnboundedOperator.conjugate_spectrum
assert_no_sorry UnboundedOperator.conjugate_continuousSpectrum
assert_no_sorry UnboundedOperator.conjugate_residualSpectrum
assert_no_sorry UnboundedOperator.conjugate_isClosed_iff
assert_no_sorry UnboundedOperator.conjugate_isSymmetric
assert_no_sorry UnboundedOperator.conjugate_mem_adjointDomain_iff
assert_no_sorry UnboundedOperator.conjugate_isSelfAdjoint
end PhysProof
-- ============================================================
