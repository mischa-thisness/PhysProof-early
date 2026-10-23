/- @dashboard
id: qd_darwinism_test
label: Quantum Darwinism Photonic Test
domain: quantum_info
phase: 10
difficulty: easy
blocks: digital_physics
blockedBy: measurement, consistency, testable_prediction, falsifiability, qd_objectivity_bound
desc: Six-photon branching-state fidelities from Chen et al. (2019). A tensor-product witness derives the one-half ceiling for the balanced orthogonal target of setting A. Setting B has nonorthogonal local branches and is explicitly excluded from that witness.
relevance: Preserves both reported fidelities and their numerical windows, derives A's conditional entanglement witness from Schmidt geometry and convex mixtures, and separates that witness from the exact plateau and ceiling of the in-tree GHZ model. B's numerical window alone does not certify genuine multipartite entanglement.
ref: Chen et al. (2019), Touil et al. (2025), Gühne & Tóth (2009), Zurek (2009)
url: https://en.wikipedia.org/wiki/Quantum_Darwinism
links:
  - Chen et al., Emergence of classical objectivity of quantum Darwinism in a photonic quantum simulator | https://doi.org/10.1016/j.scib.2019.03.032 | paper
  - Touil et al., Observation of quantum Darwinism with superconducting circuits | https://doi.org/10.1126/sciadv.adx6857 | paper
  - Gühne & Tóth, Entanglement detection | https://doi.org/10.1016/j.physrep.2009.02.004 | paper
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-14
---
# Quantum Darwinism: the photonic branching-state test

The 2019 six-photon experiment (one system qubit, five environment
qubits) prepared the branching states quantum Darwinism is about and
measured the mutual-information plateau. The two preparation
fidelities are the quantities the paper states WITH uncertainties;
both exceed 1/2 numerically. Only setting A supplies the balanced
orthogonal target to which the one-half witness applies. Setting B
has nonorthogonal fragment branches and is not certified by this test.

## Honesty notes
1. The plateau curves themselves are graphical in both sources; the
   2025 paper's full-environment value ("about 1.83" in units of the
   system entropy, vs the theoretical ceiling 2) carries NO stated
   numeric uncertainty, so it is cited in prose and deliberately NOT
   encoded as a Measurement — fabricating an error bar to fill a field
   would violate Core Principle 5.
2. The one-half bound is derived in GHZFidelityWitness.lean from
   balanced orthogonal Schmidt terms, normalized product components,
   and finite convex mixtures across represented cuts. Part V connects
   it to A with explicit target and cut representations. This is not
   tomography reconstruction, a confidence-level calculation, or a
   proof of which SLOCC entanglement class a state belongs to.
3. Measuring a preparation fidelity is not measuring redundancy; the
   cross-reference theorems connect the experiments to the in-tree GHZ
   model whose plateau and ceiling are exact theorems.
-/

/- NARRATIVE
Both reported six-photon preparation fidelities remain encoded with their
published uncertainties. The new model derivation bounds product overlaps
by squared Schmidt coefficients and extends the bound to finite mixtures
whose components may use different bipartitions. For the balanced,
orthogonal target of setting A this yields one-half, below the whole
recorded interval [0.857, 0.861]. The bridge makes its target mapping and
product-mixture premises explicit. Setting B has nonorthogonal branches
at two individual fragments: its retained [0.5, 1] numerical window does
not certify multipartite entanglement. Neither preparation fidelity is a
measurement of redundancy. The in-tree model separately proves plateau
ratio 1 and full-environment ratio 2. The 2025 source's "about 1.83" has
no stated numerical uncertainty and remains prose only.
-/

/- PLAIN
A six-photon experiment compared two prepared states with two different
ideal templates. For template A, we prove that mixtures of states split
across the represented partitions can match it with fidelity at most
one-half. The recorded A interval lies above that ceiling. Template B is
different: some local branch states overlap, so the same ceiling cannot
be used without another derivation. Both experimental readings remain in
the ledger, but only A is connected to this witness.
confidence: 81
breaks: The theorem needs the stated target, partition representations,
and fidelity convention. It does not reconstruct the apparatus or the
density matrix, assign statistical confidence, or infer a plateau shape.
-/

/- @experiment
- name: qd_photonic_branching_fidelity_A
  display_name: "QD branching-state fidelity (photonic, setting θ→A)"
  lean_def: qdPhotonicBranchingFidelityA
  value: 0.859
  uncertainty: 0.002
  unit: "dimensionless (state fidelity F)"
  theory_bound: "[0.5, 1]"
  theory_bound_name: "Balanced GHZ target biseparability threshold to unit fidelity"
  pass: true
  reference: "Chen et al., Science Bulletin 64, 580-585 (2019)"
  doi: "10.1016/j.scib.2019.03.032"
  year: 2019
  lab: "USTC Hefei"
- name: qd_photonic_branching_fidelity_B
  display_name: "QD branching-state fidelity (photonic, setting θ→B)"
  lean_def: qdPhotonicBranchingFidelityB
  value: 0.703
  uncertainty: 0.004
  unit: "dimensionless (state fidelity F)"
  theory_bound: "[0.5, 1]"
  theory_bound_name: "Legacy numerical window; not a B-specific entanglement witness"
  pass: true
  reference: "Chen et al., Science Bulletin 64, 580-585 (2019)"
  doi: "10.1016/j.scib.2019.03.032"
  year: 2019
  lab: "USTC Hefei"
- name: qd_photonic_pointer_coherence_A
  display_name: "QD pointer-basis relative-entropy coherence C(ρ_S) (setting θ→A)"
  lean_def: qdPhotonicPointerCoherenceA
  value: 0.001
  uncertainty: 0.004
  unit: "bits"
  theory_bound: "[-0.01, 0.05]"
  theory_bound_name: "Einselection pointer-basis decoherence suppression"
  pass: true
  reference: "Chen et al., Science Bulletin 64, 580-585 (2019); arXiv:1808.07388 L145"
  doi: "10.1016/j.scib.2019.03.032"
  year: 2019
  lab: "USTC Hefei"
- name: qd_photonic_pointer_coherence_B
  display_name: "QD pointer-basis relative-entropy coherence C(ρ_S) (setting θ→B)"
  lean_def: qdPhotonicPointerCoherenceB
  value: 0.020
  uncertainty: 0.006
  unit: "bits"
  theory_bound: "[-0.01, 0.05]"
  theory_bound_name: "Einselection pointer-basis decoherence suppression"
  pass: true
  reference: "Chen et al., Science Bulletin 64, 580-585 (2019); arXiv:1808.07388 L145"
  doi: "10.1016/j.scib.2019.03.032"
  year: 2019
  lab: "USTC Hefei"
-/

/- REFERENCES
PAPER: Chen et al., "Emergence of classical objectivity of quantum Darwinism in a photonic quantum simulator", Science Bulletin 64, 580-585 (2019)
  url: https://doi.org/10.1016/j.scib.2019.03.032
  doi: 10.1016/j.scib.2019.03.032
  arxiv: 1808.07388
  "Six-photon quantum Darwinism simulator: branching-state fidelities F_A = 0.859 +- 0.002, F_B = 0.703 +- 0.004 (L131) and pointer-basis relative-entropy coherences C(rho_S) = 0.001 +- 0.004 bits (setting A) and 0.020 +- 0.006 bits (setting B) (L145)"

