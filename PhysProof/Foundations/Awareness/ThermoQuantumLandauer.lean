/- @dashboard
id: awareness_thermo_quantum_landauer
label: AWARENESS · rich A2 floor kT ln 2 as the supremum of quantum erasure floors
phase: 10
difficulty: medium
domain: information_theory
blocks:
blockedBy: awareness_thermo, quantum_landauer_erasure_reeb_wolf
desc: For a fair qubit, a finite Gibbs bath at temperature T > 0 (inverse temperature 1/(k_B T) with the CODATA k_B of Thermo.lean), any bath Hamiltonian and any unitary on qubit x bath, the second law (wave-2 quantum Reeb-Wolf bound) forces the bath heat to be at least the floor k_B T (ln 2 - S(rho'_S)), where S(rho'_S) is the qubit's residual entropy. This module proves that k_B T ln 2 is exactly the least upper bound of these floors over all unitaries and all baths of dimension n+1. Upper bound: S >= 0. Approach: swap with a Gibbs qubit of gap eps, whose entropy tends to 0 as eps grows. The supremum is never attained: the residual entropy is strictly positive for every protocol, because the qubit marginal of a unitary conjugate of (uniform x Gibbs) is positive definite. Consequences: k_B T ln 2 <= E iff E clears every floor; LandauerAccounted implies E clears every floor (the converse fails, kernel-checked, because of the rational ln 2 bracket); and a budget E < k_B T ln 2 forces residual entropy at least ln 2 - E/(k_B T) > 0 in every protocol whose heat is at most E. Boundary, also kernel-checked: along the approximating swaps the actual bath heat tends to infinity, so the result is about forced floors, not about any protocol paying close to k_B T ln 2.
relevance: Thermo.lean declares the floor k_B T ln 2 as a number. This module ties that number to finite-dimensional unitary dynamics: it is the tight upper envelope of the second-law floors of near-complete qubit erasures, and the real-form A2Rich inequality is equivalent to clearing all of them. It speaks about floors only: the approximating swaps pay unbounded actual heat (swap_heat_tendsto_atTop). Whether some protocol's actual heat approaches k_B T ln 2 (achievability, which Reeb and Wolf tie to growing bath dimension) is not formalized.
ref: Reeb & Wolf, New J. Phys. 16, 103011 (2014); Landauer 1961; CODATA 2018 k_B (via Thermo.lean)
url: https://arxiv.org/abs/1306.4352
links:
  - Reeb & Wolf 2014: An improved Landauer principle with finite-size corrections | https://doi.org/10.1088/1367-2630/16/10/103011 | paper
  - Landauer 1961: Irreversibility and Heat Generation in the Computing Process | https://doi.org/10.1147/rd.53.0183 | paper
  - The Participatory Proof (AWARENESS paper) | https://physproof.thisness.us/awareness | paper
-/

/- PLAIN
Wiping a coin-flip bit clean means pushing its disorder into a warm
reservoir. The wave-2 file proved the bill for every reversible wipe: the
reservoir must take in heat at least kT ln 2, minus a discount equal to the
disorder still left on the bit. This file asks what the largest such bill is.
Answer: exactly kT ln 2. A wipe that swaps the bit with a reservoir bit whose
energy gap is huge leaves almost no disorder, so its bill comes as close to
kT ln 2 as you like. No bill ever exceeds it, and none ever reaches it: some
disorder always survives against a reservoir at positive temperature. So the
fixed fee written in the AWARENESS ledger is the top of the bill schedule,
reached only in the limit.
confidence: 72
breaks: "Bill" here is a lower bound the second law forces, not what any machine actually pays. The file also shows the near-perfect swap wipes pay real heat that grows without limit, so they do not come close to paying kT ln 2; whether some other wipe does is a separate question it does not answer.
-/

/- NARRATIVE
Thermo.lean gives AWARENESS's rich A2 a Landauer inequality: a declared energy
per erasure must clear k_B T ln 2. The number is declared, not derived.
QuantumLandauerErasure.lean (wave 2) derives, from unitary dynamics on finite
density matrices, the bound beta Q >= ln 2 - S(rho'_S) for a fair qubit and a
Gibbs bath. That bound sits below ln 2 by the residual entropy of the bit, and
the wave-2 docstring argued, without formalizing it, that the residual is
always positive. This module takes the two together. It defines the floor of a
protocol as k_B T (ln 2 - S(rho'_S)) with beta = 1/(k_B T), collects the floors
of every unitary against every finite Gibbs bath (bath type Fin (n+1)), and
proves the supremum of that set is k_B T ln 2.

The upper half is S >= 0. The lower half uses one hinge: gibbsState beta
(eps H) = gibbsState (beta eps) H, so widening the gap of a bath qubit is the
same as cooling it. The Gibbs weights of the qubit Hamiltonian diag(0, 1)
satisfy p1 = e^{-b} p0 <= e^{-b}, so p1 -> 0 and p0 -> 1, and the entropy
negMulLog p0 + negMulLog p1 tends to 0 by continuity. Swapping the fair qubit
with that bath qubit hands the system the near-pure state, so the floor tends
to k_B T ln 2. The non-attainment half formalizes the wave-2 rank argument:
uniform x Gibbs is positive definite (Kronecker), unitary conjugation keeps
that, the upstream lemma PosDef_traceRight keeps it under the partial trace,
and a positive-definite qubit has two eigenvalues in (0, 1), hence positive
entropy.

The classical counterpart is already in the tree, in LandauerErasure.lean:
exact_erasure_impossible_finite_bath (a full-support bit keeps full support
after any bijection against a Gibbs bath), approximate_erasure_reachable (a
swap with a two-level Gibbs bath reaches errors arbitrarily close to 0) and
fair_bit_attainable_errors (the attainable errors are exactly (0, 1)). This
module proves the quantum analogues of the first two, for the von Neumann
entropy floor of a unitary erasure: residualEntropy_pos for
exact_erasure_impossible_finite_bath, with the rank argument in place of the
support argument, and swap_residual_entropy_tendsto_zero for
approximate_erasure_reachable. The exact attainment of every value in
fair_bit_attainable_errors has no quantum counterpart here: no theorem in this
module says which residual entropies are attained exactly.

Everything rests on the wave-2 bound and so inherits its scope: finite
dimension, a product initial state, a fixed bath Hamiltonian, heat as the
bath's mean-energy rise. The theorem is about floors. The protocols that
approach the supremum are single sudden swaps, and the module computes their
heat, Q = eps (1/2 - p1(beta eps)), which tends to infinity: the floor tends to
k_B T ln 2 while the bill actually paid grows without bound. No protocol's
heat is shown to approach k_B T ln 2; achievability is not formalized.
-/

/- REFERENCES
PAPER: Reeb & Wolf, "An improved Landauer principle with finite-size corrections", New J. Phys. 16, 103011 (2014)
  url: https://arxiv.org/abs/1306.4352
  doi: 10.1088/1367-2630/16/10/103011
  "The equality beta Q = Delta S + I + D behind the floor used here is proved in QuantumLandauerErasure.lean. Their finite-size corrections and their achievability discussion are cited, not formalized."

PAPER: Landauer, "Irreversibility and Heat Generation in the Computing Process", IBM J. Res. Dev. 5, 183 (1961)
  doi: 10.1147/rd.53.0183
  "Original kT ln 2 argument for erasing one bit."
-/

import PhysProof.Foundations.InformationThermodynamics.QuantumLandauerErasure
import PhysProof.Foundations.Awareness.Thermo
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import PhysProof.Util.AssertPureKernel

/-! # The A2Rich Landauer floor as the supremum of quantum erasure floors

One-line answer: for every temperature `T > 0`, with `β = 1/(k_B T)` and the
CODATA `k_B` of `Thermo.lean`, the number `k_B T ln 2` is the least upper bound
of the floors `k_B T (ln 2 − S(ρ'_S))` that the quantum second law
(`QuantumLandauerErasure.quantum_landauer_heat_bound_of_pos`) forces on the
bath heat, taken over all unitaries `U` on `Fin 2 × Fin (n+1)` and all bath
Hamiltonians `H`, for every `n`. Here `ρ'_S` is the qubit marginal of
`U (u ⊗ γ_β) U†`, with `u` the maximally mixed qubit and `γ_β` the Gibbs state
of `H`. The supremum is not attained: `S(ρ'_S) > 0` for every protocol.

## Main definitions

* `invTemp T` — `1/(k_B T)`.
* `residualEntropy T H U` — `S(ρ'_S)`, the qubit's entropy after the unitary.
* `erasureHeat T H U` — the bath heat `Tr(ρ'_B H) − Tr(γ_β H)`.
* `quantumErasureFloor T H U` — `k_B T (ln 2 − S(ρ'_S))`.
* `erasureFloors T` — the set of all floors over `n`, `H : HermitianMat (Fin (n+1)) ℂ`
  and `U : 𝐔[Fin 2 × Fin (n+1)]`.

## Main results

* `quantumErasureFloor_le_landauer` — each floor is at most the protocol's heat
  and at most `k_B T ln 2` (`T > 0`).
* `gibbsState_smul` — `gibbsState β (ε • H) = gibbsState (β * ε) H`.
* `swap_residual_entropy_tendsto_zero` — swapping the qubit with the Gibbs state
  of `ε • diag(0,1)` at fixed `β > 0` leaves residual entropy tending to `0`
  as `ε → ∞`.
* `landauer_floor_isLUB` — `IsLUB (erasureFloors T) (k_B T ln 2)` for `T > 0`.
* `residualEntropy_pos`, `quantumErasureFloor_lt_kTln2`,
  `landauer_floor_not_attained` — the residual entropy is strictly positive for
  every protocol, every finite bath and every real `T`; hence, at `T > 0`,
  every floor is strictly below `k_B T ln 2` and the supremum is not a maximum.
* `landauer_real_iff_dominates_all_floors` — `k_B T ln 2 ≤ E` iff `E` is at
  least every floor (`T > 0`).
* `LandauerAccounted.dominates_all_floors` — the ℚ-bracketed A2Rich predicate
  implies its budget clears every floor. One-way only:
  `dominates_all_floors_not_landauerAccounted` is a dossier that clears every
  floor and fails `LandauerAccounted`.
* `erasure_quality_needed` — if `E < k_B T ln 2`, every protocol with heat at
  most `E` leaves residual entropy at least `ln 2 − E/(k_B T) > 0`.
* `swap_heat_eq`, `swap_heat_tendsto_atTop` — the approximating swaps pay heat
  `ε (1/2 − p₁(β ε))`, which tends to `+∞` (`T > 0`).

## Controls

* `bare_landauer_fails` — "every unitary pays at least `k_B T ln 2`" is false
  (the identity pays `0`), so the residual-entropy term is load-bearing.
* `upper_bound_fails_negative_temperature` — at `T = −1` the number
  `k_B T ln 2` is not an upper bound of the floors, so `0 ≤ T` is load-bearing.
* `exact_erasure_impossible` — the hypothesis `S(ρ'_S) = 0` has no instance, so
  no result here assumes it.
* `entropy_pos_needs_posDef` — without positive definiteness a qubit can have
  zero entropy (the pure state), so the `PosDef` hypothesis of
  `Sᵥₙ_pos_of_posDef_qubit` is load-bearing.
* `swap_pureBath_residual_zero` — swapping the fair qubit with the rank-one
  bath state `|0⟩⟨0|` (wave-2 `pureBath`, not a Gibbs state at any real `β`)
  leaves residual entropy exactly `0`, so the full rank of the Gibbs bath is
  load-bearing in the rank argument.
* `swap_residual_needs_pos_beta` — at `β = 0` the swap's residual entropy is a
  positive constant, so `0 < β` is load-bearing in
  `swap_residual_entropy_tendsto_zero`.
* `dominates_all_floors_not_landauerAccounted` — the converse of the corollary
  fails at the rational bracket.

## Where it breaks

* Floors, not achievable heat. The theorem says `k_B T ln 2` is the tight upper
  envelope of the forced lower bounds. It says nothing about whether any
  protocol's actual heat comes near `k_B T ln 2`. The approximating swaps are
  single sudden unitaries whose heat tends to `+∞`
  (`swap_heat_tendsto_atTop`). Achievability, which Reeb and Wolf tie to
  growing bath dimension, is not formalized.
* Scope of the wave-2 bound: finite dimension (bath `Fin (n+1)`), product
  initial state `u ⊗ γ_β`, fixed bath Hamiltonian, heat as the bath's
  mean-energy rise, no energy-conservation constraint on `U`, nothing about work
  by a drive. Only a fair qubit is erased.
* `k_B` is the exact CODATA value `kB_J_per_K` and `T` is real; the theorem
  holds for every `T > 0`, not at one central value.
* A2Rich's declared budget stays a declaration. The kernel shows that clearing
  `k_B T ln 2` is the same as clearing every second-law floor; whether a
  physical machine dissipates its declared budget is outside the kernel.

Provenance: session 1062 worker task
claude-awareness-landauer-floor-tight-2026-11-19.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped RealInnerProductSpace Matrix ComplexOrder MatrixOrder
open Filter Topology

namespace PhysProof.Awareness

open PhysProof.QuantumLandauerErasure

/-! ## Rescaling the bath Hamiltonian is rescaling `β` -/

/-- **Gap is inverse temperature.** `gibbsState β (ε • H) = gibbsState (β * ε) H`
for all real `β`, `ε`: both are `e^{−βεH}/Tr e^{−βεH}`. -/
theorem gibbsState_smul {dB : Type*} [Fintype dB] [DecidableEq dB] [Nonempty dB]
    (β ε : ℝ) (H : HermitianMat dB ℂ) :
    gibbsState β (ε • H) = gibbsState (β * ε) H := by
  have h : (-β) • (ε • H) = (-(β * ε)) • H := by
    rw [smul_smul]; ring_nf
  apply MState.ext
  change (partitionFunction β (ε • H))⁻¹ • ((-β) • (ε • H)).exp =
    (partitionFunction (β * ε) H)⁻¹ • ((-(β * ε)) • H).exp
  rw [partitionFunction, partitionFunction, h]

/-! ## The Gibbs qubit and its entropy -/

/-- The two Gibbs weights of `qubitHamiltonian = diag(0, 1)` at inverse
temperature `b`: `p i = e^{−b·E_i}/Z` with `E = (0, 1)`. -/
def qubitWeight (b : ℝ) (i : Fin 2) : ℝ :=
  (partitionFunction b qubitHamiltonian)⁻¹ * Real.exp (-b * ![(0 : ℝ), 1] i)

theorem qubitWeight_nonneg (b : ℝ) (i : Fin 2) : 0 ≤ qubitWeight b i :=
  mul_nonneg (inv_nonneg.mpr (partitionFunction_pos b qubitHamiltonian).le) (Real.exp_pos _).le

/-- The weights sum to `1` (the Gibbs state has unit trace). -/
theorem qubitWeight_sum (b : ℝ) : qubitWeight b 0 + qubitWeight b 1 = 1 := by
  have h := (gibbsState b qubitHamiltonian).tr
  rw [gibbs_qubit_M, HermitianMat.trace_diagonal, Fin.sum_univ_two] at h
  exact h

theorem qubitWeight_one_eq (b : ℝ) : qubitWeight b 1 = Real.exp (-b) * qubitWeight b 0 := by
  simp only [qubitWeight, Matrix.cons_val_one, Matrix.cons_val_zero, mul_zero, mul_one,
    Real.exp_zero]
  ring

/-- `S(γ_b) = negMulLog p₀ + negMulLog p₁` for the Gibbs qubit. -/
theorem Sᵥₙ_gibbs_qubit (b : ℝ) :
    Sᵥₙ (gibbsState b qubitHamiltonian) =
      Real.negMulLog (qubitWeight b 0) + Real.negMulLog (qubitWeight b 1) := by
  rw [Sᵥₙ_eq_trace_cfc, gibbs_qubit_M, HermitianMat.cfc_diagonal, HermitianMat.trace_diagonal,
    Fin.sum_univ_two]
  rfl

/-- The excited weight is at most `e^{−b}` (any real `b`). -/
theorem qubitWeight_one_le (b : ℝ) : qubitWeight b 1 ≤ Real.exp (-b) := by
  rw [qubitWeight_one_eq]
  have h0 := qubitWeight_nonneg b 1
  have h1 := qubitWeight_sum b
  have hle : qubitWeight b 0 ≤ 1 := by linarith
  calc Real.exp (-b) * qubitWeight b 0 ≤ Real.exp (-b) * 1 :=
        mul_le_mul_of_nonneg_left hle (Real.exp_pos _).le
    _ = Real.exp (-b) := mul_one _

theorem qubitWeight_one_tendsto :
    Tendsto (fun b => qubitWeight b 1) atTop (𝓝 0) :=
  tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds
    Real.tendsto_exp_neg_atTop_nhds_zero (fun b => qubitWeight_nonneg b 1) qubitWeight_one_le

theorem qubitWeight_zero_tendsto :
    Tendsto (fun b => qubitWeight b 0) atTop (𝓝 1) := by
  have h : (fun b => qubitWeight b 0) = fun b => 1 - qubitWeight b 1 := by
    funext b; have := qubitWeight_sum b; linarith
  rw [h]
  simpa using (tendsto_const_nhds (x := (1 : ℝ))).sub qubitWeight_one_tendsto

/-- The Gibbs qubit becomes pure as `b → ∞`: its entropy tends to `0`. -/
theorem Sᵥₙ_gibbs_qubit_tendsto :
    Tendsto (fun b => Sᵥₙ (gibbsState b qubitHamiltonian)) atTop (𝓝 0) := by
  simp_rw [Sᵥₙ_gibbs_qubit]
  have h0 := (Real.continuous_negMulLog.tendsto 1).comp qubitWeight_zero_tendsto
  have h1 := (Real.continuous_negMulLog.tendsto 0).comp qubitWeight_one_tendsto
  simpa using h0.add h1

/-- **Residual entropy of the swap tends to zero.** Fix `β > 0`. Swap the fair
qubit with the Gibbs state of `ε • diag(0,1)`. The qubit's entropy afterwards
is that of the Gibbs qubit at `β ε`, which tends to `0` as `ε → ∞`. At
`β = 0` the claim is false (`swap_residual_needs_pos_beta`). The case `β < 0`
(where the excited level takes over) is not treated here. -/
theorem swap_residual_entropy_tendsto_zero {β : ℝ} (hβ : 0 < β) :
    Tendsto (fun ε : ℝ => Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform
      (gibbsState β (ε • qubitHamiltonian))).traceRight) atTop (𝓝 0) := by
  simp_rw [swap_traceRight, gibbsState_smul]
  exact Sᵥₙ_gibbs_qubit_tendsto.comp (tendsto_id.const_mul_atTop hβ)

/-! ## Temperature, protocols and floors -/

theorem kB_real_pos : (0 : ℝ) < (kB_J_per_K : ℝ) := by norm_num [kB_J_per_K]

/-- Inverse temperature `β = 1/(k_B T)`, with the exact CODATA `k_B` of
`Thermo.lean` (J/K). Lean's `1/0 = 0` makes `invTemp 0 = 0`; every result that
needs `β > 0` assumes `0 < T`. -/
def invTemp (T : ℝ) : ℝ := 1 / ((kB_J_per_K : ℝ) * T)

theorem invTemp_pos {T : ℝ} (hT : 0 < T) : 0 < invTemp T :=
  one_div_pos.mpr (mul_pos kB_real_pos hT)

section protocols

variable {dB : Type*} [Fintype dB] [DecidableEq dB] [Nonempty dB]

/-- Residual entropy `S(ρ'_S)` of the qubit after the unitary `U` acts on the
fair qubit and the Gibbs bath of `H` at `β = 1/(k_B T)`. -/
def residualEntropy (T : ℝ) (H : HermitianMat dB ℂ) (U : 𝐔[Fin 2 × dB]) : ℝ :=
  Sᵥₙ (finalState U MState.uniform (gibbsState (invTemp T) H)).traceRight

/-- Heat into the bath for that protocol: `Tr(ρ'_B H) − Tr(γ_β H)` (wave-2
`bathHeat`; mean-energy rise under the fixed `H`). -/
def erasureHeat (T : ℝ) (H : HermitianMat dB ℂ) (U : 𝐔[Fin 2 × dB]) : ℝ :=
  bathHeat H U MState.uniform (gibbsState (invTemp T) H)

/-- **The forced heat floor of a protocol:** `k_B T (ln 2 − S(ρ'_S))`. -/
def quantumErasureFloor (T : ℝ) (H : HermitianMat dB ℂ) (U : 𝐔[Fin 2 × dB]) : ℝ :=
  (kB_J_per_K : ℝ) * T * (Real.log 2 - residualEntropy T H U)

/-- At `T > 0` each protocol's heat is at least its floor
(`quantum_landauer_heat_bound_of_pos` with `β = 1/(k_B T)`). -/
theorem quantumErasureFloor_le_heat {T : ℝ} (hT : 0 < T) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) : quantumErasureFloor T H U ≤ erasureHeat T H U := by
  have h := quantum_landauer_heat_bound_of_pos (invTemp_pos hT) H U MState.uniform
  rw [Sᵥₙ_uniform_qubit, invTemp, one_div, div_inv_eq_mul] at h
  unfold quantumErasureFloor residualEntropy erasureHeat invTemp
  rw [one_div]
  linarith

/-- At `T ≥ 0` each floor is at most `k_B T ln 2` (`S(ρ'_S) ≥ 0`). -/
theorem quantumErasureFloor_le_kTln2 {T : ℝ} (hT : 0 ≤ T) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) : quantumErasureFloor T H U ≤ (kB_J_per_K : ℝ) * T * Real.log 2 :=
  mul_le_mul_of_nonneg_left (sub_le_self _ (Sᵥₙ_nonneg _)) (mul_nonneg kB_real_pos.le hT)

/-- **Each floor sits between the heat and `k_B T ln 2`.** For `T > 0`, every
finite bath, every bath Hamiltonian and every unitary: floor ≤ heat and
floor ≤ `k_B T ln 2`. -/
theorem quantumErasureFloor_le_landauer {T : ℝ} (hT : 0 < T) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) :
    quantumErasureFloor T H U ≤ erasureHeat T H U ∧
      quantumErasureFloor T H U ≤ (kB_J_per_K : ℝ) * T * Real.log 2 :=
  ⟨quantumErasureFloor_le_heat hT H U, quantumErasureFloor_le_kTln2 hT.le H U⟩

