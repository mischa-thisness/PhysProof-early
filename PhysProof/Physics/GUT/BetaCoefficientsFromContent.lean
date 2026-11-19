/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.GUT.CouplingUnification
import PhysProof.Physics.QFT.SU3ColorFactors
import PhysProof.Util.AssertPureKernel

/-!
# One-loop β-coefficients assembled from the Standard Model field content

One-line answer: the typed literals `betaCoeff_SM = (-41/10, 19/6, 7)` and
`betaCoeff_MSSM = (-33/5, -1, 3)` of `CouplingUnification` are proved equal to the values one
cited one-loop formula gives on the fermions of `StandardModelGroup.SMFieldType` plus the Higgs
doublets, with the group factors `C_A` and `T_F` pinned by the Gell-Mann and Pauli generators of
`SU3ColorFactors`. The Higgs doublets are not `SMFieldType` constructors: they are typed here
as multiplets `(1, 2, ±1/2)`, and only their hypercharge is checked against the fermion content
(`higgs_hypercharge_from_content`). The same fermions give the hypercharge normalisation `3/5`
and the unification-scale Weinberg angle `3/8`, through the cited equal-normalisation condition
and the Georgi-Glashow trace relation.

## Sign convention

The tree's convention (`CouplingUnification`, lines 26 and 35): `d(1/αᵢ)/d(ln μ) = bᵢ/(2π)`, so
`bᵢ > 0` means asymptotic freedom. This is opposite to Martin's primer, whose `b_a` multiplies
`+g³/(16π²)` and reads `(41/10, -19/6, -7)` for the SM and `(33/5, 1, -3)` for the MSSM.

## Main definitions

* `nonAbelianB C₂ S_W S_S = 11/3 C₂ - 2/3 S_W - 1/3 S_S`: the one-loop coefficient of a gauge
  factor with adjoint Casimir `C₂`, left-handed Weyl fermions of total Dynkin index `S_W` and
  complex scalars of total index `S_S`. The formula is cited (Gross-Wilczek and Politzer 1973;
  Machacek-Vaughn 1983, whose `κ = 1/2` for two-component fermions gives the `2/3`, and whose
  real-scalar `1/6` gives `1/3` per complex scalar). It is not derived here. The abelian
  factor uses the same formula with `C₂ = 0` and the index replaced by `k · Y²`.
* `GaugeFactors`, `su3Factors = ⟨3, 1/2⟩`, `su2Factors = ⟨2, 1/2⟩`: the pairs `(C_A, T_F)`.
* `Multiplet` (colour dimension, isospin dimension, hypercharge), `ofField`, `higgs`.
* `su3Index`, `su2Index`, `ySq`: the contribution of one multiplet to `∑T` under `SU(3)`,
  `∑T` under `SU(2)`, and `∑Y²`, each counting every Weyl component. `qSq` is `∑Q²` over the
  components of an `SMFieldType`, computed with the in-tree `electricCharge` (`Q = T₃ + Y`).
* `gutNormalization = ∑T₃² / ∑Y²` over one generation, and
  `weinbergFromContent = ∑T₃² / ∑Q²` over one generation.
* `smBetaFromContent nGen nH` and `mssmBetaFromContent nGen`, valued in `BetaCoefficients`.

## Main results

* `su3Factors_from_generators`, `su2Factors_from_generators`: a pair `(c, t)` satisfies
  `tr(Tₐ T_b) = t δₐ_b` for all generators and `∑ₐ [Tₐ, [Tₐ, X]] = c X` for all traceless `X`
  if and only if `(t, c) = (T_F, C_A)`. The rational inputs are therefore the only values the
  generator matrices allow, not free literals.
* `nonAbelianB_supermultiplet`: `nonAbelianB C (C + S) S = 3C - S`. The SUSY formula
  `b = 3 C₂ - ∑T_chiral` follows from the same one-loop formula, with each gaugino counted as
  an adjoint Weyl fermion (adjoint index `= C_A`, cited) and each chiral multiplet as one Weyl
  fermion plus one complex scalar.
* `higgs_hypercharge_from_content`: the typed Higgs hypercharge `1/2` equals
  `Y(Q_L) - Y(d_R) = Y(u_R) - Y(Q_L) = Y(L) - Y(e_R)`, read from the in-tree `hypercharge`,
  and its components carry `Q = T₃ + Y = 1, 0`.
* `generation_traces`: per generation the `SU(3)` index sum is `2`, the `SU(2)` index sum is
  `2`, `∑Y² = 10/3` and `∑Q² = 16/3`.
