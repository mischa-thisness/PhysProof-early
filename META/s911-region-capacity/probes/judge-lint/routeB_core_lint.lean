import PhysProof.Linter
/-
ROUTE B probe 1 (s911 region-capacity): the arithmetic core.

Model: N carriers, carrier k confined to a cell of radius r k inside the
ball of radius R, with the ONE physics premise `floor : c / r k ≤ e k`
(localization-energy floor, state-independent). Everything below is
algebra + numerics; the physics lives only in `floor`.
-/
import Mathlib
import PhysProof.Physics.Quantum.BekensteinBound

set_option autoImplicit false

namespace PhysProof
namespace RegionCapacityProbe

/-- N confined carriers in a ball of radius `R`, localization constant `c`. -/
structure ConfinedCarriers (N : ℕ) (c : ℝ) where
  /-- Radius of the circumscribing ball (the Bekenstein region). -/
  R : ℝ
  /-- Confinement radius of carrier `k`'s cell. -/
  r : Fin N → ℝ
  /-- Expected energy of carrier `k` in the environment state (ground /
  rest / localization energy INCLUDED — Bekenstein's convention). -/
  e : Fin N → ℝ
  r_pos : ∀ k, 0 < r k
  /-- Embedding: every cell lies inside the ball. -/
  r_le_R : ∀ k, r k ≤ R
  /-- THE model premise: localization-energy floor. -/
  floor : ∀ k, c / r k ≤ e k

namespace ConfinedCarriers

variable {N : ℕ} {c : ℝ}

/-- Total energy of non-interacting carriers. -/
noncomputable def E (A : ConfinedCarriers N c) : ℝ := ∑ k, A.e k

/-- Energy floor of the whole array: E ≥ N·c/R. -/
theorem energy_ge (hc : 0 ≤ c) (A : ConfinedCarriers N c) :
    (N : ℝ) * (c / A.R) ≤ A.E := by
  unfold E
  have h : ∀ k ∈ (Finset.univ : Finset (Fin N)), c / A.R ≤ A.e k := fun k _ =>
    (div_le_div_of_nonneg_left hc (A.r_pos k) (A.r_le_R k)).trans (A.floor k)
  have := Finset.card_nsmul_le_sum Finset.univ A.e (c / A.R) h
  simpa [Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using this

/-- **The arithmetic core**: capacity N·L fits the Bekenstein budget of the
ball, for EVERY admissible (R, state), provided the species condition
L ≤ 2πc. -/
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

/-- The saturated configuration: every cell as large as the ball, every
carrier exactly at its floor (for the hard-wall model: the ground state). -/
noncomputable def saturated (N : ℕ) (c R : ℝ) (hR : 0 < R) :
    ConfinedCarriers N c where
  R := R
  r := fun _ => R
  e := fun _ => c / R
  r_pos := fun _ => hR
  r_le_R := fun _ => le_rfl
  floor := fun _ => le_rfl

/-- **The model can FAIL (species problem)**: if the per-carrier capacity
exceeds 2πc, the saturated (ground-state) configuration violates the
capacity inequality. So `capacity_le_bekenstein` is not true by
construction — the species condition is load-bearing. -/
theorem species_violation (hN : 0 < N) {R : ℝ} (hR : 0 < R)
    (L : ℝ) (hL : 2 * Real.pi * c < L) :
    ¬ ((N : ℝ) * L ≤ bekensteinBound R (saturated N c R hR).E) := by
  intro h
  have hEsat : (saturated N c R hR).E = (N : ℝ) * (c / R) := by
    simp [E, saturated, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  rw [hEsat] at h
  unfold bekensteinBound at h
  have key : 2 * Real.pi * R * ((N : ℝ) * (c / R)) = (N : ℝ) * (2 * Real.pi * c) := by
    field_simp
  rw [key] at h
  have hNpos : (0 : ℝ) < N := Nat.cast_pos.mpr hN
  have := mul_lt_mul_of_pos_left hL hNpos
  linarith

end ConfinedCarriers

/-! ## Numerics: which constants certify a qubit, and where it breaks -/

/-- Kato constant c = 2/π certifies the qubit: ln 2 ≤ 2π·(2/π) = 4. -/
theorem kato_species_ok : Real.log 2 ≤ 2 * Real.pi * (2 / Real.pi) := by
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have h4 : 2 * Real.pi * (2 / Real.pi) = 4 := by field_simp; ring
  rw [h4]
  have := Real.log_two_lt_d9
  linarith

/-- Hard-wall segment constant c = π/2 (ℓ ≤ 2R): ln 2 ≤ π². -/
theorem segment_species_ok : Real.log 2 ≤ 2 * Real.pi * (Real.pi / 2) := by
  have h1 := Real.log_two_lt_d9
  have h2 := Real.pi_gt_three
  nlinarith

/-- The segment model BREAKS for a 10⁵-fold degenerate fundamental mode:
ln(10⁵) > π² = 2π·(π/2). (Threshold d* = e^{π²} ≈ 19334.) -/
theorem segment_species_breaks :
    2 * Real.pi * (Real.pi / 2) < Real.log ((10 : ℝ) ^ 5) := by
  have hpi := Real.pi_lt_d4
  have hpi0 := Real.pi_pos
  -- log 10 > 2 because e² < 10.
  have he := Real.exp_one_lt_d9
  have hlog10 : 2 < Real.log 10 := by
    rw [Real.lt_log_iff_exp_lt (by norm_num)]
    have : Real.exp 2 = Real.exp 1 ^ 2 := by
      rw [← Real.exp_nat_mul]; norm_num
    rw [this]
    have h0 : 0 < Real.exp 1 := Real.exp_pos 1
    nlinarith
  rw [Real.log_pow]
  push_cast
  nlinarith

/-- End-to-end failure instance: one carrier with a 10⁵-fold degenerate
fundamental mode, cell = whole ball (ℓ = 2R), in its ground state —
the Bekenstein capacity inequality is FALSE there. -/
example : ¬ ((1 : ℕ) * Real.log ((10 : ℝ) ^ 5) ≤
    bekensteinBound 1 (ConfinedCarriers.saturated 1 (Real.pi / 2) 1 one_pos).E) := by
  have := ConfinedCarriers.species_violation (N := 1) (c := Real.pi / 2)
    Nat.one_pos one_pos _ segment_species_breaks
  simpa using this

/-- Positive instance: a qubit array at the Kato constant satisfies hBek
with L = ln 2 for EVERY admissible array. -/
example (N : ℕ) (A : ConfinedCarriers N (2 / Real.pi)) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound A.R A.E :=
  A.capacity_le_bekenstein (by positivity) _ kato_species_ok

#print axioms ConfinedCarriers.capacity_le_bekenstein
#print axioms ConfinedCarriers.species_violation
#print axioms kato_species_ok
#print axioms segment_species_breaks

end RegionCapacityProbe
end PhysProof

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