/-- **A sub-Landauer budget forces an imperfect erasure.** Let `T > 0` and
`E < k_B T ln 2`. Every protocol whose heat is at most `E` leaves residual
entropy at least `ln 2 − E/(k_B T)`, and that number is strictly positive.
Hypotheses are satisfiable: the identity protocol has heat `0`
(`identity_heat`), so it qualifies whenever `0 ≤ E`. -/
theorem erasure_quality_needed {T E : ℝ} (hT : 0 < T)
    (hE : E < (kB_J_per_K : ℝ) * T * Real.log 2) (H : HermitianMat dB ℂ) (U : 𝐔[Fin 2 × dB])
    (hQ : erasureHeat T H U ≤ E) :
    0 < Real.log 2 - E / ((kB_J_per_K : ℝ) * T) ∧
      Real.log 2 - E / ((kB_J_per_K : ℝ) * T) ≤ residualEntropy T H U := by
  have hkT : 0 < (kB_J_per_K : ℝ) * T := mul_pos kB_real_pos hT
  have hF := (quantumErasureFloor_le_heat hT H U).trans hQ
  unfold quantumErasureFloor at hF
  constructor
  · rw [sub_pos, div_lt_iff₀ hkT]
    linarith
  · have : Real.log 2 - residualEntropy T H U ≤ E / ((kB_J_per_K : ℝ) * T) := by
      rw [le_div_iff₀ hkT]; linarith
    linarith