* `smBetaFromContent_formula` (for every `nGen` and `nH`):
  `b = (-4/3 nGen - 1/10 nH, 22/3 - 4/3 nGen - 1/6 nH, 11 - 4/3 nGen)`;
  `smBetaFromContent_eq_betaCoeff_SM`: at `(3, 1)` this is `betaCoeff_SM`.
* `mssmBetaFromContent_formula` (for every `nGen`):
  `b = (-2 nGen - 3/5, 5 - 2 nGen, 9 - 2 nGen)`; `mssmBetaFromContent_eq_betaCoeff_MSSM`.
* `neutrinoR_contributes_nothing`: dropping `ν_R` from the generation leaves all four traces
  unchanged, so summing over the whole `Fintype SMFieldType` is the SM sum.
* `gut_normalization_and_weinberg`: `gutNormalization = 3/5`,
  `weinbergFromContent = 3/8 = weinbergAngle_GUT`, `weinbergFromContent = k/(1 + k)`, and the
  ratio `∑T₃²/∑Y²` is also `3/5` on each `SU(5)` multiplet of the generation separately:
  `5̄ = {d_R, L}` and `10 = {Q, u_R, e_R}`.
* `weinbergAngle_running_eq_content`: for all inverse couplings, the `3` and `5` in
  `weinbergAngle_running` are `k = gutNormalization`: `sin²θ = k a₂ / (a₁ + k a₂)`.
* `b3_asymptoticallyFree_iff`: `b₃ > 0 ↔ nGen ≤ 8`, for every `nGen` and `nH`.
* `beta_controls`: no Higgs gives `b₂ = 10/3`; without the `3/5`, `b₁ = -41/6 ≠ -41/10`;
  Weyl sums with the Dirac weight `4/3` give `b₃ = 3 ≠ 7`; four generations give
  `b₃ = 17/3`; the ratio `∑T₃²/∑Y²` is `1` on the Higgs doublet alone and `9` on the quark
  doublet alone, so `3/5` is not a per-field value.

## Why this matters

`sm_couplings_do_not_unify` and the MSSM crossing theorems of `CouplingUnification` run on
`betaCoeff_SM` and `betaCoeff_MSSM`, which are typed literals and stay so: this module does not
change what those theorems use. What it adds is a proof that the literals equal the values
assembled from the field content whose hypercharges cancel the anomalies
(`AnomalyCancellation`), with the colour and isospin factors read off kernel-checked generator
identities (`smBetaFromContent_eq_betaCoeff_SM`, `mssmBetaFromContent_eq_betaCoeff_MSSM`). The
one-loop formula itself stays cited.

## Where it breaks

* The one-loop formula (`11/3`, `2/3`, `1/3`) is cited, not derived: no loop integral or
  renormalisation is done. Two-loop terms and threshold corrections are absent.
* `T(adjoint) = C_A`, used for the gauginos, is cited. The tie lemmas fix `T_F` and `C_A` from
  the generators; they do not prove that the fundamental or adjoint representation is
  irreducible.
* `su3Index` and `su2Index` return `T_F` for a fundamental (or antifundamental) and `0`
  otherwise. That is the Dynkin index only for the dimensions that occur in this content
  (`content_dims`: colour `1` or `3`, isospin `1` or `2`); a sextet or octet would need
  its own index.
* The Higgs doublets are typed inputs, not `SMFieldType` constructors: `higgs = (1, 2, 1/2)` and
  the MSSM's `H_d = (1, 2, -1/2)` (a `let` inside `mssmBetaFromContent`) are written by hand.
  `higgs_hypercharge_from_content` checks the hypercharge `1/2` against the fermion
  hypercharges through the cited Yukawa invariance conditions, and it is the value of
  `YukawaFermionMasses.higgsHypercharge`, which this module does not import. The colour and
  isospin dimensions `(1, 2)` of the Higgs, the number of doublets `nH`, and the MSSM's second
  doublet are not derived from anything in the tree.
* `∑T₃²` is computed as the `SU(2)` index sum: for a doublet `tr(T₃²) = T_F`, which is
  `su2_trace_normalization 2 2` with `T₃ = su2Gen 2 = σ_z/2`.
* `gutNormalization = ∑T₃²/∑Y²` rests on the cited condition that a simple group normalises all
  its generators alike on a complete multiplet, and `weinbergFromContent = tr T₃² / tr Q²` is
  the cited Georgi-Glashow tree-level relation at the unification scale. Neither is derived
  here, and no `SU(5)` representation is constructed: the `5̄` and `10` subsets are named by
  their SM fields only. The controls show the ratio is not `3/5` on the Higgs doublet or on the
  quark doublet alone.
