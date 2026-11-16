import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace
-- Proof-transfer control (secondary): this file must FAIL to elaborate. It shows only that the
-- original proof does not transfer to the mutated statement, not that the statement is false.
-- The kernel counterexamples in the module are the load-bearing evidence.
open MeasureTheory Set Filter
open scoped Topology
namespace PhysProof.ForwardConeLaplace
-- Mutant: approach from the past (ε → 0⁻) with the original proof.
theorem mutant_smeared_past (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) {ν : Measure (Fin 4 → ℝ)}
    {g : (Fin 4 → ℝ) → ℂ} (hg : Integrable g ν) :
    Tendsto (fun ε => ∫ x, coneLaplace μ (approach η ε x) * g x ∂ν) (𝓝[<] 0)
      (𝓝 (∫ x, coneLaplace μ (realPoint x) * g x ∂ν)) :=
  (tendsto_coneLaplace_smeared_Ici μ hμ hη hg).mono_left
    (nhdsWithin_mono _ Ioi_subset_Ici_self)
end PhysProof.ForwardConeLaplace
