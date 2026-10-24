/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: antiunitary_borel_conjugation
label: Antiunitary conjugation at Borel grade (the Stone bridge)
phase: 1
difficulty: hard
blocks: cpt_theorem
blockedBy: borel_spectral_measure
desc: The s799 closure of the Stone bridge (prop-2026-06-15-002). Ports the s714 antiunitary conjugation layer to the Borel grade (conjBorelPVM), proves the conjugated scalar measures are the original's at the conjugated state (scalarPVMMeasureB_conjBorelPVM), proves the off-diagonal first-moment integral conjugates with a star (offDiagIntegralB_conjBorelPVM_ofReal, the antilinearity swapping the two imaginary polarization states), and derives the two payoff theorems. (1) representsBW_conjBorelPVM - if an antiunitary involution commutes with a self-adjoint operator on its graph, conjugation preserves the RepresentsBW certificate; combined with spectralMeasureB_subsingleton this yields spectralMeasureB_conjProj_fixed - EVERY spectral projection of the operator is fixed by conjugation, with no functional calculus needed. (2) commutes_generator - an antiunitary Theta with Theta U(t) = U(-t) Theta commutes with the Stone generator of the group (the two sign flips - group direction and antilinear conjugation of i - cancel in the difference quotient). Together these turn the WightmanTheory field translations_generated (s799) plus the CPT translation intertwining into PVM fixity for the Hamiltonian's spectral measure, which is exactly what cpt_preserves_mass_gap_of_conjPVM_fixed consumes.
relevance: The named blocker of cpt_preserves_mass_gap (32 logged attempts, s655 record) was the missing data path poincareRep to energyMomentumOp to spectralMeasureH plus the antiunitary conjugation layer over it. The path landed as fields (s771 represents tie, s799 translations_generated); this module is the mathematics that walks it - replacing the multi-session functional-calculus plan E(S) = 1_S(P0) with the uniqueness route through spectral_theoremB.
ref: META/stone-bridge-plan-2026-06-14.md, AntiunitaryConjugation.lean, BorelSpectralMeasure.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Streater & Wightman, PCT Spin and Statistics, Thm 4-4 | https://doi.org/10.1515/9781400884230 | source
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VIII.8 (Stone) | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Wigner, Group Theory and its Application to Quantum Mechanics (antiunitary symmetry) | https://doi.org/10.1016/B978-0-12-750550-3.X5001-0 | source
---
# Antiunitary conjugation at the Borel grade — closing the Stone bridge

`conjBorelPVM` / `representsBW_conjBorelPVM` / `spectralMeasureB_conjProj_fixed` /
`commutes_generator`: from operator commutation to PVM fixity by uniqueness,
and from group intertwining to generator commutation by the double sign flip.
-/

/- NARRATIVE
The Stone-bridge plan (prop-2026-06-15-002) always named two ingredients:
(a) a structural link tying `poincareRep` to `spectralMeasureH`, and (b) the
spectral functional calculus `E(S) = 1_S(P₀)`, priced as a multi-session
charter build. Ingredient (a) landed as data: the s771 `represents` tie and
the s799 `translations_generated` field. This module dissolves ingredient
(b): at the Borel grade the spectral measure of a self-adjoint operator is
UNIQUE (`spectralMeasureB_subsingleton`, s781/s797), so to show every
spectral projection is fixed by an antiunitary conjugation it suffices to
show the CONJUGATED PVM still represents the SAME operator — then the two
`SpectralMeasureB` values are equal, projection by projection. Conjugation
covariance of `RepresentsBW` is elementary: the diagonal scalar measures
transport along the isometry (`μ'_x = μ_{Θx}`), the energy identity rides
`‖Θv‖ = ‖v‖`, and the first-moment tie picks up exactly one `star` — the
antilinearity swaps the two imaginary polarization states `x ± i·y`, which
for the real symbol `λ` is complex conjugation. On the group side, the
generator of a strongly continuous unitary group commutes with any
antiunitary `Θ` satisfying `Θ U(t) = U(−t) Θ`: in the difference quotient
the direction flip `t ↦ −t` and the conjugation `i ↦ −i` cancel — the same
double sign flip that makes energy positive in Wigner's analysis of
time reversal.
-/