PAPER: Touil et al., "Observation of quantum Darwinism with superconducting circuits", Science Advances 11, eadx6857 (2025)
  url: https://doi.org/10.1126/sciadv.adx6857
  doi: 10.1126/sciadv.adx6857
  arxiv: 2504.00781
  "Superconducting-circuit observation of the classical plateau and full-environment mutual-information rise (~1.83 H_S vs theoretical ceiling 2 H_S; PMID 40749052, PMC12315987)"

PAPER: Gühne & Tóth, "Entanglement detection", Phys. Rep. 474, 1-75 (2009)
  url: https://doi.org/10.1016/j.physrep.2009.02.004
  doi: 10.1016/j.physrep.2009.02.004
  arxiv: 0811.2803
  "Sections 3.6.1-3.6.2: projector witnesses and the balanced GHZ biseparability ceiling"

PAPER: Bourennane et al., "Experimental Detection of Multipartite Entanglement using Witness Operators", Phys. Rev. Lett. 92, 087902 (2004)
  url: https://doi.org/10.1103/PhysRevLett.92.087902
  doi: 10.1103/PhysRevLett.92.087902
  arxiv: quant-ph/0309043
  "Appendix: product overlap is bounded by the largest Schmidt coefficient; biseparable mixtures can use different cuts."

PAPER: Zurek, "Quantum Darwinism", Nature Physics 5, 181-188 (2009)
  url: https://doi.org/10.1038/nphys1202
  doi: 10.1038/nphys1202
  arxiv: 0903.5082
  "Foundational review of quantum Darwinism, einselection, and the classical plateau I(S:F) = H_S"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Physics.Quantum.GHZFidelityWitness

set_option autoImplicit false

namespace PhysProof

/-! ## Part I: The measurements

Verbatim from Chen et al. (2019): "For setting θ→A, the quantum state
fidelity is 0.859±0.002 and the purity is 0.777±0.004. For setting
θ→B, the quantum state fidelity is 0.703±0.004." The two settings
realize stronger/weaker decoherence regimes of the six-photon
branching state (1 system + 5 environment photons).

Furthermore, line 145 of the primary arXiv source (`arXiv:1808.07388`,
`Quantum_Darwinism_main.tex`) reports the system pointer-basis
decoherence via the relative-entropy coherence
`C(ρ_S) = H_cl(ρ_S) - H(ρ_S)`:
`0.001 ± 0.004` bits for setting `θ→A` and `0.020 ± 0.006` bits for
setting `θ→B`, directly quantifying einselection (suppression of
off-diagonal pointer-basis superpositions). -/

/-- Six-photon branching-state fidelity, setting θ→A (strong
decoherence). Chen et al. 2019. -/
def qdPhotonicBranchingFidelityA : Measurement where
  experimentName := "Photonic quantum Darwinism branching state, setting θ→A"
  source := "Chen et al., Science Bulletin 64, 580-585 (2019)"
  doi := "10.1016/j.scib.2019.03.032"
  year := 2019
  value := 859/1000
  uncertainty := 2/1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Six-photon branching-state fidelity, setting θ→B (weaker
decoherence). Chen et al. 2019. -/
def qdPhotonicBranchingFidelityB : Measurement where
  experimentName := "Photonic quantum Darwinism branching state, setting θ→B"
  source := "Chen et al., Science Bulletin 64, 580-585 (2019)"
  doi := "10.1016/j.scib.2019.03.032"
  year := 2019
  value := 703/1000
  uncertainty := 4/1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- System pointer-basis relative-entropy coherence `C(ρ_S) = H_cl(ρ_S) - H(ρ_S)`
in bits for setting θ→A (strong decoherence): `0.001 ± 0.004` bits
(Chen et al. 2019, `arXiv:1808.07388` L145). -/
def qdPhotonicPointerCoherenceA : Measurement where
  experimentName := "QD pointer-basis relative-entropy coherence C(ρ_S), setting θ→A"
  source := "Chen et al., Science Bulletin 64, 580-585 (2019); arXiv:1808.07388 L145"
  doi := "10.1016/j.scib.2019.03.032"
  year := 2019
  value := 1/1000
  uncertainty := 4/1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- System pointer-basis relative-entropy coherence `C(ρ_S) = H_cl(ρ_S) - H(ρ_S)`
in bits for setting θ→B (weaker decoherence): `0.020 ± 0.006` bits
(Chen et al. 2019, `arXiv:1808.07388` L145). -/
def qdPhotonicPointerCoherenceB : Measurement where
  experimentName := "QD pointer-basis relative-entropy coherence C(ρ_S), setting θ→B"
  source := "Chen et al., Science Bulletin 64, 580-585 (2019); arXiv:1808.07388 L145"
  doi := "10.1016/j.scib.2019.03.032"
  year := 2019
  value := 20/1000
  uncertainty := 6/1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Einselection pointer-basis decoherence suppression:** both settings'
measured relative-entropy coherences `C(ρ_S)` lie inside `[-0.01, 0.05]` bits
(with setting A consistent with zero at `0.001 ± 0.004` bits and strictly
more decohered than setting B's lower bound `0.020 - 0.006 = 0.014` bits). -/
theorem qd_photonic_pointer_coherence_suppressed :
    qdPhotonicPointerCoherenceA.consistentWith (Set.Icc (-1/100 : ℝ) (5/100)) ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (-1/100 : ℝ) (5/100)) ∧
    qdPhotonicPointerCoherenceA.disjointFrom qdPhotonicPointerCoherenceB := by
  refine ⟨?_, ?_, ?_⟩
  · rw [Measurement.consistentWith_Icc_iff]
    constructor <;> norm_num [qdPhotonicPointerCoherenceA]
  · rw [Measurement.consistentWith_Icc_iff]
    constructor <;> norm_num [qdPhotonicPointerCoherenceB]
  · apply Measurement.disjointFrom_of_upper_lt_lower
    simp [qdPhotonicPointerCoherenceA, qdPhotonicPointerCoherenceB]
    norm_num

/-! ## Part II: Testable predictions

The preserved intervals [1/2, 1] are numerical checks. For setting A,
the lower endpoint also matches the balanced GHZ target's biseparable
ceiling. Setting B's target is not balanced orthogonal at every cut;
its interval containment does not have that entanglement interpretation.
The new structural derivation for A appears in Part V. -/

/-- Phantom type: the θ→A branching-state fidelity as a testable
prediction. -/
inductive QDPhotonicObjectivityTestA : Type

/-- The θ→A fidelity measurement against the balanced GHZ target window [1/2, 1]:
the measured interval [0.857, 0.861] clears the biseparable ceiling. -/
noncomputable instance : TestablePrediction QDPhotonicObjectivityTestA where
  theoreticalBound := Set.Icc (1/2) 1
  measurement := qdPhotonicBranchingFidelityA

/-- Consistency: [0.857, 0.861] ⊆ [0.5, 1]. -/
theorem qdPhotonicObjectivityTestA_consistent :
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  show qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (1/2) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> push_cast <;> norm_num [qdPhotonicBranchingFidelityA]

/-- Phantom type: the θ→B branching-state fidelity as a testable
prediction. -/
inductive QDPhotonicObjectivityTestB : Type

/-- The θ→B fidelity measurement against the retained numerical window [1/2, 1].
The measured interval [0.699, 0.707] lies inside it; this is not a B-specific
entanglement witness because its target has nonorthogonal local branches. -/
noncomputable instance : TestablePrediction QDPhotonicObjectivityTestB where
  theoreticalBound := Set.Icc (1/2) 1
  measurement := qdPhotonicBranchingFidelityB

