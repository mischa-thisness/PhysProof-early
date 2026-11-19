/- @dashboard
id: quantum_landauer_erasure_reeb_wolf
label: Quantum Landauer bound from unitary system-bath dynamics
domain: information_theory
phase: 10
difficulty: medium
blockedBy: spectrum_broadcast_information_loss, spectrum_broadcast_quantum_criterion
desc: Finite-dimensional quantum Reeb-Wolf identity. A system state rho starts uncorrelated with a bath state gamma, and a unitary U acts on the joint space. For every gamma, with no hypothesis, <rho'_B - gamma, -log gamma> = [S(rho) - S(rho'_S)] + I(S':B') + <rho'_B, log rho'_B - log gamma>, where < , > is Re Tr of the product and S is von Neumann entropy. When the support of rho'_B lies in the support of gamma (in particular for full-rank gamma), Klein's inequality gives <rho'_B - gamma, -log gamma> >= S(rho) - S(rho'_S). For the Gibbs bath gamma = exp(-beta H)/Z the left side is beta times the bath's energy increase Q, so beta*Q >= S(rho) - S(rho'_S) for every real beta, and Q >= (S(rho) - S(rho'_S))/beta when beta > 0; for a fair qubit this reads beta*Q >= log 2 - S(rho'_S). A swap with a qubit Gibbs bath at beta != 0 drops the system entropy strictly and forces Q > 0 at beta > 0, with the bound strict there. Kernel-checked controls: a pure bath with the swap violates the bound (support is load-bearing), the heat form fails for a non-Gibbs bath, and a CNOT with a pure bath shows the mutual-information term cannot be dropped from the identity. Finite dimension only.
relevance: Quantum counterpart of LandauerErasure.lean (classical finite Reeb-Wolf). Validation/LandauerTest.lean compares measured erasure heats with kT ln 2. For unitary dynamics on finite density matrices this module derives beta*Q >= log 2 - S(rho'_S) for a fair qubit: the kT ln 2 line lowered by the residual entropy S(rho'_S) of the bit after the unitary. Against a full-rank bath that residual is positive, so the derived bound sits strictly below log 2 (a rank argument stated in the docstring of quantum_landauer_qubit, not formalized). Reeb and Wolf's finite-size corrections are not formalized. It does not touch the experimental literals or their open s921 owner decision.
ref: Reeb & Wolf, New J. Phys. 16, 103011 (2014)
url: https://arxiv.org/abs/1306.4352
links:
  - Reeb & Wolf 2014: An improved Landauer principle with finite-size corrections | https://doi.org/10.1088/1367-2630/16/10/103011 | paper
  - Esposito, Lindenberg & Van den Broeck 2010: Entropy production as correlation between system and reservoir | https://doi.org/10.1088/1367-2630/12/1/013013 | paper
  - Landauer 1961: Irreversibility and Heat Generation in the Computing Process | https://doi.org/10.1147/rd.53.0183 | paper
-/

/- PLAIN
A qubit (the bit) sits next to a warm quantum reservoir (the bath). Any
reversible quantum motion of the pair may act, the kind that never merges two
states into one. If the bit ends up more ordered, its lost disorder has to go
somewhere. The file proves the exact bill. The bath's thermal bookkeeping
change equals the disorder the bit lost, plus what bit and bath now share,
plus how far the bath was pushed from thermal balance. The last two are never
negative when the bath is spread over all its states. So the bath takes in at
least the bit's lost disorder, counted in units of temperature, as heat. A
bath frozen into one pure state breaks this, and the file shows it.
confidence: 74
breaks: Finite-dimensional density matrices only. "Heat" is the bath's mean-energy rise under its fixed Hamiltonian; nothing is said about work done by an outside drive, energy conservation, or whether any device reaches the bound. The reservoir picture also hides that the left side is defined for every bath state and only becomes heat over temperature for a Gibbs bath.
-/

/- NARRATIVE
LandauerErasure.lean proves the classical finite Reeb-Wolf identity and says
the quantum statement was not formalized. This module proves it for finite
quantum systems. Three facts carry the proof. Conjugation by a unitary keeps
the spectrum, so it keeps von Neumann entropy. Entropy adds on a product state.
And S(sigma) = -<log sigma, sigma>. With those, the identity
<rho'_B - gamma, -log gamma> = dS + I + D is linear algebra, and it holds for
every bath state gamma. Klein's inequality, proved in-tree without the upstream
relative-entropy definition that embeds an admitted proof, makes D nonnegative
once the support of rho'_B lies in that of gamma. Mutual information is
nonnegative by the same in-tree route. For gamma = exp(-beta H)/Z the matrix
log is -beta H - log Z, so the left side becomes beta times the bath's energy
change. Controls show what each hypothesis does: a pure bath with a swap gives
D = -log 2 and breaks the bound, and a CNOT with a pure bath makes I = log 2,
so the identity fails without its mutual-information term.
-/

/- REFERENCES
PAPER: Reeb & Wolf, "An improved Landauer principle with finite-size corrections", New J. Phys. 16, 103011 (2014)
  url: https://arxiv.org/abs/1306.4352
  doi: 10.1088/1367-2630/16/10/103011
  "Unitary on system plus a thermal reservoir; Landauer's bound as the equality beta*Q = dS + I(S':R') + D(rho'_R || rho_R). This module proves that equality and the resulting bound in finite dimension; the finite-size corrections are not formalized."

PAPER: Esposito, Lindenberg & Van den Broeck, "Entropy production as correlation between system and reservoir", New J. Phys. 12, 013013 (2010)
  url: https://arxiv.org/abs/0908.1125
  doi: 10.1088/1367-2630/12/1/013013
  "Entropy production written as system-reservoir mutual information plus the reservoir's relative entropy to its initial Gibbs state; the same two terms appear in `quantum_reeb_wolf_identity`."

PAPER: Landauer, "Irreversibility and Heat Generation in the Computing Process", IBM J. Res. Dev. 5, 183 (1961)
  doi: 10.1147/rd.53.0183
  "Original argument that logically irreversible erasure of one bit dissipates at least kT ln 2."
-/

import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastInformationLoss
import QuantumInfo.ForMathlib.Isometry
import PhysProof.Util.AssertPureKernel

/-! # Quantum Landauer bound from unitary system-bath dynamics

One-line answer: for finite-dimensional states, a system state `ρ` and a bath
state `γ` that start as `ρ ⊗ γ`, and any unitary `U` on the joint space, with
`ρ' = U (ρ ⊗ γ) U†`,
`⟪ρ'_B − γ, −log γ⟫ = [S(ρ) − S(ρ'_S)] + I(S':B') + ⟪ρ'_B, log ρ'_B − log γ⟫`
holds for every `γ`. When `supp ρ'_B ⊆ supp γ` (for instance `γ` full rank)
the last two terms are nonnegative, and for a Gibbs bath `γ = e^{−βH}/Z` the
left side is `β·Q` with `Q = Tr(ρ'_B H) − Tr(γ H)`. So `β·Q ≥ S(ρ) − S(ρ'_S)`
for every real `β`.

Conventions. `⟪A, B⟫` is the real Hilbert–Schmidt inner product `Re Tr(AB)`
on Hermitian matrices. `HermitianMat.log` is `Real.log` through the
functional calculus, so it sends the kernel to `0` (`Real.log 0 = 0`); for a
singular `γ` the left side is therefore not a heat. `MState.exp_val H` is
`⟪ρ, H⟫ = Tr(ρ H)`. `ρ.traceRight` is the system marginal `ρ'_S` and
`ρ.traceLeft` is the bath marginal `ρ'_B`.

## Main definitions

* `finalState U ρ γ` — the joint state `U (ρ ⊗ γ) U†`.
* `partitionFunction β H`, `gibbsState β H` — `Z = Tr e^{−βH}` and the
  density matrix `e^{−βH}/Z`, built with `HermitianMat.exp`.
* `bathHeat H U ρ γ` — `Tr(ρ'_B H) − Tr(γ H)`, the bath's mean-energy rise
  under its fixed Hamiltonian `H`.
* `permUnitary σ`, `swapUnitary d`, `cnotUnitary` — permutation unitaries
  used for the witnesses and controls.
* `qubitHamiltonian`, `pureBath` — `diag(0, 1)` and `|0⟩⟨0|` on a qubit.

## Main results

* `Sᵥₙ_U_conj` — `S(U ρ U†) = S(ρ)`.
* `quantum_reeb_wolf_identity` — the identity above, no hypothesis on `γ`.
* `quantum_landauer_bound_of_support`, `quantum_landauer_bound` — the bound
  under `γ.ker ≤ ρ'_B.ker`, and under `γ.ker = ⊥` (full rank).
* `quantum_reeb_wolf_identity_umegaki` — for full-rank `γ` the last term is
  the in-tree Umegaki relative entropy `D(ρ'_B ‖ γ)`.
* `log_gibbsState`, `gibbs_log_flux` — `log γ_β = −log Z · 1 − β H`, so
  `⟪σ − γ_β, −log γ_β⟫ = β (Tr σH − Tr γ_β H)` for every state `σ`.
* `quantum_reeb_wolf_heat_identity`, `quantum_landauer_heat_bound`,
  `quantum_landauer_heat_bound_of_pos`, `quantum_landauer_qubit` — the heat
  forms: `β·Q = ΔS + I + D`, `β·Q ≥ ΔS` for every real `β`,
  `Q ≥ ΔS/β` for `β > 0`, and `β·Q ≥ log 2 − S(ρ'_S)` for a fair qubit.
* `Sᵥₙ_lt_log_card_of_ne_uniform` — a state other than the maximally mixed
  one has entropy strictly below `log d` (from Klein's equality case).
* Witness: `swap_gibbs_qubit_strict_drop`, `swap_gibbs_qubit_heat_pos`,
  `swap_gibbs_qubit_bound_strict` — swapping a fair qubit with the Gibbs
  state of `diag(0,1)` at `β ≠ 0` lowers the system entropy strictly, forces
  `Q > 0` at `β > 0`, and leaves `β·Q` strictly above the entropy drop.
* Controls: `pure_bath_violates_bound`, `bound_needs_support_hypothesis`,
  `pure_bath_violates_heat_bound`, `heat_bound_needs_gibbs_bath`,
  `pure_bath_swap_terms`, `identity_needs_mutualInfo_term`,
  `heat_bound_flip_fails`.

## Where it breaks

* Finite dimension only: `MState` on finite types. Infinite baths, continuous
  variables and the thermodynamic limit are not formalized.
* The initial state is the product `ρ ⊗ γ` and the bath Hamiltonian `H` is
  fixed. Heat means the bath's mean-energy rise. Energy conservation is not
  assumed for `U`, and nothing is said about work done by an external drive
  or about the system Hamiltonian.
* Reeb and Wolf's finite-size corrections (bounds depending on the bath
  dimension) are not formalized, and nothing shows the bound is attained;
  `swap_gibbs_qubit_bound_strict` shows the swap witness does not attain it.
* The upstream `qRelativeEnt` is not used: its definition embeds an admitted
  proof (noted at `SpectrumBroadcastQuantumCriterion.umegakiEntropy`). The
  relative-entropy term is written as the explicit trace
  `⟪ρ'_B, log ρ'_B − log γ⟫`.
* No experimental number is touched. `Validation/LandauerTest.lean` and its
  open s921 owner decision are outside this module.

Provenance: session 1062 worker task
claude-quantum-landauer-reeb-wolf-2026-11-16.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder

namespace PhysProof.QuantumLandauerErasure

open PhysProof.QuantumDarwinism

/-! ## Unitary dynamics keeps von Neumann entropy -/

/-- Conjugation by a unitary keeps the (sorted) spectrum, hence the von Neumann
entropy: `S(U ρ U†) = S(ρ)`. -/
theorem Sᵥₙ_U_conj {d : Type*} [Fintype d] [DecidableEq d] (ρ : MState d) (U : 𝐔[d]) :
    Sᵥₙ (ρ.U_conj U) = Sᵥₙ ρ := by
  rw [Sᵥₙ, Sᵥₙ, MState.U_conj_spectrum_eq]

variable {dS dB : Type*} [Fintype dS] [DecidableEq dS] [Fintype dB] [DecidableEq dB]

/-- The joint state after the dynamics: system state `ρ` and bath state `γ`
start uncorrelated, then the unitary `U` acts, `ρ' = U (ρ ⊗ γ) U†`. -/
def finalState (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB) : MState (dS × dB) :=
  (ρ ⊗ᴹ γ).U_conj U

/-- The joint entropy after the dynamics is the initial sum `S(ρ) + S(γ)`. -/
theorem Sᵥₙ_finalState (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB) :
    Sᵥₙ (finalState U ρ γ) = Sᵥₙ ρ + Sᵥₙ γ := by
  rw [finalState, Sᵥₙ_U_conj, SpectrumBroadcastInformationLoss.entropy_product]

/-! ## The identity and the bound -/

/-- **Quantum Reeb–Wolf identity.** For every system state `ρ`, every bath
state `γ` and every unitary `U`, with `ρ' = U (ρ ⊗ γ) U†`:
`⟪ρ'_B − γ, −log γ⟫ = [S(ρ) − S(ρ'_S)] + I(S':B') + ⟪ρ'_B, log ρ'_B − log γ⟫`.
No hypothesis on `γ`: for singular `γ` the matrix log uses `log 0 = 0`, the
identity still holds, but its last term can be negative (`pure_bath_swap_terms`). -/
theorem quantum_reeb_wolf_identity (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB) :
    ⟪(finalState U ρ γ).traceLeft.M - γ.M, -γ.M.log⟫ =
      (Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight) + qMutualInfo (finalState U ρ γ) +
        ⟪(finalState U ρ γ).traceLeft.M,
          (finalState U ρ γ).traceLeft.M.log - γ.M.log⟫ := by
  have hS := Sᵥₙ_finalState U ρ γ
  set σ := (finalState U ρ γ).traceLeft with hσ
  have h1 : Sᵥₙ σ = -⟪σ.M, σ.M.log⟫ := by
    rw [Sᵥₙ_eq_neg_trace_log, HermitianMat.inner_comm]
  have h2 : Sᵥₙ γ = -⟪γ.M, γ.M.log⟫ := by
    rw [Sᵥₙ_eq_neg_trace_log, HermitianMat.inner_comm]
  simp only [qMutualInfo]
  rw [← hσ, hS, HermitianMat.inner_sub_right, HermitianMat.inner_sub_left,
    HermitianMat.inner_neg_right, HermitianMat.inner_neg_right]
  linarith

/-- **Quantum Landauer bound, support form.** If the bath's final support lies
in the support of `γ` (`γ.ker ≤ ρ'_B.ker`), then
`S(ρ) − S(ρ'_S) ≤ ⟪ρ'_B − γ, −log γ⟫`. Mutual information is nonnegative and
Klein's inequality makes the relative-entropy term nonnegative. -/
theorem quantum_landauer_bound_of_support (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB)
    (h : γ.M.ker ≤ (finalState U ρ γ).traceLeft.M.ker) :
    Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight ≤
      ⟪(finalState U ρ γ).traceLeft.M - γ.M, -γ.M.log⟫ := by
  rw [quantum_reeb_wolf_identity]
  have hI := SpectrumBroadcastQuantumCriterion.mutualInfo_nonneg (finalState U ρ γ)
  have hD := SpectrumBroadcastQuantumCriterion.relative_inner_nonneg _ γ h
  linarith

/-- **Quantum Landauer bound, full-rank bath.** For a bath state with trivial
kernel, `S(ρ) − S(ρ'_S) ≤ ⟪ρ'_B − γ, −log γ⟫` for every unitary `U` and every
system state `ρ`. The hypothesis is load-bearing (`bound_needs_support_hypothesis`). -/
theorem quantum_landauer_bound (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB)
    (hγ : γ.M.ker = ⊥) :
    Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight ≤
      ⟪(finalState U ρ γ).traceLeft.M - γ.M, -γ.M.log⟫ :=
  quantum_landauer_bound_of_support U ρ γ (by rw [hγ]; exact bot_le)

/-- For a full-rank bath the last term of the identity is the in-tree Umegaki
relative entropy `D(ρ'_B ‖ γ)` (finite, as a real number). -/
theorem quantum_reeb_wolf_identity_umegaki (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB)
    (hγ : γ.M.ker = ⊥) :
    ⟪(finalState U ρ γ).traceLeft.M - γ.M, -γ.M.log⟫ =
      (Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight) + qMutualInfo (finalState U ρ γ) +
        (SpectrumBroadcastQuantumCriterion.umegakiEntropy (finalState U ρ γ).traceLeft γ).toReal := by
  rw [SpectrumBroadcastQuantumCriterion.umegakiEntropy_toReal _ _ (by rw [hγ]; exact bot_le),
    quantum_reeb_wolf_identity]

/-! ## Gibbs bath and heat -/

/-- Partition function `Z = Tr e^{−βH}` of a bath Hamiltonian `H`. -/
def partitionFunction (β : ℝ) (H : HermitianMat dB ℂ) : ℝ :=
  ((-β) • H).exp.trace

theorem partitionFunction_pos [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ) :
    0 < partitionFunction β H :=
  HermitianMat.trace_pos (HermitianMat.exp_pos _)

/-- The Gibbs (canonical) state `γ_β = e^{−βH}/Z` of the bath Hamiltonian `H`
at inverse temperature `β`, for any real `β`. -/
def gibbsState [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ) : MState dB where
  M := (partitionFunction β H)⁻¹ • ((-β) • H).exp
  nonneg := smul_nonneg (inv_nonneg.mpr (partitionFunction_pos β H).le)
    (HermitianMat.exp_nonneg _)
  tr := by
    rw [HermitianMat.trace_smul]
    exact inv_mul_cancel₀ (partitionFunction_pos β H).ne'

/-- The functional-calculus log undoes the exponential: `log (e^A) = A`. -/
theorem log_exp_eq_self (A : HermitianMat dB ℂ) : A.exp.log = A := by
  rw [HermitianMat.exp, HermitianMat.log, ← HermitianMat.cfc_comp]
  have : (Real.log ∘ Real.exp) = id := by funext x; simp
  rw [this, HermitianMat.cfc_id]

/-- `log γ_β = −log Z · 1 − β H`. -/
theorem log_gibbsState [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ) :
    (gibbsState β H).M.log = (-Real.log (partitionFunction β H)) • 1 + (-β) • H := by
  change ((partitionFunction β H)⁻¹ • ((-β) • H).exp).log = _
  rw [HermitianMat.log_smul (inv_ne_zero (partitionFunction_pos β H).ne'),
    log_exp_eq_self, Real.log_inv]

/-- A Gibbs state has full rank. -/
theorem gibbsState_ker [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ) :
    (gibbsState β H).M.ker = ⊥ := by
  have : (gibbsState β H).M.NonSingular := by
    change ((partitionFunction β H)⁻¹ • ((-β) • H).exp).NonSingular
    exact HermitianMat.nonSingular_smul
      (isUnit_iff_ne_zero.mpr (inv_ne_zero (partitionFunction_pos β H).ne'))
  exact HermitianMat.nonSingular_iff_ker_bot.mp this

/-- Against a Gibbs bath the left side of the identity is `β` times an energy
difference: `⟪σ − γ_β, −log γ_β⟫ = β (Tr σH − Tr γ_β H)` for every bath state
`σ`, every real `β`. -/
theorem gibbs_log_flux [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ) (σ : MState dB) :
    ⟪σ.M - (gibbsState β H).M, -(gibbsState β H).M.log⟫ =
      β * (σ.exp_val H - (gibbsState β H).exp_val H) := by
  rw [log_gibbsState]
  simp only [MState.exp_val, neg_add, neg_smul, neg_neg, HermitianMat.inner_add_right,
    HermitianMat.inner_smul_right, HermitianMat.inner_one, HermitianMat.inner_sub_right,
    HermitianMat.trace_sub, MState.tr]
  ring

/-- Heat delivered to the bath: `Q = Tr(ρ'_B H) − Tr(γ H)`, the bath's mean
energy after the dynamics minus before, with its Hamiltonian `H` held fixed.
Energy conservation is not assumed for `U`; nothing is claimed about work by a
drive. -/
def bathHeat (H : HermitianMat dB ℂ) (U : 𝐔[dS × dB]) (ρ : MState dS) (γ : MState dB) : ℝ :=
  (finalState U ρ γ).traceLeft.exp_val H - γ.exp_val H

/-- **Heat form of the identity.** For a Gibbs bath and every real `β`:
`β·Q = [S(ρ) − S(ρ'_S)] + I(S':B') + ⟪ρ'_B, log ρ'_B − log γ_β⟫`. -/
theorem quantum_reeb_wolf_heat_identity [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ)
    (U : 𝐔[dS × dB]) (ρ : MState dS) :
    β * bathHeat H U ρ (gibbsState β H) =
      (Sᵥₙ ρ - Sᵥₙ (finalState U ρ (gibbsState β H)).traceRight) +
        qMutualInfo (finalState U ρ (gibbsState β H)) +
        ⟪(finalState U ρ (gibbsState β H)).traceLeft.M,
          (finalState U ρ (gibbsState β H)).traceLeft.M.log - (gibbsState β H).M.log⟫ := by
  rw [bathHeat, ← gibbs_log_flux, quantum_reeb_wolf_identity]

/-- **Quantum Landauer heat bound.** For a Gibbs bath, every unitary and every
real `β`: `S(ρ) − S(ρ'_S) ≤ β·Q`. No sign condition on `β` is needed in this
form. -/
theorem quantum_landauer_heat_bound [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ)
    (U : 𝐔[dS × dB]) (ρ : MState dS) :
    Sᵥₙ ρ - Sᵥₙ (finalState U ρ (gibbsState β H)).traceRight ≤
      β * bathHeat H U ρ (gibbsState β H) := by
  rw [bathHeat, ← gibbs_log_flux]
  exact quantum_landauer_bound U ρ _ (gibbsState_ker β H)

/-- At positive temperature (`β = 1/(k_B T) > 0`) the bath takes in at least
`(S(ρ) − S(ρ'_S))/β` of heat, i.e. `Q ≥ k_B T · ΔS`. -/
theorem quantum_landauer_heat_bound_of_pos [Nonempty dB] {β : ℝ} (hβ : 0 < β)
    (H : HermitianMat dB ℂ) (U : 𝐔[dS × dB]) (ρ : MState dS) :
    (Sᵥₙ ρ - Sᵥₙ (finalState U ρ (gibbsState β H)).traceRight) / β ≤
      bathHeat H U ρ (gibbsState β H) := by
  rw [div_le_iff₀ hβ, mul_comm]
  exact quantum_landauer_heat_bound β H U ρ

/-! ## The maximally mixed state -/

section uniformGap

variable {d : Type*} [Fintype d] [DecidableEq d]

theorem uniform_M_eq [Nonempty d] :
    (MState.uniform : MState d).M =
      ((Finset.univ.card (α := d) : ℝ)⁻¹) • (1 : HermitianMat d ℂ) := by
  rw [MState.uniform, MState.coe_ofClassical, ← HermitianMat.diagonal_one,
    ← HermitianMat.diagonal_mul]
  congr 1
  funext x
  simp [ProbDistribution.uniform_def]

omit [DecidableEq d] in
theorem card_univ_pos [Nonempty d] : (0 : ℝ) < (Finset.univ.card (α := d) : ℝ) := by
  exact_mod_cast Finset.Nonempty.card_pos Finset.univ_nonempty

theorem uniform_ker [Nonempty d] : (MState.uniform : MState d).M.ker = ⊥ := by
  have : (MState.uniform : MState d).M.NonSingular := by
    rw [uniform_M_eq]
    exact HermitianMat.nonSingular_smul (isUnit_iff_ne_zero.mpr (inv_ne_zero card_univ_pos.ne'))
  exact HermitianMat.nonSingular_iff_ker_bot.mp this

theorem log_uniform [Nonempty d] :
    (MState.uniform : MState d).M.log = (-Real.log (Finset.univ.card (α := d) : ℝ)) • 1 := by
  rw [uniform_M_eq, HermitianMat.log_smul (inv_ne_zero card_univ_pos.ne'), HermitianMat.log_one,
    add_zero, Real.log_inv]

/-- Relative trace to the maximally mixed state: `⟪γ, log γ − log u⟫ = log d − S(γ)`. -/
theorem relative_trace_uniform [Nonempty d] (γ : MState d) :
    ⟪γ.M, γ.M.log - (MState.uniform : MState d).M.log⟫ =
      Real.log (Finset.univ.card (α := d) : ℝ) - Sᵥₙ γ := by
  rw [log_uniform, HermitianMat.inner_sub_left, HermitianMat.inner_smul_right,
    HermitianMat.inner_one, MState.tr, Sᵥₙ_eq_neg_trace_log, HermitianMat.inner_comm]
  ring

/-- Any state other than the maximally mixed one has entropy strictly below
`log d`. Proof: Klein's equality case against the full-rank uniform state. -/
theorem Sᵥₙ_lt_log_card_of_ne_uniform [Nonempty d] (γ : MState d) (h : γ ≠ MState.uniform) :
    Sᵥₙ γ < Real.log (Finset.univ.card (α := d) : ℝ) := by
  have hk : (MState.uniform : MState d).M.ker ≤ γ.M.ker := by rw [uniform_ker]; exact bot_le
  have h0 := SpectrumBroadcastQuantumCriterion.relative_inner_nonneg γ _ hk
  have hne : ⟪γ.M, γ.M.log - (MState.uniform : MState d).M.log⟫ ≠ 0 := fun hz =>
    h ((SpectrumBroadcastQuantumCriterion.relative_inner_eq_zero_iff γ _ hk).mp hz)
  rw [relative_trace_uniform] at h0 hne
  have := lt_of_le_of_ne h0 (Ne.symm hne)
  linarith

end uniformGap

theorem Sᵥₙ_uniform_qubit : Sᵥₙ (MState.uniform : MState (Fin 2)) = Real.log 2 := by
  rw [MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform, Finset.card_univ, Fintype.card_fin]
  norm_num

/-- **Fair-qubit form.** A maximally mixed qubit, any finite Gibbs bath and any
unitary: `β·Q ≥ log 2 − S(ρ'_S)` for every real `β`. The residual entropy
`S(ρ'_S)` of the bit after the unitary is part of the bound, so this is not the
bare `kT ln 2` line. Against a Gibbs bath (full rank, `gibbsState_ker`) the bit
is never erased exactly: `ρ ⊗ γ` has full rank, so does its unitary conjugate,
and the partial trace of a positive definite matrix is positive definite, so
`S(ρ'_S) > 0` and the right side of the bound is strictly below `log 2`. That
rank argument is not formalized here; the theorem states only the inequality. -/
theorem quantum_landauer_qubit [Nonempty dB] (β : ℝ) (H : HermitianMat dB ℂ)
    (U : 𝐔[Fin 2 × dB]) :
    Real.log 2 - Sᵥₙ (finalState U MState.uniform (gibbsState β H)).traceRight ≤
      β * bathHeat H U MState.uniform (gibbsState β H) := by
  rw [← Sᵥₙ_uniform_qubit]
  exact quantum_landauer_heat_bound β H U _

/-! ## Permutation unitaries -/

/-- The permutation matrix of `σ`, as a unitary. -/
def permUnitary {d : Type*} [Fintype d] [DecidableEq d] (σ : Equiv.Perm d) : 𝐔[d] :=
  ⟨σ.permMatrix ℂ, σ.permMatrix_mem_unitaryGroup⟩

/-- Conjugating by a permutation matrix relabels the basis. -/
theorem U_conj_permUnitary {d : Type*} [Fintype d] [DecidableEq d] (ρ : MState d)
    (σ : Equiv.Perm d) : ρ.U_conj (permUnitary σ) = ρ.relabel σ := by
  apply MState.ext_m
  change σ.permMatrix ℂ * ρ.m * (σ.permMatrix ℂ)ᴴ = ρ.m.submatrix σ σ
  rw [Matrix.conjTranspose_permMatrix]
  simp only [Equiv.Perm.permMatrix, PEquiv.toMatrix_toPEquiv_mul,
    PEquiv.mul_toMatrix_toPEquiv, Matrix.submatrix_submatrix]
  rfl

/-- The SWAP unitary on `d × d`. -/
def swapUnitary (d : Type*) [Fintype d] [DecidableEq d] : 𝐔[d × d] :=
  permUnitary (Equiv.prodComm d d)

theorem finalState_swap {d : Type*} [Fintype d] [DecidableEq d] (ρ γ : MState d) :
    finalState (swapUnitary d) ρ γ = (ρ ⊗ᴹ γ).SWAP := by
  rw [finalState, swapUnitary, U_conj_permUnitary]
  rfl

/-- After the swap the system holds the old bath state. -/
theorem swap_traceRight {d : Type*} [Fintype d] [DecidableEq d] (ρ γ : MState d) :
    (finalState (swapUnitary d) ρ γ).traceRight = γ := by
  rw [finalState_swap, MState.traceRight_SWAP, MState.traceLeft_prod_eq]

/-- After the swap the bath holds the old system state. -/
theorem swap_traceLeft {d : Type*} [Fintype d] [DecidableEq d] (ρ γ : MState d) :
    (finalState (swapUnitary d) ρ γ).traceLeft = ρ := by
  rw [finalState_swap, MState.traceLeft_SWAP, MState.traceRight_prod_eq]

/-! ## A non-degenerate witness: swap with a qubit Gibbs bath -/

/-- The qubit Hamiltonian `diag(0, 1)`. -/
def qubitHamiltonian : HermitianMat (Fin 2) ℂ := HermitianMat.diagonal ℂ ![0, 1]

theorem gibbs_qubit_M (β : ℝ) :
    (gibbsState β qubitHamiltonian).M = HermitianMat.diagonal ℂ
      (fun i => (partitionFunction β qubitHamiltonian)⁻¹ * Real.exp (-β * ![(0 : ℝ), 1] i)) := by
  change ((partitionFunction β qubitHamiltonian)⁻¹ • ((-β) • qubitHamiltonian).exp) = _
  rw [qubitHamiltonian, ← HermitianMat.diagonal_mul, HermitianMat.exp,
    HermitianMat.cfc_diagonal, ← HermitianMat.diagonal_mul]
  rfl

/-- At `β ≠ 0` the qubit Gibbs state is not maximally mixed. -/
theorem gibbs_qubit_ne_uniform {β : ℝ} (hβ : β ≠ 0) :
    gibbsState β qubitHamiltonian ≠ MState.uniform := by
  intro h
  have hM := congrArg MState.M h
  rw [gibbs_qubit_M, MState.uniform, MState.coe_ofClassical] at hM
  have h0 := congrArg (fun A : HermitianMat (Fin 2) ℂ => A.mat 0 0) hM
  have h1 := congrArg (fun A : HermitianMat (Fin 2) ℂ => A.mat 1 1) hM
  simp only [HermitianMat.diagonal_mat, Matrix.diagonal_apply_eq,
    ProbDistribution.uniform_def] at h0 h1
  have hZ := inv_ne_zero (partitionFunction_pos β qubitHamiltonian).ne'
  have he : Real.exp (-β * ![(0 : ℝ), 1] 1) = Real.exp (-β * ![(0 : ℝ), 1] 0) :=
    mul_left_cancel₀ hZ (by exact_mod_cast h1.trans h0.symm)
  simp only [Matrix.cons_val_one, Matrix.cons_val_zero, mul_zero, mul_one, Real.exp_zero,
    Real.exp_eq_one_iff, neg_eq_zero] at he
  exact hβ he

/-- **Witness, strictly positive entropy drop.** Swapping a fair qubit with the
Gibbs state of `diag(0,1)` at any `β ≠ 0` strictly lowers the system entropy,
so the bound's right side is strictly positive in this instance. -/
theorem swap_gibbs_qubit_strict_drop {β : ℝ} (hβ : β ≠ 0) :
    0 < Sᵥₙ (MState.uniform : MState (Fin 2)) -
      Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform
        (gibbsState β qubitHamiltonian)).traceRight := by
  rw [swap_traceRight, Sᵥₙ_uniform_qubit]
  have := Sᵥₙ_lt_log_card_of_ne_uniform _ (gibbs_qubit_ne_uniform hβ)
  simp only [Finset.card_univ, Fintype.card_fin, Nat.cast_ofNat] at this
  linarith

/-- **Witness, positive heat.** At positive temperature that swap must put
strictly positive heat into the bath; this is derived from the bound, not
computed from the matrices. -/
theorem swap_gibbs_qubit_heat_pos {β : ℝ} (hβ : 0 < β) :
    0 < bathHeat qubitHamiltonian (swapUnitary (Fin 2)) MState.uniform
      (gibbsState β qubitHamiltonian) := by
  have h1 := swap_gibbs_qubit_strict_drop hβ.ne'
  have h2 := quantum_landauer_heat_bound β qubitHamiltonian (swapUnitary (Fin 2)) MState.uniform
  exact pos_of_mul_pos_right (lt_of_lt_of_le h1 h2) hβ.le

/-- **The swap does not attain the bound.** In the witness the final state is
a product (`I = 0`) and the bath ends maximally mixed, away from `γ_β`, so the
relative-entropy term is strictly positive and `β·Q` exceeds the entropy drop. -/
theorem swap_gibbs_qubit_bound_strict {β : ℝ} (hβ : β ≠ 0) :
    Sᵥₙ (MState.uniform : MState (Fin 2)) -
        Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform
          (gibbsState β qubitHamiltonian)).traceRight <
      β * bathHeat qubitHamiltonian (swapUnitary (Fin 2)) MState.uniform
        (gibbsState β qubitHamiltonian) := by
  rw [quantum_reeb_wolf_heat_identity]
  set γ := gibbsState β qubitHamiltonian with hγ
  have hL := swap_traceLeft (MState.uniform : MState (Fin 2)) γ
  have hR := swap_traceRight (MState.uniform : MState (Fin 2)) γ
  have hI : qMutualInfo (finalState (swapUnitary (Fin 2)) MState.uniform γ) = 0 := by
    rw [qMutualInfo, hL, hR, Sᵥₙ_finalState]
    ring
  have hk : γ.M.ker ≤ (MState.uniform : MState (Fin 2)).M.ker := by
    rw [hγ, gibbsState_ker]
    exact bot_le
  have hD0 := SpectrumBroadcastQuantumCriterion.relative_inner_nonneg MState.uniform γ hk
  have hDne : ⟪(MState.uniform : MState (Fin 2)).M,
      (MState.uniform : MState (Fin 2)).M.log - γ.M.log⟫ ≠ 0 := fun hz =>
    gibbs_qubit_ne_uniform hβ
      ((SpectrumBroadcastQuantumCriterion.relative_inner_eq_zero_iff _ _ hk).mp hz).symm
  rw [hI, hL]
  have := lt_of_le_of_ne hD0 (Ne.symm hDne)
  linarith

/-! ## Controls -/

/-- A pure bath `|0⟩⟨0|`, written as a classical point mass. -/
def pureBath : MState (Fin 2) := MState.ofClassical (ProbDistribution.constant 0)

/-- With the convention `log 0 = 0`, the matrix log of the pure bath vanishes. -/
theorem log_pureBath : pureBath.M.log = 0 := by
  rw [pureBath, MState.coe_ofClassical, HermitianMat.log, HermitianMat.cfc_diagonal]
  convert HermitianMat.diagonal_zero (𝕜 := ℂ) (n := Fin 2)
  funext i
  fin_cases i <;> simp

theorem Sᵥₙ_pureBath : Sᵥₙ pureBath = 0 := by
  rw [pureBath, Sᵥₙ_ofClassical, Hₛ_constant_eq_zero]

/-- The pure bath is not full rank, so `quantum_landauer_bound` does not apply. -/
theorem pureBath_not_full_rank : pureBath.M.ker ≠ ⊥ := by
  intro h
  have hdet := (HermitianMat.nonSingular_iff_det_ne_zero).mp
    ((HermitianMat.nonSingular_iff_ker_bot).mpr h)
  apply hdet
  rw [pureBath, MState.coe_ofClassical, HermitianMat.diagonal_mat, Matrix.det_diagonal,
    Fin.prod_univ_two]
  simp

/-- The pure bath is no Gibbs state, at any real `β` and any Hamiltonian. -/
theorem pureBath_ne_gibbsState (β : ℝ) (H : HermitianMat (Fin 2) ℂ) :
    pureBath ≠ gibbsState β H := by
  intro h
  exact pureBath_not_full_rank (h ▸ gibbsState_ker β H)

/-- **Control: support is load-bearing.** Swap a fair qubit with a pure bath.
The left side is `0` while the entropy drop is `log 2 > 0`. -/
theorem pure_bath_violates_bound :
    ⟪(finalState (swapUnitary (Fin 2)) MState.uniform pureBath).traceLeft.M - pureBath.M,
        -pureBath.M.log⟫ <
      Sᵥₙ (MState.uniform : MState (Fin 2)) -
        Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform pureBath).traceRight := by
  rw [log_pureBath, neg_zero, HermitianMat.inner_zero_right, swap_traceRight, Sᵥₙ_pureBath,
    Sᵥₙ_uniform_qubit, sub_zero]
  exact Real.log_pos one_lt_two

/-- The bound with its support hypothesis dropped is false. -/
theorem bound_needs_support_hypothesis :
    ¬ ∀ (U : 𝐔[Fin 2 × Fin 2]) (ρ γ : MState (Fin 2)),
      Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight ≤
        ⟪(finalState U ρ γ).traceLeft.M - γ.M, -γ.M.log⟫ := by
  intro h
  exact absurd (h (swapUnitary (Fin 2)) MState.uniform pureBath)
    (not_le.mpr pure_bath_violates_bound)

/-- **Control: the heat form needs a Gibbs bath.** Same swap, bath Hamiltonian
`H = 0`: no heat flows at any `β`, yet the entropy drop is `log 2`. -/
theorem pure_bath_violates_heat_bound (β : ℝ) :
    β * bathHeat 0 (swapUnitary (Fin 2)) MState.uniform pureBath <
      Sᵥₙ (MState.uniform : MState (Fin 2)) -
        Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform pureBath).traceRight := by
  rw [bathHeat, MState.exp_val_zero, MState.exp_val_zero, sub_zero, mul_zero, swap_traceRight,
    Sᵥₙ_pureBath, Sᵥₙ_uniform_qubit, sub_zero]
  exact Real.log_pos one_lt_two

/-- The heat bound with the Gibbs hypothesis dropped (any bath state `γ`) is false. -/
theorem heat_bound_needs_gibbs_bath :
    ¬ ∀ (β : ℝ) (H : HermitianMat (Fin 2) ℂ) (U : 𝐔[Fin 2 × Fin 2]) (ρ γ : MState (Fin 2)),
      Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight ≤ β * bathHeat H U ρ γ := by
  intro h
  exact absurd (h 1 0 (swapUnitary (Fin 2)) MState.uniform pureBath)
    (not_le.mpr (pure_bath_violates_heat_bound 1))

/-- **Each term of the identity at the pure-bath swap.** Left side `0`,
entropy drop `log 2`, mutual information `0`, relative-trace term `−log 2`.
The identity balances (`0 = log 2 + 0 − log 2`); the bound fails because the
last term is negative once `supp ρ'_B ⊄ supp γ`. -/
theorem pure_bath_swap_terms :
    let ρ' := finalState (swapUnitary (Fin 2)) MState.uniform pureBath
    ⟪ρ'.traceLeft.M - pureBath.M, -pureBath.M.log⟫ = 0 ∧
    Sᵥₙ (MState.uniform : MState (Fin 2)) - Sᵥₙ ρ'.traceRight = Real.log 2 ∧
    qMutualInfo ρ' = 0 ∧
    ⟪ρ'.traceLeft.M, ρ'.traceLeft.M.log - pureBath.M.log⟫ = -Real.log 2 := by
  intro ρ'
  have hL : ρ'.traceLeft = MState.uniform := swap_traceLeft _ _
  have hR : ρ'.traceRight = pureBath := swap_traceRight _ _
  have hS : Sᵥₙ ρ' = Sᵥₙ (MState.uniform : MState (Fin 2)) + Sᵥₙ pureBath :=
    Sᵥₙ_finalState _ _ _
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [log_pureBath, neg_zero, HermitianMat.inner_zero_right]
  · rw [hR, Sᵥₙ_pureBath, Sᵥₙ_uniform_qubit, sub_zero]
  · rw [qMutualInfo, hL, hR, hS]
    ring
  · rw [hL, log_pureBath, sub_zero, HermitianMat.inner_comm, ← neg_neg ⟪_, _⟫,
      ← Sᵥₙ_eq_neg_trace_log, Sᵥₙ_uniform_qubit]

theorem uniform_qubit_m :
    (MState.uniform : MState (Fin 2)).m = Matrix.diagonal (fun _ => (1 / 2 : ℂ)) := by
  change Matrix.diagonal (fun x => ((ProbDistribution.uniform x : ℝ) : ℂ)) = _
  congr 1
  funext x
  simp [ProbDistribution.uniform_def]

theorem pureBath_m : pureBath.m = Matrix.diagonal (fun x => if x = 0 then (1 : ℂ) else 0) := by
  change Matrix.diagonal (fun x => ((ProbDistribution.constant (0 : Fin 2) x : ℝ) : ℂ)) = _
  congr 1
  funext x
  fin_cases x <;> simp

/-- CNOT as a permutation of the two-qubit basis: it exchanges `|10⟩` and `|11⟩`
(system qubit first, as control). -/
def cnotPerm : Equiv.Perm (Fin 2 × Fin 2) := Equiv.swap (1, 0) (1, 1)

/-- The CNOT unitary. -/
def cnotUnitary : 𝐔[Fin 2 × Fin 2] := permUnitary cnotPerm

theorem cnot_traceLeft :
    (finalState cnotUnitary MState.uniform pureBath).traceLeft = MState.uniform := by
  rw [finalState, cnotUnitary, U_conj_permUnitary]
  apply MState.ext_m
  ext i j
  change (∑ a, ((MState.uniform ⊗ᴹ pureBath).relabel cnotPerm).m (a, i) (a, j)) =
    (MState.uniform : MState (Fin 2)).m i j
  simp only [MState.relabel_m, Matrix.submatrix_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;>
    simp [cnotPerm, Equiv.swap_apply_def, uniform_qubit_m, pureBath_m]

theorem cnot_traceRight :
    (finalState cnotUnitary MState.uniform pureBath).traceRight = MState.uniform := by
  rw [finalState, cnotUnitary, U_conj_permUnitary]
  apply MState.ext_m
  ext i j
  change (∑ a, ((MState.uniform ⊗ᴹ pureBath).relabel cnotPerm).m (i, a) (j, a)) =
    (MState.uniform : MState (Fin 2)).m i j
  simp only [MState.relabel_m, Matrix.submatrix_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;>
    simp [cnotPerm, Equiv.swap_apply_def, uniform_qubit_m, pureBath_m]

/-- A CNOT copying a fair qubit into a pure bath creates `log 2` of mutual
information. -/
theorem cnot_mutualInfo :
    qMutualInfo (finalState cnotUnitary MState.uniform pureBath) = Real.log 2 := by
  rw [qMutualInfo, cnot_traceLeft, cnot_traceRight, Sᵥₙ_finalState, Sᵥₙ_pureBath,
    Sᵥₙ_uniform_qubit]
  ring

/-- **Control: the mutual-information term cannot be dropped.** The identity
with `I(S':B')` removed fails at the CNOT example: the left side is `0`, the
entropy drop is `0`, and the relative-trace term is `−log 2`. -/
theorem identity_needs_mutualInfo_term :
    ¬ ∀ (U : 𝐔[Fin 2 × Fin 2]) (ρ γ : MState (Fin 2)),
      ⟪(finalState U ρ γ).traceLeft.M - γ.M, -γ.M.log⟫ =
        (Sᵥₙ ρ - Sᵥₙ (finalState U ρ γ).traceRight) +
          ⟪(finalState U ρ γ).traceLeft.M, (finalState U ρ γ).traceLeft.M.log - γ.M.log⟫ := by
  intro h
  have h1 := h cnotUnitary MState.uniform pureBath
  rw [cnot_traceLeft, cnot_traceRight, log_pureBath, neg_zero, HermitianMat.inner_zero_right,
    sub_zero, sub_self, zero_add, HermitianMat.inner_comm, ← neg_neg ⟪_, _⟫,
    ← Sᵥₙ_eq_neg_trace_log, Sᵥₙ_uniform_qubit] at h1
  have := Real.log_pos one_lt_two
  linarith

/-- **Control: the inequality does not flip.** At the swap witness the reversed
heat bound `β·Q ≤ ΔS` is false for every `β ≠ 0`. -/
theorem heat_bound_flip_fails {β : ℝ} (hβ : β ≠ 0) :
    ¬ (β * bathHeat qubitHamiltonian (swapUnitary (Fin 2)) MState.uniform
          (gibbsState β qubitHamiltonian) ≤
        Sᵥₙ (MState.uniform : MState (Fin 2)) -
          Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform
            (gibbsState β qubitHamiltonian)).traceRight) :=
  not_le.mpr (swap_gibbs_qubit_bound_strict hβ)

/-! ## Instances -/

-- Unitary invariance on a concrete state and a concrete unitary.
example : Sᵥₙ ((MState.uniform : MState (Fin 2)).U_conj (permUnitary (Equiv.swap 0 1))) =
    Real.log 2 := by
  rw [Sᵥₙ_U_conj, Sᵥₙ_uniform_qubit]

-- The full-rank bound applied to a Gibbs bath and the CNOT.
example (β : ℝ) :
    Sᵥₙ (MState.uniform : MState (Fin 2)) -
        Sᵥₙ (finalState cnotUnitary MState.uniform (gibbsState β qubitHamiltonian)).traceRight ≤
      ⟪(finalState cnotUnitary MState.uniform (gibbsState β qubitHamiltonian)).traceLeft.M -
          (gibbsState β qubitHamiltonian).M,
        -(gibbsState β qubitHamiltonian).M.log⟫ :=
  quantum_landauer_bound _ _ _ (gibbsState_ker β qubitHamiltonian)

-- The `β·Q` form needs no sign hypothesis: it holds at `β = −1`.
example : Real.log 2 -
      Sᵥₙ (finalState (swapUnitary (Fin 2)) MState.uniform
        (gibbsState (-1) qubitHamiltonian)).traceRight ≤
    (-1) * bathHeat qubitHamiltonian (swapUnitary (Fin 2)) MState.uniform
      (gibbsState (-1) qubitHamiltonian) :=
  quantum_landauer_qubit (-1) qubitHamiltonian (swapUnitary (Fin 2))

-- At `β = 1` the swap pays strictly positive heat.
example : 0 < bathHeat qubitHamiltonian (swapUnitary (Fin 2)) MState.uniform
    (gibbsState 1 qubitHamiltonian) :=
  swap_gibbs_qubit_heat_pos one_pos

-- Positive-temperature heat form at `β = 2`, CNOT dynamics.
example : (Real.log 2 -
      Sᵥₙ (finalState cnotUnitary MState.uniform (gibbsState 2 qubitHamiltonian)).traceRight) / 2 ≤
    bathHeat qubitHamiltonian cnotUnitary MState.uniform (gibbsState 2 qubitHamiltonian) := by
  rw [← Sᵥₙ_uniform_qubit]
  exact quantum_landauer_heat_bound_of_pos two_pos qubitHamiltonian cnotUnitary _

#check @Sᵥₙ_U_conj
#check @quantum_reeb_wolf_identity
#check @quantum_landauer_bound
#check @quantum_landauer_heat_bound
#check @quantum_landauer_qubit
#check @pure_bath_violates_bound
#check @identity_needs_mutualInfo_term

assert_pure_kernel Sᵥₙ_U_conj
assert_pure_kernel finalState
assert_pure_kernel Sᵥₙ_finalState
assert_pure_kernel quantum_reeb_wolf_identity
assert_pure_kernel quantum_landauer_bound_of_support
assert_pure_kernel quantum_landauer_bound
assert_pure_kernel quantum_reeb_wolf_identity_umegaki
assert_pure_kernel partitionFunction
assert_pure_kernel partitionFunction_pos
assert_pure_kernel gibbsState
assert_pure_kernel log_exp_eq_self
assert_pure_kernel log_gibbsState
assert_pure_kernel gibbsState_ker
assert_pure_kernel gibbs_log_flux
assert_pure_kernel bathHeat
assert_pure_kernel quantum_reeb_wolf_heat_identity
assert_pure_kernel quantum_landauer_heat_bound
assert_pure_kernel quantum_landauer_heat_bound_of_pos
assert_pure_kernel uniform_M_eq
assert_pure_kernel card_univ_pos
assert_pure_kernel uniform_ker
assert_pure_kernel log_uniform
assert_pure_kernel relative_trace_uniform
assert_pure_kernel Sᵥₙ_lt_log_card_of_ne_uniform
assert_pure_kernel Sᵥₙ_uniform_qubit
assert_pure_kernel quantum_landauer_qubit
assert_pure_kernel permUnitary
assert_pure_kernel U_conj_permUnitary
assert_pure_kernel swapUnitary
assert_pure_kernel finalState_swap
assert_pure_kernel swap_traceRight
assert_pure_kernel swap_traceLeft
assert_pure_kernel qubitHamiltonian
assert_pure_kernel gibbs_qubit_M
assert_pure_kernel gibbs_qubit_ne_uniform
assert_pure_kernel swap_gibbs_qubit_strict_drop
assert_pure_kernel swap_gibbs_qubit_heat_pos
assert_pure_kernel swap_gibbs_qubit_bound_strict
assert_pure_kernel pureBath
assert_pure_kernel log_pureBath
assert_pure_kernel Sᵥₙ_pureBath
assert_pure_kernel pureBath_not_full_rank
assert_pure_kernel pureBath_ne_gibbsState
assert_pure_kernel pure_bath_violates_bound
assert_pure_kernel bound_needs_support_hypothesis
assert_pure_kernel pure_bath_violates_heat_bound
assert_pure_kernel heat_bound_needs_gibbs_bath
assert_pure_kernel pure_bath_swap_terms
assert_pure_kernel uniform_qubit_m
assert_pure_kernel pureBath_m
assert_pure_kernel cnotPerm
assert_pure_kernel cnotUnitary
assert_pure_kernel cnot_traceLeft
assert_pure_kernel cnot_traceRight
assert_pure_kernel cnot_mutualInfo
assert_pure_kernel identity_needs_mutualInfo_term
assert_pure_kernel heat_bound_flip_fails

end PhysProof.QuantumLandauerErasure
