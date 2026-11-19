/- @dashboard
id: phase_covariant_cloning
label: Phase-Covariant 1→3 Cloner — 5/6 on the Whole Equator
domain: quantum_info
phase: 10
difficulty: medium
blockedBy: quantum_cloning_test, buzek_hillery_cloner
blocks:
desc: An explicit ancilla-free 1→3 qubit cloner, |0⟩ ↦ |W⟩ = (|001⟩+|010⟩+|100⟩)/√3 and |1⟩ ↦ |W̄⟩ = (|011⟩+|101⟩+|110⟩)/√3, written as a three-qubit amplitude table. Its three single-qubit marginals are computed by explicit partial traces and proved equal to (2/3)|ψ⟩⟨ψ| + (1/3)·diag(|b|²,|a|²) for input ψ = a|0⟩ + b|1⟩. For unit inputs the clone fidelity is 2/3 + (2/3)|a|²|b|²: exactly 5/6 for every equatorial input (and only there), exactly 2/3 at the two poles (and only there), and 7/9 on average over the Bloch sphere.
relevance: QuantumCloningTest.lean records the Sciarrino 2005 phase-covariant measurement F ≈ 0.833 ± 0.02 and cites the optimal phase-covariant law phaseCovariantFidelityOdd 3 = 5/6 with no achieving map in the tree. This module supplies an achieving map, an isometry, with all three clones at fidelity exactly 5/6 on every equatorial input. Its fidelity varies with the input and falls to 2/3 < 7/9 at the poles, so it does not reach the universal 1→3 value on every input. That 5/6 is optimal among phase-covariant cloners stays cited (Fan et al. 2002; D'Ariano–Macchiavello 2003); only achievability is proved.
ref: Sciarrino & De Martini, PRA 72, 062313 (2005); Fan, Matsumoto, Wang, Wadati, PRA 65, 012304 (2002); D'Ariano & Macchiavello, PRA 67, 042306 (2003); Werner, PRA 58, 1827 (1998)
url: https://doi.org/10.1103/PhysRevA.72.062313
-/

/- PLAIN
One original goes in and three copies come out. The machine does not read the original. It spreads the original's single "0 or 1" over three slots in a fixed, symmetric way, so each copy carries a share of it plus a little noise. We compute each copy exactly by averaging over the two slots we are not looking at. The quality of a copy depends only on the original's latitude on the globe of qubit states. On the equator every copy is five-sixths faithful. That is the value the 2005 optical experiment aimed for, and it lies inside the 0.833 ± 0.02 the experiment reports. At the poles it drops to two-thirds. Averaged over the whole globe it is seven-ninths, the best that any machine copying all originals equally well can manage, according to the cited theorem.
confidence: 78
breaks: "Latitude on a globe" is the Bloch-sphere picture: the fidelity is an overlap probability, not a fraction of readable text, and "copies" are reduced density matrices of one entangled three-qubit state, not independent objects. The proof covers achievability only. That no phase-covariant copier beats five-sixths is cited, not proved here, and the seven-ninths average matching the universal optimum is an equality of numbers, not a derived optimality statement.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="22" cy="40" r="14" stroke="var(--text2)"/>
  <ellipse cx="22" cy="40" rx="14" ry="4.5" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="22" cy="26" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="22" cy="54" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="38" y1="40" x2="50" y2="40" stroke="var(--text2)"/>
  <polyline points="47 37 50 40 47 43" stroke="var(--text2)"/>
  <rect x="54" y="14" width="18" height="12" rx="1.5" stroke="var(--green)"/>
  <rect x="54" y="34" width="18" height="12" rx="1.5" stroke="var(--green)"/>
  <rect x="54" y="54" width="18" height="12" rx="1.5" stroke="var(--green)"/>
  <text x="63" y="23" font-size="7" fill="var(--green)" stroke="none" text-anchor="middle">5/6</text>
  <text x="63" y="43" font-size="7" fill="var(--green)" stroke="none" text-anchor="middle">5/6</text>
  <text x="63" y="63" font-size="7" fill="var(--green)" stroke="none" text-anchor="middle">5/6</text>
</svg>
-/

import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Basic.Complex.Basic
import Mathlib.Analysis.RCLike.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Complex.Order
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic.LinearCombination
import PhysProof.Physics.Quantum.BuzekHillery
import PhysProof.Validation.QuantumCloningTest
import PhysProof.Util.AssertPureKernel

/-!
# An explicit 1→3 phase-covariant cloner: achievability of 5/6 on the equator

`QuantumCloningTest.lean` cites the optimal phase-covariant `1→M` fidelity for
odd `M`, `phaseCovariantFidelityOdd M = 1/2 + (M+1)/(4M)`, whose `M = 3`
value `5/6` is the number behind the Sciarrino–De Martini (2005) measurement
`F ≈ 0.833 ± 0.02`. No map attaining it was in the tree (a search of
`PhysProof/` for phase-covariant, economical, W-state and 1→3 cloner
constructions on 2026-11-18 found none). This module builds one and computes
all three of its clones exactly.

## Construction

The ancilla-free map on a qubit `ψ = a|0⟩ + b|1⟩` is

    |0⟩ ↦ |W⟩ = (|001⟩ + |010⟩ + |100⟩)/√3
    |1⟩ ↦ |W̄⟩ = (|011⟩ + |101⟩ + |110⟩)/√3

so `ψ ↦ a|W⟩ + b|W̄⟩`: the amplitude of a three-qubit basis state is `a` if it
has exactly one `1`, `b` if it has exactly two, and `0` otherwise. As in
`BuzekHillery.lean`, `pcOutput a b` stores this state **scaled by `√3`**, so
every amplitude is `a`, `b` or `0` and no square root appears. The factor
`1/3` is restored in the marginals, and `pcOutput_inner` records the scaling.
The rank-one matrix `|ψ⟩⟨ψ|` (`BuzekHillery.inputProjector`) and the unit-input
bridge `a·conj a + b·conj b = 1` (`BuzekHillery.unit_input_bridge`) are reused
from that module, not redefined.

## Main results

All statements below are sorry-free and use only `propext`,
`Classical.choice` and `Quot.sound`.

* `pcOutput_inner`: `⟨Φ(ψ), Φ(ψ')⟩ = 3⟨ψ, ψ'⟩`, so `ψ ↦ Φ(ψ)/√3` is an
  isometry `ℂ² → ℂ⁸`. In particular `⟨W|W̄⟩ = 0` and both have norm one
  (`wState_orthogonal_wBarState`, `wState_norm`, `wBarState_norm`).
* `marginal1_eq_marginal2`, `marginal1_eq_marginal3`: the three one-qubit
  marginals are the same matrix (the cloner is symmetric), for every `a, b`.
* `marginal1_apply`, `marginal1_mixture`: each marginal is
  `[[(2|a|²+|b|²)/3, (2/3)·a·b̄], [(2/3)·b·ā, (|a|²+2|b|²)/3]]`, equivalently
  `(2/3)|ψ⟩⟨ψ| + (1/3)·diag(|b|², |a|²)`. This is a ring identity with no
  normalization hypothesis. `marginal1_posSemidef` and `marginal1_trace` make
  it a density matrix for unit input.
* `cloneFidelity_eq`: `⟨ψ|ρ|ψ⟩ = (2/3)(|a|²+|b|²)² + (2/3)|a|²|b|²`, and
  `cloneFidelity_unit`: `= 2/3 + (2/3)|a|²|b|²` for unit input;
  `cloneFidelity_unit_latitude`: `= 2/3 + (1 − z²)/6` with
  `z = |a|² − |b|²` the Bloch `z`-coordinate.
* `cloneFidelity_equatorial` and `clones_equatorial_fidelity`: fidelity
  **exactly `5/6` on all three clones for every equatorial input**, i.e. every
  `(a, b)` with `|a|² = |b|² = 1/2`, with no phase convention.
  `cloneFidelity_eq_five_sixths_iff`: among unit inputs, `5/6` is attained
  exactly on the equator. `cloneFidelity_le_five_sixths`: it is the maximum.
* `cloneFidelity_north`, `cloneFidelity_south`,
  `cloneFidelity_eq_two_thirds_iff`: fidelity `2/3` exactly at the two poles.
  `two_thirds_le_cloneFidelity`: `2/3` is the minimum over unit inputs.
* `pcOutput_phase_covariant`: `R_u^{⊗3} Φ(ψ) = u · Φ(R_u ψ)` with
  `R_u = diag(1, u)`, an amplitude identity valid for every `u : ℂ`; for
  `|u| = 1` this is covariance under rotations about the Bloch `z`-axis,
  up to the global phase `u`. `marginal1_phase_covariant` is the marginal
  form, `cloneFidelity_phase_invariant` the fidelity form.
* `cloneFidelity_bloch`: at the Bloch point `(θ, φ)` the fidelity is
  `2/3 + sin²θ/6`. `blochAverage`: its average over the sphere is `7/9`.
  `latitudeAverage`: `(1/2)∫_{-1}^{1} (2/3 + (1 − c²)/6) dc = 7/9`, a real
  integral of the closed form of `cloneFidelity_bloch_latitude`. The change of
  variables `c = cos θ` linking it to the sphere average is not formalized;
  `blochAverage` is the statement about the cloner.
* `marginal1_eq_buzekHillery_cloneA_iff`: for unit input, the 1→3 clone equals
  the Bužek–Hillery 1→2 clone `(2/3)|ψ⟩⟨ψ| + (1/6)·1` as a matrix if and only if
  the input is equatorial.
* Bridge to `QuantumCloningTest.lean`: the equatorial fidelity equals
  `phaseCovariantFidelityOdd 3` and lies in the Sciarrino `1σ` interval
  `[0.813, 0.853]` and in the `SciarrinoPhaseCovariantTest` band `[7/9, 0.86]`;
  the sphere average equals `wernerUniversalFidelity 3`; the pole value `2/3`
  lies strictly below it, so the map is not a universal cloner at the Werner
  level (`not_universal_at_werner`).

## Honest scope

**Proved here:** achievability. One explicit isometry attains fidelity `5/6`
on each of its three clones for every pure equatorial input, and its fidelity
on every pure input is computed in closed form.

**Cited, not proved here:** optimality. That no phase-covariant 1→3 cloner
exceeds `5/6` on the equator is the cited law
`phaseCovariantFidelityOdd` (Fan–Matsumoto–Wang–Wadati, PRA 65, 012304
(2002); D'Ariano–Macchiavello, PRA 67, 042306 (2003)), whose optimality proof
stays open in `QuantumCloningTest.lean`. Likewise `wernerUniversalFidelity 3 =
7/9` is Werner's cited universal optimum. The equality of this cloner's sphere
average with `7/9` is an equality of numbers. Reading it as "this cloner,
averaged over all rotations, saturates the universal 1→3 bound" needs the
standard twirling argument and Werner's theorem, neither of which is
formalized here.

**Conventions.** Fidelity is the single-clone overlap `⟨ψ|ρ|ψ⟩` with a pure
input, as in `BuzekHillery.lean`. The sphere average is defined by the
spherical-coordinate formula `(1/4π)∫₀^{2π}∫₀^π F(θ, φ) sin θ dθ dφ` with the
Bloch parametrization `a = cos(θ/2)`, `b = e^{iφ} sin(θ/2)`. This is the
standard normalized surface measure, used here as the definition; it is not
derived from a measure on a sphere in Mathlib. The extension of the isometry
to a unitary on a larger space, and the cloner as a channel on mixed inputs,
are standard and not formalized. The Sciarrino comparison sets an ideal value
beside a cited experimental interval; the module does not model the
experiment's apparatus.

**Layering.** The bridge theorems import `PhysProof.Validation.QuantumCloningTest`
so that they name the in-tree objects (`phaseCovariantFidelityOdd`,
`wernerUniversalFidelity`, `sciarrino_1to3_phase_covariant_cloning`) and
break if those change. Edges touching `Validation/` are exempt from the
architecture-layer gate. If `QuantumCloningTest.lean` should later cite this
cloner itself, that bridge section has to move there and this import has to go.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof.Quantum.PhaseCovariantCloning

open Matrix

/-! ## The cloner state and its three marginals -/

/-- The phase-covariant cloner output for input `ψ = a|0⟩ + b|1⟩`, **scaled by
`√3`**: the state `√3·(a|W⟩ + b|W̄⟩)`. Index order `(qubit 1, qubit 2, qubit 3)`.
Nonzero amplitudes:

    Φ(0,0,1) = Φ(0,1,0) = Φ(1,0,0) = a      (one excitation: |W⟩)
    Φ(0,1,1) = Φ(1,0,1) = Φ(1,1,0) = b      (two excitations: |W̄⟩)

and `Φ(0,0,0) = Φ(1,1,1) = 0`. The normalization `1/3` is restored in the
marginals. -/
noncomputable def pcOutput (a b : ℂ) : Fin 2 → Fin 2 → Fin 2 → ℂ :=
  ![![![0, a], ![a, b]], ![![a, b], ![b, 0]]]

/-- `√3·|W⟩ = |001⟩ + |010⟩ + |100⟩`, the image of `|0⟩` (scaled). -/
noncomputable def wState : Fin 2 → Fin 2 → Fin 2 → ℂ := pcOutput 1 0

/-- `√3·|W̄⟩ = |011⟩ + |101⟩ + |110⟩`, the image of `|1⟩` (scaled). -/
noncomputable def wBarState : Fin 2 → Fin 2 → Fin 2 → ℂ := pcOutput 0 1

/-- Reduced density matrix of **clone 1**: the partial trace of `|Φ⟩⟨Φ|/3` over
qubits 2 and 3, `ρ₁(i,j) = (1/3)·∑_{q,r} Φ(i,q,r)·conj Φ(j,q,r)`. -/
noncomputable def marginal1 (a b : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => (1 / 3 : ℂ) * ∑ q : Fin 2, ∑ r : Fin 2,
    pcOutput a b i q r * (starRingEnd ℂ) (pcOutput a b j q r)

/-- Reduced density matrix of **clone 2**: partial trace over qubits 1 and 3. -/
noncomputable def marginal2 (a b : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => (1 / 3 : ℂ) * ∑ p : Fin 2, ∑ r : Fin 2,
    pcOutput a b p i r * (starRingEnd ℂ) (pcOutput a b p j r)

/-- Reduced density matrix of **clone 3**: partial trace over qubits 1 and 2. -/
noncomputable def marginal3 (a b : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => (1 / 3 : ℂ) * ∑ p : Fin 2, ∑ q : Fin 2,
    pcOutput a b p q i * (starRingEnd ℂ) (pcOutput a b p q j)

/-- The quadratic form `⟨ψ|ρ|ψ⟩ = ∑ᵢⱼ conj ψᵢ · ρᵢⱼ · ψⱼ` for `ψ = (a, b)`. For
a unit input and a clone marginal `ρ` this is the clone fidelity. -/
noncomputable def qform (ρ : Matrix (Fin 2) (Fin 2) ℂ) (a b : ℂ) : ℂ :=
  ∑ i : Fin 2, ∑ j : Fin 2, (starRingEnd ℂ) (![a, b] i) * ρ i j * ![a, b] j

/-! ### Entry sanity checks -/

example (a b : ℂ) : pcOutput a b 0 0 0 = 0 := by simp [pcOutput]
example (a b : ℂ) : pcOutput a b 1 0 0 = a := by simp [pcOutput]
example (a b : ℂ) : pcOutput a b 0 1 1 = b := by simp [pcOutput]
example (a b : ℂ) : pcOutput a b 1 1 1 = 0 := by simp [pcOutput]

/-- The rank-one matrix `|ψ⟩⟨ψ|` is reused from `BuzekHillery.inputProjector`
(entrywise `ψᵢ · conj ψⱼ`), not redefined here. It is Mathlib's
`vecMulVec ψ (star ψ)`, which is what `marginal1_posSemidef` needs. -/
theorem inputProjector_eq_vecMulVec (a b : ℂ) :
    BuzekHillery.inputProjector a b = Matrix.vecMulVec ![a, b] (star ![a, b]) := rfl

/-- Linearity of the encoding: `Φ(a, b) = a·W + b·W̄` (both scaled by `√3`). -/
theorem pcOutput_eq_add (a b : ℂ) : pcOutput a b = a • wState + b • wBarState := by
  funext p q r
  fin_cases p <;> fin_cases q <;> fin_cases r <;> simp [pcOutput, wState, wBarState]

/-! ## The isometry -/

/-- **Inner-product preservation** (conjugate-linear in the first slot):
`⟨Φ(ψ), Φ(ψ')⟩ = 3·⟨ψ, ψ'⟩`. The factor `3` is the disclosed `√3` scaling squared,
so `ψ ↦ Φ(ψ)/√3` is an isometry `ℂ² → ℂ⁸`, a physical (norm-preserving linear)
evolution. Its extension to a unitary on a larger space is standard and not
formalized here. -/
theorem pcOutput_inner (a b a' b' : ℂ) :
    (∑ p : Fin 2, ∑ q : Fin 2, ∑ r : Fin 2,
      (starRingEnd ℂ) (pcOutput a b p q r) * pcOutput a' b' p q r) =
    3 * ((starRingEnd ℂ) a * a' + (starRingEnd ℂ) b * b') := by
  simp only [pcOutput, Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
    map_zero]
  ring

/-- `⟨W|W̄⟩ = 0`: the two code words are orthogonal. -/
theorem wState_orthogonal_wBarState :
    (∑ p : Fin 2, ∑ q : Fin 2, ∑ r : Fin 2,
      (starRingEnd ℂ) (wState p q r) * wBarState p q r) = 0 := by
  rw [wState, wBarState, pcOutput_inner]; simp

/-- `‖√3·W‖² = 3`, i.e. `|W⟩` has norm one. -/
theorem wState_norm :
    (∑ p : Fin 2, ∑ q : Fin 2, ∑ r : Fin 2,
      (starRingEnd ℂ) (wState p q r) * wState p q r) = 3 := by
  rw [wState, pcOutput_inner]; simp

/-- `‖√3·W̄‖² = 3`, i.e. `|W̄⟩` has norm one. -/
theorem wBarState_norm :
    (∑ p : Fin 2, ∑ q : Fin 2, ∑ r : Fin 2,
      (starRingEnd ℂ) (wBarState p q r) * wBarState p q r) = 3 := by
  rw [wBarState, pcOutput_inner]; simp

/-- For unit input the scaled output has `‖Φ‖² = 3`, so the physical state `Φ/√3`
is normalized. The unit-input bridge `a·conj a + b·conj b = 1` is
`BuzekHillery.unit_input_bridge`, reused here. -/
theorem pcOutput_norm {a b : ℂ} (h : Complex.normSq a + Complex.normSq b = 1) :
    (∑ p : Fin 2, ∑ q : Fin 2, ∑ r : Fin 2,
      (starRingEnd ℂ) (pcOutput a b p q r) * pcOutput a b p q r) = 3 := by
  rw [pcOutput_inner]
  linear_combination (3 : ℂ) * BuzekHillery.unit_input_bridge h

/-! ## The clone marginals -/

/-- Clones 1 and 2 are the same matrix, for every `a, b`. -/
theorem marginal1_eq_marginal2 (a b : ℂ) : marginal1 a b = marginal2 a b := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [marginal1, marginal2, pcOutput, Fin.sum_univ_two]

/-- Clones 1 and 3 are the same matrix, for every `a, b`. -/
theorem marginal1_eq_marginal3 (a b : ℂ) : marginal1 a b = marginal3 a b := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [marginal1, marginal3, pcOutput, Fin.sum_univ_two]

/-- **The clone marginal in closed form**, for every `a, b` (no normalization):
`ρ = [[(2|a|²+|b|²)/3, (2/3)·a·b̄], [(2/3)·b·ā, (|a|²+2|b|²)/3]]`. -/
theorem marginal1_apply (a b : ℂ) :
    marginal1 a b = !![(2 * (a * (starRingEnd ℂ) a) + b * (starRingEnd ℂ) b) / 3,
      (2 / 3) * (a * (starRingEnd ℂ) b);
      (2 / 3) * (b * (starRingEnd ℂ) a),
      (a * (starRingEnd ℂ) a + 2 * (b * (starRingEnd ℂ) b)) / 3] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [marginal1, pcOutput, Fin.sum_univ_two] <;> ring

/-- **Mixture form**, for every `a, b`:
`ρ = (2/3)·|ψ⟩⟨ψ| + (1/3)·diag(|b|², |a|²)`. With weight `2/3` the clone is the
input; the remaining `1/3` is the input with its two populations swapped and its
coherence removed. That noise term is a multiple of the identity exactly when
`|a|² = |b|²`, i.e. on the equator. -/
theorem marginal1_mixture (a b : ℂ) :
    marginal1 a b = (2 / 3 : ℂ) • BuzekHillery.inputProjector a b +
      (1 / 3 : ℂ) • Matrix.diagonal ![b * (starRingEnd ℂ) b, a * (starRingEnd ℂ) a] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [marginal1, BuzekHillery.inputProjector, pcOutput, Fin.sum_univ_two,
      Matrix.diagonal] <;> ring

open scoped ComplexOrder in
/-- The clone marginal is positive semidefinite for every `a, b`: by
`marginal1_mixture` it is a nonnegative combination of `|ψ⟩⟨ψ|` and a diagonal
matrix with nonnegative entries. -/
theorem marginal1_posSemidef (a b : ℂ) : (marginal1 a b).PosSemidef := by
  rw [marginal1_mixture]
  refine Matrix.PosSemidef.add ?_ ?_
  · rw [inputProjector_eq_vecMulVec]
    exact (Matrix.posSemidef_vecMulVec_self_star _).smul (by rw [Complex.le_def]; norm_num)
  · refine Matrix.PosSemidef.smul ?_ (by rw [Complex.le_def]; norm_num)
    refine Matrix.PosSemidef.diagonal ?_
    intro i
    fin_cases i
    · simp only [Complex.mul_conj]
      exact Complex.zero_le_real.mpr (Complex.normSq_nonneg _)
    · simp only [Complex.mul_conj]
      exact Complex.zero_le_real.mpr (Complex.normSq_nonneg _)

open scoped ComplexOrder in
/-- The clone marginal is Hermitian, for every `a, b`. -/
theorem marginal1_isHermitian (a b : ℂ) : (marginal1 a b).IsHermitian :=
  (marginal1_posSemidef a b).isHermitian

/-- For unit input the clone marginal has trace one. With
`marginal1_posSemidef` it is a density matrix. -/
theorem marginal1_trace {a b : ℂ} (h : Complex.normSq a + Complex.normSq b = 1) :
    (marginal1 a b).trace = 1 := by
  have hS := BuzekHillery.unit_input_bridge h
  simp only [Matrix.trace, Matrix.diag, marginal1, Matrix.of_apply, pcOutput,
    Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, map_zero]
  linear_combination hS

/-! ## The fidelity in closed form -/

/-- The fidelity quadratic form as a **homogeneous polynomial identity** (no
normalization): `⟨ψ|ρ|ψ⟩ = (2/3)(|a|²+|b|²)² + (2/3)|a|²|b|²`, with `|a|²` written
`a·conj a`. Pure `ring`. -/
theorem qform_marginal1 (a b : ℂ) :
    qform (marginal1 a b) a b =
      (2 / 3 : ℂ) * (a * (starRingEnd ℂ) a + b * (starRingEnd ℂ) b) ^ 2 +
      (2 / 3 : ℂ) * (a * (starRingEnd ℂ) a) * (b * (starRingEnd ℂ) b) := by
  simp only [qform, marginal1, Matrix.of_apply, pcOutput, Fin.sum_univ_two,
    Matrix.cons_val_zero, Matrix.cons_val_one, map_zero]
  ring

/-- The fidelity quadratic form is real: it is the cast of
`(2/3)(|a|²+|b|²)² + (2/3)|a|²|b|²`. -/
theorem qform_marginal1_ofReal (a b : ℂ) :
    qform (marginal1 a b) a b =
      (((2 / 3) * (Complex.normSq a + Complex.normSq b) ^ 2 +
        (2 / 3) * Complex.normSq a * Complex.normSq b : ℝ) : ℂ) := by
  rw [qform_marginal1, Complex.mul_conj, Complex.mul_conj]
  push_cast
  ring

/-- The quadratic form `⟨ψ|ρ₁|ψ⟩` as a real number (its real part; it has no
imaginary part, `qform_marginal1_eq_ofReal`). For a unit input `(a, b)` this is
the clone fidelity, and it is the same for all three clones (`qform_marginal2`,
`qform_marginal3`); for other `(a, b)` it is only the quadratic form. -/
noncomputable def cloneFidelity (a b : ℂ) : ℝ := (qform (marginal1 a b) a b).re

/-- `F(a, b) = (2/3)(|a|²+|b|²)² + (2/3)|a|²|b|²`, for every `a, b`. -/
theorem cloneFidelity_eq (a b : ℂ) :
    cloneFidelity a b = (2 / 3) * (Complex.normSq a + Complex.normSq b) ^ 2 +
        (2 / 3) * Complex.normSq a * Complex.normSq b := by
  rw [cloneFidelity, qform_marginal1_ofReal, Complex.ofReal_re]

/-- The complex quadratic form equals the real fidelity, for every `a, b`. -/
theorem qform_marginal1_eq_ofReal (a b : ℂ) :
    qform (marginal1 a b) a b = (cloneFidelity a b : ℂ) := by
  rw [qform_marginal1_ofReal, cloneFidelity_eq]

/-- Clone 2 has the same fidelity as clone 1. -/
theorem qform_marginal2 (a b : ℂ) :
    qform (marginal2 a b) a b = (cloneFidelity a b : ℂ) := by
  rw [← marginal1_eq_marginal2, qform_marginal1_eq_ofReal]

/-- Clone 3 has the same fidelity as clone 1. -/
theorem qform_marginal3 (a b : ℂ) :
    qform (marginal3 a b) a b = (cloneFidelity a b : ℂ) := by
  rw [← marginal1_eq_marginal3, qform_marginal1_eq_ofReal]

/-- **Fidelity on unit inputs**: `F = 2/3 + (2/3)|a|²|b|²`. -/
theorem cloneFidelity_unit {a b : ℂ} (h : Complex.normSq a + Complex.normSq b = 1) :
    cloneFidelity a b = 2 / 3 + (2 / 3) * Complex.normSq a * Complex.normSq b := by
  rw [cloneFidelity_eq, h]; ring

/-- **Fidelity depends only on latitude**: for unit input,
`F = 2/3 + (1 − z²)/6` with `z = |a|² − |b|²` the Bloch `z`-coordinate. -/
theorem cloneFidelity_unit_latitude {a b : ℂ}
    (h : Complex.normSq a + Complex.normSq b = 1) :
    cloneFidelity a b = 2 / 3 + (1 - (Complex.normSq a - Complex.normSq b) ^ 2) / 6 := by
  rw [cloneFidelity_unit h]
  have hb : Complex.normSq b = 1 - Complex.normSq a := by linarith
  rw [hb]; ring

/-! ## Five-sixths on the equator, two-thirds at the poles -/

/-- **Achievability on the equator**: fidelity exactly `5/6` for **every**
equatorial input, i.e. every `(a, b)` with `|a|² = |b|² = 1/2` (these two
hypotheses imply the input is a unit vector). No phase convention is imposed. -/
theorem cloneFidelity_equatorial {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) : cloneFidelity a b = 5 / 6 := by
  rw [cloneFidelity_eq, ha, hb]; norm_num

/-- **All three clones at `5/6`** on every equatorial input. -/
theorem clones_equatorial_fidelity {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) :
    qform (marginal1 a b) a b = 5 / 6 ∧ qform (marginal2 a b) a b = 5 / 6 ∧
      qform (marginal3 a b) a b = 5 / 6 := by
  rw [qform_marginal1_eq_ofReal, qform_marginal2, qform_marginal3,
    cloneFidelity_equatorial ha hb]
  norm_num

/-- Among unit inputs, `F = 5/6` holds **exactly** on the equator
`|a|² = |b|²`. -/
theorem cloneFidelity_eq_five_sixths_iff {a b : ℂ}
    (h : Complex.normSq a + Complex.normSq b = 1) :
    cloneFidelity a b = 5 / 6 ↔ Complex.normSq a = Complex.normSq b := by
  rw [cloneFidelity_unit_latitude h]
  constructor
  · intro hF
    have hz : (Complex.normSq a - Complex.normSq b) ^ 2 = 0 := by linarith
    have := pow_eq_zero_iff (n := 2) (by norm_num) |>.mp hz
    linarith
  · intro hab
    rw [hab]; norm_num

/-- `5/6` is the maximum of this cloner's fidelity over unit inputs. -/
theorem cloneFidelity_le_five_sixths {a b : ℂ}
    (h : Complex.normSq a + Complex.normSq b = 1) : cloneFidelity a b ≤ 5 / 6 := by
  rw [cloneFidelity_unit_latitude h]
  nlinarith [sq_nonneg (Complex.normSq a - Complex.normSq b)]

/-- `2/3` is the minimum of this cloner's fidelity over unit inputs. -/
theorem two_thirds_le_cloneFidelity {a b : ℂ}
    (h : Complex.normSq a + Complex.normSq b = 1) : 2 / 3 ≤ cloneFidelity a b := by
  rw [cloneFidelity_unit h]
  have := mul_nonneg (Complex.normSq_nonneg a) (Complex.normSq_nonneg b)
  nlinarith

/-- North pole `|0⟩`: fidelity `2/3`. -/
theorem cloneFidelity_north : cloneFidelity 1 0 = 2 / 3 := by
  rw [cloneFidelity_eq]; simp

/-- South pole `|1⟩`: fidelity `2/3`. -/
theorem cloneFidelity_south : cloneFidelity 0 1 = 2 / 3 := by
  rw [cloneFidelity_eq]; simp

/-- Among unit inputs, `F = 2/3` holds **exactly** at the poles `a = 0` or
`b = 0`. -/
theorem cloneFidelity_eq_two_thirds_iff {a b : ℂ}
    (h : Complex.normSq a + Complex.normSq b = 1) :
    cloneFidelity a b = 2 / 3 ↔ a = 0 ∨ b = 0 := by
  rw [cloneFidelity_unit h, ← Complex.normSq_eq_zero, ← Complex.normSq_eq_zero]
  constructor
  · intro hF
    have : Complex.normSq a * Complex.normSq b = 0 := by linarith
    exact mul_eq_zero.mp this
  · rintro (ha | hb)
    · rw [ha]; ring
    · rw [hb]; ring

/-- **Negative control (the equatorial hypothesis is needed):** `5/6` is not
attained on every unit input; the north pole gives `2/3`. -/
theorem not_forall_unit_cloneFidelity_eq_five_sixths :
    ¬ ∀ a b : ℂ, Complex.normSq a + Complex.normSq b = 1 → cloneFidelity a b = 5 / 6 := by
  intro hall
  have := hall 1 0 (by simp)
  rw [cloneFidelity_north] at this
  norm_num at this

/-- **Negative control (both latitude hypotheses are needed):** `|a|² = 1/2` alone
does not give `5/6`. At `a = (1 + i)/2`, `b = 0` (not a unit vector) the form is
`(2/3)(1/2)² = 1/6`. -/
theorem not_forall_half_cloneFidelity_eq_five_sixths :
    ¬ ∀ a b : ℂ, Complex.normSq a = 1 / 2 → cloneFidelity a b = 5 / 6 := by
  intro hall
  have ha : Complex.normSq ((1 + Complex.I) / 2) = 1 / 2 := by
    simp [Complex.normSq_apply]; norm_num
  have := hall ((1 + Complex.I) / 2) 0 ha
  rw [cloneFidelity_eq, ha] at this
  norm_num at this

/-! ## Phase covariance -/

/-- **Phase covariance at the amplitude level**: with `R_u = diag(1, u)`,
`(R_u ⊗ R_u ⊗ R_u) Φ(a, b) = u · Φ(a, u·b)`, i.e. `R_u^{⊗3} Φ(ψ) = u · Φ(R_u ψ)`.
An algebraic identity for every `u : ℂ`; for `|u| = 1` it says the cloner commutes
with rotations about the Bloch `z`-axis up to the global phase `u`. -/
theorem pcOutput_phase_covariant (u a b : ℂ) (p q r : Fin 2) :
    ![1, u] p * ![1, u] q * ![1, u] r * pcOutput a b p q r =
      u * pcOutput a (u * b) p q r := by
  fin_cases p <;> fin_cases q <;> fin_cases r <;> simp [pcOutput] <;> ring

/-- **Phase covariance of the marginal**: for `|u| = 1`,
`ρ(a, u·b) = R_u ρ(a, b) R_u†` with `R_u = diag(1, u)`. -/
theorem marginal1_phase_covariant {u : ℂ} (hu : Complex.normSq u = 1) (a b : ℂ) :
    marginal1 a (u * b) =
      Matrix.diagonal ![1, u] * marginal1 a b * Matrix.diagonal ![1, (starRingEnd ℂ) u] := by
  have hu' : u * (starRingEnd ℂ) u = 1 := by
    rw [Complex.mul_conj, hu]; simp
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [marginal1, pcOutput, Matrix.mul_apply, Matrix.diagonal, Fin.sum_univ_two] <;>
    first
      | ring1
      | linear_combination (b * (starRingEnd ℂ) b) * hu'
      | linear_combination (-(1 / 3) * (a * (starRingEnd ℂ) a)) * hu'

/-- The fidelity is invariant under the phase `b ↦ u·b`, `|u| = 1`. -/
theorem cloneFidelity_phase_invariant {u : ℂ} (hu : Complex.normSq u = 1) (a b : ℂ) :
    cloneFidelity a (u * b) = cloneFidelity a b := by
  rw [cloneFidelity_eq, cloneFidelity_eq, Complex.normSq_mul, hu, one_mul]

/-! ## Bloch-sphere parametrization and the sphere average -/

/-- Bloch parametrization, first amplitude: `a = cos(θ/2)`. -/
noncomputable def blochA (θ : ℝ) : ℂ := (Real.cos (θ / 2) : ℂ)

/-- Bloch parametrization, second amplitude: `b = e^{iφ} sin(θ/2)`. -/
noncomputable def blochB (θ φ : ℝ) : ℂ :=
  Complex.exp ((φ : ℂ) * Complex.I) * (Real.sin (θ / 2) : ℂ)

theorem normSq_blochA (θ : ℝ) : Complex.normSq (blochA θ) = Real.cos (θ / 2) ^ 2 := by
  rw [blochA, Complex.normSq_ofReal]; ring

theorem normSq_blochB (θ φ : ℝ) :
    Complex.normSq (blochB θ φ) = Real.sin (θ / 2) ^ 2 := by
  rw [blochB, Complex.normSq_mul, Complex.normSq_ofReal, Complex.normSq_eq_norm_sq,
    Complex.norm_exp_ofReal_mul_I]
  ring

/-- Every Bloch point is a unit vector. -/
theorem bloch_unit (θ φ : ℝ) :
    Complex.normSq (blochA θ) + Complex.normSq (blochB θ φ) = 1 := by
  rw [normSq_blochA, normSq_blochB, Real.cos_sq_add_sin_sq]

/-- **Fidelity at the Bloch point `(θ, φ)`**: `F = 2/3 + sin²θ/6`, independent of
`φ`. -/
theorem cloneFidelity_bloch (θ φ : ℝ) :
    cloneFidelity (blochA θ) (blochB θ φ) = 2 / 3 + Real.sin θ ^ 2 / 6 := by
  rw [cloneFidelity_unit (bloch_unit θ φ), normSq_blochA, normSq_blochB]
  have h2 : Real.sin θ = 2 * Real.sin (θ / 2) * Real.cos (θ / 2) := by
    rw [← Real.sin_two_mul]; ring_nf
  rw [h2]; ring

/-- The same in the variable `c = cos θ`: `F = 2/3 + (1 − c²)/6`. -/
theorem cloneFidelity_bloch_latitude (θ φ : ℝ) :
    cloneFidelity (blochA θ) (blochB θ φ) = 2 / 3 + (1 - Real.cos θ ^ 2) / 6 := by
  rw [cloneFidelity_bloch, Real.sin_sq]

/-- **Every point of the equator, by phase**: at `θ = π/2` the fidelity is `5/6`
for every azimuth `φ`. -/
theorem cloneFidelity_equator_phase (φ : ℝ) :
    cloneFidelity (blochA (Real.pi / 2)) (blochB (Real.pi / 2) φ) = 5 / 6 := by
  rw [cloneFidelity_bloch, Real.sin_pi_div_two]; norm_num

/-- **Sphere average `7/9`**: with the normalized surface measure in spherical
coordinates, `(1/4π)∫₀^{2π}∫₀^π F(θ, φ) sin θ dθ dφ = 7/9`. The inner integral is
`(2/3)∫ sin θ + (1/6)∫ sin³θ = 4/3 + 2/9 = 14/9`. -/
theorem blochAverage :
    (1 / (4 * Real.pi)) * ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
      cloneFidelity (blochA θ) (blochB θ φ) * Real.sin θ = 7 / 9 := by
  have hpt : ∀ θ φ : ℝ, cloneFidelity (blochA θ) (blochB θ φ) * Real.sin θ =
      (2 / 3) * Real.sin θ + (1 / 6) * Real.sin θ ^ 3 := by
    intro θ φ; rw [cloneFidelity_bloch]; ring
  simp_rw [hpt]
  have hinner : ∫ θ in (0 : ℝ)..Real.pi, ((2 / 3) * Real.sin θ + (1 / 6) * Real.sin θ ^ 3)
      = 14 / 9 := by
    rw [intervalIntegral.integral_add, intervalIntegral.integral_const_mul,
      intervalIntegral.integral_const_mul, integral_sin, integral_sin_pow_three]
    · simp only [Real.cos_zero, Real.cos_pi]; norm_num
    · exact (continuous_const.mul Real.continuous_sin).intervalIntegrable _ _
    · exact (continuous_const.mul (Real.continuous_sin.pow 3)).intervalIntegrable _ _
  rw [hinner, intervalIntegral.integral_const, smul_eq_mul]
  have hpi : Real.pi ≠ 0 := Real.pi_pos.ne'
  field_simp
  ring

/-- **The latitude-variable integral**:
`(1/2)∫_{-1}^{1} (2/3 + (1 − c²)/6) dc = 7/9`, by `integral_pow`. This is a
real-calculus identity about the literal polynomial; it does not mention
`cloneFidelity`. The integrand is the closed form of
`cloneFidelity_bloch_latitude`. The change of variables `c = cos θ` is not
formalized; `blochAverage` is the statement about the cloner. -/
theorem latitudeAverage :
    (1 / 2) * ∫ c in (-1 : ℝ)..1, (2 / 3 + (1 - c ^ 2) / 6) = 7 / 9 := by
  have : ∀ c : ℝ, 2 / 3 + (1 - c ^ 2) / 6 = 5 / 6 - (1 / 6) * c ^ 2 := by intro c; ring
  simp_rw [this]
  rw [intervalIntegral.integral_sub, intervalIntegral.integral_const,
    intervalIntegral.integral_const_mul, integral_pow]
  · norm_num
  · exact intervalIntegrable_const
  · exact (continuous_const.mul (continuous_pow 2)).intervalIntegrable _ _

/-! ## On the equator the 1→3 clone is the Bužek–Hillery 1→2 clone -/

/-- On every equatorial input, the 1→3 phase-covariant clone **equals** the
Bužek–Hillery 1→2 universal clone `(2/3)|ψ⟩⟨ψ| + (1/6)·1` as a matrix. For
these two attaining maps, this matrix identity explains the value coincidence
`phase_covariant_1to3_eq_universal_1to2` in `QuantumCloningTest.lean`. The
coincidence of the two optima still rests on the cited optimality laws, and the
identity is not an operational reduction between the two tasks. -/
theorem marginal1_eq_buzekHillery_cloneA {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) :
    marginal1 a b = BuzekHillery.cloneA a b := by
  have h : Complex.normSq a + Complex.normSq b = 1 := by rw [ha, hb]; norm_num
  have ha' : a * (starRingEnd ℂ) a = 1 / 2 := by rw [Complex.mul_conj, ha]; push_cast; ring
  have hb' : b * (starRingEnd ℂ) b = 1 / 2 := by rw [Complex.mul_conj, hb]; push_cast; ring
  rw [BuzekHillery.cloneA_eq h]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [marginal1, BuzekHillery.inputProjector, pcOutput, Fin.sum_univ_two] <;>
    first
      | ring1
      | linear_combination (1 / 3 : ℂ) * hb'
      | linear_combination (1 / 3 : ℂ) * ha'

/-- For unit input, the 1→3 clone equals the Bužek–Hillery 1→2 clone **if and only
if** the input is equatorial (`|a|² = |b|²`). Off the equator the two differ. -/
theorem marginal1_eq_buzekHillery_cloneA_iff {a b : ℂ}
    (h : Complex.normSq a + Complex.normSq b = 1) :
    marginal1 a b = BuzekHillery.cloneA a b ↔ Complex.normSq a = Complex.normSq b := by
  constructor
  · intro hM
    have h11 := congrFun (congrFun hM 1) 1
    rw [BuzekHillery.cloneA_eq h] at h11
    simp [marginal1, BuzekHillery.inputProjector, pcOutput, Fin.sum_univ_two,
      Complex.mul_conj] at h11
    have hre := congrArg Complex.re h11
    simp at hre
    linarith
  · intro hab
    have ha : Complex.normSq a = 1 / 2 := by linarith
    have hb : Complex.normSq b = 1 / 2 := by linarith
    exact marginal1_eq_buzekHillery_cloneA ha hb

/-! ## Control: the basis-copying (GHZ-type) map has the opposite trade-off -/

/-- The map `|0⟩ ↦ |000⟩`, `|1⟩ ↦ |111⟩` (copies the computational basis). Used
only as a contrast. -/
noncomputable def ghzOutput (a b : ℂ) : Fin 2 → Fin 2 → Fin 2 → ℂ :=
  ![![![a, 0], ![0, 0]], ![![0, 0], ![0, b]]]

/-- Clone-1 marginal of the basis-copying map: `diag(|a|², |b|²)`. -/
noncomputable def ghzMarginal1 (a b : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.of fun i j => ∑ q : Fin 2, ∑ r : Fin 2,
    ghzOutput a b i q r * (starRingEnd ℂ) (ghzOutput a b j q r)

/-- Basis-copying fidelity: `|a|⁴ + |b|⁴`. -/
theorem qform_ghzMarginal1 (a b : ℂ) :
    qform (ghzMarginal1 a b) a b =
      (((Complex.normSq a) ^ 2 + (Complex.normSq b) ^ 2 : ℝ) : ℂ) := by
  simp only [qform, ghzMarginal1, Matrix.of_apply, ghzOutput, Fin.sum_univ_two,
    Matrix.cons_val_zero, Matrix.cons_val_one, map_zero]
  push_cast
  rw [← Complex.mul_conj, ← Complex.mul_conj]
  ring

/-- **Control:** the basis-copying map gives only `1/2` on every equatorial input,
against `5/6` for the W-map. The coherence `a·b̄` that the W-map keeps is what
it loses. -/
theorem ghz_equatorial {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) : qform (ghzMarginal1 a b) a b = 1 / 2 := by
  rw [qform_ghzMarginal1, ha, hb]; norm_num

/-- **Control:** at the north pole the basis-copying map is perfect (`1`),
against `2/3` for the W-map. -/
theorem ghz_north : qform (ghzMarginal1 1 0) 1 0 = 1 := by
  rw [qform_ghzMarginal1]; simp

/-! ## Bridge to `QuantumCloningTest.lean` -/

/-- The equatorial fidelity of this cloner **is** the cited optimal phase-covariant
value `phaseCovariantFidelityOdd 3 = 5/6`. This proves achievability of the
cited law at `M = 3`; its optimality stays cited. -/
theorem equatorial_eq_phaseCovariantFidelityOdd {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) :
    cloneFidelity a b = ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ) := by
  rw [cloneFidelity_equatorial ha hb, phaseCovariantFidelityOdd_three]; norm_num

/-- The sphere average of this cloner's fidelity equals Werner's cited universal
1→3 optimum `wernerUniversalFidelity 3 = 7/9`. An equality of numbers; see the
module docstring for what it does and does not show. -/
theorem blochAverage_eq_wernerUniversalFidelity_three :
    (1 / (4 * Real.pi)) * ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
      cloneFidelity (blochA θ) (blochB θ φ) * Real.sin θ =
      ((wernerUniversalFidelity 3 : ℚ) : ℝ) := by
  rw [blochAverage, wernerUniversalFidelity_three]; norm_num

/-- The pole fidelity `2/3` lies strictly below `wernerUniversalFidelity 3 = 7/9`. -/
theorem pole_lt_wernerUniversalFidelity_three :
    cloneFidelity 1 0 < ((wernerUniversalFidelity 3 : ℚ) : ℝ) := by
  rw [cloneFidelity_north, wernerUniversalFidelity_three]; norm_num

/-- **Not universal at the Werner level:** this cloner does not reach
`wernerUniversalFidelity 3 = 7/9` on every unit input (the north pole gives
`2/3`). Phase-covariant and universal cloning are different tasks. -/
theorem not_universal_at_werner :
    ¬ ∀ a b : ℂ, Complex.normSq a + Complex.normSq b = 1 →
      ((wernerUniversalFidelity 3 : ℚ) : ℝ) ≤ cloneFidelity a b := by
  intro h
  have := h 1 0 (by simp)
  linarith [pole_lt_wernerUniversalFidelity_three]

/-- The equatorial fidelity `5/6` lies in the Sciarrino–De Martini `1σ` interval
`[0.833 − 0.02, 0.833 + 0.02] = [0.813, 0.853]` (cited measurement). -/
theorem equatorial_mem_sciarrino_interval {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) :
    cloneFidelity a b ∈ sciarrino_1to3_phase_covariant_cloning.interval := by
  rw [cloneFidelity_equatorial ha hb]
  simp only [Measurement.interval, sciarrino_1to3_phase_covariant_cloning, Set.mem_Icc]
  constructor <;> push_cast <;> norm_num

/-- The equatorial fidelity `5/6` lies in the `SciarrinoPhaseCovariantTest`
theoretical band `[7/9, 0.86]`. -/
theorem equatorial_mem_sciarrino_band {a b : ℂ} (ha : Complex.normSq a = 1 / 2)
    (hb : Complex.normSq b = 1 / 2) :
    cloneFidelity a b ∈
      TestablePrediction.theoreticalBound (alpha := SciarrinoPhaseCovariantTest) := by
  rw [cloneFidelity_equatorial ha hb]
  change (5 / 6 : ℝ) ∈ Set.Icc (7 / 9) (86 / 100)
  constructor <;> norm_num

/-- **Summary: the cited phase-covariant value is attained by an explicit
isometry.** Conjuncts: (1) the map is an isometry up to the disclosed factor `3`;
(2) on every equatorial input all three clones have fidelity
`phaseCovariantFidelityOdd 3 = 5/6`; (3) that value lies in the Sciarrino `1σ`
interval; (4) the sphere average is `wernerUniversalFidelity 3 = 7/9`; (5) the
pole fidelity `2/3` is below it, so the map is not universal at that level.
Optimality of `5/6` (and of `7/9`) is cited, not proved. -/
theorem phase_covariant_1to3_achievability_matches_derived :
    (∀ a b a' b' : ℂ, (∑ p : Fin 2, ∑ q : Fin 2, ∑ r : Fin 2,
      (starRingEnd ℂ) (pcOutput a b p q r) * pcOutput a' b' p q r) =
        3 * ((starRingEnd ℂ) a * a' + (starRingEnd ℂ) b * b')) ∧
    (∀ a b : ℂ, Complex.normSq a = 1 / 2 → Complex.normSq b = 1 / 2 →
      qform (marginal1 a b) a b = ((phaseCovariantFidelityOdd 3 : ℚ) : ℂ) ∧
      qform (marginal2 a b) a b = ((phaseCovariantFidelityOdd 3 : ℚ) : ℂ) ∧
      qform (marginal3 a b) a b = ((phaseCovariantFidelityOdd 3 : ℚ) : ℂ)) ∧
    ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ) ∈ sciarrino_1to3_phase_covariant_cloning.interval ∧
    (1 / (4 * Real.pi)) * ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
      cloneFidelity (blochA θ) (blochB θ φ) * Real.sin θ =
      ((wernerUniversalFidelity 3 : ℚ) : ℝ) ∧
    cloneFidelity 1 0 < ((wernerUniversalFidelity 3 : ℚ) : ℝ) := by
  refine ⟨pcOutput_inner, fun a b ha hb => ?_, ?_,
    blochAverage_eq_wernerUniversalFidelity_three, pole_lt_wernerUniversalFidelity_three⟩
  · obtain ⟨h1, h2, h3⟩ := clones_equatorial_fidelity ha hb
    rw [phaseCovariantFidelityOdd_three]
    push_cast
    exact ⟨h1, h2, h3⟩
  · rw [phaseCovariantFidelityOdd_three]
    simp only [Measurement.interval, sciarrino_1to3_phase_covariant_cloning, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-! ## Concrete instances -/

/-- A concrete equatorial input, `a = (1 + i)/2`, `b = (1 − i)/2`: all clones at `5/6`. -/
example : cloneFidelity ((1 + Complex.I) / 2) ((1 - Complex.I) / 2) = 5 / 6 := by
  apply cloneFidelity_equatorial
  · simp [Complex.normSq_apply]; norm_num
  · simp [Complex.normSq_apply]; norm_num

/-- The Bloch north pole `θ = 0` gives `2/3`. -/
example (φ : ℝ) : cloneFidelity (blochA 0) (blochB 0 φ) = 2 / 3 := by
  rw [cloneFidelity_bloch]; simp

/-- A latitude in between, `θ = π/6` (`sin θ = 1/2`): `2/3 + 1/24 = 17/24`. -/
example (φ : ℝ) : cloneFidelity (blochA (Real.pi / 6)) (blochB (Real.pi / 6) φ) = 17 / 24 := by
  rw [cloneFidelity_bloch, Real.sin_pi_div_six]; norm_num

/-! ## Type checks and axiom audit -/

#check @pcOutput
#check @marginal1
#check @cloneFidelity
#check @pcOutput_inner
#check @marginal1_mixture
#check @marginal1_posSemidef
#check @cloneFidelity_unit
#check @cloneFidelity_equatorial
#check @cloneFidelity_eq_five_sixths_iff
#check @cloneFidelity_eq_two_thirds_iff
#check @pcOutput_phase_covariant
#check @blochAverage
#check @latitudeAverage
#check @marginal1_eq_buzekHillery_cloneA_iff
#check @phase_covariant_1to3_achievability_matches_derived

#print axioms pcOutput_inner
#print axioms marginal1_posSemidef
#print axioms cloneFidelity_equatorial
#print axioms clones_equatorial_fidelity
#print axioms cloneFidelity_eq_five_sixths_iff
#print axioms marginal1_phase_covariant
#print axioms blochAverage
#print axioms latitudeAverage
#print axioms marginal1_eq_buzekHillery_cloneA_iff
#print axioms phase_covariant_1to3_achievability_matches_derived

/-! ## Kernel guards -/

assert_pure_kernel inputProjector_eq_vecMulVec
assert_pure_kernel pcOutput_eq_add
assert_pure_kernel pcOutput_inner
assert_pure_kernel wState_orthogonal_wBarState
assert_pure_kernel wState_norm
assert_pure_kernel wBarState_norm
assert_pure_kernel pcOutput_norm
assert_pure_kernel marginal1_eq_marginal2
assert_pure_kernel marginal1_eq_marginal3
assert_pure_kernel marginal1_apply
assert_pure_kernel marginal1_mixture
assert_pure_kernel marginal1_posSemidef
assert_pure_kernel marginal1_isHermitian
assert_pure_kernel marginal1_trace
assert_pure_kernel qform_marginal1
assert_pure_kernel qform_marginal1_ofReal
assert_pure_kernel cloneFidelity_eq
assert_pure_kernel qform_marginal1_eq_ofReal
assert_pure_kernel qform_marginal2
assert_pure_kernel qform_marginal3
assert_pure_kernel cloneFidelity_unit
assert_pure_kernel cloneFidelity_unit_latitude
assert_pure_kernel cloneFidelity_equatorial
assert_pure_kernel clones_equatorial_fidelity
assert_pure_kernel cloneFidelity_eq_five_sixths_iff
assert_pure_kernel cloneFidelity_le_five_sixths
assert_pure_kernel two_thirds_le_cloneFidelity
assert_pure_kernel cloneFidelity_north
assert_pure_kernel cloneFidelity_south
assert_pure_kernel cloneFidelity_eq_two_thirds_iff
assert_pure_kernel not_forall_unit_cloneFidelity_eq_five_sixths
assert_pure_kernel not_forall_half_cloneFidelity_eq_five_sixths
assert_pure_kernel pcOutput_phase_covariant
assert_pure_kernel marginal1_phase_covariant
assert_pure_kernel cloneFidelity_phase_invariant
assert_pure_kernel normSq_blochA
assert_pure_kernel normSq_blochB
assert_pure_kernel bloch_unit
assert_pure_kernel cloneFidelity_bloch
assert_pure_kernel cloneFidelity_bloch_latitude
assert_pure_kernel cloneFidelity_equator_phase
assert_pure_kernel blochAverage
assert_pure_kernel latitudeAverage
assert_pure_kernel marginal1_eq_buzekHillery_cloneA
assert_pure_kernel marginal1_eq_buzekHillery_cloneA_iff
assert_pure_kernel qform_ghzMarginal1
assert_pure_kernel ghz_equatorial
assert_pure_kernel ghz_north
assert_pure_kernel equatorial_eq_phaseCovariantFidelityOdd
assert_pure_kernel blochAverage_eq_wernerUniversalFidelity_three
assert_pure_kernel pole_lt_wernerUniversalFidelity_three
assert_pure_kernel not_universal_at_werner
assert_pure_kernel equatorial_mem_sciarrino_interval
assert_pure_kernel equatorial_mem_sciarrino_band
assert_pure_kernel phase_covariant_1to3_achievability_matches_derived

end PhysProof.Quantum.PhaseCovariantCloning