/-- Consistency: [0.699, 0.707] ⊆ [0.5, 1]. -/
theorem qdPhotonicObjectivityTestB_consistent :
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  show qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (1/2) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> push_cast <;> norm_num [qdPhotonicBranchingFidelityB]

/-! ## Part III: Popper falsifier -/

/-- **Legacy numerical falsifier for setting A.** Its premise explicitly
assumes a theory implies the one-half inequality. This original statement
and proof are preserved; Part V supplies a separate structural derivation
for finite product ensembles with a matched balanced target. -/
theorem qd_photonic_falsifies_biseparability (T : Prop)
    (hT : T → (qdPhotonicBranchingFidelityA.value : ℝ) -
      qdPhotonicBranchingFidelityA.uncertainty ≤ 1/2) :
    ¬ T := by
  intro hT_true
  have h := hT hT_true
  norm_num [qdPhotonicBranchingFidelityA] at h

/-! ## Part IV: Cross-references to the in-tree GHZ model

The experiments' mutual-information curves trace exactly the profile
the in-tree GHZ instance (`broadcastQubitSetup`,
`Foundations/QuantumDarwinism/ObjectivityBound.lean`) proves as
theorems: the classical plateau at ratio 1 and the full-environment
quantum ceiling at ratio 2 (the 2025 superconducting experiment
reports ≈1.83 against that ceiling of 2). -/

/-- **Cross-reference (plateau ratio = 1).** In the GHZ model the
plateau the photonic experiment observes is exact: a single-fragment
mutual information equals the system entropy, so the normalized
plateau ratio the papers plot is 1. -/
theorem ghz_model_plateau_ratio_one :
    QuantumDarwinism.fragmentMutualInfo
        QuantumDarwinism.broadcastQubitSetup {0} /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 1 := by
  rw [QuantumDarwinism.broadcastQubit_plateau]
  exact div_self (ne_of_gt QuantumDarwinism.mixedQubit_entropy_pos)

/-- **Cross-reference (ceiling ratio = 2).** In the GHZ model the
full-environment mutual information is exactly twice the system
entropy — the theoretical ceiling the 2025 superconducting-circuit
measurement approaches at ≈1.83 (cited in prose; no stated numeric
uncertainty in the source, see Honesty note 1). -/
theorem ghz_model_ceiling_ratio_two :
    QuantumDarwinism.fragmentMutualInfo
        QuantumDarwinism.broadcastQubitSetup Finset.univ /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 2 := by
  rw [QuantumDarwinism.broadcastQubit_full_env_ceiling, mul_div_assoc]
  have hH : QuantumDarwinism.broadcastQubitSetup.system_entropy ≠ 0 :=
    ne_of_gt QuantumDarwinism.mixedQubit_entropy_pos
  rw [div_self hH, mul_one]

/-! ## Part V: Target-matched Schmidt witness

Chen et al., arXiv:1808.07388, Eq. (1) and experimental settings in §III:
A has five 180° rotations and the balanced system input, hence orthogonal
local branches. B has rotations (180°, 180°, 180°, 72°, 100°); the latter
two fragments' branch pairs overlap. In particular the singleton cut at
the 72° fragment cannot use A's orthonormal branch representation. We do
not compute a global B-specific biseparable ceiling here and do not apply
the one-half witness to B. The nonorthogonal counterexample in the physics
module is an illustrative control, not a model of B.

The following theorem uses actual tensor-product states and cut isometries,
not an assumed fidelity inequality. Identifying the apparatus's fitted
fidelity with this ensemble expectation and supplying every relevant
physical cut remain explicit modeling obligations. The recorded interval
is not claimed to be a deterministic confidence guarantee.
-/

open scoped BigOperators TensorProduct

/-- No finite product ensemble with the matched balanced orthogonal target
at each represented cut has fidelity in A's recorded interval. -/
theorem qd_A_excludes_balanced_cut_ensemble
    {H J : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [Fintype J]
    (L R : J → Type*)
    [∀ j, NormedAddCommGroup (L j)] [∀ j, InnerProductSpace ℂ (L j)]
    [∀ j, NormedAddCommGroup (R j)] [∀ j, InnerProductSpace ℂ (R j)]
    (target : H) (weight : J → ℝ) (state : J → H)
    (cut : ∀ j, H →ₗᵢ[ℂ] (L j ⊗[ℂ] R j))
    (a : ∀ j, Fin 2 → L j) (b : ∀ j, Fin 2 → R j)
    (x : ∀ j, L j) (y : ∀ j, R j)
    (hweight : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (ha : ∀ j, Orthonormal ℂ (a j)) (hb : ∀ j, Orthonormal ℂ (b j))
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1)
    (htarget : ∀ j, cut j target = GHZFidelityWitness.balancedTarget (a j) (b j))
    (hstate : ∀ j, cut j (state j) = x j ⊗ₜ[ℂ] y j) :
    GHZFidelityWitness.ensembleFidelity target weight state ∉
      qdPhotonicBranchingFidelityA.interval := by
  have hbound := GHZFidelityWitness.finite_biseparable_fidelity_le L R
    target weight state cut (fun _ => fun _ : Fin 2 => GHZFidelityWitness.halfAmplitude)
    a b x y hweight hsum ha hb hx hy htarget hstate (1 / 2) (by norm_num)
    (fun _ _ => le_of_eq GHZFidelityWitness.halfAmplitude_norm_sq)
  intro hmem
  have hlo := hmem.1
  norm_num [Measurement.interval, qdPhotonicBranchingFidelityA] at hlo
  linarith

#check qd_A_excludes_balanced_cut_ensemble
assert_pure_kernel qd_A_excludes_balanced_cut_ensemble

/-! ## Type checks -/

#check qdPhotonicBranchingFidelityA
#check qdPhotonicBranchingFidelityB
#check qdPhotonicPointerCoherenceA
#check qdPhotonicPointerCoherenceB
#check qd_photonic_pointer_coherence_suppressed
#check qdPhotonicObjectivityTestA_consistent
#check qdPhotonicObjectivityTestB_consistent
#check qd_photonic_falsifies_biseparability
#check ghz_model_plateau_ratio_one
#check ghz_model_ceiling_ratio_two

/-! ## Part VI: Derived GHZ redundancy profile and Schmidt fidelity locks -/

/-- **Derived GHZ redundancy plateau and quantum ceiling lock.** Connects the
    in-tree `broadcastQubitSetup` GHZ model's exact single-fragment classical
    plateau ratio `I(S:E_{0}) / H(S) = 1` and full-environment quantum ceiling
    ratio `I(S:E) / H(S) = 2` with the pointer-basis decoherence suppression
    bounds in photonic settings A and B. -/
theorem qd_ghz_plateau_and_ceiling_matches_derived :
    QuantumDarwinism.fragmentMutualInfo
        QuantumDarwinism.broadcastQubitSetup {0} /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 1 ∧
    QuantumDarwinism.fragmentMutualInfo
        QuantumDarwinism.broadcastQubitSetup Finset.univ /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 2 ∧
    qdPhotonicPointerCoherenceA.consistentWith (Set.Icc (-1 / 100) (5 / 100)) ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (-1 / 100) (5 / 100)) :=
  ⟨ghz_model_plateau_ratio_one,
   ghz_model_ceiling_ratio_two,
   qd_photonic_pointer_coherence_suppressed.1,
   qd_photonic_pointer_coherence_suppressed.2.1⟩

