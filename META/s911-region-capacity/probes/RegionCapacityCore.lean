import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

/-! Route C probe 1 (s911 region-capacity): the confined-carrier witness for `hBek`.

Physical model: N two-level carriers (ground energy 0, excitation energy ω k) confined
in a ball of radius R. ONE model premise: every excitation localized in the ball costs at
least the ball's lowest Dirichlet mode energy, `π / R ≤ ω k` (massless field, ħ = c = 1).
Environment energy = the branching / uniform-broadcast expectation: each carrier excited
with probability 1/2, E = (∑ ω) / 2.  Derivation: 2πR·E = πR·∑ω ≥ π²·N ≥ N·log 2. -/

set_option autoImplicit false

open PhysProof PhysProof.QuantumDarwinism

namespace PhysProof.QuantumDarwinism.RegionCapacityProbe

/-- N two-level carriers confined in a ball of radius `R`. -/
structure ConfinedQubitEnv (N : ℕ) where
  R : ℝ
  ω : Fin N → ℝ
  hR : 0 < R
  /-- THE model premise (lowest Dirichlet mode of a ball of radius R: k₁R = π). -/
  confinement : ∀ k, Real.pi / R ≤ ω k

/-- Energy of the environment in the branching state (|0…0⟩+|1…1⟩)/√2, equivalently in the
uniform classical broadcast ensemble p(0…0) = p(1…1) = 1/2: each carrier excited w.p. 1/2. -/
noncomputable def ConfinedQubitEnv.branchEnergy {N : ℕ} (env : ConfinedQubitEnv N) : ℝ :=
  (∑ k, env.ω k) / 2

/-- Sum of the confinement floors. -/
theorem ConfinedQubitEnv.card_mul_floor_le_sum {N : ℕ} (env : ConfinedQubitEnv N) :
    (N : ℝ) * (Real.pi / env.R) ≤ ∑ k, env.ω k := by
  have h := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) =>
    env.confinement k)
  simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h

/-- log 2 < π² (the whole numerical content of the witness; margin ≈ 14×). -/
theorem log_two_lt_pi_sq : Real.log 2 < Real.pi ^ 2 := by
  have h1 : Real.log 2 < 1 := by
    have := Real.log_two_lt_d9; norm_num at this ⊢; linarith
  have h2 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  nlinarith

/-- **hBek DERIVED (arithmetic core, proved).** For EVERY admissible confined environment,
the N-qubit capacity fits the Bekenstein budget of its own branch energy. -/
theorem confined_capacity_le_bekenstein {N : ℕ} (env : ConfinedQubitEnv N) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound env.R env.branchEnergy := by
  have hR := env.hR
  have hsum := env.card_mul_floor_le_sum
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hpiR : 0 ≤ Real.pi * env.R := by positivity
  have hkey : Real.pi * env.R * ((N : ℝ) * (Real.pi / env.R)) = Real.pi ^ 2 * N := by
    field_simp
  have h1 : Real.pi * env.R * ((N : ℝ) * (Real.pi / env.R)) ≤
      Real.pi * env.R * ∑ k, env.ω k := mul_le_mul_of_nonneg_left hsum hpiR
  have h2 : (N : ℝ) * Real.log 2 ≤ Real.pi ^ 2 * N := by
    nlinarith [log_two_lt_pi_sq]
  have hunf : bekensteinBound env.R env.branchEnergy = Real.pi * env.R * ∑ k, env.ω k := by
    unfold bekensteinBound ConfinedQubitEnv.branchEnergy; ring
  rw [hunf]; linarith

/-! ### The other four premises on the general-N classical broadcast (casBroadcastSetup N) -/

theorem casBroadcast_system_entropy_pos (N : ℕ) :
    0 < (casBroadcastSetup N).system_entropy := mixedQubit_entropy_pos

