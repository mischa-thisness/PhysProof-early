import DensityLeafLerch

noncomputable section
open MeasureTheory Filter
open scoped Nat Topology

namespace PhysProof.DensityRoute

theorem assigned_statement {g : E3 → ℝ} (hg : Continuous g) (hint : ∀ l : ℝ, 0 < l → Integrable (fun x => Real.exp (-l * ‖x‖ ^ 2) * g x)) {D K l₀ : ℝ} (hl₀ : 0 < l₀) (hdecay : ∀ l, l₀ ≤ l → |∫ x, Real.exp (-l * ‖x‖ ^ 2) * g x| ≤ K * Real.exp (-l * D ^ 2)) {R : ℝ} (hR0 : 0 ≤ R) (hR : R < D) : ∫ x in Metric.closedBall (0 : E3) R, g x = 0 :=
  closedBall_integral_eq_zero_of_gaussian_decay hg hint hl₀ hdecay hR0 hR

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let a := env.find? ``assigned_statement
  let b := env.find? ``closedBall_integral_eq_zero_of_gaussian_decay
  match a, b with
  | some a, some b =>
      logInfo m!"raw Expr types equal: {a.type == b.type}; isTheorem: {b.isTheorem}"
  | _, _ => throwError "constant missing"

#print axioms closedBall_integral_eq_zero_of_gaussian_decay
end PhysProof.DensityRoute