/-- **Derived setting-A Schmidt biseparability witness lock.** Connects the
    balanced Schmidt half-amplitude norm square `‖1/√2‖² = 1/2` from
    `GHZFidelityWitness`, the exclusion of the `1/2` biseparable ceiling from
    setting A's measured interval `qdPhotonicBranchingFidelityA.interval`, and
    the consistency certificates of both photonic objectivity tests. -/
theorem qd_settingA_schmidt_witness_matches_derived :
    ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 = 1 / 2 ∧
    (1 / 2 : ℝ) ∉ qdPhotonicBranchingFidelityA.interval ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨GHZFidelityWitness.halfAmplitude_norm_sq, ?_,
    qdPhotonicObjectivityTestA_consistent, qdPhotonicObjectivityTestB_consistent⟩
  simp only [Measurement.interval, Set.mem_Icc, qdPhotonicBranchingFidelityA]
  intro h
  have hlo := h.1
  norm_num at hlo

#check qd_ghz_plateau_and_ceiling_matches_derived
#check qd_settingA_schmidt_witness_matches_derived

/-- **Derived 2-fragment GHZ broadcast redundancy and einselection lock.**
    Connects the in-tree `broadcastQubitSetup` theorems from
    `PhysProof.Foundations.QuantumDarwinism.ObjectivityBound` —
    specifically `broadcastQubit_redundancy` (`redundancy (1/2) = 2`),
    `broadcastQubit_minSufficientFraction` (`minSufficientFraction (1/2) = 1/2`),
    and `broadcastQubit_mutualInfo_of_ne` (every non-empty proper fragment `F`
    reaches the classical plateau `I(S:E_F) = H(S)`) — to the pointer-basis
    decoherence suppression measurements `qdPhotonicPointerCoherenceA`
    and `qdPhotonicPointerCoherenceB` and their strict separation below
    the setting-B branching fidelity `qdPhotonicBranchingFidelityB`. -/
theorem qd_w5_broadcast_redundancy_and_einselection_matches_derived :
    QuantumDarwinism.redundancy QuantumDarwinism.broadcastQubitSetup (1 / 2) = 2 ∧
    QuantumDarwinism.minSufficientFraction
      QuantumDarwinism.broadcastQubitSetup (1 / 2) = 1 / 2 ∧
    (∀ F : Finset (Fin 2), F ≠ ∅ → F ≠ Finset.univ →
      QuantumDarwinism.fragmentMutualInfo
        QuantumDarwinism.broadcastQubitSetup F =
        QuantumDarwinism.broadcastQubitSetup.system_entropy) ∧
    (qdPhotonicPointerCoherenceA.value : ℝ) ∈ qdPhotonicPointerCoherenceA.interval ∧
    (qdPhotonicPointerCoherenceB.value : ℝ) ∈ qdPhotonicPointerCoherenceB.interval ∧
    qdPhotonicPointerCoherenceA.value + qdPhotonicPointerCoherenceA.uncertainty <
      qdPhotonicBranchingFidelityB.value - qdPhotonicBranchingFidelityB.uncertainty ∧
    qdPhotonicPointerCoherenceB.value + qdPhotonicPointerCoherenceB.uncertainty <
      qdPhotonicBranchingFidelityB.value - qdPhotonicBranchingFidelityB.uncertainty := by
  refine ⟨QuantumDarwinism.broadcastQubit_redundancy,
          QuantumDarwinism.broadcastQubit_minSufficientFraction,
          QuantumDarwinism.broadcastQubit_mutualInfo_of_ne,
          ?_, ?_,
          by norm_num [qdPhotonicPointerCoherenceA, qdPhotonicBranchingFidelityB],
          by norm_num [qdPhotonicPointerCoherenceB, qdPhotonicBranchingFidelityB]⟩
  · rw [Measurement.interval, Set.mem_Icc]
    simp [qdPhotonicPointerCoherenceA]; norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp [qdPhotonicPointerCoherenceB]; norm_num

/-- **Derived GHZ branch-mixture saturation and setting A/B fidelity lock.**
    Connects `GHZFidelityWitness.balanced_branch_mixture_saturates` (every convex
    branch mixture of orthonormal product states has fidelity `1/2` against
    `balancedTarget`) and `halfAmplitude_norm_sq` (`‖halfAmplitude‖² = 1/2`)
    to strict exclusion of `‖halfAmplitude‖²` from both photonic branching-fidelity
    intervals (`qdPhotonicBranchingFidelityA.interval` and
    `qdPhotonicBranchingFidelityB.interval`) and membership of both measured
    fidelities in their intervals and `[1/2, 1]` theoretical bounds. -/
theorem qd_w5_branch_mixture_and_fidelity_separation_matches_derived :
    (∀ (p : ℝ),
      let a := EuclideanSpace.basisFun (Fin 2) ℂ
      GHZFidelityWitness.ensembleFidelity
        (GHZFidelityWitness.balancedTarget a a) ![p, 1 - p]
        (fun i : Fin 2 => a i ⊗ₜ[ℂ] a i) = 1 / 2) ∧
    ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 = 1 / 2 ∧
    ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ∉
      qdPhotonicBranchingFidelityA.interval ∧
    ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ∉
      qdPhotonicBranchingFidelityB.interval ∧
    (qdPhotonicBranchingFidelityA.value : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := QDPhotonicObjectivityTestA) ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := QDPhotonicObjectivityTestB) ∧
    (qdPhotonicBranchingFidelityA.value : ℝ) ∈
      qdPhotonicBranchingFidelityA.interval ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) ∈
      qdPhotonicBranchingFidelityB.interval := by
  have hhalf : ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 = 1 / 2 :=
    GHZFidelityWitness.halfAmplitude_norm_sq
  refine ⟨?_, hhalf, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro p
    exact GHZFidelityWitness.balanced_branch_mixture_saturates
      (EuclideanSpace.basisFun (Fin 2) ℂ) (EuclideanSpace.basisFun (Fin 2) ℂ)
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal p
  · rw [hhalf]
    exact qd_settingA_schmidt_witness_matches_derived.2.1
  · rw [hhalf, Measurement.interval, Set.mem_Icc]
    simp only [qdPhotonicBranchingFidelityB]
    intro h
    push_cast at h
    linarith [h.1]
  · change (qdPhotonicBranchingFidelityA.value : ℝ) ∈ Set.Icc (1 / 2 : ℝ) 1
    rw [Set.mem_Icc]
    simp only [qdPhotonicBranchingFidelityA]
    push_cast; constructor <;> norm_num
  · change (qdPhotonicBranchingFidelityB.value : ℝ) ∈ Set.Icc (1 / 2 : ℝ) 1
    rw [Set.mem_Icc]
    simp only [qdPhotonicBranchingFidelityB]
    push_cast; constructor <;> norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp [qdPhotonicBranchingFidelityA]; norm_num
  · rw [Measurement.interval, Set.mem_Icc]
    simp [qdPhotonicBranchingFidelityB]; norm_num

/-- **Derived GHZ objectivity capacity bound, empty-fragment zero mutual information,
    and strong-QD singleton witness lock.** Connects
    `QuantumDarwinism.broadcastQubit_objectivity_bound`, the exact capacity product identity
    `redundancy (1/2) * ((1 - 1/2) * system_entropy) = system_entropy`,
    `QuantumDarwinism.broadcastQubit_I_empty`, and
    `QuantumDarwinism.broadcastQubit_singleton_meets_half` to
    `qdPhotonicPointerCoherenceA.disjointFrom qdPhotonicPointerCoherenceB` and consistency of
    both photonic objectivity tests. -/