end protocols

/-! ## Exact erasure is impossible: the rank argument -/

/-- A state with trivial kernel is positive definite. -/
theorem posDef_of_ker_bot {d : Type*} [Fintype d] [DecidableEq d] (ρ : MState d)
    (h : ρ.M.ker = ⊥) : ρ.M.mat.PosDef := by
  have : ρ.M.NonSingular := HermitianMat.nonSingular_iff_ker_bot.mpr h
  exact (HermitianMat.nonSingular_iff_posDef_of_PSD ρ.nonneg).mp this

/-- A positive-definite qubit state has strictly positive entropy: both
eigenvalues lie in `(0, 1)`. -/
theorem Sᵥₙ_pos_of_posDef_qubit (σ : MState (Fin 2)) (h : σ.M.mat.PosDef) : 0 < Sᵥₙ σ := by
  have hS : Sᵥₙ σ = ∑ i, Real.negMulLog (σ.M.H.eigenvalues i) := rfl
  have hsum : ∑ i, σ.M.H.eigenvalues i = 1 := by
    rw [HermitianMat.sum_eigenvalues_eq_trace, σ.tr]
  rw [Fin.sum_univ_two] at hsum
  have h0 : 0 < σ.M.H.eigenvalues 0 := h.eigenvalues_pos 0
  have h1 : 0 < σ.M.H.eigenvalues 1 := h.eigenvalues_pos 1
  have key : ∀ x : ℝ, 0 < x → x < 1 → 0 < Real.negMulLog x := fun x hx0 hx1 => by
    have := Real.mul_log_neg hx0 hx1
    change 0 < -x * Real.log x
    linarith [neg_mul x (Real.log x)]
  rw [hS, Fin.sum_univ_two]
  exact add_pos (key _ h0 (by linarith)) (key _ h1 (by linarith))

