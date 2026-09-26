/-
ROUTE B probe 2 (s911 region-capacity): compose the Route-B hBek discharge
with objectivity_geometrically_bounded on a REAL QDarwinismSetup
(casBroadcastSetup N, ClassicalBroadcast.lean), discharging hsys, hAL,
hcap, hne from in-tree theorems. The ConfinedCarriers block is copied
verbatim from routeB_core.lean (probes cannot import each other).
-/
import Mathlib
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace RegionCapacityProbe

structure ConfinedCarriers (N : ℕ) (c : ℝ) where
  R : ℝ
  r : Fin N → ℝ
  e : Fin N → ℝ
  r_pos : ∀ k, 0 < r k
  r_le_R : ∀ k, r k ≤ R
  floor : ∀ k, c / r k ≤ e k

namespace ConfinedCarriers

variable {N : ℕ} {c : ℝ}

noncomputable def E (A : ConfinedCarriers N c) : ℝ := ∑ k, A.e k

theorem energy_ge (hc : 0 ≤ c) (A : ConfinedCarriers N c) :
    (N : ℝ) * (c / A.R) ≤ A.E := by
  unfold E
  have h : ∀ k ∈ (Finset.univ : Finset (Fin N)), c / A.R ≤ A.e k := fun k _ =>
    (div_le_div_of_nonneg_left hc (A.r_pos k) (A.r_le_R k)).trans (A.floor k)
  have := Finset.card_nsmul_le_sum Finset.univ A.e (c / A.R) h
  simpa [Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using this

theorem capacity_le_bekenstein (hc : 0 ≤ c) (A : ConfinedCarriers N c)
    (L : ℝ) (hLc : L ≤ 2 * Real.pi * c) :
    (N : ℝ) * L ≤ bekensteinBound A.R A.E := by
  rcases Nat.eq_zero_or_pos N with hN | hN
  · subst hN
    simp [E, bekensteinBound]
  · have hR : 0 < A.R := lt_of_lt_of_le (A.r_pos ⟨0, hN⟩) (A.r_le_R ⟨0, hN⟩)
    have hE := energy_ge hc A
    have hN' : (0 : ℝ) ≤ N := Nat.cast_nonneg N
    have key : 2 * Real.pi * A.R * ((N : ℝ) * (c / A.R)) =
        (N : ℝ) * (2 * Real.pi * c) := by
      field_simp
    unfold bekensteinBound
    calc (N : ℝ) * L ≤ (N : ℝ) * (2 * Real.pi * c) :=
          mul_le_mul_of_nonneg_left hLc hN'
      _ = 2 * Real.pi * A.R * ((N : ℝ) * (c / A.R)) := key.symm
      _ ≤ 2 * Real.pi * A.R * A.E := by
          apply mul_le_mul_of_nonneg_left hE
          have := Real.pi_pos
          positivity

end ConfinedCarriers

theorem kato_species_ok : Real.log 2 ≤ 2 * Real.pi * (2 / Real.pi) := by
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have h4 : 2 * Real.pi * (2 / Real.pi) = 4 := by field_simp; ring
  rw [h4]
  have := Real.log_two_lt_d9
  linarith

open QuantumDarwinism

/-- hcap for the classical broadcast at L = S(mixedQubit): S_F ≤ |F|·L. -/
theorem casBroadcast_cap (N : ℕ) (F : Finset (Fin N)) :
    (casBroadcastSetup N).S_fragment F ≤
      (F.card : ℝ) * vonNeumannEntropy mixedQubit := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  change (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) ≤
    (F.card : ℝ) * vonNeumannEntropy mixedQubit
  by_cases hFe : F = ∅
  · subst hFe
    rw [if_pos rfl]
    exact mul_nonneg (Nat.cast_nonneg _) hS.le
  · have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
      exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
    rw [if_neg hFe]
    nlinarith

/-- hne for the classical broadcast: any singleton meets the threshold. -/
theorem casBroadcast_ne (N : ℕ) (hN : 1 ≤ N) (δ : ℝ) (hδ0 : 0 ≤ δ) :
    ∃ F : Finset (Fin N),
      fragmentMutualInfo (casBroadcastSetup N) F ≥
        (1 - δ) * (casBroadcastSetup N).system_entropy := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
  rw [casBroadcast_plateau N _ (Finset.singleton_ne_empty _)]
  change vonNeumannEntropy mixedQubit ≥ (1 - δ) * vonNeumannEntropy mixedQubit
  nlinarith

/-- **Route B headline**: the objectivity bound for N classical-broadcast
agent qubits carried by N confined carriers inside a ball — hBek is
DISCHARGED by the localization floor + species condition, and hsys, hAL,
hcap, hne by in-tree theorems. The only premise left is the physics one
(inside `A : ConfinedCarriers N c`) plus the species inequality. -/
theorem casBroadcast_objectivity_confined (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    {c : ℝ} (hc : 0 ≤ c) (hspecies : Real.log 2 ≤ 2 * Real.pi * c)
    (A : ConfinedCarriers N c) :
    redundancy (casBroadcastSetup N) δ *
        ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound A.R A.E := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  exact objectivity_geometrically_bounded hN (casBroadcastSetup N) δ hδ1 hS
    (vonNeumannEntropy mixedQubit) hS (casBroadcast_arakiLieb N)
    (casBroadcast_cap N) (casBroadcast_ne N hN δ hδ0) A.R A.E
    (A.capacity_le_bekenstein hc _ (by rw [vonNeumannEntropy_mixedQubit]; exact hspecies))

/-- Closed, Kato-constant form with the exact redundancy R_δ = N and
S = ln 2 substituted: N·(1-δ)·ln 2 ≤ 4π·R·E for EVERY admissible array. -/
theorem casBroadcast_confined_kato (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (A : ConfinedCarriers N (2 / Real.pi)) :
    (N : ℝ) * ((1 - δ) * Real.log 2) ≤ 4 * Real.pi * A.R * A.E := by
  have h := casBroadcast_objectivity_confined N hN δ hδ0 hδ1
    (by positivity) kato_species_ok A
  rw [casBroadcast_redundancy N hN δ hδ0 hδ1] at h
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 := by
    change vonNeumannEntropy mixedQubit = Real.log 2
    exact vonNeumannEntropy_mixedQubit
  rw [hS] at h
  have hunf : 2 * bekensteinBound A.R A.E = 4 * Real.pi * A.R * A.E := by
    unfold bekensteinBound; ring
  linarith

/-- Degenerate-model check: the Kato floor ALONE already gives
4πRE ≥ 8N, so the instance is honest-but-loose (slack ≥ 8/ln 2 ≈ 11.5 at
δ = 0): non-gravitating matter sits far below the Bekenstein ceiling
(only black holes saturate it — cf. BekensteinTest.bekenstein_saturation). -/
theorem kato_floor_slack (N : ℕ) (A : ConfinedCarriers N (2 / Real.pi)) :
    8 * (N : ℝ) ≤ 4 * Real.pi * A.R * A.E := by
  have h := A.capacity_le_bekenstein (by positivity) 4 (by
    have : 2 * Real.pi * (2 / Real.pi) = 4 := by
      field_simp; ring
    rw [this])
  unfold bekensteinBound at h
  linarith

#print axioms casBroadcast_objectivity_confined
#print axioms casBroadcast_confined_kato
#print axioms kato_floor_slack

end RegionCapacityProbe
end PhysProof