theorem qd_w4_objectivity_bound_and_strong_qd_witness_matches_derived :
    QuantumDarwinism.redundancy QuantumDarwinism.broadcastQubitSetup (1 / 2) *
      ((1 - 1 / 2) * QuantumDarwinism.broadcastQubitSetup.system_entropy) =
      QuantumDarwinism.broadcastQubitSetup.system_entropy ∧
    QuantumDarwinism.redundancy QuantumDarwinism.broadcastQubitSetup (1 / 2) *
      ((1 - 1 / 2) * QuantumDarwinism.broadcastQubitSetup.system_entropy) ≤
      2 * (2 : ℝ) * QuantumDarwinism.vonNeumannEntropy QuantumDarwinism.mixedQubit ∧
    QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup ∅ = 0 ∧
    (∀ k : Fin 2,
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {k} ≥
        (1 - 1 / 2) * QuantumDarwinism.broadcastQubitSetup.system_entropy) ∧
    qdPhotonicPointerCoherenceA.disjointFrom qdPhotonicPointerCoherenceB ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, QuantumDarwinism.broadcastQubit_objectivity_bound,
    QuantumDarwinism.broadcastQubit_I_empty,
    QuantumDarwinism.broadcastQubit_singleton_meets_half,
    qd_photonic_pointer_coherence_suppressed.2.2,
    qdPhotonicObjectivityTestA_consistent,
    qdPhotonicObjectivityTestB_consistent⟩
  rw [QuantumDarwinism.broadcastQubit_redundancy]
  ring

/-- **Derived balanced non-separability, unbalanced `3/4` Schmidt control,
    and setting A/B separation lock.** Connects `GHZFidelityWitness.balanced_target_not_product` and
    `GHZFidelityWitness.unbalanced_product_control` (`pureFidelity = 3/4` for Schmidt weights
    `(√(3/4), 1/2)`) on `EuclideanSpace.basisFun (Fin 2) ℂ` to the strict separation of setting B
    below `3/4` and setting A above `3/4`, plus
    `qdPhotonicBranchingFidelityB.disjointFrom qdPhotonicBranchingFidelityA`. -/
theorem qd_w4_unbalanced_and_nonorthogonal_schmidt_controls_matches_derived :
    (let a := EuclideanSpace.basisFun (Fin 2) ℂ
     GHZFidelityWitness.pureFidelity
       (GHZFidelityWitness.balancedTarget a a)
       (GHZFidelityWitness.balancedTarget a a) = 1 ∧
     ¬ ∃ (x y : EuclideanSpace ℂ (Fin 2)),
       ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ GHZFidelityWitness.balancedTarget a a = x ⊗ₜ[ℂ] y) ∧
    (let a := EuclideanSpace.basisFun (Fin 2) ℂ
     let s : Fin 2 → ℂ := ![(Real.sqrt (3 / 4 : ℝ) : ℂ), (1 / 2 : ℂ)]
     ‖GHZFidelityWitness.schmidtState s a a‖ = 1 ∧
     GHZFidelityWitness.pureFidelity
       (GHZFidelityWitness.schmidtState s a a) (a 0 ⊗ₜ[ℂ] a 0) = 3 / 4) ∧
    (qdPhotonicBranchingFidelityB.value : ℝ) + qdPhotonicBranchingFidelityB.uncertainty <
      3 / 4 ∧
    (3 / 4 : ℝ) <
      (qdPhotonicBranchingFidelityA.value : ℝ) - qdPhotonicBranchingFidelityA.uncertainty ∧
    qdPhotonicBranchingFidelityB.disjointFrom qdPhotonicBranchingFidelityA := by
  refine ⟨GHZFidelityWitness.balanced_target_not_product _ _
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal,
    GHZFidelityWitness.unbalanced_product_control _ _
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal,
    by norm_num [qdPhotonicBranchingFidelityB],
    by norm_num [qdPhotonicBranchingFidelityA], ?_⟩
  apply Measurement.disjointFrom_of_upper_lt_lower
  simp [qdPhotonicBranchingFidelityB, qdPhotonicBranchingFidelityA]
  norm_num

/-- Quantifies the two-sided biseparable-witness excess
`357/1000 ≤ a - ‖halfAmplitude‖^2 ≤ 361/1000` for every
`a ∈ qdPhotonicBranchingFidelityA.interval`, the inter-setting fidelity separation
`3/20 ≤ a - b ≤ 41/250` between Settings A and B, and the pointer-coherence suppression gap
`9/1000 ≤ cB - cA ≤ 29/1000` between `qdPhotonicPointerCoherenceB.interval` and
`qdPhotonicPointerCoherenceA.interval`. -/
theorem qd_w15_settingA_biseparable_excess_and_coherence_gap_matches_derived :
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      357 / 1000 ≤ a - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ∧
      a - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ≤ 361 / 1000) ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        3 / 20 ≤ a - b ∧ a - b ≤ 41 / 250) ∧
    (∀ cA ∈ qdPhotonicPointerCoherenceA.interval,
      ∀ cB ∈ qdPhotonicPointerCoherenceB.interval,
        9 / 1000 ≤ cB - cA ∧ cB - cA ≤ 29 / 1000) := by
  refine ⟨?_, ?_, ?_⟩
  · intro a ha
    rw [Measurement.interval, Set.mem_Icc] at ha
    simp only [qdPhotonicBranchingFidelityA] at ha
    push_cast at ha
    rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    constructor <;> linarith [ha.1, ha.2]
  · intro a ha b hb
    rw [Measurement.interval, Set.mem_Icc] at ha hb
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at ha hb
    constructor <;> linarith [ha.1, ha.2, hb.1, hb.2]
  · intro cA hcA cB hcB
    rw [Measurement.interval, Set.mem_Icc] at hcA hcB
    simp only [qdPhotonicPointerCoherenceA] at hcA
    simp only [qdPhotonicPointerCoherenceB] at hcB
    push_cast at hcA hcB
    constructor <;> linarith [hcA.1, hcA.2, hcB.1, hcB.2]