section rank

variable {dB : Type*} [Fintype dB] [DecidableEq dB] [Nonempty dB]

/-- The qubit marginal after any unitary is positive definite, for every real
`β` and every bath Hamiltonian: `u ⊗ γ_β` is positive definite (Kronecker of
positive-definite factors), conjugation by a unitary keeps that, and so does
the partial trace (upstream `PosDef_traceRight`). -/
theorem finalState_traceRight_posDef (β : ℝ) (H : HermitianMat dB ℂ) (U : 𝐔[Fin 2 × dB]) :
    (finalState U MState.uniform (gibbsState β H)).traceRight.M.mat.PosDef := by
  have hu := posDef_of_ker_bot _ (uniform_ker (d := Fin 2))
  have hg := posDef_of_ker_bot _ (gibbsState_ker β H)
  have hprod : ((MState.uniform : MState (Fin 2)) ⊗ᴹ gibbsState β H).M.mat.PosDef :=
    HermitianMat.PosDef_kronecker _ _ hu hg
  have hU : (finalState U MState.uniform (gibbsState β H)).M.mat.PosDef :=
    HermitianMat.conj_posDef hprod (Unitary.toUnits U).isUnit
  exact PosDef_traceRight _ hU

/-- **The residual entropy is strictly positive** for every unitary, every
finite bath, every bath Hamiltonian and every real `T` (no sign condition: the
Gibbs state has full rank at every real `β`). This formalizes the rank argument
stated in prose at `quantum_landauer_qubit`. -/
theorem residualEntropy_pos (T : ℝ) (H : HermitianMat dB ℂ) (U : 𝐔[Fin 2 × dB]) :
    0 < residualEntropy T H U :=
  Sᵥₙ_pos_of_posDef_qubit _ (finalState_traceRight_posDef _ H U)

