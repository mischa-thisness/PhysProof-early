import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace
-- Proof-transfer control (secondary): this file must FAIL to elaborate. It shows only that the
-- original proof does not transfer to the mutated statement, not that the statement is false.
-- The kernel counterexamples in the module are the load-bearing evidence.
open MeasureTheory Set Filter
open scoped Topology
namespace PhysProof.ForwardConeLaplace
-- Mutant: differentiability claimed on the closed tube with the original proof.
theorem mutant_hasFDerivAt_closed (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ closedForwardTube) : HasFDerivAt (coneLaplace μ) (coneLaplaceDeriv μ z) z := by
  have hz0 : 0 < margin (imPart z) := (mem_forwardTube_iff z).1 hz
  exact coneLaplace_hasFDerivAt μ hμ ((mem_forwardTube_iff z).2 hz0)
end PhysProof.ForwardConeLaplace