/- PLAIN
A mirror that reverses the direction of time gets two minus signs when it
looks at a movie of the system: it plays the film backwards, and it flips
the imaginary unit that quantum mechanics uses to wind the film. The two
minus signs cancel, so the mirror agrees with the original about the
energy meter itself. And because at this grade the energy meter's
calibration certificate is provably unique, agreeing about the meter means
agreeing about every one of its bands — no band-by-band recalibration
(functional calculus) is needed.
confidence: 84
breaks: "two minus signs cancel" compresses a limit computation over a punctured filter; "calibration certificate" is the RepresentsBW predicate, whose first-moment clause has no everyday counterpart; the mirror metaphor suggests optics, while the theorem is about Hilbert-space involutions.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="8" x2="40" y2="52" stroke="var(--text3)" stroke-dasharray="3 2"/>
  <path d="M12 20 C20 12, 30 12, 36 18" stroke="var(--blue)"/>
  <path d="M36 18 l-4 -1 m4 1 l-1 -4" stroke="var(--blue)"/>
  <path d="M68 20 C60 12, 50 12, 44 18" stroke="var(--red)"/>
  <path d="M44 18 l4 -1 m-4 1 l1 -4" stroke="var(--red)"/>
  <text x="10" y="34" font-size="6" fill="var(--blue)" stroke="none">U(t)</text>
  <text x="60" y="34" font-size="6" fill="var(--red)" stroke="none">U(−t)</text>
  <line x1="12" y1="62" x2="68" y2="62" stroke="var(--green)" stroke-width="2"/>
  <line x1="30" y1="58" x2="30" y2="66" stroke="var(--green)" stroke-width="2"/>
  <line x1="50" y1="58" x2="50" y2="66" stroke="var(--green)" stroke-width="2"/>
  <text x="14" y="76" font-size="6" fill="var(--green)" stroke="none">E([a,b]) fixed: unique</text></svg>
-/

import PhysProof.Analysis.UnboundedOperator.AntiunitaryConjugation
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

namespace AntiunitaryInvolution

variable (Θ : AntiunitaryInvolution H)

/-! ## Graph-level commutation with an unbounded operator -/

/-- **`Θ` commutes with `T` on its graph**: `Θ` maps `D(T)` into itself and
    intertwines the action, `T(Θx) = Θ(Tx)`. Involutivity of `Θ` makes the
    domain condition symmetric (see `representsBW_conjBorelPVM`'s domain
    clause, which uses both directions). This is the exact operator-level
    output of `commutes_generator` below and the exact input of
    `spectralMeasureB_conjProj_fixed`. -/
