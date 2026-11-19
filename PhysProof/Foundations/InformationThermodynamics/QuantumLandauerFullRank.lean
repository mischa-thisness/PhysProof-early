/- @dashboard
id: quantum_landauer_full_rank_no_exact_erasure
label: Quantum Landauer: a full-rank bath forbids exact erasure
domain: information_theory
phase: 10
difficulty: medium
blockedBy: quantum_landauer_erasure_reeb_wolf
desc: Formalizes the rank argument that QuantumLandauerErasure.lean left in the docstring of quantum_landauer_qubit. For finite-dimensional states, if the system state rho and the bath state gamma both have trivial kernel (full rank), then for every unitary U the joint state U (rho (x) gamma) U* and its system marginal rho'_S have trivial kernel. A full-rank state in dimension at least 2 has von Neumann entropy strictly above 0, so S(rho'_S) > 0 and the system marginal is never pure. For a fair qubit and a full-rank bath this gives log 2 - S(rho'_S) < log 2 for every U: the entropy drop that the quantum Reeb-Wolf bound charges is strictly below log 2, so the derived lower bound on beta*Q sits strictly below the kT ln 2 line (it does not say beta*Q itself is below log 2). A finite Gibbs bath at any real beta is full rank, and every full-rank state is the Gibbs state of H = -log gamma at beta = 1, so full rank coincides with being the beta = 1 Gibbs state of some Hamiltonian. Kernel-checked controls: a pure bath with the swap leaves the bit exactly pure, a two-qubit bath |0><0| (x) I/2 of entropy log 2, with two of its four eigenvalues zero, also lets a swap leave the bit exactly pure (so the proved obstruction is full rank, not positive bath entropy; zero bath entropy is not necessary), a pure system with the identity unitary stays pure, entropy positivity fails in dimension 1, and no bath-independent gap exists (for every epsilon > 0, swapping the fair qubit with some full-rank qubit bath leaves S(rho'_S) < epsilon). Finite dimension only; the strictness is pointwise in U and the bath, not a uniform gap. One direction only: a bath that is not full rank need not allow exact erasure, and the sharp condition for a fair qubit (rank gamma <= d_B/2, from a rank count) is not formalized.
relevance: Quantum counterpart of LandauerErasure.exact_erasure_impossible_finite_bath (classical, full-support bit and finite Gibbs bath). It proves the rank argument that the relevance line of QuantumLandauerErasure.lean marks as not formalized; updating that line is an integration task outside this module. It does not formalize Reeb and Wolf's finite-size corrections, and it does not touch the experimental literals in Validation/LandauerTest.lean or their open s921 owner decision.
ref: Reeb & Wolf, New J. Phys. 16, 103011 (2014)
url: https://arxiv.org/abs/1306.4352
links:
  - Reeb & Wolf 2014: An improved Landauer principle with finite-size corrections | https://doi.org/10.1088/1367-2630/16/10/103011 | paper
  - Landauer 1961: Irreversibility and Heat Generation in the Computing Process | https://doi.org/10.1147/rd.53.0183 | paper
-/

/- PLAIN
A qubit (the bit) sits next to a quantum reservoir (the bath) that is spread
over every one of its states, as a bath at any finite temperature is. Any reversible quantum motion
of the pair may act. The file proves that the bit can never come out in a
perfectly definite state. A state spread over every direction stays spread
after a reversible motion, and the part of it that belongs to the bit is
spread over every direction too. A bit spread that way keeps some disorder.
So the disorder the bit loses is always strictly less than one full bit, and
the minimum heat bill the earlier file derived is always strictly below
kT ln 2. The leftover can be made as small as you like by picking a suitable
bath (energy levels far apart compared with its temperature), so there is no
fixed minimum leftover.
confidence: 80
breaks: Finite-dimensional density matrices only. "Never definite" is exact for each motion and each bath, but the leftover disorder has no lower bound that holds for all baths at once. The bound being below kT ln 2 is a statement about the lower bound the identity derives, not a claim that any device spends less than kT ln 2 of heat.
-/

