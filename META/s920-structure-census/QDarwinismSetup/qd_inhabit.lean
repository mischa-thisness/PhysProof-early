import PhysProof.Foundations.QuantumDarwinism.SynergyBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound

set_option autoImplicit false

/-!
s920 structure census — QDarwinismSetup, probe 1 (questions 1, 2, 4).

Q1: inhabited at EVERY N (casBroadcastSetup N).
Q2: NOT a subsingleton at any N: a pure-system setup (S(ρ_S) = 0) differs from
    casBroadcastSetup N (S(ρ_S) = log 2) in the physically meaningful field
    `system_entropy`.  At N ≥ 2, casBroadcast vs synergy (same ρ_S) differ in
    the fragment mutual information I(S:{0}) = log 2 vs 0.
Q4 (healthy part): the `hsystem_entropy` pin genuinely constrains —
    system_entropy ≤ log dim H_S, and system_entropy = 0 ↔ ρ_S pure.
-/

namespace PhysProof.QuantumDarwinism.Census

/-- The pure state |1⟩⟨1| on the one-dimensional system ℂ. -/
noncomputable def pureC : DensityOperator ℂ := pureStateDensity (1 : ℂ) (by simp)

theorem pureC_entropy : vonNeumannEntropy pureC = 0 :=
  (vonNeumannEntropy_zero_iff_pure pureC).mpr (pureStateDensity_isPure _ _)

/-- A pure-system setup at every N, all oracles zero (an honest object: a pure,
uncorrelated system). -/
noncomputable def pureSetup (N : ℕ) : QDarwinismSetup.{0, 0} N where
  H_S := ℂ
  H_E := fun _ => EuclideanSpace ℂ (Fin 2)
  ρ_S := pureC
  system_entropy := vonNeumannEntropy pureC
  hsystem_entropy := rfl
  S_fragment := fun _ => 0
  S_system_fragment := fun _ => 0
  S_fragment_nonneg := fun _ => le_rfl
  S_system_fragment_nonneg := fun _ => le_rfl
  subadditivity := fun _ => by
    show (0 : ℝ) ≤ vonNeumannEntropy pureC + 0
    rw [pureC_entropy]; norm_num

/-- Q1: inhabited at every N. -/
theorem inhabited_every_N (N : ℕ) : Nonempty (QDarwinismSetup.{0, 0} N) :=
  ⟨casBroadcastSetup N⟩

/-- Q2: two inhabitants differing in the system entropy, at every N. -/
theorem system_entropy_differs (N : ℕ) :
    (pureSetup N).system_entropy = 0 ∧
      (casBroadcastSetup N).system_entropy = Real.log 2 := by
  refine ⟨pureC_entropy, ?_⟩
  show vonNeumannEntropy mixedQubit = Real.log 2
  exact vonNeumannEntropy_mixedQubit

theorem not_subsingleton (N : ℕ) : ¬ Subsingleton (QDarwinismSetup.{0, 0} N) := by
  intro h
  have he := congrArg QDarwinismSetup.system_entropy
    (Subsingleton.elim (pureSetup N) (casBroadcastSetup N))
  rw [(system_entropy_differs N).1, (system_entropy_differs N).2] at he
  have : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  linarith

/-- Q2 (oracle field): same ρ_S, different fragment mutual information at {0}
for N ≥ 2: perfect broadcast (log 2) vs XOR synergy (0). -/
theorem mutualInfo_differs (N : ℕ) (hN : 2 ≤ N) :
    fragmentMutualInfo (casBroadcastSetup N) {⟨0, by omega⟩} = Real.log 2 ∧
      fragmentMutualInfo (synergyBroadcastSetup N) {⟨0, by omega⟩} = 0 := by
  refine ⟨?_, ?_⟩
  · rw [casBroadcast_plateau N _ (Finset.singleton_ne_empty _)]
    exact vonNeumannEntropy_mixedQubit
  · apply synergy_I_proper
    intro hu
    have hmem : (⟨1, by omega⟩ : Fin N) ∈ ({⟨0, by omega⟩} : Finset (Fin N)) := by
      rw [hu]; exact Finset.mem_univ _
    simp at hmem

/-- Q4 (healthy field): the system-entropy pin really constrains — it is
bounded by log dim H_S for EVERY setup, and vanishes exactly on pure ρ_S. -/
theorem system_entropy_le_log_dim {N : ℕ} (s : QDarwinismSetup N)
    (hdim : 0 < Module.finrank ℂ s.H_S) :
    s.system_entropy ≤ Real.log (Module.finrank ℂ s.H_S) := by
  rw [s.hsystem_entropy]; exact vonNeumannEntropy_le_log_finrank s.ρ_S hdim

theorem system_entropy_zero_iff_pure {N : ℕ} (s : QDarwinismSetup N) :
    s.system_entropy = 0 ↔ s.ρ_S.IsPure := by
  rw [s.hsystem_entropy]; exact vonNeumannEntropy_zero_iff_pure s.ρ_S

/-- Q4 (healthy field): subadditivity really constrains — I(S:F) ≥ 0 for every
setup (this is the library's `fragmentMutualInfo_nonneg`). -/
theorem mi_nonneg {N : ℕ} (s : QDarwinismSetup N) (F : Finset (Fin N)) :
    0 ≤ fragmentMutualInfo s F := fragmentMutualInfo_nonneg s F

end PhysProof.QuantumDarwinism.Census

open PhysProof.QuantumDarwinism.Census in
#print axioms inhabited_every_N
open PhysProof.QuantumDarwinism.Census in
#print axioms not_subsingleton
open PhysProof.QuantumDarwinism.Census in
#print axioms mutualInfo_differs
open PhysProof.QuantumDarwinism.Census in
#print axioms system_entropy_le_log_dim
open PhysProof.QuantumDarwinism.Census in
#print axioms system_entropy_zero_iff_pure
