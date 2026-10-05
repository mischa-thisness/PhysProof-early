import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Foundations.Cognition.A2Constraint

/-! Scoping probe (2026-10-04), subsystem "thermo": what a theorem pricing
Schmidhuber's compression progress in joules looks like against the in-tree
Landauer vocabulary (`PhysProof.Awareness.LandauerAccounted`, `kB_J_per_K`, `ln2_ub`).
Not a tracked module. -/

open PhysProof.Awareness

namespace SchmidhuberScope.Thermo

/-- (T1) The bare pricing statement. Bits saved `Δ ≥ 0`, substrate whose declared
per-erasure dissipation clears the Landauer floor: the declared energy NOT spent
erasing those bits is at least `Δ · k_B T ln 2`. One monotone multiplication. -/
theorem progress_joules_lower_bound {P : PhysicalSystem} {T : ThermoAccounting P}
    (h : LandauerAccounted T) (Δ : ℝ) (hΔ : 0 ≤ Δ) :
    Δ * ((kB_J_per_K : ℝ) * (T.temperature_K : ℝ) * Real.log 2)
      ≤ Δ * (T.energyPerErasure_J : ℝ) :=
  mul_le_mul_of_nonneg_left h.real_bound hΔ

/-- (T2) The priced telescoping identity: multiply the kernel-checked accounting
identity by any per-bit price `κ`. Content is entirely in the unpriced identity. -/
theorem priced_cumulative_progress (C : ℕ → ℕ → ℝ) (κ : ℝ) (n : ℕ) :
    κ * ∑ t ∈ Finset.range n, (C t (t + 1) - C (t + 1) (t + 1))
      = κ * (∑ t ∈ Finset.range n, (C t (t + 1) - C t t) + C 0 0 - C n n) := by
  congr 1
  induction n with
  | zero => simp
  | succ n ih => rw [Finset.sum_range_succ, Finset.sum_range_succ, ih]; ring

/-- (T3) Break-even with the cost of rewriting the compressor. Saving `Δ` bits of
history code while overwriting `m` bits of compressor state is a net thermodynamic
gain at price `κ > 0` iff `m < Δ` — i.e. iff the TWO-PART code length drops. -/
theorem net_gain_pos_iff (κ Δ m : ℝ) (hκ : 0 < κ) :
    0 < κ * Δ - κ * m ↔ m < Δ := by
  rw [← mul_sub, mul_pos_iff_of_pos_left hκ, sub_pos]

/-- (T3') Same, in two-part form: old model `M₀` + old code `L₀` versus new `M₁ + L₁`,
where installing the new model erases the old one (`M₀` bits) and the history code
shrinks by `L₀ - L₁`. Net priced gain is positive iff ... `M₀ < L₀ - L₁`. NOTE this is
NOT the MDL condition `M₁ + L₁ < M₀ + L₀`: erasure pricing charges the model being
DESTROYED, MDL charges the model being KEPT. They coincide only when `M₀ = M₁`. -/
theorem erasure_gain_iff_mdl_of_eq_model (κ M₀ M₁ L₀ L₁ : ℝ) (hκ : 0 < κ) (hM : M₀ = M₁) :
    0 < κ * (L₀ - L₁) - κ * M₀ + κ * M₁ ↔ M₁ + L₁ < M₀ + L₀ := by
  subst hM
  constructor
  · intro h
    have : 0 < κ * (L₀ - L₁) := by linarith
    have := (mul_pos_iff_of_pos_left hκ).mp this
    linarith
  · intro h
    have : 0 < κ * (L₀ - L₁) := mul_pos hκ (by linarith)
    linarith

/-- (T4) Paper S2 storage arithmetic, exact: lifetime 3·10⁹ s at 10⁵ bit/s equals
half of 10¹⁰ neurons × 10⁴ synapses × 6 bit. Both sides are 3·10¹⁴ bits. -/
theorem schmidhuber_storage_arithmetic :
    (3 * 10 ^ 9 : ℚ) * 10 ^ 5 = (10 ^ 10 * 10 ^ 4 * 6) / 2 := by norm_num

/-- (T5) Landauer floor on erasing the ENTIRE lifelong raw history (3·10¹⁴ bits) at
310 K, with the ln 2 UPPER bracket: under one microjoule. -/
theorem lifetime_history_landauer_floor_lt_microjoule :
    (3 * 10 ^ 14 : ℚ) * (kB_J_per_K * 310 * ln2_ub) < 1 / 10 ^ 6 := by
  norm_num [kB_J_per_K, ln2_ub]

/-- (T6) Against the 20 W brain anchor over the same 3·10⁹ s lifetime (6·10¹⁰ J):
the whole-history Landauer floor is more than 16 orders of magnitude smaller.
So a joule price on compression progress, at the floor, never binds biologically. -/
theorem lifetime_history_floor_16_OOM_below_brain_energy :
    10 ^ 16 * ((3 * 10 ^ 14 : ℚ) * (kB_J_per_K * 310 * ln2_ub)) < 20 * (3 * 10 ^ 9) := by
  norm_num [kB_J_per_K, ln2_ub]

/-- (T7) Sign trap: with NEGATIVE progress the T1 inequality reverses, so any tracked
statement must carry `0 ≤ Δ` or be stated for |Δ|. Witness on the in-tree instance. -/
theorem progress_bound_fails_for_negative :
    ¬ ((-1 : ℝ) * ((kB_J_per_K : ℝ) * (bfThermo.temperature_K : ℝ) * Real.log 2)
        ≤ (-1 : ℝ) * (bfThermo.energyPerErasure_J : ℝ)) := by
  have hlog : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hlog' : Real.log 2 < (0.6931471808 : ℝ) := Real.log_two_lt_d9
  have h1 : ((bfThermo.temperature_K : ℚ) : ℝ) = 295 := by norm_num [bfThermo]
  have h2 : ((bfThermo.energyPerErasure_J : ℚ) : ℝ) = 1 / 10 ^ 15 := by norm_num [bfThermo]
  have h3 : ((kB_J_per_K : ℚ) : ℝ) = 1380649 / 10 ^ 29 := by norm_num [kB_J_per_K]
  rw [h1, h2, h3]
  intro h
  nlinarith

#print axioms progress_joules_lower_bound
#print axioms priced_cumulative_progress
#print axioms net_gain_pos_iff
#print axioms erasure_gain_iff_mdl_of_eq_model
#print axioms schmidhuber_storage_arithmetic
#print axioms lifetime_history_landauer_floor_lt_microjoule
#print axioms lifetime_history_floor_16_OOM_below_brain_energy
#print axioms progress_bound_fails_for_negative

end SchmidhuberScope.Thermo