* `CouplingUnification.lean` and `GUTTest.lean` are not edited. The notes in
  `CouplingUnification` that the β-coefficients are not assembled from Dynkin/Casimir group
  theory (lines 337-338 and 430-431), and the note in
  `Validation/ParticlePhysics/GUTTest.lean` (lines 501-504) that the β-coefficients are
  recorded experimental numerals, become inaccurate once this module lands. GUTTest's point
  that no end-to-end running of `3/8` down to `M_Z` exists stays true.

## References

* D. J. Gross and F. Wilczek, PRL 30 (1973) 1343; H. D. Politzer, PRL 30 (1973) 1346.
* M. E. Machacek and M. T. Vaughn, Nucl. Phys. B 222 (1983) 83.
* S. P. Martin, *A Supersymmetry Primer*, arXiv:hep-ph/9709356 (sign convention, MSSM values).
* H. Georgi, H. R. Quinn and S. Weinberg, PRL 33 (1974) 451; H. Georgi and S. L. Glashow,
  PRL 32 (1974) 438.

All are cited, not read in this run. The arithmetic was rechecked independently with exact
rational arithmetic, and the two in-tree literal triples are reproduced exactly.

Provenance: session 1062, task claude-gut-beta-coefficients-from-field-content-2026-11-19.
-/

set_option autoImplicit false

namespace PhysProof.BetaFromContent

open PhysProof.QFT.SU3ColorFactors

attribute [local instance] LieRing.ofAssociativeRing

/-! ## The cited one-loop formula -/

/-- **One-loop coefficient of a gauge factor** (cited, not derived), in the tree's convention
    `d(1/α)/d(ln μ) = b/(2π)`:
    `b = 11/3 C₂ - 2/3 S_W - 1/3 S_S`, where `C₂` is the adjoint Casimir, `S_W` the total Dynkin
    index of the left-handed Weyl fermions and `S_S` that of the complex scalars. A Dirac fermion
    counts as two Weyl fermions. For `U(1)` put `C₂ = 0` and replace each index by `k · Y²`. -/
def nonAbelianB (C₂ S_W S_S : ℚ) : ℚ := 11 / 3 * C₂ - 2 / 3 * S_W - 1 / 3 * S_S

/-- **The SUSY formula from the general one.** Count each gaugino as a left-handed Weyl fermion in
    the adjoint (index `C₂`, the cited identity `T(adj) = C_A`) and each chiral multiplet of index
    `S` as one Weyl fermion plus one complex scalar. The one-loop formula then gives
    `3 C₂ - S`, for every `C₂` and `S`. -/
theorem nonAbelianB_supermultiplet (C₂ S : ℚ) : nonAbelianB C₂ (C₂ + S) S = 3 * C₂ - S := by
  unfold nonAbelianB
  ring

/-! ## Group factors, pinned by the generators -/

/-- The two group-theory inputs of a simple gauge factor. -/
structure GaugeFactors where
  /-- The adjoint quadratic Casimir `C_A`. -/
  casimirAdj : ℚ
  /-- The Dynkin index `T_F` of the fundamental, `tr(Tₐ T_b) = T_F δₐ_b`. -/
  indexFund : ℚ

/-- `SU(3)`: `C_A = 3`, `T_F = 1/2`; `su3Factors_from_generators` shows these are forced. -/
def su3Factors : GaugeFactors := ⟨3, 1 / 2⟩

/-- `SU(2)`: `C_A = 2`, `T_F = 1/2`; `su2Factors_from_generators` shows these are forced. -/
def su2Factors : GaugeFactors := ⟨2, 1 / 2⟩

/-- **`SU(3)` tie.** For complex `c, t`: the eight colour generators `colorGen` satisfy
    `tr(Tₐ T_b) = t δₐ_b` for all `a, b` and `∑ₐ [Tₐ, [Tₐ, X]] = c X` for every traceless `X`
    if and only if `t = T_F = 1/2` and `c = C_A = 3`. The forward direction instantiates at
    `a = b = 0` and at `X = colorGen 0`; the reverse is `su3_trace_normalization` and
    `su3_adjoint_casimir`. -/