/-- Establishes that the normalized quantum discord step `(I(S:E) - I(S:F₁)) / H(S) = 1` between
the full environment and the single-fragment classical plateau in `broadcastQubitSetup`, pairs it
with the non-orthogonal branch control `GHZFidelityWitness.nonorthogonal_branch_control` showing
that dropping local branch orthogonality yields a product state with fidelity `1`, and confirms
`TestablePrediction.isConsistent` for both photonic settings. -/
theorem qd_w15_ghz_full_minus_plateau_and_nonorthogonal_control_matches_derived :
    (QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup Finset.univ -
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0}) /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 1 ∧
    (let a := EuclideanSpace.basisFun (Fin 2) ℂ
     let right := ∑ i : Fin 2, GHZFidelityWitness.halfAmplitude • a i
     let target := GHZFidelityWitness.schmidtState
       (fun _ : Fin 2 => GHZFidelityWitness.halfAmplitude) (fun _ => a 0) a
     ‖a 0‖ = 1 ∧ ‖right‖ = 1 ∧ target = a 0 ⊗ₜ[ℂ] right ∧
       GHZFidelityWitness.pureFidelity target (a 0 ⊗ₜ[ℂ] right) = 1) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_,
    GHZFidelityWitness.nonorthogonal_branch_control _ _
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal
      (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal,
    qdPhotonicObjectivityTestA_consistent,
    qdPhotonicObjectivityTestB_consistent⟩
  rw [sub_div, ghz_model_ceiling_ratio_two, ghz_model_plateau_ratio_one]
  norm_num

/-- Connects the single-fragment mutual-information symmetry `I(S:E_{0}) = I(S:E_{1})` and
two-fragment additivity `I(S:E_{0}) + I(S:E_{1}) = I(S:E)` in `broadcastQubitSetup` to the
two-sided excess `199/1000 ≤ b - ‖halfAmplitude‖^2 ≤ 207/1000` of every
`b ∈ qdPhotonicBranchingFidelityB.interval` above the balanced-GHZ biseparable ceiling and
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]`. -/
theorem qd_w18_singleton_plateau_symmetry_and_settingB_biseparable_excess_matches_derived :
    QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} =
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1} ∧
    QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} +
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1} =
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup Finset.univ ∧
    (∀ b ∈ qdPhotonicBranchingFidelityB.interval,
      199 / 1000 ≤ b - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ∧
      b - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ≤ 207 / 1000) ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) := by
  have h0 :
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} =
        QuantumDarwinism.broadcastQubitSetup.system_entropy :=
    QuantumDarwinism.broadcastQubit_mutualInfo_of_ne {0} (by decide) (by decide)
  have h1 :
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1} =
        QuantumDarwinism.broadcastQubitSetup.system_entropy :=
    QuantumDarwinism.broadcastQubit_mutualInfo_of_ne {1} (by decide) (by decide)
  refine ⟨by rw [h0, h1], ?_, ?_, ?_⟩
  · rw [h0, h1, QuantumDarwinism.broadcastQubit_full_env_ceiling]
    ring
  · intro b hb
    rw [Measurement.interval, Set.mem_Icc] at hb
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at hb
    rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    constructor <;> linarith [hb.1, hb.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Quantifies the two-sided unit-fidelity deficit `139/1000 ≤ 1 - a ≤ 143/1000` and partition
identity `(1 - a) + (a - ‖halfAmplitude‖^2) = ‖halfAmplitude‖^2` across
`qdPhotonicBranchingFidelityA.interval`, evaluates the exact inter-setting central midpoint
`781/1000`, and locks the tight 1σ intervals for both pointer-coherence measurements. -/
theorem qd_w18_settingA_headroom_and_pointer_coherence_tight_enclosures_matches_derived :
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      139 / 1000 ≤ 1 - a ∧
      1 - a ≤ 143 / 1000 ∧
      (1 - a) + (a - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) =
        ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) ∧
    ((qdPhotonicBranchingFidelityA.value : ℝ) +
      (qdPhotonicBranchingFidelityB.value : ℝ)) / 2 = 781 / 1000 ∧
    qdPhotonicPointerCoherenceA.consistentWith (Set.Icc (-3 / 1000 : ℝ) (5 / 1000)) ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (14 / 1000 : ℝ) (26 / 1000)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro a ha
    rw [Measurement.interval, Set.mem_Icc] at ha
    simp only [qdPhotonicBranchingFidelityA] at ha
    push_cast at ha
    rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    refine ⟨by linarith [ha.2], by linarith [ha.1], by ring⟩
  · norm_num [qdPhotonicBranchingFidelityA, qdPhotonicBranchingFidelityB]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceA]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceB]

/-- Connects the exact doubling relation `2 * I(S:E_{0}) = I(S:E)` and the reciprocal scaling law
`redundancy (1/2) * minSufficientFraction (1/2) = 1` in `broadcastQubitSetup` to the two-sided
unit-fidelity deficit `293/1000 ≤ 1 - b ≤ 301/1000` and partition identity
`(1 - b) + (b - ‖halfAmplitude‖^2) = ‖halfAmplitude‖^2` across `qdPhotonicBranchingFidelityB.interval`,
paired with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_w22_broadcast_plateau_double_and_settingB_headroom_matches_derived :
    2 * QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} =
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup Finset.univ ∧
    (QuantumDarwinism.redundancy QuantumDarwinism.broadcastQubitSetup (1 / 2) : ℝ) *
      QuantumDarwinism.minSufficientFraction QuantumDarwinism.broadcastQubitSetup (1 / 2) = 1 ∧
    (∀ b ∈ qdPhotonicBranchingFidelityB.interval,
      293 / 1000 ≤ 1 - b ∧
      1 - b ≤ 301 / 1000 ∧
      (1 - b) + (b - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) =
        ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [QuantumDarwinism.broadcastQubit_plateau, QuantumDarwinism.broadcastQubit_full_env_ceiling]
  · rw [QuantumDarwinism.broadcastQubit_redundancy,
        QuantumDarwinism.broadcastQubit_minSufficientFraction]
    norm_num
  · intro b hb
    rw [Measurement.interval, Set.mem_Icc] at hb
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at hb
    rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    refine ⟨by linarith [hb.2], by linarith [hb.1], by ring⟩
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Quantifies the two-sided joint fidelity sum `1556/1000 ≤ a + b ≤ 1568/1000` and biseparable-excess
difference identity `(a - ‖halfAmplitude‖^2) - (b - ‖halfAmplitude‖^2) = a - b` across
`qdPhotonicBranchingFidelityA.interval` and `qdPhotonicBranchingFidelityB.interval`, together with
the two-sided pointer-coherence sum `11/1000 ≤ cA + cB ≤ 31/1000` and tight 1σ consistency bounds
for both pointer-coherence measurements. -/
theorem qd_w22_fidelity_coherence_tradeoff_and_interval_sums_matches_derived :
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        1556 / 1000 ≤ a + b ∧
        a + b ≤ 1568 / 1000 ∧
        (a - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) -
          (b - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) = a - b) ∧
    (∀ cA ∈ qdPhotonicPointerCoherenceA.interval,
      ∀ cB ∈ qdPhotonicPointerCoherenceB.interval,
        11 / 1000 ≤ cA + cB ∧ cA + cB ≤ 31 / 1000) ∧
    qdPhotonicPointerCoherenceA.consistentWith (Set.Icc (-3 / 1000 : ℝ) (5 / 1000)) ∧
    qdPhotonicPointerCoherenceB.consistentWith (Set.Icc (14 / 1000 : ℝ) (26 / 1000)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro a ha b hb
    rw [Measurement.interval, Set.mem_Icc] at ha hb
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at ha hb
    refine ⟨by linarith [ha.1, hb.1], by linarith [ha.2, hb.2], by ring⟩
  · intro cA hcA cB hcB
    rw [Measurement.interval, Set.mem_Icc] at hcA hcB
    simp only [qdPhotonicPointerCoherenceA] at hcA
    simp only [qdPhotonicPointerCoherenceB] at hcB
    push_cast at hcA hcB
    constructor <;> linarith [hcA.1, hcA.2, hcB.1, hcB.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceA]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicPointerCoherenceB]

/-- Connects the second-fragment normalized quantum discord step
`(I(S:E) - I(S:E_{1})) / H(S) = 1` in `broadcastQubitSetup` to the two-sided excess
`107/1000 ≤ a - 3/4 ≤ 111/1000` of `qdPhotonicBranchingFidelityA.interval` above the unbalanced
`3/4` Schmidt control and the two-sided deficit `43/1000 ≤ 3/4 - b ≤ 51/1000` of
`qdPhotonicBranchingFidelityB.interval` below `3/4`, paired with `qdPhotonicBranchingFidelityB`
1σ consistency `[699/1000, 707/1000]` and `QDPhotonicObjectivityTestB`. -/
theorem qd_w26_second_fragment_discord_and_unbalanced_excess_matches_derived :
    (QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup Finset.univ -
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1}) /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 1 ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      107 / 1000 ≤ a - 3 / 4 ∧ a - 3 / 4 ≤ 111 / 1000) ∧
    (∀ b ∈ qdPhotonicBranchingFidelityB.interval,
      43 / 1000 ≤ 3 / 4 - b ∧ 3 / 4 - b ≤ 51 / 1000) ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  have h01 :
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1} =
        QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} :=
    qd_w18_singleton_plateau_symmetry_and_settingB_biseparable_excess_matches_derived.1.symm
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · rw [h01, sub_div, ghz_model_ceiling_ratio_two, ghz_model_plateau_ratio_one]
    norm_num
  · intro a ha
    rw [Measurement.interval, Set.mem_Icc] at ha
    simp only [qdPhotonicBranchingFidelityA] at ha
    push_cast at ha
    constructor <;> linarith [ha.1, ha.2]
  · intro b hb
    rw [Measurement.interval, Set.mem_Icc] at hb
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at hb
    constructor <;> linarith [hb.1, hb.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Quantifies the joint unit-fidelity headroom sum `432/1000 ≤ (1 - a) + (1 - b) ≤ 444/1000` and
headroom difference identity `(1 - b) - (1 - a) = a - b` across Settings A and B, together with the
within-setting fidelity-minus-coherence intervals `852/1000 ≤ a - cA ≤ 864/1000` and
`673/1000 ≤ b - cB ≤ 693/1000`, paired with `qdPhotonicBranchingFidelityA` 1σ consistency
`[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_w26_joint_headroom_sum_and_fidelity_coherence_difference_matches_derived :
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        432 / 1000 ≤ (1 - a) + (1 - b) ∧
        (1 - a) + (1 - b) ≤ 444 / 1000 ∧
        (1 - b) - (1 - a) = a - b) ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ cA ∈ qdPhotonicPointerCoherenceA.interval,
        852 / 1000 ≤ a - cA ∧ a - cA ≤ 864 / 1000) ∧
    (∀ b ∈ qdPhotonicBranchingFidelityB.interval,
      ∀ cB ∈ qdPhotonicPointerCoherenceB.interval,
        673 / 1000 ≤ b - cB ∧ b - cB ≤ 693 / 1000) ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · intro a ha b hb
    rw [Measurement.interval, Set.mem_Icc] at ha hb
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at ha hb
    refine ⟨by linarith [ha.2, hb.2], by linarith [ha.1, hb.1], by ring⟩
  · intro a ha cA hcA
    rw [Measurement.interval, Set.mem_Icc] at ha hcA
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicPointerCoherenceA] at hcA
    push_cast at ha hcA
    constructor <;> linarith [ha.1, ha.2, hcA.1, hcA.2]
  · intro b hb cB hcB
    rw [Measurement.interval, Set.mem_Icc] at hb hcB
    simp only [qdPhotonicBranchingFidelityB] at hb
    simp only [qdPhotonicPointerCoherenceB] at hcB
    push_cast at hb hcB
    constructor <;> linarith [hb.1, hb.2, hcB.1, hcB.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Connects the single-fragment mutual-information average
`(I(S:E_{0}) + I(S:E_{1})) / 2 = H(S)` and full-environment saturation
`I(S:E) - (I(S:E_{0}) + I(S:E_{1})) = 0` in `broadcastQubitSetup` to the two-sided excess
`278/1000 ≤ (a + b) / 2 - ‖halfAmplitude‖^2 ≤ 284/1000` of the inter-setting midpoint fidelity
above the balanced-GHZ biseparable ceiling, paired with `qdPhotonicBranchingFidelityA` 1σ
consistency `[857/1000, 861/1000]` and `QDPhotonicObjectivityTestA`. -/
theorem qd_w30_singleton_plateau_mean_and_midpoint_biseparable_excess_matches_derived :
    (QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} +
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1}) / 2 =
      QuantumDarwinism.broadcastQubitSetup.system_entropy ∧
    QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup Finset.univ -
      (QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} +
        QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {1}) = 0 ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        278 / 1000 ≤ (a + b) / 2 - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ∧
        (a + b) / 2 - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2 ≤ 284 / 1000) ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  have h01 := qd_w18_singleton_plateau_symmetry_and_settingB_biseparable_excess_matches_derived.1
  have hsum := qd_w18_singleton_plateau_symmetry_and_settingB_biseparable_excess_matches_derived.2.1
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [← h01, QuantumDarwinism.broadcastQubit_plateau]
    ring
  · linarith [hsum]
  · intro a ha b hb
    rw [Measurement.interval, Set.mem_Icc] at ha hb
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at ha hb
    rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    constructor <;> linarith [ha.1, ha.2, hb.1, hb.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Quantifies the within-setting fidelity-plus-coherence intervals `854/1000 ≤ a + cA ≤ 866/1000`
and `713/1000 ≤ b + cB ≤ 733/1000`, together with the combined net excess
`56/1000 ≤ (a - 3/4) + (b - 3/4) ≤ 68/1000` above two unbalanced `3/4` Schmidt controls across
Settings A and B, paired with `qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]`
and `QDPhotonicObjectivityTestB`. -/
theorem qd_w30_fidelity_plus_coherence_intervals_and_unbalanced_sum_matches_derived :
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ cA ∈ qdPhotonicPointerCoherenceA.interval,
        854 / 1000 ≤ a + cA ∧ a + cA ≤ 866 / 1000) ∧
    (∀ b ∈ qdPhotonicBranchingFidelityB.interval,
      ∀ cB ∈ qdPhotonicPointerCoherenceB.interval,
        713 / 1000 ≤ b + cB ∧ b + cB ≤ 733 / 1000) ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        56 / 1000 ≤ (a - 3 / 4) + (b - 3 / 4) ∧
        (a - 3 / 4) + (b - 3 / 4) ≤ 68 / 1000) ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · intro a ha cA hcA
    rw [Measurement.interval, Set.mem_Icc] at ha hcA
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicPointerCoherenceA] at hcA
    push_cast at ha hcA
    constructor <;> linarith [ha.1, ha.2, hcA.1, hcA.2]
  · intro b hb cB hcB
    rw [Measurement.interval, Set.mem_Icc] at hb hcB
    simp only [qdPhotonicBranchingFidelityB] at hb
    simp only [qdPhotonicPointerCoherenceB] at hcB
    push_cast at hb hcB
    constructor <;> linarith [hb.1, hb.2, hcB.1, hcB.2]
  · intro a ha b hb
    rw [Measurement.interval, Set.mem_Icc] at ha hb
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at ha hb
    constructor <;> linarith [ha.1, ha.2, hb.1, hb.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

/-- Connects the normalized plateau-plus-ceiling sum
`(I(S:E_{0}) + I(S:E)) / H(S) = 3` and redundancy-fraction product
`R_{1/2} · f_{1/2} = 1` in `broadcastQubitSetup` to the two-sided combined biseparable-excess sum
`556/1000 ≤ (a - ‖halfAmplitude‖^2) + (b - ‖halfAmplitude‖^2) ≤ 568/1000` across Settings A and B,
paired with `qdPhotonicBranchingFidelityA` 1σ consistency `[857/1000, 861/1000]` and
`QDPhotonicObjectivityTestA`. -/
theorem qd_w34_plateau_ceiling_matches_derived :
    (QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup {0} +
      QuantumDarwinism.fragmentMutualInfo QuantumDarwinism.broadcastQubitSetup Finset.univ) /
      QuantumDarwinism.broadcastQubitSetup.system_entropy = 3 ∧
    (QuantumDarwinism.redundancy QuantumDarwinism.broadcastQubitSetup (1 / 2) : ℝ) *
      QuantumDarwinism.minSufficientFraction QuantumDarwinism.broadcastQubitSetup (1 / 2) = 1 ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        556 / 1000 ≤
          (a - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) +
            (b - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) ∧
        (a - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) +
          (b - ‖GHZFidelityWitness.halfAmplitude‖ ^ 2) ≤ 568 / 1000) ∧
    qdPhotonicBranchingFidelityA.consistentWith (Set.Icc (857 / 1000 : ℝ) (861 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestA) := by
  refine ⟨?_, ?_, ?_, ?_, qdPhotonicObjectivityTestA_consistent⟩
  · rw [add_div, ghz_model_plateau_ratio_one, ghz_model_ceiling_ratio_two]
    norm_num
  · rw [QuantumDarwinism.broadcastQubit_redundancy,
        QuantumDarwinism.broadcastQubit_minSufficientFraction]
    norm_num
  · intro a ha b hb
    rw [Measurement.interval, Set.mem_Icc] at ha hb
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    push_cast at ha hb
    rw [GHZFidelityWitness.halfAmplitude_norm_sq]
    constructor <;> linarith [ha.1, ha.2, hb.1, hb.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityA]

/-- Quantifies the inter-setting pointer-coherence gap interval `9/1000 ≤ cB - cA ≤ 29/1000` and
the cross-setting coherence-corrected fidelity gap interval
`159/1000 ≤ (a - cA) - (b - cB) ≤ 191/1000` across Settings A and B, paired with
`qdPhotonicBranchingFidelityB` 1σ consistency `[699/1000, 707/1000]` and
`QDPhotonicObjectivityTestB`. -/
theorem qd_w34_coherence_spans_matches_derived :
    (∀ cA ∈ qdPhotonicPointerCoherenceA.interval,
      ∀ cB ∈ qdPhotonicPointerCoherenceB.interval,
        9 / 1000 ≤ cB - cA ∧ cB - cA ≤ 29 / 1000) ∧
    (∀ a ∈ qdPhotonicBranchingFidelityA.interval,
      ∀ b ∈ qdPhotonicBranchingFidelityB.interval,
        ∀ cA ∈ qdPhotonicPointerCoherenceA.interval,
          ∀ cB ∈ qdPhotonicPointerCoherenceB.interval,
            159 / 1000 ≤ (a - cA) - (b - cB) ∧
            (a - cA) - (b - cB) ≤ 191 / 1000) ∧
    qdPhotonicBranchingFidelityB.consistentWith (Set.Icc (699 / 1000 : ℝ) (707 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := QDPhotonicObjectivityTestB) := by
  refine ⟨?_, ?_, ?_, qdPhotonicObjectivityTestB_consistent⟩
  · intro cA hcA cB hcB
    rw [Measurement.interval, Set.mem_Icc] at hcA hcB
    simp only [qdPhotonicPointerCoherenceA] at hcA
    simp only [qdPhotonicPointerCoherenceB] at hcB
    push_cast at hcA hcB
    constructor <;> linarith [hcA.1, hcA.2, hcB.1, hcB.2]
  · intro a ha b hb cA hcA cB hcB
    rw [Measurement.interval, Set.mem_Icc] at ha hb hcA hcB
    simp only [qdPhotonicBranchingFidelityA] at ha
    simp only [qdPhotonicBranchingFidelityB] at hb
    simp only [qdPhotonicPointerCoherenceA] at hcA
    simp only [qdPhotonicPointerCoherenceB] at hcB
    push_cast at ha hb hcA hcB
    constructor <;> linarith [ha.1, ha.2, hb.1, hb.2, hcA.1, hcA.2, hcB.1, hcB.2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [qdPhotonicBranchingFidelityB]

#check qd_w5_broadcast_redundancy_and_einselection_matches_derived
#check qd_w5_branch_mixture_and_fidelity_separation_matches_derived
#check qd_w4_objectivity_bound_and_strong_qd_witness_matches_derived
#check qd_w4_unbalanced_and_nonorthogonal_schmidt_controls_matches_derived
#check qd_w15_settingA_biseparable_excess_and_coherence_gap_matches_derived
#check qd_w15_ghz_full_minus_plateau_and_nonorthogonal_control_matches_derived
#check qd_w18_singleton_plateau_symmetry_and_settingB_biseparable_excess_matches_derived
#check qd_w18_settingA_headroom_and_pointer_coherence_tight_enclosures_matches_derived
#check qd_w22_broadcast_plateau_double_and_settingB_headroom_matches_derived
#check qd_w22_fidelity_coherence_tradeoff_and_interval_sums_matches_derived
#check qd_w26_second_fragment_discord_and_unbalanced_excess_matches_derived
#check qd_w26_joint_headroom_sum_and_fidelity_coherence_difference_matches_derived
#check qd_w30_singleton_plateau_mean_and_midpoint_biseparable_excess_matches_derived
#check qd_w30_fidelity_plus_coherence_intervals_and_unbalanced_sum_matches_derived
#check qd_w34_plateau_ceiling_matches_derived
#check qd_w34_coherence_spans_matches_derived
example :
    QuantumDarwinism.redundancy QuantumDarwinism.broadcastQubitSetup (1 / 2) = 2 :=
  qd_w5_broadcast_redundancy_and_einselection_matches_derived.1

assert_pure_kernel qd_ghz_plateau_and_ceiling_matches_derived
assert_pure_kernel qd_settingA_schmidt_witness_matches_derived
assert_pure_kernel qd_w5_broadcast_redundancy_and_einselection_matches_derived
assert_pure_kernel qd_w5_branch_mixture_and_fidelity_separation_matches_derived
assert_pure_kernel qd_w4_objectivity_bound_and_strong_qd_witness_matches_derived
assert_pure_kernel qd_w4_unbalanced_and_nonorthogonal_schmidt_controls_matches_derived
assert_pure_kernel qd_w15_settingA_biseparable_excess_and_coherence_gap_matches_derived
assert_pure_kernel qd_w15_ghz_full_minus_plateau_and_nonorthogonal_control_matches_derived
assert_pure_kernel qd_w18_singleton_plateau_symmetry_and_settingB_biseparable_excess_matches_derived
assert_pure_kernel qd_w18_settingA_headroom_and_pointer_coherence_tight_enclosures_matches_derived
assert_pure_kernel qd_w22_broadcast_plateau_double_and_settingB_headroom_matches_derived
assert_pure_kernel qd_w22_fidelity_coherence_tradeoff_and_interval_sums_matches_derived
assert_pure_kernel qd_w26_second_fragment_discord_and_unbalanced_excess_matches_derived
assert_pure_kernel qd_w26_joint_headroom_sum_and_fidelity_coherence_difference_matches_derived
assert_pure_kernel qd_w30_singleton_plateau_mean_and_midpoint_biseparable_excess_matches_derived
assert_pure_kernel qd_w30_fidelity_plus_coherence_intervals_and_unbalanced_sum_matches_derived
assert_pure_kernel qd_w34_plateau_ceiling_matches_derived
assert_pure_kernel qd_w34_coherence_spans_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry qd_photonic_pointer_coherence_suppressed
assert_no_sorry qdPhotonicObjectivityTestA_consistent
assert_no_sorry qdPhotonicObjectivityTestB_consistent
assert_no_sorry qd_photonic_falsifies_biseparability
assert_no_sorry ghz_model_plateau_ratio_one
assert_no_sorry ghz_model_ceiling_ratio_two
end PhysProof
-- ============================================================