/-- At `T > 0` every floor is strictly below `k_B T ln 2`. -/
theorem quantumErasureFloor_lt_kTln2 {T : ℝ} (hT : 0 < T) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) : quantumErasureFloor T H U < (kB_J_per_K : ℝ) * T * Real.log 2 :=
  mul_lt_mul_of_pos_left (sub_lt_self _ (residualEntropy_pos T H U)) (mul_pos kB_real_pos hT)

end rank

/-! ## The set of floors and its supremum -/

/-- All forced floors at temperature `T`: one for each bath dimension `n + 1`
(a Gibbs state needs a nonempty bath), each bath Hamiltonian and each unitary
on qubit × bath. Indexing baths by `Fin (n+1)` keeps the set in one universe. -/
def erasureFloors (T : ℝ) : Set ℝ :=
  {x | ∃ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
    quantumErasureFloor T H U = x}

/-- The floor of the swap with the Gibbs qubit of gap `ε`. -/
theorem swap_floor_eq (T ε : ℝ) :
    quantumErasureFloor T (ε • qubitHamiltonian) (swapUnitary (Fin 2)) =
      (kB_J_per_K : ℝ) * T * (Real.log 2 - Sᵥₙ (gibbsState (invTemp T * ε) qubitHamiltonian)) := by
  rw [quantumErasureFloor, residualEntropy, swap_traceRight, gibbsState_smul]

theorem swap_floor_mem (T ε : ℝ) :
    quantumErasureFloor T (ε • qubitHamiltonian) (swapUnitary (Fin 2)) ∈ erasureFloors T :=
  ⟨1, ε • qubitHamiltonian, swapUnitary (Fin 2), rfl⟩

/-- Along the swap family the floor tends to `k_B T ln 2` (`T > 0`). -/
theorem swap_floor_tendsto {T : ℝ} (hT : 0 < T) :
    Tendsto (fun ε : ℝ => quantumErasureFloor T (ε • qubitHamiltonian) (swapUnitary (Fin 2)))
      atTop (𝓝 ((kB_J_per_K : ℝ) * T * Real.log 2)) := by
  have h := swap_residual_entropy_tendsto_zero (invTemp_pos hT)
  have h2 := (tendsto_const_nhds (x := Real.log 2)).sub h
  have h3 := h2.const_mul ((kB_J_per_K : ℝ) * T)
  simpa [quantumErasureFloor, residualEntropy] using h3

/-- **`k_B T ln 2` is the least upper bound of the forced floors** at every
temperature `T > 0`. Upper bound: `S(ρ'_S) ≥ 0`. Least: the swap family's
floors tend to it. Not attained: `landauer_floor_not_attained`. -/
theorem landauer_floor_isLUB {T : ℝ} (hT : 0 < T) :
    IsLUB (erasureFloors T) ((kB_J_per_K : ℝ) * T * Real.log 2) := by
  refine ⟨?_, ?_⟩
  · rintro x ⟨n, H, U, rfl⟩
    exact quantumErasureFloor_le_kTln2 hT.le H U
  · intro b hb
    exact le_of_tendsto' (swap_floor_tendsto hT) (fun ε => hb (swap_floor_mem T ε))

/-- **The supremum is not a maximum.** No protocol's floor equals `k_B T ln 2`. -/
theorem landauer_floor_not_attained {T : ℝ} (hT : 0 < T) :
    (kB_J_per_K : ℝ) * T * Real.log 2 ∉ erasureFloors T := by
  rintro ⟨n, H, U, h⟩
  exact (quantumErasureFloor_lt_kTln2 hT H U).ne h

/-- Every number below `k_B T ln 2` is beaten by some protocol's floor. -/
theorem exists_floor_gt {T b : ℝ} (hT : 0 < T) (hb : b < (kB_J_per_K : ℝ) * T * Real.log 2) :
    ∃ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
      b < quantumErasureFloor T H U := by
  obtain ⟨c, ⟨n, H, U, rfl⟩, hbc, -⟩ := (landauer_floor_isLUB hT).exists_between hb
  exact ⟨n, H, U, hbc⟩

/-- Hence every number below `k_B T ln 2` is beaten by some protocol's actual
heat (heat ≥ floor). This is a statement about existence of costly protocols,
not about cheap ones. -/
theorem exists_protocol_heat_gt {T b : ℝ} (hT : 0 < T)
    (hb : b < (kB_J_per_K : ℝ) * T * Real.log 2) :
    ∃ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
      b < erasureHeat T H U := by
  obtain ⟨n, H, U, h⟩ := exists_floor_gt hT hb
  exact ⟨n, H, U, h.trans_le (quantumErasureFloor_le_heat hT H U)⟩