theorem su3Factors_from_generators (c t : ℂ) :
    ((∀ a b : Fin 8, (colorGen a * colorGen b).trace = if a = b then t else 0) ∧
      ∀ X : Matrix (Fin 3) (Fin 3) ℂ, X.trace = 0 →
        ∑ a, ⁅colorGen a, ⁅colorGen a, X⁆⁆ = c • X) ↔
      t = (su3Factors.indexFund : ℂ) ∧ c = (su3Factors.casimirAdj : ℂ) := by
  constructor
  · rintro ⟨ht, hc⟩
    refine ⟨?_, ?_⟩
    · have h := ht 0 0
      rw [su3_trace_normalization] at h
      simp only [ite_true] at h
      rw [← h]
      simp [su3Factors]
    · have h := hc (colorGen 0) (colorGen_traceless 0)
      rw [su3_adjoint_casimir _ (colorGen_traceless 0)] at h
      have h01 := congrArg (fun M : Matrix (Fin 3) (Fin 3) ℂ => M 0 1) h
      simp only [Matrix.smul_apply, smul_eq_mul] at h01
      have hne : colorGen 0 0 1 ≠ 0 := by
        simp [colorGen, colorCoeffR, GaugeLieAlgebra.gellMannMatrix]
      rw [← mul_right_cancel₀ hne h01]
      simp [su3Factors]
  · rintro ⟨rfl, rfl⟩
    refine ⟨fun a b => ?_, fun X hX => ?_⟩
    · rw [su3_trace_normalization]
      simp [su3Factors]
    · rw [su3_adjoint_casimir X hX]
      simp [su3Factors]

/-- **`SU(2)` tie.** For complex `c, t`: the generators `su2Gen a = σₐ/2` satisfy
    `tr(Tₐ T_b) = t δₐ_b` and `∑ₐ [Tₐ, [Tₐ, X]] = c X` for every traceless `X` if and only if
    `t = T_F = 1/2` and `c = C_A = 2`. At `a = b = 2` the trace condition is `tr(T₃²) = T_F`,
    the doublet's `∑T₃² = (1/2)² + (-1/2)²` used by `gutNormalization`. -/
theorem su2Factors_from_generators (c t : ℂ) :
    ((∀ a b : Fin 3, (su2Gen a * su2Gen b).trace = if a = b then t else 0) ∧
      ∀ X : Matrix (Fin 2) (Fin 2) ℂ, X.trace = 0 →
        ∑ a, ⁅su2Gen a, ⁅su2Gen a, X⁆⁆ = c • X) ↔
      t = (su2Factors.indexFund : ℂ) ∧ c = (su2Factors.casimirAdj : ℂ) := by
  have htr : (su2Gen 0).trace = 0 := by
    simp [su2Gen, Matrix.trace_fin_two, PhysProof.Quantum.Pauli.σX]
  constructor
  · rintro ⟨ht, hc⟩
    refine ⟨?_, ?_⟩
    · have h := ht 0 0
      rw [su2_trace_normalization] at h
      simp only [ite_true] at h
      rw [← h]
      simp [su2Factors]
    · have h := hc (su2Gen 0) htr
      rw [su2_adjoint_casimir _ htr] at h
      have h01 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h
      simp only [Matrix.smul_apply, smul_eq_mul] at h01
      have hne : su2Gen 0 0 1 ≠ 0 := by
        simp [su2Gen, PhysProof.Quantum.Pauli.σX]
      rw [← mul_right_cancel₀ hne h01]
      simp [su2Factors]
  · rintro ⟨rfl, rfl⟩
    refine ⟨fun a b => ?_, fun X hX => ?_⟩
    · rw [su2_trace_normalization]
      simp [su2Factors]
    · rw [su2_adjoint_casimir X hX]
      simp [su2Factors]

/-! ## The field content -/

/-- A multiplet of left-handed Weyl fermions (or of complex scalars): its `SU(3)` dimension, its
    `SU(2)` dimension and its hypercharge `Y` (convention `Q = T₃ + Y`). -/
structure Multiplet where
  /-- Dimension of the colour representation. -/
  color : ℕ
  /-- Dimension of the weak-isospin representation. -/
  iso : ℕ
  /-- Hypercharge, with `Q = T₃ + Y`. -/
  Y : ℚ

/-- The multiplet of an `SMFieldType`, read from `colorDim`, `weakIsospinDim` and
    `hypercharge` of `StandardModelGroup`. The right-handed fields are counted as Weyl
    multiplets; their conjugates have the same index and the same `Y²`. -/
def ofField (f : SMFieldType) : Multiplet := ⟨colorDim f, weakIsospinDim f, hypercharge f⟩

/-- The SM Higgs doublet `(1, 2, 1/2)`, a complex scalar. A typed input, not an `SMFieldType`
    constructor; `higgs_hypercharge_from_content` checks its hypercharge. -/
def higgs : Multiplet := ⟨1, 2, 1 / 2⟩

/-- `SU(3)` index of a multiplet: `T_F` per colour triplet, times the isospin multiplicity.
    Correct for colour dimensions `1` and `3` only (see `content_dims`). -/
def su3Index (m : Multiplet) : ℚ := m.iso * if m.color = 3 then su3Factors.indexFund else 0

/-- `SU(2)` index of a multiplet: `T_F` per isospin doublet, times the colour multiplicity.
    Correct for isospin dimensions `1` and `2` only (see `content_dims`). For a doublet it is
    also `∑T₃² = (1/2)² + (-1/2)²`. -/
