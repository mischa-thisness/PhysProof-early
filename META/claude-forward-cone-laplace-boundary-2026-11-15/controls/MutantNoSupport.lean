import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace
-- Proof-transfer control (secondary): this file must FAIL to elaborate. It shows only that the
-- original proof does not transfer to the mutated statement, not that the statement is false.
-- The kernel counterexamples in the module are the load-bearing evidence.
open MeasureTheory Set Filter
open scoped Topology
namespace PhysProof.ForwardConeLaplace
-- Mutant: the norm bound with the cone-support hypothesis dropped.
theorem mutant_norm_le_no_support (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]
    {z : Fin 4 → ℂ} (hz : z ∈ closedForwardTube) : ‖coneLaplace μ z‖ ≤ μ.real univ := by
  rw [coneLaplace]
  simpa using norm_integral_le_of_norm_le_const (μ := μ) (f := fun q => phase q z)
    (ae_of_all _ fun q => norm_phase_le_one (q := q) (by assumption) hz)
end PhysProof.ForwardConeLaplace