/-- **Real-form A2Rich is exactly "clears every forced floor".** For `T > 0`
and every real `E`: `k_B T ln 2 ≤ E` iff `E` is at least the floor of every
unitary erasure of a fair qubit against every finite Gibbs bath at `T`. -/
theorem landauer_real_iff_dominates_all_floors {T : ℝ} (hT : 0 < T) (E : ℝ) :
    (kB_J_per_K : ℝ) * T * Real.log 2 ≤ E ↔
      ∀ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
        quantumErasureFloor T H U ≤ E := by
  rw [isLUB_le_iff (landauer_floor_isLUB hT)]
  constructor
  · intro h n H U
    exact h ⟨n, H, U, rfl⟩
  · rintro h x ⟨n, H, U, rfl⟩
    exact h n H U

/-- **A2Rich's Landauer predicate clears every forced floor.** If a dossier is
`LandauerAccounted` (rational bracket `ln2_ub`), its declared energy per
erasure is at least the floor of every protocol at its ledger temperature.
One-way: `dominates_all_floors_not_landauerAccounted`. -/
theorem LandauerAccounted.dominates_all_floors {P : PhysicalSystem} {A : ThermoAccounting P}
    (h : LandauerAccounted A) (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ)
    (U : 𝐔[Fin 2 × Fin (n + 1)]) :
    quantumErasureFloor (A.temperature_K : ℝ) H U ≤ (A.energyPerErasure_J : ℝ) :=
  (landauer_real_iff_dominates_all_floors (by exact_mod_cast h.1) _).mp h.real_bound n H U

/-! ## The approximating swaps pay unbounded heat -/

/-- `⟪diag f, diag g⟫ = ∑ f i g i`: the `C = 1` case of the in-tree
`SpectrumBroadcastQuantumCriterion.inner_diagonal_conj`. -/
theorem inner_diagonal_diagonal {d : Type*} [Fintype d] [DecidableEq d] (f g : d → ℝ) :
    ⟪(HermitianMat.diagonal ℂ f : HermitianMat d ℂ), HermitianMat.diagonal ℂ g⟫ =
      ∑ i, f i * g i := by
  rw [← HermitianMat.conj_one (HermitianMat.diagonal ℂ g),
    PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.inner_diagonal_conj]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.sum_eq_single i (fun j _ hj => by simp [Ne.symm hj]) (by simp)]
  simp

/-- The heat of the swap with the Gibbs qubit of gap `ε`: the bath ends maximally
mixed, so `Q = ε (1/2 − p₁(β ε))` with `β = 1/(k_B T)`. -/
theorem swap_heat_eq (T ε : ℝ) :
    erasureHeat T (ε • qubitHamiltonian) (swapUnitary (Fin 2)) =
      ε * (1 / 2 - qubitWeight (invTemp T * ε) 1) := by
  rw [erasureHeat, bathHeat, swap_traceLeft, gibbsState_smul, MState.exp_val, MState.exp_val,
    HermitianMat.inner_smul_right, HermitianMat.inner_smul_right, gibbs_qubit_M,
    MState.uniform, MState.coe_ofClassical, qubitHamiltonian, inner_diagonal_diagonal,
    inner_diagonal_diagonal, Fin.sum_univ_two, Fin.sum_univ_two]
  simp only [qubitWeight, Fin.isValue, ProbDistribution.uniform_def, Finset.card_univ,
    Fintype.card_fin, Nat.cast_ofNat, one_div, Matrix.cons_val_zero, mul_zero,
    Matrix.cons_val_one, Matrix.cons_val_fin_one, mul_one, zero_add, Nat.succ_eq_add_one,
    Nat.reduceAdd, Real.exp_zero]
  unfold qubitHamiltonian
  ring

/-- **The swaps that approach the supremum pay unbounded heat.** At `T > 0`,
along the family whose floors tend to `k_B T ln 2` (`swap_floor_tendsto`), the
actual bath heat tends to `+∞` (it is at least `ε/4` for large `ε`). So
`landauer_floor_isLUB` is a statement about forced floors: it does not exhibit
any protocol whose heat is close to `k_B T ln 2`. -/
theorem swap_heat_tendsto_atTop {T : ℝ} (hT : 0 < T) :
    Tendsto (fun ε : ℝ => erasureHeat T (ε • qubitHamiltonian) (swapUnitary (Fin 2)))
      atTop atTop := by
  have hβ := invTemp_pos hT
  have hexp : Tendsto (fun ε : ℝ => Real.exp (-(invTemp T * ε))) atTop (𝓝 0) :=
    Real.tendsto_exp_neg_atTop_nhds_zero.comp (tendsto_id.const_mul_atTop hβ)
  have hev : ∀ᶠ ε : ℝ in atTop, Real.exp (-(invTemp T * ε)) < 1 / 4 :=
    hexp.eventually (eventually_lt_nhds (by norm_num))
  have hlin : Tendsto (fun ε : ℝ => ε / 4) atTop atTop :=
    tendsto_id.atTop_div_const (by norm_num)
  refine tendsto_atTop_mono' atTop ?_ hlin
  filter_upwards [hev, eventually_ge_atTop 0] with ε h1 h2
  rw [swap_heat_eq]
  have hw := qubitWeight_one_le (invTemp T * ε)
  nlinarith

/-! ## Controls -/

/-- The identity unitary on qubit × bath, as a permutation unitary. -/
def idUnitary (dB : Type*) [Fintype dB] [DecidableEq dB] : 𝐔[Fin 2 × dB] :=
  permUnitary (Equiv.refl _)

section identity

variable {dB : Type*} [Fintype dB] [DecidableEq dB] [Nonempty dB]

omit [Nonempty dB] in
theorem finalState_idUnitary (ρ : MState (Fin 2)) (γ : MState dB) :
    finalState (idUnitary dB) ρ γ = ρ ⊗ᴹ γ := by
  rw [finalState, idUnitary, U_conj_permUnitary, MState.relabel_refl]

/-- Doing nothing leaves the bit fair: residual entropy `ln 2`. -/
theorem identity_residualEntropy (T : ℝ) (H : HermitianMat dB ℂ) :
    residualEntropy T H (idUnitary dB) = Real.log 2 := by
  rw [residualEntropy, finalState_idUnitary, MState.traceRight_prod_eq, Sᵥₙ_uniform_qubit]

/-- Doing nothing costs no heat. -/
theorem identity_heat (T : ℝ) (H : HermitianMat dB ℂ) :
    erasureHeat T H (idUnitary dB) = 0 := by
  rw [erasureHeat, bathHeat, finalState_idUnitary, MState.traceLeft_prod_eq, sub_self]