def su2Index (m : Multiplet) : ℚ := m.color * if m.iso = 2 then su2Factors.indexFund else 0

/-- `∑Y²` over the Weyl components of a multiplet. -/
def ySq (m : Multiplet) : ℚ := m.color * m.iso * m.Y ^ 2

/-- `∑Q²` over the Weyl components of an `SMFieldType`, with `Q = electricCharge f T₃` and
    `T₃ = ±1/2` on a doublet, `0` on a singlet. -/
def qSq (f : SMFieldType) : ℚ :=
  colorDim f * if weakIsospinDim f = 2 then
    electricCharge f (1 / 2) ^ 2 + electricCharge f (-1 / 2) ^ 2
  else electricCharge f 0 ^ 2

/-- **The index functions are exhaustive on this content.** Every `SMFieldType` has colour
    dimension `1` or `3` and isospin dimension `1` or `2`, so the `else 0` branches of `su3Index`
    and `su2Index` are reached only by singlets. -/
theorem content_dims (f : SMFieldType) :
    (colorDim f = 1 ∨ colorDim f = 3) ∧ (weakIsospinDim f = 1 ∨ weakIsospinDim f = 2) := by
  cases f <;> simp [colorDim, weakIsospinDim]

/-- **The typed Higgs hypercharge matches the fermion content.** `higgs.Y = 1/2` equals
    `Y(Q_L) - Y(d_R)`, `Y(u_R) - Y(Q_L)` and `Y(L) - Y(e_R)`, each read from the in-tree
    `hypercharge`. These are the conditions (cited, not derived) for the Yukawa terms
    `Q̄_L H d_R`, `Q̄_L H̃ u_R` and `L̄ H e_R` to be `U(1)_Y` invariant, with `H̃ = iσ₂H*` of
    hypercharge `-1/2`. Under `Q = T₃ + Y` the upper and lower components have charges `1`
    and `0`. Only the hypercharge is checked: the dimensions `(1, 2)` stay typed. -/
theorem higgs_hypercharge_from_content :
    higgs.Y = hypercharge .quarkDoubletL - hypercharge .downQuarkR ∧
    higgs.Y = hypercharge .upQuarkR - hypercharge .quarkDoubletL ∧
    higgs.Y = hypercharge .leptonDoubletL - hypercharge .electronR ∧
    1 / 2 + higgs.Y = 1 ∧ -1 / 2 + higgs.Y = 0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> simp [higgs, hypercharge] <;> norm_num

/-- **Per-generation traces.** Summed over `SMFieldType` (which includes `ν_R`):
    `∑T(SU(3)) = 2`, `∑T(SU(2)) = 2`, `∑Y² = 10/3` and `∑Q² = 16/3`. -/
theorem generation_traces :
    ∑ f, su3Index (ofField f) = 2 ∧ ∑ f, su2Index (ofField f) = 2 ∧
      ∑ f, ySq (ofField f) = 10 / 3 ∧ ∑ f, qSq f = 16 / 3 := by
  rw [show (Finset.univ : Finset SMFieldType) = {.quarkDoubletL, .upQuarkR, .downQuarkR,
    .leptonDoubletL, .electronR, .neutrinoR} from rfl]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    simp [su3Index, su2Index, ySq, qSq, ofField, su3Factors, su2Factors, colorDim,
      weakIsospinDim, hypercharge, electricCharge] <;> norm_num

/-- **`ν_R` contributes nothing.** Removing the right-handed neutrino from the generation leaves
    all four traces unchanged: it is a colour singlet, an isospin singlet and has `Y = Q = 0`. So
    the sums over the whole `Fintype SMFieldType` are the sums over the five SM fields. -/
theorem neutrinoR_contributes_nothing :
    ∑ f ∈ Finset.univ.erase .neutrinoR, su3Index (ofField f) = ∑ f, su3Index (ofField f) ∧
    ∑ f ∈ Finset.univ.erase .neutrinoR, su2Index (ofField f) = ∑ f, su2Index (ofField f) ∧
    ∑ f ∈ Finset.univ.erase .neutrinoR, ySq (ofField f) = ∑ f, ySq (ofField f) ∧
    ∑ f ∈ Finset.univ.erase .neutrinoR, qSq f = ∑ f, qSq f := by
  refine ⟨Finset.sum_erase _ ?_, Finset.sum_erase _ ?_, Finset.sum_erase _ ?_,
    Finset.sum_erase _ ?_⟩ <;>
    simp [su3Index, su2Index, ySq, qSq, ofField, colorDim, weakIsospinDim, hypercharge,
      electricCharge]

