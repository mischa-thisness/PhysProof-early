import DensityLeafDecay
noncomputable section
open MeasureTheory
namespace PhysProof.DensityRoute

/-- The task's statement, verbatim, discharged only by the compiled constant. -/
theorem pin_statement {κ : ℝ} {u : ℝ → E3 → ℝ} (hT : GaussianTransmutation κ u) {C : ℝ} (hC : ∀ t x, |u t x| ≤ C) {T' ε : ℝ} (hε : 0 < ε) {c₀ : E3} (hvan : ∀ t x, |t| < T' → ‖x - c₀‖ < ε → u t x = 0) {t : ℝ} (ht : |t| < T') (a : E3) : ∃ K l₀ : ℝ, 0 < l₀ ∧ ∀ l, l₀ ≤ l → |∫ y : E3, Real.exp (-l * ‖y‖ ^ 2) * (Real.exp (inner ℝ a y) * u t (c₀ + y))| ≤ K * Real.exp (-l * (T' - |t|) ^ 2) :=
  gaussian_decay_of_cylinder hT hC hε hvan ht a

/-- Instrument control: a sorry must show up as `sorryAx`. -/
theorem instrument_control : (1 : ℕ) = 2 := by sorry

#print axioms pin_statement
#print axioms gaussian_decay_of_cylinder
#print axioms instrument_control
end PhysProof.DensityRoute