/-- hcap at L = log 2: a fragment of k agents holds at most k bits. -/
theorem casBroadcast_hcap (N : ℕ) (F : Finset (Fin N)) :
    (casBroadcastSetup N).S_fragment F ≤ (F.card : ℝ) * Real.log 2 := by
  change (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) ≤ _
  rw [vonNeumannEntropy_mixedQubit]
  split
  · exact mul_nonneg (Nat.cast_nonneg _) (Real.log_nonneg (by norm_num))
  · rename_i hFe
    have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
      exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
    nlinarith [Real.log_pos (by norm_num : (1 : ℝ) < 2)]

/-- hne: a single agent meets the (1-δ) threshold. -/
theorem casBroadcast_hne {N : ℕ} (hN : 0 < N) (δ : ℝ) (hδ0 : 0 ≤ δ) :
    ∃ F : Finset (Fin N),
      fragmentMutualInfo (casBroadcastSetup N) F ≥
        (1 - δ) * (casBroadcastSetup N).system_entropy := by
  refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
  rw [casBroadcast_plateau N _ (Finset.singleton_ne_empty _)]
  have hS := casBroadcast_system_entropy_pos N
  nlinarith

/-- **THE WITNESS (general N): the objectivity bound with hBek DERIVED, not assumed.**
Every premise of `objectivity_geometrically_bounded` is discharged: hsys, hAL, hcap, hne
from the classical-broadcast instance, hBek from the confinement premise. -/
theorem casBroadcast_objectivity_confined {N : ℕ} (hN : 0 < N)
    (env : ConfinedQubitEnv N) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (casBroadcastSetup N) δ *
        ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound env.R env.branchEnergy :=
  objectivity_geometrically_bounded hN (casBroadcastSetup N) δ hδ1
    (casBroadcast_system_entropy_pos N) (Real.log 2) (Real.log_pos (by norm_num))
    (casBroadcast_arakiLieb N) (casBroadcast_hcap N) (casBroadcast_hne hN δ hδ0)
    env.R env.branchEnergy (confined_capacity_le_bekenstein env)

/-- Nondegenerate reading: R_δ = N exactly (casBroadcast_redundancy), so the witness says
N·(1-δ)·log 2 ≤ 4πR·E — a real inequality between an observer count and energy × size. -/
theorem casBroadcast_observers_le_energy_size {N : ℕ} (hN : 0 < N)
    (env : ConfinedQubitEnv N) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    (N : ℝ) * ((1 - δ) * Real.log 2) ≤ 4 * Real.pi * env.R * env.branchEnergy := by
  have h := casBroadcast_objectivity_confined hN env δ hδ0 hδ1
  rw [casBroadcast_redundancy N hN δ hδ0 hδ1] at h
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 := vonNeumannEntropy_mixedQubit
  rw [hS] at h
  have hunf : 2 * bekensteinBound env.R env.branchEnergy =
      4 * Real.pi * env.R * env.branchEnergy := by unfold bekensteinBound; ring
  linarith

/-! ### How it FAILS (the witness is not true by construction) -/

/-- **Sub-wavelength failure.** Drop the confinement premise: carriers whose excitation
energy is below log 2/(πR) (too soft to be localized in the ball) VIOLATE hBek at their own
branch energy, for every N ≥ 1. The premise is load-bearing. -/
theorem hBek_fails_subwavelength {N : ℕ} (hN : 0 < N) (R ω : ℝ)
    (hsmall : Real.pi * R * ω < Real.log 2) :
    bekensteinBound R ((N : ℝ) * ω / 2) < (N : ℝ) * Real.log 2 := by
  have hNpos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN
  have hunf : bekensteinBound R ((N : ℝ) * ω / 2) = (N : ℝ) * (Real.pi * R * ω) := by
    unfold bekensteinBound; ring
  rw [hunf]
  exact mul_lt_mul_of_pos_left hsmall hNpos

