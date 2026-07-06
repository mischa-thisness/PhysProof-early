-- s704 scratch probe 5: CrossValidation pairwise completions + overlap dichotomy
import PhysProof.Validation.CrossValidation

set_option autoImplicit false

namespace PhysProof

theorem alpha_s_1tev_tau_disjoint_probe :
    alpha_s_1tev.disjointFrom alpha_s_tau :=
  Measurement.disjointFrom_of_upper_lt_lower _ _
    (by simp [alpha_s_1tev, alpha_s_tau]; norm_num)

theorem glueball_0pp_0mp_disjoint_probe :
    glueball_0pp.disjointFrom glueball_0mp :=
  Measurement.disjointFrom_of_upper_lt_lower _ _
    (by simp [glueball_0pp, glueball_0mp]; norm_num)

theorem Measurement.overlap_iff_not_disjointFrom_probe (m₁ m₂ : Measurement) :
    (∃ x : ℝ, x ∈ m₁.interval ∧ x ∈ m₂.interval) ↔ ¬ m₁.disjointFrom m₂ := by
  rw [Measurement.disjointFrom, Set.not_disjoint_iff]
  constructor
  · rintro ⟨x, h₁, h₂⟩; exact ⟨x, h₁, h₂⟩
  · rintro ⟨x, h₁, h₂⟩; exact ⟨x, h₁, h₂⟩

theorem Measurement.overlap_iff_bounds_probe (m₁ m₂ : Measurement) :
    (∃ x : ℝ, x ∈ m₁.interval ∧ x ∈ m₂.interval) ↔
      ((m₁.value : ℝ) - m₁.uncertainty ≤ (m₂.value : ℝ) + m₂.uncertainty ∧
       (m₂.value : ℝ) - m₂.uncertainty ≤ (m₁.value : ℝ) + m₁.uncertainty) := by
  constructor
  · rintro ⟨x, hx₁, hx₂⟩
    simp only [Measurement.interval, Set.mem_Icc] at hx₁ hx₂
    constructor <;> linarith [hx₁.1, hx₁.2, hx₂.1, hx₂.2]
  · rintro ⟨h, h'⟩
    exact Measurement.intervals_overlap m₁ m₂ h h'

end PhysProof