/-! ## Hypercharge normalisation and the Weinberg angle -/

/-- **GUT normalisation of hypercharge**, `k = ∑T₃² / ∑Y²` over one generation. The physics
    premise (cited, not derived): a simple group normalises all its generators alike on a
    complete multiplet, so the `U(1)` generator is `√k · Y` and `α₁ = α'/k`. The numerator is the
    `SU(2)` index sum, which equals `∑T₃²` because a doublet has `tr(T₃²) = T_F`. -/
def gutNormalization : ℚ := (∑ f, su2Index (ofField f)) / ∑ f, ySq (ofField f)

/-- **Weinberg angle from the content**, `sin²θ_W = ∑T₃² / ∑Q²` over one generation: the
    tree-level Georgi-Glashow relation at the unification scale (cited). -/
def weinbergFromContent : ℚ := (∑ f, su2Index (ofField f)) / ∑ f, qSq f

/-- **`k = 3/5` and `sin²θ_W = 3/8`.** `gutNormalization = 2/(10/3) = 3/5`;
    `weinbergFromContent = 2/(16/3) = 3/8`, which is `weinbergAngle_GUT`, and which here also
    equals `k/(1 + k)`, the value `g'² = k g²` gives at equal couplings. The ratio
    `∑T₃²/∑Y²` is `3/5` on each `SU(5)` multiplet separately, `5̄ = {d_R, L}` and
    `10 = {Q, u_R, e_R}` (named by their SM fields; no `SU(5)` representation is built). -/
theorem gut_normalization_and_weinberg :
    gutNormalization = 3 / 5 ∧ weinbergFromContent = weinbergAngle_GUT ∧
      weinbergFromContent = gutNormalization / (1 + gutNormalization) ∧
      (∑ f ∈ {.downQuarkR, .leptonDoubletL}, su2Index (ofField f)) /
          (∑ f ∈ {.downQuarkR, .leptonDoubletL}, ySq (ofField f)) = 3 / 5 ∧
      (∑ f ∈ {.quarkDoubletL, .upQuarkR, .electronR}, su2Index (ofField f)) /
          (∑ f ∈ {.quarkDoubletL, .upQuarkR, .electronR}, ySq (ofField f)) = 3 / 5 := by
  obtain ⟨-, h2, hY, hQ⟩ := generation_traces
  have hk : gutNormalization = 3 / 5 := by
    rw [gutNormalization, h2, hY]
    norm_num
  refine ⟨hk, ?_, ?_, ?_, ?_⟩
  · rw [weinbergFromContent, h2, hQ, weinbergAngle_GUT]
    norm_num
  · rw [weinbergFromContent, h2, hQ, hk]
    norm_num
  all_goals
    simp [su2Index, ySq, ofField, su2Factors, colorDim, weakIsospinDim, hypercharge]
    norm_num

