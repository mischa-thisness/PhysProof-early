/- @dashboard
id: qd_darwinism_test
label: Quantum Darwinism Photonic Test
domain: quantum_info
phase: 10
difficulty: easy
blocks: digital_physics
blockedBy: measurement, consistency, testable_prediction, falsifiability, qd_objectivity_bound
desc: First experimental anchor for the quantum-Darwinism stack — the six-photon branching-state fidelities of the 2019 photonic quantum simulator (Chen et al., Science Bulletin 64, 580), tested against the GHZ-class biseparability threshold F > 1/2 that witnesses the genuine multipartite branching structure quantum Darwinism requires.
relevance: Quantum Darwinism's mutual-information plateau I(S:F) ≈ S(ρ_S) was observed photonically (2019) and in superconducting circuits (2025), but no Measurement anchored it in Validation/. This file records the two branching-state preparation fidelities the photonic paper states WITH uncertainties (0.859±0.002 and 0.703±0.004), checks them against the biseparable ceiling 1/2, and cross-references the in-tree GHZ model (broadcastQubitSetup) whose exact plateau I(S:{i}) = S and ceiling I(S:univ) = 2S are the theorems the experiments' curves trace.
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
both clear the GHZ-class biseparability ceiling F = 1/2, witnessing
the genuine multipartite branching structure.

## Honesty notes
1. The plateau curves themselves are graphical in both sources; the
   2025 paper's full-environment value ("about 1.83" in units of the
   system entropy, vs the theoretical ceiling 2) carries NO stated
   numeric uncertainty, so it is cited in prose and deliberately NOT
   encoded as a Measurement — fabricating an error bar to fill a field
   would violate Core Principle 5.
2. The inference "F > 1/2 ⟹ genuine multipartite entanglement" is the
   standard GHZ-class fidelity witness (Gühne & Tóth 2009, §6.3); its
   validity is a cited theorem of quantum information, not something
   this file proves.
3. Measuring a preparation fidelity is not measuring redundancy; the
   cross-reference theorems connect the experiments to the in-tree GHZ
   model whose plateau and ceiling are exact theorems.
-/

/- NARRATIVE
The first experimental anchor for the quantum-Darwinism stack. The 2019
six-photon photonic simulator (one system qubit, five environment photons)
prepared the branching states quantum Darwinism is about and measured the
mutual-information plateau; this module records the two preparation
fidelities the paper states WITH uncertainties (0.859±0.002 for the strong-
decoherence setting, 0.703±0.004 for the weaker one) as rational
Measurements, checks each against the GHZ-class biseparability window
[1/2, 1] with kernel-checked consistency proofs, and carries the Popper
falsifier: any biseparable model of the preparation is refuted by the
measured interval. Two cross-reference theorems tie the experiments to the
in-tree GHZ model of ObjectivityBound.lean, whose plateau ratio 1 and
full-environment ceiling ratio 2 are exact theorems — the profile the 2019
and 2025 experiments' curves trace (the 2025 superconducting full-
environment value "about 1.83" is cited in prose only, because its source
states no numeric uncertainty and inventing one would violate Core
Principle 5).
-/

/- PLAIN
A lab in Hefei built the exact three-roomed rumor mill our GHZ model
describes — one secret, five eavesdropping photons — and published signed,
error-barred receipts for how faithfully the mill was built. We filed those
receipts in the ledger, proved they clear the bar that certifies genuine
multi-party entanglement (fidelity above one-half), and pointed at the two
model numbers the experiment's plots chase: every eavesdropper hears the
whole story (ratio 1), and all of them together hear it twice over
(ratio 2).
confidence: 81
breaks: "receipts" are state fidelities, one step removed from the
mutual-information plateau itself, which both papers report only
graphically; and the biseparability bar certifies the state's
entanglement class, not the plateau shape directly.
-/

/- @experiment
- name: qd_photonic_branching_fidelity_A
  display_name: "QD branching-state fidelity (photonic, setting θ→A)"
  lean_def: qdPhotonicBranchingFidelityA
  value: 0.859
  uncertainty: 0.002
  unit: "dimensionless (state fidelity F)"
  theory_bound: "[0.5, 1]"
  theory_bound_name: "GHZ-class biseparability threshold to unit fidelity"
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
  theory_bound_name: "GHZ-class biseparability threshold to unit fidelity"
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
  "Section 6.3: GHZ-class biseparability ceiling F <= 1/2"

PAPER: Zurek, "Quantum Darwinism", Nature Physics 5, 181-188 (2009)
  url: https://doi.org/10.1038/nphys1202
  doi: 10.1038/nphys1202
  arxiv: 0903.5082
  "Foundational review of quantum Darwinism, einselection, and the classical plateau I(S:F) = H_S"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound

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

The theoretical bound is the GHZ-class fidelity window (1/2, 1]:
biseparable six-qubit states satisfy F ≤ 1/2 for GHZ-class target
states (Gühne & Tóth 2009, §6.3), and fidelity is bounded by 1 by
definition. We state the bound as the closed interval [1/2, 1]; the
strict biseparability refutation is Part III's falsifier. -/

/-- Phantom type: the θ→A branching-state fidelity as a testable
prediction. -/
inductive QDPhotonicObjectivityTestA : Type

/-- The θ→A fidelity measurement against the GHZ-class window [1/2, 1]:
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

/-- The θ→B fidelity measurement against the GHZ-class window [1/2, 1]:
the measured interval [0.699, 0.707] clears the biseparable ceiling. -/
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

/-- **Falsifier: biseparability of the θ→A preparation is refuted.**

Any theory T asserting the θ→A six-photon state was biseparable — i.e.
that its GHZ-class fidelity obeys the biseparable ceiling F ≤ 1/2
(Gühne & Tóth 2009) — contradicts the measured central value 0.859,
even at the lower edge of its uncertainty interval. Modus tollens in
the house `bekenstein_falsifies_supersaturation` shape. The residual
premise (validity of the fidelity witness itself) is cited, not
proved here — see Honesty note 2 in the module docstring. -/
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