/-- The identity's floor is `0`. -/
theorem identity_floor (T : ℝ) (H : HermitianMat dB ℂ) :
    quantumErasureFloor T H (idUnitary dB) = 0 := by
  rw [quantumErasureFloor, identity_residualEntropy, sub_self, mul_zero]

end identity

/-- **Control: the bare Landauer claim fails.** "Every unitary on a fair qubit
and a finite Gibbs bath pays at least `k_B T ln 2`" is false at every `T > 0`:
the identity pays `0`. The residual-entropy term in the floor is load-bearing. -/
theorem bare_landauer_fails {T : ℝ} (hT : 0 < T) :
    ¬ ∀ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
      (kB_J_per_K : ℝ) * T * Real.log 2 ≤ erasureHeat T H U := by
  intro h
  have h0 := h 0 0 (idUnitary _)
  rw [identity_heat] at h0
  have : 0 < (kB_J_per_K : ℝ) * T * Real.log 2 :=
    mul_pos (mul_pos kB_real_pos hT) (Real.log_pos one_lt_two)
  linarith

/-- **Control: the sign of `T` is load-bearing.** At `T = −1` the number
`k_B T ln 2` is negative while the identity's floor is `0`, so it is not an
upper bound of the floors. -/
theorem upper_bound_fails_negative_temperature :
    (kB_J_per_K : ℝ) * (-1) * Real.log 2 ∉ upperBounds (erasureFloors (-1)) := by
  intro h
  have h0 : (0 : ℝ) ≤ (kB_J_per_K : ℝ) * (-1) * Real.log 2 :=
    h ⟨0, 0, idUnitary _, identity_floor (-1) 0⟩
  have : 0 < (kB_J_per_K : ℝ) * Real.log 2 := mul_pos kB_real_pos (Real.log_pos one_lt_two)
  linarith

/-- **Control: exact erasure has no instance.** No protocol, at any real `T`,
leaves zero residual entropy. Every theorem above avoids this hypothesis. -/
theorem exact_erasure_impossible (T : ℝ) :
    ¬ ∃ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
      residualEntropy T H U = 0 := by
  rintro ⟨n, H, U, h⟩
  exact (residualEntropy_pos T H U).ne' h

/-- **Control: positive definiteness is load-bearing** in
`Sᵥₙ_pos_of_posDef_qubit`. Without it the claim fails at the pure qubit
`|0⟩⟨0|` (wave-2 `pureBath`, entropy `0`). This control is about the helper's
hypothesis only. That the bath's full rank matters for the protocol is the
separate control `swap_pureBath_residual_zero`. -/
theorem entropy_pos_needs_posDef : ¬ ∀ σ : MState (Fin 2), 0 < Sᵥₙ σ := by
  intro h
  have := h pureBath
  rw [Sᵥₙ_pureBath] at this
  exact lt_irrefl _ this

/-- **Control: the bath's full rank is load-bearing** in the rank argument
(`finalState_traceRight_posDef`, `residualEntropy_pos`). Replace the Gibbs bath
by the rank-one state `|0⟩⟨0|` (wave-2 `pureBath`) and swap: the qubit ends in
`|0⟩⟨0|` and its residual entropy is exactly `0`, so exact erasure happens.
`pureBath` is not the Gibbs state of any qubit Hamiltonian at any real `β`
(wave-2 `pureBath_ne_gibbsState`), so this protocol lies outside
`erasureFloors` and does not contradict `exact_erasure_impossible`. -/
theorem swap_pureBath_residual_zero :
    Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform pureBath).traceRight = 0 := by
  rw [swap_traceRight, Sᵥₙ_pureBath]

-- The rank-one bath is outside the Gibbs family at every real `β`.
example (β : ℝ) (H : HermitianMat (Fin 2) ℂ) : pureBath ≠ gibbsState β H :=
  pureBath_ne_gibbsState β H

/-- **Control: `0 < β` is load-bearing** in `swap_residual_entropy_tendsto_zero`.
At `β = 0` the bath qubit is the same full-rank state for every gap, so the
swap's residual entropy is a positive constant and does not tend to `0`. -/
theorem swap_residual_needs_pos_beta :
    ¬ Tendsto (fun ε : ℝ => Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform
      (gibbsState 0 (ε • qubitHamiltonian))).traceRight) atTop (𝓝 0) := by
  simp_rw [swap_traceRight, gibbsState_smul, zero_mul]
  intro h
  have hpos : 0 < Sᵥₙ (gibbsState 0 qubitHamiltonian) :=
    Sᵥₙ_pos_of_posDef_qubit _ (posDef_of_ker_bot _ (gibbsState_ker 0 _))
  have h0 := tendsto_nhds_unique tendsto_const_nhds h
  linarith

/-- `ln 2 < 0.6931471807`, from Mathlib's `Real.log_two_near_10`. -/
theorem log_two_lt_6931471807 : Real.log 2 < 6931471807 / 10 ^ 10 := by
  have h := (abs_le.mp Real.log_two_near_10).2
  calc Real.log 2 ≤ 287209 / 414355 + 1 / 10 ^ 10 := by linarith
    _ < 6931471807 / 10 ^ 10 := by norm_num

/-- A dossier for the 295 K substrate whose budget `k_B · 295 · 0.6931471807` J
lies strictly between the true floor `k_B · 295 · ln 2` and the bracketed floor
`k_B · 295 · ln2_ub`. A test object for the converse of
`LandauerAccounted.dominates_all_floors`, not a physical claim. -/
def bracketGapAccounting : ThermoAccounting bfSubstrate where
  temperature_K := 295
  energyPerErasure_J := kB_J_per_K * 295 * (6931471807 / 10 ^ 10)
  erasuresPerStep := 1
  storedBits := 10 ^ 12
  radius_m := 1 / 10
  mass_kg := 1
  temp_matches := by norm_num [bfSubstrate]

theorem bracketGap_dominates_all_floors (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ)
    (U : 𝐔[Fin 2 × Fin (n + 1)]) :
    quantumErasureFloor (bracketGapAccounting.temperature_K : ℝ) H U ≤
      (bracketGapAccounting.energyPerErasure_J : ℝ) := by
  refine (landauer_real_iff_dominates_all_floors
    (show (0 : ℝ) < ((295 : ℚ) : ℝ) by norm_num) _).mp ?_ n H U
  change (kB_J_per_K : ℝ) * ((295 : ℚ) : ℝ) * Real.log 2 ≤
    ((kB_J_per_K * 295 * (6931471807 / 10 ^ 10) : ℚ) : ℝ)
  push_cast
  exact mul_le_mul_of_nonneg_left log_two_lt_6931471807.le
    (mul_nonneg kB_real_pos.le (by norm_num))