/- NARRATIVE
QuantumLandauerErasure.lean proves the quantum Reeb-Wolf bound
beta*Q >= log 2 - S(rho'_S) for a fair qubit and states in prose that a
full-rank bath forces S(rho'_S) > 0. This module proves that sentence. Full
rank is carried by determinants through the first two steps: the Kronecker
product of nonsingular matrices is nonsingular, and conjugation by a unitary
(a unit in the matrix ring) keeps nonsingularity. The partial trace needs
positivity: a positive definite joint matrix has a positive definite marginal
(QuantumInfo's PosDef_traceRight). Positivity of entropy is then spectral:
the eigenvalues of a trace-one positive definite matrix are positive and sum
to 1, so in dimension at least 2 one of them lies strictly inside (0, 1), and
its -x log x term is positive. Controls mark each hypothesis: the pure bath
with a swap erases exactly, a bath of entropy log 2 with two zero eigenvalues
out of four (|0><0| (x) I/2) erases exactly too, a pure system under the identity stays pure, a
one-dimensional system has zero entropy, and full-rank qubit baths of small
entropy show that the gap is not uniform.
-/

/- REFERENCES
PAPER: Reeb & Wolf, "An improved Landauer principle with finite-size corrections", New J. Phys. 16, 103011 (2014)
  url: https://arxiv.org/abs/1306.4352
  doi: 10.1088/1367-2630/16/10/103011
  "Unitary on system plus a thermal reservoir; Landauer's bound as an equality. This module proves only the finite-dimensional rank consequence that exact erasure against a full-rank reservoir is impossible; the paper's finite-size corrections are not formalized."

PAPER: Landauer, "Irreversibility and Heat Generation in the Computing Process", IBM J. Res. Dev. 5, 183 (1961)
  doi: 10.1147/rd.53.0183
  "Original argument that logically irreversible erasure of one bit dissipates at least kT ln 2."
-/

import PhysProof.Foundations.InformationThermodynamics.QuantumLandauerErasure
import QuantumInfo.Finite.Entropy.SSA
import Mathlib.Analysis.SpecialFunctions.BinaryEntropy
import PhysProof.Util.AssertPureKernel

/-! # Quantum Landauer: a full-rank bath forbids exact erasure

One-line answer: for finite-dimensional states with `ρ.M.ker = ⊥` and
`γ.M.ker = ⊥`, and every unitary `U` on the joint space, the system marginal
`ρ'_S` of `U (ρ ⊗ γ) U†` has trivial kernel, so in system dimension at least
`2` it has `S(ρ'_S) > 0` and is not a pure state. For a fair qubit and a
full-rank bath this makes
the entropy drop `log 2 − S(ρ'_S)` in `quantum_landauer_qubit` strictly less
than `log 2`.

Conventions follow `QuantumLandauerErasure.lean`: `finalState U ρ γ` is
`U (ρ ⊗ γ) U†`, `traceRight` is the system marginal, `traceLeft` the bath
marginal, and "full rank" means `M.ker = ⊥` for the `HermitianMat` of the
state.

## Main results

* `prod_ker_eq_bot`, `U_conj_ker_eq_bot`, `finalState_ker_eq_bot` — full rank
  passes to `ρ ⊗ γ` and to its unitary conjugate.
* `traceRight_ker_eq_bot`, `traceRight_finalState_ker_eq_bot` — the system
  marginal of a full-rank joint state has full rank.
* `Sᵥₙ_pos_of_ker_eq_bot` — `[Nontrivial d]`: a full-rank state has `S > 0`.
* `Sᵥₙ_traceRight_finalState_pos`, `entropy_drop_lt` — `S(ρ'_S) > 0`, so
  `S(ρ) − S(ρ'_S) < S(ρ)`.
* `quantum_landauer_qubit_strict`, `quantum_landauer_qubit_gibbs_strict` — for
  a fair qubit and a full-rank (for instance Gibbs) bath,
  `log 2 − S(ρ'_S) < log 2` for every `U`; in the Gibbs case together with the
  heat bound `log 2 − S(ρ'_S) ≤ β·Q` from `quantum_landauer_qubit`.
* `no_exact_erasure_full_rank`, `no_exact_erasure_full_rank_bath`,
  `no_exact_erasure_gibbs_bath` — no unitary leaves the system marginal pure.
* `exp_log_of_posDef`, `gibbsState_neg_log`, `ker_eq_bot_iff_gibbs` — every
  full-rank state is `gibbsState 1 (−log γ)`, so the full-rank hypothesis says
  exactly that the bath is the `β = 1` Gibbs state of some Hamiltonian.
* Controls: `pureBath_eq_pure`, `pure_bath_swap_exact_erasure`,
  `no_exact_erasure_needs_full_rank_bath`, `qubit_strict_needs_full_rank_bath`,
  `pure_system_stays_pure`, `no_exact_erasure_needs_full_rank_system`,
  `entropy_pos_needs_nontrivial`, `no_uniform_gap`, `no_bath_independent_gap`,
  `no_uniform_gap_gibbs`.
* Control on the converse: `swapFirst`, `finalState_swapFirst`,
  `halfPureBath_swap_exact_erasure`, `halfPureBath_ker_ne_bot`,
  `exact_erasure_does_not_need_pure_bath` — the bath `|0⟩⟨0| ⊗ I/2` has entropy
  `log 2`, is not full rank, and lets a swap erase a fair qubit exactly, so
  exact erasure does not need a zero-entropy bath.

## Where it breaks

* Finite dimension only, as in `QuantumLandauerErasure.lean`.
* The strictness is pointwise: for each `U` and each full-rank bath,
  `S(ρ'_S) > 0`. For a fair qubit, no positive lower bound on `S(ρ'_S)` holds
  for all full-rank qubit baths at once (`no_uniform_gap`,
  `no_bath_independent_gap`, `no_uniform_gap_gibbs`). For one fixed bath a
  gap uniform over `U` is the standard consequence of compactness of the
  unitary group and continuity of entropy; that argument is not formalized
  here, and neither are Reeb and Wolf's quantitative finite-size corrections.
* The strict inequality is about the lower bound `log 2 − S(ρ'_S)` that the
  identity derives. Nothing here says the heat `β·Q` itself is below
  `log 2`; the in-tree swap witness `swap_gibbs_qubit_bound_strict` shows the
  heat can exceed that lower bound.
* One direction only: full rank ⇒ no exact erasure. A bath that is not full
  rank need not allow exact erasure, and the sharp rank condition (for a fair
  qubit, `rank γ ≤ d_B / 2`, suggested by a rank count) is not formalized.
  Zero bath entropy is not necessary for exact erasure
  (`exact_erasure_does_not_need_pure_bath`).
* "Exact erasure" is read as "the system marginal is a pure state"
  (`MState.pure ψ` for some ket `ψ`), which covers erasure to `|0⟩⟨0|` and to
  any other pure target.

Provenance: session 1062 worker task
claude-quantum-landauer-full-rank-no-exact-erasure-2026-11-19.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder

namespace PhysProof.QuantumLandauerFullRank

open PhysProof.QuantumLandauerErasure

/-! ## Full rank through the product and the dynamics -/

variable {dS dB : Type*} [Fintype dS] [DecidableEq dS] [Fintype dB] [DecidableEq dB]

/-- The product of two full-rank states has full rank:
`det (A ⊗ B) = det A ^ |n| · det B ^ |m|`. -/
theorem prod_ker_eq_bot (ρ : MState dS) (γ : MState dB) (hρ : ρ.M.ker = ⊥)
    (hγ : γ.M.ker = ⊥) : (ρ ⊗ᴹ γ).M.ker = ⊥ := by
  have := ρ.nonempty
  have := γ.nonempty
  have : ρ.M.NonSingular := HermitianMat.nonSingular_iff_ker_bot.mpr hρ
  have : γ.M.NonSingular := HermitianMat.nonSingular_iff_ker_bot.mpr hγ
  change (HermitianMat.kronecker ρ.M γ.M).ker = ⊥
  exact HermitianMat.nonSingular_ker_bot

/-- Conjugation by a unitary keeps full rank (a unitary matrix is a unit). -/
theorem U_conj_ker_eq_bot {d : Type*} [Fintype d] [DecidableEq d] (ρ : MState d) (U : 𝐔[d])
    (hρ : ρ.M.ker = ⊥) : (ρ.U_conj U).M.ker = ⊥ := by
  have : ρ.M.NonSingular := HermitianMat.nonSingular_iff_ker_bot.mpr hρ
  have hU : IsUnit (U : Matrix d d ℂ) := Unitary.isUnit_coe
  change (ρ.M.conj U.val).ker = ⊥
  exact HermitianMat.nonSingular_iff_ker_bot.mp (HermitianMat.nonSingular_conj hU)

/-- **The joint state after the dynamics has full rank** when the system and
bath states do: `U (ρ ⊗ γ) U†` has trivial kernel for every unitary `U`. -/
theorem finalState_ker_eq_bot (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB)
    (hρ : ρ.M.ker = ⊥) (hγ : γ.M.ker = ⊥) : (finalState U ρ γ).M.ker = ⊥ :=
  U_conj_ker_eq_bot _ U (prod_ker_eq_bot ρ γ hρ hγ)

/-- The system marginal of a full-rank joint state has full rank: a positive
definite joint matrix has a positive definite partial trace. -/
theorem traceRight_ker_eq_bot (ρ : MState (dS × dB)) (hρ : ρ.M.ker = ⊥) :
    ρ.traceRight.M.ker = ⊥ := by
  have : Nonempty dB := ρ.nonempty.map Prod.snd
  have hpd : ρ.M.mat.PosDef :=
    (HermitianMat.nonSingular_iff_posDef_of_PSD ρ.nonneg).mp
      (HermitianMat.nonSingular_iff_ker_bot.mpr hρ)
  exact HermitianMat.nonSingular_iff_ker_bot.mp
    (HermitianMat.nonSingular_of_posDef (PosDef_traceRight ρ.M hpd))

/-- **The system marginal after the dynamics has full rank**, for full-rank
`ρ` and `γ` and every unitary `U`. -/
theorem traceRight_finalState_ker_eq_bot (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB)
    (hρ : ρ.M.ker = ⊥) (hγ : γ.M.ker = ⊥) : (finalState U ρ γ).traceRight.M.ker = ⊥ :=
  traceRight_ker_eq_bot _ (finalState_ker_eq_bot U ρ γ hρ hγ)

/-! ## A full-rank state in dimension at least two has positive entropy -/

/-- `-x log x > 0` on the open interval `(0, 1)`. -/
theorem negMulLog_pos_of_mem_Ioo {x : ℝ} (h0 : 0 < x) (h1 : x < 1) :
    0 < Real.negMulLog x := by
  rw [Real.negMulLog, neg_mul]
  have := Real.log_neg h0 h1
  nlinarith

/-- **A full-rank state in dimension at least two has positive von Neumann
entropy.** Its eigenvalues are positive and sum to `1`; with two indices
`i ≠ j`, `λ_i < 1`, so `-λ_i log λ_i > 0`, and every other term is
nonnegative. The `Nontrivial` hypothesis is load-bearing
(`entropy_pos_needs_nontrivial`). -/
theorem Sᵥₙ_pos_of_ker_eq_bot {d : Type*} [Fintype d] [DecidableEq d] [Nontrivial d]
    (ρ : MState d) (hρ : ρ.M.ker = ⊥) : 0 < Sᵥₙ ρ := by
  have : ρ.M.NonSingular := HermitianMat.nonSingular_iff_ker_bot.mpr hρ
  have hne := HermitianMat.nonSingular_eigenvalue_ne_zero (A := ρ.M)
  have hnn : ∀ i, 0 ≤ ρ.M.H.eigenvalues i := fun i => ρ.psd.eigenvalues_nonneg i
  have hpos : ∀ i, 0 < ρ.M.H.eigenvalues i := fun i => lt_of_le_of_ne (hnn i) (hne i).symm
  have hsum : ∑ i, ρ.M.H.eigenvalues i = 1 := by
    rw [HermitianMat.sum_eigenvalues_eq_trace, ρ.tr]
  obtain ⟨i, j, hij⟩ := exists_pair_ne d
  have hlt : ρ.M.H.eigenvalues i < 1 := by
    rw [← hsum]
    have := Finset.add_le_sum (s := Finset.univ) (f := ρ.M.H.eigenvalues) (fun k _ => hnn k)
      (Finset.mem_univ i) (Finset.mem_univ j) hij
    linarith [hpos j]
  rw [Sᵥₙ, Hₛ]
  have hterm : 0 < H₁ (ρ.spectrum.prob i) := by
    rw [H₁]
    exact negMulLog_pos_of_mem_Ioo (hpos i) hlt
  calc (0 : ℝ) < H₁ (ρ.spectrum.prob i) := hterm
    _ ≤ ∑ x, H₁ (ρ.spectrum.prob x) :=
      Finset.single_le_sum (f := fun x => H₁ (ρ.spectrum.prob x)) (fun k _ => H₁_nonneg _)
        (Finset.mem_univ i)

/-- **The system keeps positive entropy.** In system dimension at least two,
for full-rank `ρ` and `γ` and every unitary, `S(ρ'_S) > 0`. -/
theorem Sᵥₙ_traceRight_finalState_pos [Nontrivial dS] (U : 𝐔[dS × dB]) (ρ : MState dS)
    (γ : MState dB) (hρ : ρ.M.ker = ⊥) (hγ : γ.M.ker = ⊥) :
    0 < Sᵥₙ (finalState U ρ γ).traceRight :=
  Sᵥₙ_pos_of_ker_eq_bot _ (traceRight_finalState_ker_eq_bot U ρ γ hρ hγ)

/-- The entropy drop the Reeb–Wolf bound charges is strictly below the
initial entropy: `S(ρ) − S(ρ'_S) < S(ρ)`, for full-rank `ρ`, `γ`, every `U`,
system dimension at least two. -/
theorem entropy_drop_lt [Nontrivial dS] (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB)
    (hρ : ρ.M.ker = ⊥) (hγ : γ.M.ker = ⊥) :
    Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight < Sᵥₙ ρ := by
  have := Sᵥₙ_traceRight_finalState_pos U ρ γ hρ hγ
  linarith

/-! ## The fair qubit -/

/-- **Strict fair-qubit form.** For every unitary `U` and every full-rank
bath state `γ`, `log 2 − S(ρ'_S) < log 2` with `ρ = MState.uniform` on a
qubit. `log 2 − S(ρ'_S)` is the lower bound on `β·Q` in
`quantum_landauer_qubit`; this says that lower bound is strictly below
`log 2`, not that `β·Q` is. -/
theorem quantum_landauer_qubit_strict (U : 𝐔[Fin 2 × dB]) (γ : MState dB)
    (hγ : γ.M.ker = ⊥) :
    Real.log 2 - Sᵥₙ (finalState U MState.uniform γ).traceRight < Real.log 2 := by
  have := Sᵥₙ_traceRight_finalState_pos U MState.uniform γ uniform_ker hγ
  linarith

/-- **Gibbs bath, both halves.** For a finite Gibbs bath at any real `β` and
any unitary: `log 2 − S(ρ'_S) ≤ β·Q` (the in-tree `quantum_landauer_qubit`)
and `log 2 − S(ρ'_S) < log 2` (the rank argument). -/
theorem quantum_landauer_qubit_gibbs_strict [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) :
    Real.log 2 - Sᵥₙ (finalState U MState.uniform (gibbsState β H)).traceRight ≤
        β * bathHeat H U MState.uniform (gibbsState β H) ∧
      Real.log 2 - Sᵥₙ (finalState U MState.uniform (gibbsState β H)).traceRight <
        Real.log 2 :=
  ⟨quantum_landauer_qubit β H U, quantum_landauer_qubit_strict U _ (gibbsState_ker β H)⟩

/-! ## No exact erasure -/

/-- **No unitary leaves the system pure** when the system and bath states are
full rank and the system has dimension at least two: a pure state has entropy
`0`, the marginal has entropy `> 0`. -/
theorem no_exact_erasure_full_rank [Nontrivial dS] (U : 𝐔[dS × dB]) (ρ : MState dS)
    (γ : MState dB) (hρ : ρ.M.ker = ⊥) (hγ : γ.M.ker = ⊥) :
    ¬ ∃ ψ : Ket dS, (finalState U ρ γ).traceRight = MState.pure ψ := by
  rintro ⟨ψ, hψ⟩
  have h := Sᵥₙ_traceRight_finalState_pos U ρ γ hρ hγ
  rw [hψ, Sᵥₙ_of_pure_zero] at h
  exact lt_irrefl 0 h

/-- **No exact erasure of a fair qubit against a full-rank bath.** For every
unitary `U` and every full-rank bath state `γ`, the qubit's final marginal is
not `MState.pure ψ` for any ket `ψ`. Quantum counterpart of
`LandauerErasure.exact_erasure_impossible_finite_bath`. -/
theorem no_exact_erasure_full_rank_bath (U : 𝐔[Fin 2 × dB]) (γ : MState dB)
    (hγ : γ.M.ker = ⊥) :
    ¬ ∃ ψ : Ket (Fin 2), (finalState U MState.uniform γ).traceRight = MState.pure ψ :=
  no_exact_erasure_full_rank U MState.uniform γ uniform_ker hγ

/-- No exact erasure against a finite Gibbs bath, at any real `β`. -/
theorem no_exact_erasure_gibbs_bath [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) :
    ¬ ∃ ψ : Ket (Fin 2),
      (finalState U MState.uniform (gibbsState β H)).traceRight = MState.pure ψ :=
  no_exact_erasure_full_rank_bath U _ (gibbsState_ker β H)

/-! ## Full rank is Gibbs at `β = 1` -/

/-- `exp (log A) = A` for positive definite `A` (the functional-calculus
`log` inverts `exp` on `(0, ∞)`). -/
theorem exp_log_of_posDef {d : Type*} [Fintype d] [DecidableEq d] (A : HermitianMat d ℂ)
    (hA : A.mat.PosDef) : A.log.exp = A := by
  rw [HermitianMat.exp, HermitianMat.log, ← HermitianMat.cfc_comp,
    HermitianMat.cfc_congr_of_posDef hA (g := id) (fun x hx => by
      simp [Real.exp_log (show (0 : ℝ) < x from hx)])]
  exact HermitianMat.cfc_id A

/-- **Every full-rank state is a Gibbs state**: `γ = gibbsState 1 (−log γ)`. -/
theorem gibbsState_neg_log [Nonempty dB] (γ : MState dB) (hγ : γ.M.ker = ⊥) :
    gibbsState 1 (-γ.M.log) = γ := by
  have hpd : γ.M.mat.PosDef :=
    (HermitianMat.nonSingular_iff_posDef_of_PSD γ.nonneg).mp
      (HermitianMat.nonSingular_iff_ker_bot.mpr hγ)
  have hexp : ((-1 : ℝ) • -γ.M.log).exp = γ.M := by
    rw [neg_one_smul, neg_neg, exp_log_of_posDef _ hpd]
  have hZ : partitionFunction 1 (-γ.M.log) = 1 := by
    rw [partitionFunction, hexp, γ.tr]
  apply MState.ext
  change (partitionFunction 1 (-γ.M.log))⁻¹ • ((-1 : ℝ) • -γ.M.log).exp = γ.M
  rw [hZ, hexp, inv_one, one_smul]

/-- **Full rank is the same as Gibbs at `β = 1`.** A bath state has full rank
iff it is `gibbsState 1 H` for some Hamiltonian `H`, so the full-rank
hypothesis in this file is exactly that assumption. -/
theorem ker_eq_bot_iff_gibbs [Nonempty dB] (γ : MState dB) :
    γ.M.ker = ⊥ ↔ ∃ H : HermitianMat dB ℂ, γ = gibbsState 1 H :=
  ⟨fun h => ⟨-γ.M.log, (gibbsState_neg_log γ h).symm⟩,
    fun ⟨H, hH⟩ => hH ▸ gibbsState_ker 1 H⟩

/-! ## Controls -/

/-- The in-tree pure bath `|0⟩⟨0|` is the pure state of the basis ket `|0⟩`. -/
theorem pureBath_eq_pure : pureBath = MState.pure (Ket.basis 0) := by
  apply MState.ext_m
  rw [pureBath_m]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [MState.pure_apply, Ket.basis, Ket.apply]

/-- **Control: with a pure bath the swap erases exactly.** Swapping a fair
qubit with `|0⟩⟨0|` leaves the qubit in the pure state `|0⟩⟨0|`. -/
theorem pure_bath_swap_exact_erasure :
    (finalState (swapUnitary (Fin 2)) MState.uniform pureBath).traceRight =
      MState.pure (Ket.basis 0) := by
  rw [swap_traceRight, pureBath_eq_pure]

/-- **Control: the full-rank bath hypothesis is load-bearing.** The
no-exact-erasure statement with `hγ` dropped is false. -/
theorem no_exact_erasure_needs_full_rank_bath :
    ¬ ∀ (U : 𝐔[Fin 2 × Fin 2]) (γ : MState (Fin 2)),
      ¬ ∃ ψ : Ket (Fin 2), (finalState U MState.uniform γ).traceRight = MState.pure ψ :=
  fun h => h (swapUnitary (Fin 2)) pureBath ⟨Ket.basis 0, pure_bath_swap_exact_erasure⟩

/-- **Control: the strict qubit inequality needs the full-rank bath.** At the
pure-bath swap `log 2 − S(ρ'_S) = log 2`, so the strict form fails. -/
theorem qubit_strict_needs_full_rank_bath :
    ¬ ∀ (U : 𝐔[Fin 2 × Fin 2]) (γ : MState (Fin 2)),
      Real.log 2 - Sᵥₙ (finalState U MState.uniform γ).traceRight < Real.log 2 := by
  intro h
  have h1 := h (swapUnitary (Fin 2)) pureBath
  rw [swap_traceRight, Sᵥₙ_pureBath, sub_zero] at h1
  exact lt_irrefl _ h1

/-! ## Control: a mixed bath with two zero eigenvalues also erases exactly

The proved direction is "exact erasure ⇒ the bath is not full rank". A pure
bath is enough (`pure_bath_swap_exact_erasure`), but zero bath entropy is not
needed: the two-qubit bath `|0⟩⟨0| ⊗ I/2` has entropy `log 2` and still lets a
swap erase a fair qubit exactly. What the rank argument rules out is full rank,
not positive entropy. A rank count suggests that for a fair qubit the sharp
condition is `rank γ ≤ d_B / 2`; that condition is not formalized here. -/

/-- The permutation `(a, (b, e)) ↦ (b, (a, e))`: swap the system with the
first factor of a product bath. -/
def swapFirst (d e : Type*) : Equiv.Perm (d × (d × e)) where
  toFun x := (x.2.1, (x.1, x.2.2))
  invFun x := (x.2.1, (x.1, x.2.2))
  left_inv _ := rfl
  right_inv _ := rfl

/-- Relabelling `ρ ⊗ (σ ⊗ τ)` by `swapFirst` gives `σ ⊗ (ρ ⊗ τ)`. -/
theorem prod_relabel_swapFirst {d e : Type*} [Fintype d] [DecidableEq d] [Fintype e]
    [DecidableEq e] (ρ σ : MState d) (τ : MState e) :
    (ρ ⊗ᴹ (σ ⊗ᴹ τ)).relabel (swapFirst d e) = σ ⊗ᴹ (ρ ⊗ᴹ τ) := by
  apply MState.ext_m
  ext x y
  change ((ρ.M.kronecker (σ.M.kronecker τ.M)).mat) ((swapFirst d e) x) ((swapFirst d e) y) =
    (σ.M.kronecker (ρ.M.kronecker τ.M)).mat x y
  simp only [HermitianMat.kronecker_mat, Matrix.kroneckerMap_apply, swapFirst, Equiv.coe_fn_mk]
  ring

/-- With a product bath `σ ⊗ τ`, the unitary of `swapFirst` hands the system
the old state `σ` of the first bath factor, for every system state `ρ`. -/
theorem finalState_swapFirst {d e : Type*} [Fintype d] [DecidableEq d] [Fintype e]
    [DecidableEq e] (ρ σ : MState d) (τ : MState e) :
    (finalState (permUnitary (swapFirst d e)) ρ (σ ⊗ᴹ τ)).traceRight = σ := by
  rw [finalState, U_conj_permUnitary, prod_relabel_swapFirst, MState.traceRight_prod_eq]

/-- The two-qubit bath `|0⟩⟨0| ⊗ I/2`: one pure qubit beside one maximally
mixed qubit. -/
def halfPureBath : MState (Fin 2 × Fin 2) := pureBath ⊗ᴹ MState.uniform

/-- The bath `|0⟩⟨0| ⊗ I/2` has entropy `log 2`, not `0`. -/
theorem Sᵥₙ_halfPureBath : Sᵥₙ halfPureBath = Real.log 2 := by
  rw [halfPureBath, PhysProof.QuantumDarwinism.SpectrumBroadcastInformationLoss.entropy_product,
    Sᵥₙ_pureBath, Sᵥₙ_uniform_qubit, zero_add]

/-- **Control: a bath of entropy `log 2` erases exactly.** Swapping the fair
qubit with the pure first factor of `|0⟩⟨0| ⊗ I/2` leaves the qubit in the
pure state `|0⟩⟨0|`. -/
theorem halfPureBath_swap_exact_erasure :
    (finalState (permUnitary (swapFirst (Fin 2) (Fin 2))) MState.uniform
      halfPureBath).traceRight = MState.pure (Ket.basis 0) := by
  rw [halfPureBath, finalState_swapFirst, pureBath_eq_pure]

/-- The bath `|0⟩⟨0| ⊗ I/2` is not full rank. The proof runs through the
module's own theorem: a full-rank bath would forbid the exact erasure of
`halfPureBath_swap_exact_erasure` (`no_exact_erasure_full_rank_bath`). -/
theorem halfPureBath_ker_ne_bot : halfPureBath.M.ker ≠ ⊥ := fun h =>
  no_exact_erasure_full_rank_bath _ halfPureBath h ⟨Ket.basis 0, halfPureBath_swap_exact_erasure⟩

/-- **Control: exact erasure does not need a zero-entropy bath.** The naive
claim "if some unitary erases the fair qubit exactly, the bath has entropy
`0`" is false: `|0⟩⟨0| ⊗ I/2` has entropy `log 2 > 0` and erases exactly
under `swapFirst`. -/
theorem exact_erasure_does_not_need_pure_bath :
    ¬ ∀ (U : 𝐔[Fin 2 × (Fin 2 × Fin 2)]) (γ : MState (Fin 2 × Fin 2)),
      (∃ ψ : Ket (Fin 2), (finalState U MState.uniform γ).traceRight = MState.pure ψ) →
        Sᵥₙ γ = 0 := by
  intro h
  have h0 := h _ halfPureBath ⟨Ket.basis 0, halfPureBath_swap_exact_erasure⟩
  rw [Sᵥₙ_halfPureBath] at h0
  exact (Real.log_pos one_lt_two).ne' h0

/-- The identity unitary leaves every state unchanged: `1 ρ 1† = ρ`. -/
theorem U_conj_one {d : Type*} [Fintype d] [DecidableEq d] (ρ : MState d) :
    ρ.U_conj 1 = ρ := by
  apply MState.ext_m
  change ((1 : 𝐔[d]) : Matrix d d ℂ) * ρ.m * ((1 : 𝐔[d]) : Matrix d d ℂ)ᴴ = ρ.m
  simp

/-- **Control: a pure system stays pure.** With the identity unitary the
system marginal is the initial system state, whatever the bath. -/
theorem pure_system_stays_pure (γ : MState dB) :
    (finalState 1 pureBath γ).traceRight = MState.pure (Ket.basis 0) := by
  rw [finalState, U_conj_one, MState.traceRight_prod_eq, pureBath_eq_pure]

/-- **Control: the full-rank system hypothesis is load-bearing.** Even with the
full-rank uniform bath, a pure system under the identity unitary stays pure. -/
theorem no_exact_erasure_needs_full_rank_system :
    ¬ ∀ (U : 𝐔[Fin 2 × Fin 2]) (ρ γ : MState (Fin 2)), γ.M.ker = ⊥ →
      ¬ ∃ ψ : Ket (Fin 2), (finalState U ρ γ).traceRight = MState.pure ψ :=
  fun h => h 1 pureBath MState.uniform uniform_ker ⟨Ket.basis 0, pure_system_stays_pure _⟩

/-- **Control: entropy positivity needs dimension at least two.** On a
one-dimensional space the only state is full rank and has entropy `0`. -/
theorem entropy_pos_needs_nontrivial :
    ¬ ∀ ρ : MState (Fin 1), ρ.M.ker = ⊥ → 0 < Sᵥₙ ρ := by
  intro h
  have h1 := h MState.uniform uniform_ker
  rw [Sᵥₙ_unit_zero] at h1
  exact lt_irrefl 0 h1

/-- A coin state `diag(p, 1 − p)` with `0 < p < 1` has full rank. -/
theorem coinState_ker {p : Prob} (h0 : 0 < (p : ℝ)) (h1 : (p : ℝ) < 1) :
    (MState.ofClassical (ProbDistribution.coin p)).M.ker = ⊥ := by
  apply HermitianMat.nonSingular_iff_ker_bot.mp
  rw [HermitianMat.nonSingular_iff_det_ne_zero, MState.coe_ofClassical, HermitianMat.diagonal_mat,
    Matrix.det_diagonal, Fin.prod_univ_two]
  simp only [ProbDistribution.coin_val_zero, ProbDistribution.coin_val_one, Prob.coe_one_minus]
  have : (1 : ℝ) - p ≠ 0 := by linarith
  exact mul_ne_zero (Complex.ofReal_ne_zero.mpr h0.ne') (Complex.ofReal_ne_zero.mpr this)

/-- **Control: no bath-independent gap.** For every `ε > 0` there is a
full-rank qubit bath (a coin state `diag(p, 1 − p)` with small `p > 0`) such
that swapping it with the fair qubit leaves `S(ρ'_S) < ε`. The bath depends on
`ε`. So `S(ρ'_S) > 0` holds for each bath, but no single positive constant
bounds it below for all full-rank qubit baths (`no_bath_independent_gap`):
`quantum_landauer_qubit_strict` cannot be upgraded to
`log 2 − S(ρ'_S) ≤ log 2 − c` with one `c > 0` for all such baths. -/
theorem no_uniform_gap (ε : ℝ) (hε : 0 < ε) :
    ∃ γ : MState (Fin 2), γ.M.ker = ⊥ ∧
      Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform γ).traceRight < ε := by
  obtain ⟨δ, hδ, hball⟩ := Metric.continuousAt_iff.mp
    Real.binEntropy_continuous.continuousAt ε hε
  set x : ℝ := min (δ / 2) (1 / 2) with hx
  have hx0 : 0 < x := lt_min (by linarith) (by norm_num)
  have hx1 : x < 1 := lt_of_le_of_lt (min_le_right _ _) (by norm_num)
  have hxδ : x < δ := lt_of_le_of_lt (min_le_left _ _) (by linarith)
  let p : Prob := ⟨x, hx0.le, hx1.le⟩
  refine ⟨MState.ofClassical (ProbDistribution.coin p), coinState_ker hx0 hx1, ?_⟩
  rw [swap_traceRight, Sᵥₙ_ofClassical, Hₛ_coin]
  have hd : dist x 0 < δ := by
    rw [Real.dist_eq, sub_zero, abs_of_pos hx0]
    exact hxδ
  have := hball hd
  rw [Real.binEntropy_zero, Real.dist_eq, sub_zero] at this
  exact lt_of_le_of_lt (le_abs_self _) this

/-- **Control: no positive constant works for all full-rank qubit baths.**
There is no `c > 0` with `c ≤ S(ρ'_S)` for every unitary and every full-rank
qubit bath; the swap with a low-entropy coin bath (`no_uniform_gap`) breaks
any candidate. -/
theorem no_bath_independent_gap :
    ¬ ∃ c : ℝ, 0 < c ∧ ∀ (U : 𝐔[Fin 2 × Fin 2]) (γ : MState (Fin 2)), γ.M.ker = ⊥ →
      c ≤ Sᵥₙ (finalState U MState.uniform γ).traceRight := by
  rintro ⟨c, hc, h⟩
  obtain ⟨γ, hγ, hS⟩ := no_uniform_gap c hc
  exact absurd (h (swapUnitary (Fin 2)) γ hγ) (not_le.mpr hS)

/-- **The same with Gibbs baths.** For every `ε > 0` there is a qubit bath
Hamiltonian `H` (depending on `ε`; here `H = −log γ` for the coin bath of
`no_uniform_gap`) whose Gibbs state at `β = 1` makes the swap leave
`S(ρ'_S) < ε`. -/
theorem no_uniform_gap_gibbs (ε : ℝ) (hε : 0 < ε) :
    ∃ H : HermitianMat (Fin 2) ℂ,
      Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform (gibbsState 1 H)).traceRight < ε := by
  obtain ⟨γ, hγ, hS⟩ := no_uniform_gap ε hε
  exact ⟨-γ.M.log, by rw [gibbsState_neg_log γ hγ]; exact hS⟩

/-! ## Instances -/

-- The Gibbs state of `diag(0,1)` at `β = 2`, CNOT dynamics: the qubit keeps
-- positive entropy, so the derived bound is strictly below `log 2`.
example : 0 < Sᵥₙ (finalState cnotUnitary MState.uniform (gibbsState 2 qubitHamiltonian)).traceRight :=
  Sᵥₙ_traceRight_finalState_pos _ _ _ uniform_ker (gibbsState_ker 2 qubitHamiltonian)

example : Real.log 2 -
      Sᵥₙ (finalState cnotUnitary MState.uniform (gibbsState 2 qubitHamiltonian)).traceRight <
    Real.log 2 :=
  (quantum_landauer_qubit_gibbs_strict 2 qubitHamiltonian cnotUnitary).2

-- No unitary on a fair qubit and the qubit Gibbs bath of `diag(0,1)` at
-- `β = −1` (negative temperature) erases exactly.
example (U : 𝐔[Fin 2 × Fin 2]) : ¬ ∃ ψ : Ket (Fin 2), (finalState U MState.uniform
    (gibbsState (-1) qubitHamiltonian)).traceRight = MState.pure ψ :=
  no_exact_erasure_gibbs_bath (-1) qubitHamiltonian U

-- A qutrit system and a qubit bath, both maximally mixed: the qutrit marginal
-- after any unitary has full rank.
example (U : 𝐔[Fin 3 × Fin 2]) :
    (finalState U (MState.uniform : MState (Fin 3)) (MState.uniform : MState (Fin 2))).traceRight.M.ker = ⊥ :=
  traceRight_finalState_ker_eq_bot U _ _ uniform_ker uniform_ker

-- The uniform qubit state is the Gibbs state of `−log(1/2 · 1) = (log 2) · 1`.
example : gibbsState 1 (-(MState.uniform : MState (Fin 2)).M.log) = MState.uniform :=
  gibbsState_neg_log _ uniform_ker

#check @finalState_ker_eq_bot
#check @traceRight_finalState_ker_eq_bot
#check @Sᵥₙ_pos_of_ker_eq_bot
#check @quantum_landauer_qubit_strict
#check @no_exact_erasure_full_rank_bath
#check @ker_eq_bot_iff_gibbs
#check @no_exact_erasure_needs_full_rank_bath
#check @no_uniform_gap
#check @exact_erasure_does_not_need_pure_bath

assert_pure_kernel prod_ker_eq_bot
assert_pure_kernel U_conj_ker_eq_bot
assert_pure_kernel finalState_ker_eq_bot
assert_pure_kernel traceRight_ker_eq_bot
assert_pure_kernel traceRight_finalState_ker_eq_bot
assert_pure_kernel negMulLog_pos_of_mem_Ioo
assert_pure_kernel Sᵥₙ_pos_of_ker_eq_bot
assert_pure_kernel Sᵥₙ_traceRight_finalState_pos
assert_pure_kernel entropy_drop_lt
assert_pure_kernel quantum_landauer_qubit_strict
assert_pure_kernel quantum_landauer_qubit_gibbs_strict
assert_pure_kernel no_exact_erasure_full_rank
assert_pure_kernel no_exact_erasure_full_rank_bath
assert_pure_kernel no_exact_erasure_gibbs_bath
assert_pure_kernel exp_log_of_posDef
assert_pure_kernel gibbsState_neg_log
assert_pure_kernel ker_eq_bot_iff_gibbs
assert_pure_kernel pureBath_eq_pure
assert_pure_kernel pure_bath_swap_exact_erasure
assert_pure_kernel no_exact_erasure_needs_full_rank_bath
assert_pure_kernel qubit_strict_needs_full_rank_bath
assert_pure_kernel swapFirst
assert_pure_kernel prod_relabel_swapFirst
assert_pure_kernel finalState_swapFirst
assert_pure_kernel halfPureBath
assert_pure_kernel Sᵥₙ_halfPureBath
assert_pure_kernel halfPureBath_swap_exact_erasure
assert_pure_kernel halfPureBath_ker_ne_bot
assert_pure_kernel exact_erasure_does_not_need_pure_bath
assert_pure_kernel U_conj_one
assert_pure_kernel pure_system_stays_pure
assert_pure_kernel no_exact_erasure_needs_full_rank_system
assert_pure_kernel entropy_pos_needs_nontrivial
assert_pure_kernel coinState_ker
assert_pure_kernel no_uniform_gap
assert_pure_kernel no_bath_independent_gap
assert_pure_kernel no_uniform_gap_gibbs

end PhysProof.QuantumLandauerFullRank