def Commutes (T : UnboundedOperator H) : Prop :=
  ∀ (x : H) (hx : x ∈ T.domain),
    ∃ (hx' : Θ.toFun x ∈ T.domain),
      T.toFun ⟨Θ.toFun x, hx'⟩ = Θ.toFun (T.toFun ⟨x, hx⟩)

/-! ## Conjugation of a Borel-grade PVM -/

/-- **Conjugation of a `BorelPVM` is a `BorelPVM`** — the Borel-grade port
    of the s714 `conjPVM`. The set-algebra laws transport by the involution;
    σ-additivity transports by continuity of the isometry `Θ` plus
    additivity under finite sums. -/
def conjBorelPVM (E : BorelPVM H) : BorelPVM H where
  proj := fun S hS => Θ.conjProj (E.proj S hS)
  proj_empty := by rw [E.proj_empty, Θ.conjProj_zero]
  proj_univ := by rw [E.proj_univ, Θ.conjProj_id]
  proj_inter := by
    intro S T hS hT
    ext x
    simp only [conjProj_apply, ContinuousLinearMap.comp_apply, Θ.involution]
    rw [E.proj_inter]
    rfl
  proj_iUnion_disjoint := by
    intro f hf hdisj x
    have h := E.proj_iUnion_disjoint f hf hdisj (Θ.toFun x)
    have hcont := (Θ.continuous.tendsto _).comp h
    simp only [Function.comp_def] at hcont
    convert hcont using 1
    · funext n
      rw [Θ.map_sum]
      rfl
    · rfl

@[simp] theorem conjBorelPVM_proj (E : BorelPVM H) (S : Set ℝ)
    (hS : MeasurableSet S) :
    (Θ.conjBorelPVM E).proj S hS = Θ.conjProj (E.proj S hS) := rfl

/-- The diagonal scalar measure of the conjugated PVM at state `x` is the
    original's at the conjugated state: `μ'_x = μ_{Θx}`. Pure isometry:
    `‖Θ(E(S)(Θx))‖ = ‖E(S)(Θx)‖`. -/
theorem scalarPVMMeasureB_conjBorelPVM (E : BorelPVM H) (x : H) :
    BorelPVM.scalarPVMMeasureB (Θ.conjBorelPVM E) x
      = BorelPVM.scalarPVMMeasureB E (Θ.toFun x) := by
  refine MeasureTheory.Measure.ext fun S hS => ?_
  rw [BorelPVM.scalarPVMMeasureB_apply _ x S hS,
    BorelPVM.scalarPVMMeasureB_apply _ (Θ.toFun x) S hS]
  simp only [conjBorelPVM_proj, conjProj_apply, Θ.norm_map]

/-- **The off-diagonal first-moment integral conjugates with a `star`.**
    The four polarization states transport as `Θ(x ± y) = Θx ± Θy` but
    `Θ(x ∓ i·y) = Θx ± i·Θy` — the antilinearity swaps the two imaginary
    states, and for the real symbol `λ` (each diagonal integral is real)
    that swap is exactly complex conjugation. -/
theorem offDiagIntegralB_conjBorelPVM_ofReal (E : BorelPVM H) (x y : H) :
    BorelPVM.offDiagIntegralB (Θ.conjBorelPVM E) (fun lam => (lam : ℂ)) x y
      = starRingEnd ℂ (BorelPVM.offDiagIntegralB E (fun lam => (lam : ℂ))
          (Θ.toFun x) (Θ.toFun y)) := by
  have hstate₃ : Θ.toFun (x - Complex.I • y)
      = Θ.toFun x + Complex.I • Θ.toFun y := by
    rw [Θ.map_sub, Θ.map_smulc]
    simp [Complex.conj_I, sub_neg_eq_add]
  have hstate₄ : Θ.toFun (x + Complex.I • y)
      = Θ.toFun x - Complex.I • Θ.toFun y := by
    rw [Θ.map_add, Θ.map_smulc]
    simp [Complex.conj_I, sub_eq_add_neg]
  simp only [BorelPVM.offDiagIntegralB, Θ.scalarPVMMeasureB_conjBorelPVM]
  rw [Θ.map_add x y, Θ.map_sub x y, hstate₃, hstate₄]
  rw [integral_complex_ofReal, integral_complex_ofReal,
    integral_complex_ofReal, integral_complex_ofReal]
  have key : ∀ (a b p q : ℝ),
      ((a : ℂ) - b + ((p : ℂ) - q) * Complex.I) / 4
        = starRingEnd ℂ (((a : ℂ) - b + ((q : ℂ) - p) * Complex.I) / 4) := by
    intro a b p q
    simp only [map_div₀, _root_.map_add, _root_.map_sub, _root_.map_mul,
      Complex.conj_ofReal, Complex.conj_I, map_ofNat]
    ring
  exact key _ _ _ _

/-! ## Covariance of the representation certificate, and PVM fixity -/

/-- **Conjugation preserves `RepresentsBW`** when `Θ` commutes with the
    operator: if `E` represents `T` at the weak-operator Borel grade, so
    does `Θ E Θ`. The domain clause and energy clause ride `μ'_x = μ_{Θx}`
    and the isometry; the first-moment tie picks up two cancelling
    conjugations (one from the antiunitary inner-product identity, one from
    `offDiagIntegralB_conjBorelPVM_ofReal`). -/
theorem representsBW_conjBorelPVM {T : UnboundedOperator H}
    {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (hbw : BoundedTransformLift.RepresentsBW T hsa E)
    (hcomm : Θ.Commutes T) :
    BoundedTransformLift.RepresentsBW T hsa (Θ.conjBorelPVM E) := by
  obtain ⟨⟨hdom, henergy⟩, htie⟩ := hbw
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · -- domain clause: x ∈ D(T) ↔ λ² integrable against μ'_x = μ_{Θx}
    intro x
    rw [Θ.scalarPVMMeasureB_conjBorelPVM]
    constructor
    · intro hx
      obtain ⟨hx', -⟩ := hcomm x hx
      exact (hdom (Θ.toFun x)).mp hx'
    · intro hint
      have hx' : Θ.toFun x ∈ (T.domain : Set H) := (hdom (Θ.toFun x)).mpr hint
      obtain ⟨hx'', -⟩ := hcomm (Θ.toFun x) hx'
      rwa [Θ.involution] at hx''
  · -- energy clause: ∫ λ² dμ_{Θx} = ‖T(Θx)‖² = ‖Θ(Tx)‖² = ‖Tx‖²
    intro x
    obtain ⟨hx', hval⟩ := hcomm (↑x) x.2
    have henergy' : ∫ lam, lam ^ 2
          ∂(BorelPVM.scalarPVMMeasureB E (Θ.toFun (↑x : H)))
        = ‖T.toFun ⟨Θ.toFun (↑x : H), hx'⟩‖ ^ 2 :=
      henergy ⟨Θ.toFun (↑x : H), hx'⟩
    rw [Θ.scalarPVMMeasureB_conjBorelPVM, henergy', hval, Θ.norm_map]
  · -- first-moment tie: one star from antiunitarity, one from the swap
    intro x y
    obtain ⟨hx', hvx⟩ := hcomm (↑x) x.2
    obtain ⟨hy', -⟩ := hcomm (↑y) y.2
    have htie' : @inner ℂ H _ (T.toFun ⟨Θ.toFun (↑x : H), hx'⟩)
          (Θ.toFun (↑y : H))
        = BorelPVM.offDiagIntegralB E (fun lam => (lam : ℂ))
          (Θ.toFun (↑x : H)) (Θ.toFun (↑y : H)) :=
      htie ⟨Θ.toFun (↑x : H), hx'⟩ ⟨Θ.toFun (↑y : H), hy'⟩
    rw [Θ.offDiagIntegralB_conjBorelPVM_ofReal, ← htie', hvx, Θ.antiunitary]
    exact (inner_conj_symm _ _).symm

/-- **PVM fixity from operator commutation, by uniqueness — the Stone
    bridge's functional-calculus step, dissolved.** If the antiunitary `Θ`
    commutes with the self-adjoint `T` on its graph, then every spectral
    projection of `T`'s (unique) Borel spectral measure is fixed by
    conjugation: `Θ E(S) Θ = E(S)`. No functional calculus `E(S) = 1_S(T)`
    is needed: the conjugated PVM carries a transported `RepresentsBW`
    certificate for the SAME operator, and `spectralMeasureB_subsingleton`
    (s781/s797) pins it to the original. -/
theorem spectralMeasureB_conjProj_fixed [Nontrivial H]
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) (hcomm : Θ.Commutes T)
    (S : Set ℝ) (hS : MeasurableSet S) :
    Θ.conjProj (E.pvm.proj S hS) = E.pvm.proj S hS := by
  have heq : (⟨Θ.conjBorelPVM E.pvm,
      Θ.representsBW_conjBorelPVM E.represents hcomm⟩ : SpectralMeasureB T hsa)
      = E :=
    spectralMeasureB_subsingleton _ E
  exact congrArg (fun F : SpectralMeasureB T hsa => F.pvm.proj S hS) heq

/-! ## The Stone-generator side: group intertwining ⟹ generator commutation -/

/-- **An antiunitary intertwiner of a unitary group commutes with its Stone
    generator.** If `Θ U(t) = U(−t) Θ` for all `t`, then `Θ` maps the
    generator's domain into itself and `A(Θx) = Θ(Ax)`: in the difference
    quotient, the substitution `t ↦ −t` and the antilinear conjugation
    `(ti)⁻¹ ↦ (−ti)⁻¹` cancel exactly — Wigner's double sign flip. This is
    why time reversal preserves (rather than negates) the Hamiltonian. -/
theorem commutes_generator (G : StronglyContUnitaryGroup H)
    (hconj : ∀ (t : ℝ) (v : H),
      Θ.toFun ((G.U t).toClm v) = (G.U (-t)).toClm (Θ.toFun v)) :
    Θ.Commutes G.generator := by
  intro x hx
  have hspec : Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds hx.choose) := hx.choose_spec
  -- negation maps the punctured filter at 0 to itself
  have hneg : Filter.Tendsto (fun t : ℝ => -t)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) := by
    apply tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within
    · have h0 : Filter.Tendsto (fun t : ℝ => -t) (nhds (0 : ℝ))
          (nhds (0 : ℝ)) := by
        simpa using (continuous_neg.tendsto (0 : ℝ))
      exact h0.mono_left nhdsWithin_le_nhds
    · apply eventually_nhdsWithin_of_forall
      intro t ht
      simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at ht ⊢
      simpa using ht
  -- the difference quotient of Θx is Θ of the quotient of x at −t
  have hquot_eq : ∀ t : ℝ,
      ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm (Θ.toFun x) - Θ.toFun x)
        = Θ.toFun ((((-t : ℝ) : ℂ) * Complex.I)⁻¹ •
            ((G.U (-t)).toClm x - x)) := by
    intro t
    have hU : (G.U t).toClm (Θ.toFun x) = Θ.toFun ((G.U (-t)).toClm x) := by
      simpa [neg_neg] using (hconj (-t) x).symm
    rw [hU, Θ.map_smulc, Θ.map_sub]
    congr 1
    rw [map_inv₀, map_mul, Complex.conj_ofReal, Complex.conj_I,
      Complex.ofReal_neg, neg_mul_neg]
  -- push the limit through Θ (continuous) and the negation substitution
  have h1 : Filter.Tendsto
      (fun t : ℝ => ((((-t : ℝ)) : ℂ) * Complex.I)⁻¹ •
        ((G.U (-t)).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds hx.choose) := by
    have := hspec.comp hneg
    simpa [Function.comp_def] using this
  have h2 : Filter.Tendsto
      (fun t : ℝ => Θ.toFun ((((-t : ℝ) : ℂ) * Complex.I)⁻¹ •
        ((G.U (-t)).toClm x - x)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (Θ.toFun hx.choose)) := by
    have := (Θ.continuous.tendsto hx.choose).comp h1
    simpa [Function.comp_def] using this
  have hΘquot : Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
        ((G.U t).toClm (Θ.toFun x) - Θ.toFun x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (Θ.toFun hx.choose)) :=
    h2.congr (fun t => (hquot_eq t).symm)
  have hx' : Θ.toFun x ∈ G.generator.domain := ⟨Θ.toFun hx.choose, hΘquot⟩
  refine ⟨hx', ?_⟩
  -- both values are limits of the same quotient: unique
  change hx'.choose = Θ.toFun hx.choose
  exact tendsto_nhds_unique hx'.choose_spec hΘquot

end AntiunitaryInvolution

/-! ### Type checks -/

#check @AntiunitaryInvolution.Commutes
#check @AntiunitaryInvolution.conjBorelPVM
#check @AntiunitaryInvolution.scalarPVMMeasureB_conjBorelPVM
#check @AntiunitaryInvolution.offDiagIntegralB_conjBorelPVM_ofReal
#check @AntiunitaryInvolution.representsBW_conjBorelPVM
#check @AntiunitaryInvolution.spectralMeasureB_conjProj_fixed
#check @AntiunitaryInvolution.commutes_generator

-- The bridge layer is sorry-free at birth.
assert_no_sorry AntiunitaryInvolution.conjBorelPVM
assert_no_sorry AntiunitaryInvolution.scalarPVMMeasureB_conjBorelPVM
assert_no_sorry AntiunitaryInvolution.offDiagIntegralB_conjBorelPVM_ofReal
assert_no_sorry AntiunitaryInvolution.representsBW_conjBorelPVM
assert_no_sorry AntiunitaryInvolution.spectralMeasureB_conjProj_fixed
assert_no_sorry AntiunitaryInvolution.commutes_generator

end PhysProof