theorem bracketGap_not_accounted : ¬ LandauerAccounted bracketGapAccounting := by
  rintro ⟨-, -, h⟩
  have h' : kB_J_per_K * 295 * ln2_ub ≤ kB_J_per_K * 295 * (6931471807 / 10 ^ 10) := h
  norm_num [kB_J_per_K, ln2_ub] at h'

/-- **Control: the corollary is one-way.** Some dossier clears every forced
floor and still fails `LandauerAccounted`, because the predicate uses the
rational upper bracket `ln2_ub` of `ln 2`. -/
theorem dominates_all_floors_not_landauerAccounted :
    ∃ A : ThermoAccounting bfSubstrate,
      (∀ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
        quantumErasureFloor (A.temperature_K : ℝ) H U ≤ (A.energyPerErasure_J : ℝ)) ∧
      ¬ LandauerAccounted A :=
  ⟨bracketGapAccounting, bracketGap_dominates_all_floors, bracketGap_not_accounted⟩

/-! ## Instances -/

-- The supremum at the AWARENESS ledger temperature 295 K.
example : IsLUB (erasureFloors 295) ((kB_J_per_K : ℝ) * 295 * Real.log 2) :=
  landauer_floor_isLUB (by norm_num)

-- The declared 1 fJ budget of `bfThermo` clears the floor of the unit-gap swap.
example : quantumErasureFloor ((bfThermo.temperature_K : ℚ) : ℝ) qubitHamiltonian
      (swapUnitary (Fin 2)) ≤ ((bfThermo.energyPerErasure_J : ℚ) : ℝ) :=
  bfThermo_landauer.dominates_all_floors 1 qubitHamiltonian (swapUnitary (Fin 2))

-- A zero budget at 295 K: the identity protocol qualifies (heat 0), and the
-- residual entropy is at least `ln 2`.
example : 0 < Real.log 2 - 0 / ((kB_J_per_K : ℝ) * 295) ∧
    Real.log 2 - 0 / ((kB_J_per_K : ℝ) * 295) ≤
      residualEntropy 295 (0 : HermitianMat (Fin 1) ℂ) (idUnitary (Fin 1)) :=
  erasure_quality_needed (by norm_num)
    (mul_pos (mul_pos kB_real_pos (by norm_num)) (Real.log_pos one_lt_two)) _ _
    (by rw [identity_heat])

-- Half the Landauer floor at 295 K is beaten by some protocol's heat.
example : ∃ (n : ℕ) (H : HermitianMat (Fin (n + 1)) ℂ) (U : 𝐔[Fin 2 × Fin (n + 1)]),
    (kB_J_per_K : ℝ) * 295 * Real.log 2 / 2 < erasureHeat 295 H U :=
  exists_protocol_heat_gt (by norm_num)
    (half_lt_self (mul_pos (mul_pos kB_real_pos (by norm_num)) (Real.log_pos one_lt_two)))

-- The unit-gap swap at 295 K leaves strictly positive residual entropy.
example : 0 < residualEntropy 295 qubitHamiltonian (swapUnitary (Fin 2)) :=
  residualEntropy_pos _ _ _

#check @gibbsState_smul
#check @swap_residual_entropy_tendsto_zero
#check @quantumErasureFloor_le_landauer
#check @landauer_floor_isLUB
#check @landauer_floor_not_attained
#check @landauer_real_iff_dominates_all_floors
#check @LandauerAccounted.dominates_all_floors
#check @erasure_quality_needed
#check @swap_heat_tendsto_atTop
#check @swap_pureBath_residual_zero

assert_pure_kernel gibbsState_smul
assert_pure_kernel qubitWeight
assert_pure_kernel qubitWeight_nonneg
assert_pure_kernel qubitWeight_sum
assert_pure_kernel qubitWeight_one_eq
assert_pure_kernel Sᵥₙ_gibbs_qubit
assert_pure_kernel qubitWeight_one_le
assert_pure_kernel qubitWeight_one_tendsto
assert_pure_kernel qubitWeight_zero_tendsto
assert_pure_kernel Sᵥₙ_gibbs_qubit_tendsto
assert_pure_kernel swap_residual_entropy_tendsto_zero
assert_pure_kernel kB_real_pos
assert_pure_kernel invTemp
assert_pure_kernel invTemp_pos
assert_pure_kernel residualEntropy
assert_pure_kernel erasureHeat
assert_pure_kernel quantumErasureFloor
assert_pure_kernel quantumErasureFloor_le_heat
assert_pure_kernel quantumErasureFloor_le_kTln2
assert_pure_kernel quantumErasureFloor_le_landauer
assert_pure_kernel erasure_quality_needed
assert_pure_kernel posDef_of_ker_bot
assert_pure_kernel Sᵥₙ_pos_of_posDef_qubit
assert_pure_kernel finalState_traceRight_posDef
assert_pure_kernel residualEntropy_pos
assert_pure_kernel quantumErasureFloor_lt_kTln2
assert_pure_kernel erasureFloors
assert_pure_kernel swap_floor_eq
assert_pure_kernel swap_floor_mem
assert_pure_kernel swap_floor_tendsto
assert_pure_kernel landauer_floor_isLUB
assert_pure_kernel landauer_floor_not_attained
assert_pure_kernel exists_floor_gt
assert_pure_kernel exists_protocol_heat_gt
assert_pure_kernel landauer_real_iff_dominates_all_floors
assert_pure_kernel LandauerAccounted.dominates_all_floors
assert_pure_kernel inner_diagonal_diagonal
assert_pure_kernel swap_heat_eq
assert_pure_kernel swap_heat_tendsto_atTop
assert_pure_kernel idUnitary
assert_pure_kernel finalState_idUnitary
assert_pure_kernel identity_residualEntropy
assert_pure_kernel identity_heat
assert_pure_kernel identity_floor
assert_pure_kernel bare_landauer_fails
assert_pure_kernel upper_bound_fails_negative_temperature
assert_pure_kernel exact_erasure_impossible
assert_pure_kernel entropy_pos_needs_posDef
assert_pure_kernel swap_pureBath_residual_zero
assert_pure_kernel swap_residual_needs_pos_beta
assert_pure_kernel log_two_lt_6931471807
assert_pure_kernel bracketGapAccounting
assert_pure_kernel bracketGap_dominates_all_floors
assert_pure_kernel bracketGap_not_accounted
assert_pure_kernel dominates_all_floors_not_landauerAccounted

end PhysProof.Awareness