/-- Concrete counter-instance: R = 1, ω = 1/10 (π/10 ≈ 0.31 < log 2 ≈ 0.69), N = 2.
Confinement fails (π/1 > 1/10) and so does hBek. -/
theorem hBek_counterexample :
    bekensteinBound 1 (((2 : ℕ) : ℝ) * (1 / 10) / 2) < ((2 : ℕ) : ℝ) * Real.log 2 := by
  apply hBek_fails_subwavelength (by norm_num) 1 (1 / 10)
  have h1 : Real.pi < 3.15 := Real.pi_lt_d2
  have h2 : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  nlinarith

/-- **Species / degeneracy failure.** Replace each qubit carrier by a d-level carrier (one
ground state, d−1 degenerate excited states at energy ω). Even with confinement satisfied
WITH EQUALITY (ω = π/R), the capacity log d exceeds 2πR·E_mix = 2π²(d−1)/d once
log d > 2π² — here d = 10⁹. The per-carrier capacity L = log 2 is load-bearing. -/
theorem species_violation :
    bekensteinBound 1 ((((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ) * (Real.pi / 1)) <
      Real.log ((10 ^ 9 : ℕ) : ℝ) := by
  have hpi : Real.pi < 3.15 := Real.pi_lt_d2
  have hpi0 : 0 < Real.pi := Real.pi_pos
  -- LHS ≤ 2π² < 19.9
  have hfrac : (((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ) ≤ 1 := by
    rw [div_le_one (by positivity)]; linarith
  have hfrac0 : 0 ≤ (((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ) := by
    apply div_nonneg <;> push_cast <;> norm_num
  have hL : bekensteinBound 1 ((((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ) *
      (Real.pi / 1)) ≤ 2 * Real.pi ^ 2 := by
    unfold bekensteinBound
    rw [div_one]
    have : 2 * Real.pi * 1 * ((((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ) * Real.pi) =
        2 * Real.pi ^ 2 * ((((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ)) := by ring
    rw [this]
    have hpp : 0 ≤ 2 * Real.pi ^ 2 := by positivity
    calc 2 * Real.pi ^ 2 * ((((10 ^ 9 : ℕ) : ℝ) - 1) / ((10 ^ 9 : ℕ) : ℝ))
        ≤ 2 * Real.pi ^ 2 * 1 := mul_le_mul_of_nonneg_left hfrac hpp
      _ = 2 * Real.pi ^ 2 := by ring
  -- RHS: log 10⁹ > 20 since exp 20 < 10⁹
  have he : Real.exp 1 < 2.7182818286 := Real.exp_one_lt_d9
  have he20 : Real.exp 20 < ((10 ^ 9 : ℕ) : ℝ) := by
    have h20 : Real.exp 20 = Real.exp 1 ^ 20 := by
      rw [← Real.exp_nat_mul]; norm_num
    rw [h20]
    have h0 : 0 ≤ Real.exp 1 := (Real.exp_pos 1).le
    calc Real.exp 1 ^ 20 < (2.7182818286 : ℝ) ^ 20 := by gcongr
      _ < ((10 ^ 9 : ℕ) : ℝ) := by norm_num
  have hlog : (20 : ℝ) < Real.log ((10 ^ 9 : ℕ) : ℝ) := by
    rw [Real.lt_log_iff_exp_lt (by positivity)]; exact he20
  have hpi2 : Real.pi ^ 2 < 10 := by nlinarith
  have h3 : 2 * Real.pi ^ 2 < 20 := by linarith
  exact lt_of_le_of_lt hL (h3.trans hlog)

#check @confined_capacity_le_bekenstein
#check @casBroadcast_objectivity_confined
#check @casBroadcast_observers_le_energy_size
#check @hBek_fails_subwavelength
#check @species_violation
#print axioms casBroadcast_objectivity_confined
#print axioms species_violation

end PhysProof.QuantumDarwinism.RegionCapacityProbe