/-- **The `3` and `5` of `weinbergAngle_running` are `k`.** For all real inverse couplings
    `a₁ = α₁⁻¹`, `a₂ = α₂⁻¹` (no positivity needed, with Lean's `x/0 = 0` on both sides):
    `3 a₂ / (5 a₁ + 3 a₂) = k a₂ / (a₁ + k a₂)` with `k = gutNormalization`. -/
theorem weinbergAngle_running_eq_content (a₁ a₂ : ℝ) :
    weinbergAngle_running a₁ a₂ =
      (gutNormalization : ℝ) * a₂ / (a₁ + (gutNormalization : ℝ) * a₂) := by
  rw [gut_normalization_and_weinberg.1]
  unfold weinbergAngle_running
  push_cast
  rw [← mul_div_mul_left ((3 / 5 : ℝ) * a₂) (a₁ + 3 / 5 * a₂) (by norm_num : (5 : ℝ) ≠ 0)]
  congr 1 <;> ring

/-! ## The β-coefficients -/

/-- **SM one-loop coefficients from the content**, with `nGen` generations of `SMFieldType` and
    `nH` Higgs doublets. `b₁` uses `k · Y²` with `k = gutNormalization`. -/
def smBetaFromContent (nGen nH : ℕ) : BetaCoefficients where
  b1 := nonAbelianB 0 (gutNormalization * (nGen * ∑ f, ySq (ofField f)))
    (gutNormalization * (nH * ySq higgs))
  b2 := nonAbelianB su2Factors.casimirAdj (nGen * ∑ f, su2Index (ofField f))
    (nH * su2Index higgs)
  b3 := nonAbelianB su3Factors.casimirAdj (nGen * ∑ f, su3Index (ofField f))
    (nH * su3Index higgs)

/-- **MSSM one-loop coefficients from the content**: `nGen` generations of chiral multiplets and
    the two Higgs doublets `H_u = (1, 2, 1/2)` and `H_d = (1, 2, -1/2)`, both typed inputs
    (`H_d` is the local `hd`, with `Y = -higgs.Y`). Each factor uses
    `nonAbelianB C (C + S) S`: gauginos as adjoint Weyl fermions, chiral multiplets as one Weyl
    fermion and one complex scalar each (`nonAbelianB_supermultiplet`). -/
def mssmBetaFromContent (nGen : ℕ) : BetaCoefficients :=
  let hd : Multiplet := ⟨1, 2, -1 / 2⟩
  let b : ℚ → ℚ → ℚ := fun C S => nonAbelianB C (C + S) S
  { b1 := b 0 (gutNormalization * (nGen * ∑ f, ySq (ofField f) + ySq higgs + ySq hd))
    b2 := b su2Factors.casimirAdj
      (nGen * ∑ f, su2Index (ofField f) + su2Index higgs + su2Index hd)
    b3 := b su3Factors.casimirAdj
      (nGen * ∑ f, su3Index (ofField f) + su3Index higgs + su3Index hd) }

/-- **The SM coefficients for every `nGen` and `nH`:**
    `b₁ = -4/3 nGen - 1/10 nH`, `b₂ = 22/3 - 4/3 nGen - 1/6 nH`, `b₃ = 11 - 4/3 nGen`. -/
theorem smBetaFromContent_formula (nGen nH : ℕ) :
    (smBetaFromContent nGen nH).b1 = -(4 / 3) * nGen - 1 / 10 * nH ∧
    (smBetaFromContent nGen nH).b2 = 22 / 3 - 4 / 3 * nGen - 1 / 6 * nH ∧
    (smBetaFromContent nGen nH).b3 = 11 - 4 / 3 * nGen := by
  obtain ⟨h3, h2, hY, -⟩ := generation_traces
  have hk := gut_normalization_and_weinberg.1
  simp only [smBetaFromContent, nonAbelianB, h3, h2, hY, hk]
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [su3Index, su2Index, ySq, higgs, su2Factors, su3Factors] <;> ring

/-- **`smBetaFromContent 3 1 = betaCoeff_SM`.** Three generations and one Higgs doublet give
    `(-41/10, 19/6, 7)`, the literal of `CouplingUnification`. -/
theorem smBetaFromContent_eq_betaCoeff_SM : smBetaFromContent 3 1 = betaCoeff_SM := by
  obtain ⟨h1, h2, h3⟩ := smBetaFromContent_formula 3 1
  have e : smBetaFromContent 3 1 = ⟨(smBetaFromContent 3 1).b1, (smBetaFromContent 3 1).b2,
      (smBetaFromContent 3 1).b3⟩ := rfl
  rw [e, h1, h2, h3, betaCoeff_SM]
  norm_num

/-- **The MSSM coefficients for every `nGen`:**
    `b₁ = -2 nGen - 3/5`, `b₂ = 5 - 2 nGen`, `b₃ = 9 - 2 nGen`. -/
theorem mssmBetaFromContent_formula (nGen : ℕ) :
    (mssmBetaFromContent nGen).b1 = -2 * nGen - 3 / 5 ∧
    (mssmBetaFromContent nGen).b2 = 5 - 2 * nGen ∧
    (mssmBetaFromContent nGen).b3 = 9 - 2 * nGen := by
  obtain ⟨h3, h2, hY, -⟩ := generation_traces
  have hk := gut_normalization_and_weinberg.1
  simp only [mssmBetaFromContent, nonAbelianB_supermultiplet, h3, h2, hY, hk]
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [su3Index, su2Index, ySq, higgs, su2Factors, su3Factors] <;> ring

/-- **`mssmBetaFromContent 3 = betaCoeff_MSSM`**: `(-33/5, -1, 3)`. -/
theorem mssmBetaFromContent_eq_betaCoeff_MSSM : mssmBetaFromContent 3 = betaCoeff_MSSM := by
  obtain ⟨h1, h2, h3⟩ := mssmBetaFromContent_formula 3
  have e : mssmBetaFromContent 3 = ⟨(mssmBetaFromContent 3).b1, (mssmBetaFromContent 3).b2,
      (mssmBetaFromContent 3).b3⟩ := rfl
  rw [e, h1, h2, h3, betaCoeff_MSSM]
  norm_num

/-- **Asymptotic freedom of `SU(3)` holds exactly up to eight generations**: for every `nGen` and
    every number of Higgs doublets `nH`, `0 < b₃ ↔ nGen ≤ 8` (`b₃ = 11 - 4 nGen/3`; the Higgs is
    a colour singlet). -/
theorem b3_asymptoticallyFree_iff (nGen nH : ℕ) :
    0 < (smBetaFromContent nGen nH).b3 ↔ nGen ≤ 8 := by
  rw [(smBetaFromContent_formula nGen nH).2.2]
  constructor
  · intro h
    by_contra hn
    have h9 : (9 : ℚ) ≤ nGen := by exact_mod_cast (by omega : 9 ≤ nGen)
    linarith
  · intro hn
    have h8 : (nGen : ℚ) ≤ 8 := by exact_mod_cast hn
    linarith

/-- **Controls.** (1) Without the Higgs, `b₂ = 10/3`, not `19/6`. (2) Without the `3/5`,
    `b₁ = -41/6`, not `-41/10`. (3) Weyl sums weighted with the Dirac coefficient `4/3`
    (equivalently, every Weyl fermion counted twice) give `b₃ = 3`, not `7`. (4) Four generations
    give `b₃ = 17/3`. (5) `∑T₃²/∑Y²` is `1` on the Higgs doublet alone and `9` on the quark
    doublet alone, so `3/5` is not a per-field value (it holds on the `5̄` and `10` subsets,
    `gut_normalization_and_weinberg`). The `b₃ = 3` of (3) equals the MSSM `b₃` by
    arithmetic coincidence (`11 - 8 = 9 - 6`); no physical link is claimed. -/
theorem beta_controls :
    (smBetaFromContent 3 0).b2 = 10 / 3 ∧
    nonAbelianB 0 (3 * ∑ f, ySq (ofField f)) (ySq higgs) = -41 / 6 ∧
    nonAbelianB 0 (3 * ∑ f, ySq (ofField f)) (ySq higgs) ≠ betaCoeff_SM.b1 ∧
    nonAbelianB su3Factors.casimirAdj (2 * (3 * ∑ f, su3Index (ofField f))) 0 = 3 ∧
    (smBetaFromContent 4 1).b3 = 17 / 3 ∧
    su2Index higgs / ySq higgs = 1 ∧
    su2Index (ofField .quarkDoubletL) / ySq (ofField .quarkDoubletL) = 9 := by
  obtain ⟨h3, -, hY, -⟩ := generation_traces
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [(smBetaFromContent_formula 3 0).2.1]
    norm_num
  · rw [hY]
    simp [nonAbelianB, ySq, higgs]
    norm_num
  · rw [hY, betaCoeff_SM]
    simp [nonAbelianB, ySq, higgs]
    norm_num
  · rw [h3]
    simp [nonAbelianB, su3Factors]
    norm_num
  · rw [(smBetaFromContent_formula 4 1).2.2]
    norm_num
  · simp [su2Index, ySq, higgs, su2Factors]
    norm_num
  · simp [su2Index, ySq, ofField, colorDim, weakIsospinDim, hypercharge, su2Factors]
    norm_num

/-! ## Instances and kernel checks -/

#check @su3Factors_from_generators
#check @su2Factors_from_generators
#check @nonAbelianB_supermultiplet
#check @higgs_hypercharge_from_content
#check @generation_traces
#check @smBetaFromContent_eq_betaCoeff_SM
#check @mssmBetaFromContent_eq_betaCoeff_MSSM
#check @gut_normalization_and_weinberg
#check @weinbergAngle_running_eq_content
#check @b3_asymptoticallyFree_iff

assert_pure_kernel nonAbelianB_supermultiplet
assert_pure_kernel su3Factors_from_generators
assert_pure_kernel su2Factors_from_generators
assert_pure_kernel content_dims
assert_pure_kernel higgs_hypercharge_from_content
assert_pure_kernel generation_traces
assert_pure_kernel neutrinoR_contributes_nothing
assert_pure_kernel gut_normalization_and_weinberg
assert_pure_kernel weinbergAngle_running_eq_content
assert_pure_kernel smBetaFromContent_formula
assert_pure_kernel smBetaFromContent_eq_betaCoeff_SM
assert_pure_kernel mssmBetaFromContent_formula
assert_pure_kernel mssmBetaFromContent_eq_betaCoeff_MSSM
assert_pure_kernel b3_asymptoticallyFree_iff
assert_pure_kernel beta_controls

#print axioms su3Factors_from_generators
#print axioms su2Factors_from_generators
#print axioms higgs_hypercharge_from_content
#print axioms generation_traces
#print axioms gut_normalization_and_weinberg
#print axioms weinbergAngle_running_eq_content
#print axioms smBetaFromContent_eq_betaCoeff_SM
#print axioms mssmBetaFromContent_eq_betaCoeff_MSSM
#print axioms b3_asymptoticallyFree_iff
#print axioms beta_controls

end PhysProof.BetaFromContent
