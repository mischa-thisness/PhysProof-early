import PhysProof.Validation.CognitiveArchitectureTest

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope

open PhysProof

/-- Paper S2 figures, transcribed as ℚ defs (order-of-magnitude figures with no error
    bars: the s763 rule says ℚ def, not Measurement). -/
def schLifetime_s : ℚ := 3 * 10 ^ 9
def schNeurons : ℚ := 10 ^ 10
def schSynapsesPerNeuron : ℚ := 10 ^ 4
def schBitsPerSynapse : ℚ := 6
def schRawFraction : ℚ := 1 / 2
def schInputRate_bits_per_s : ℚ := 10 ^ 5

/-- The paper's storage arithmetic closes EXACTLY: lifetime × rate = half the capacity. -/
theorem schmidhuber_storage_exact :
    schLifetime_s * schInputRate_bits_per_s =
      schRawFraction * (schNeurons * schSynapsesPerNeuron * schBitsPerSynapse) := by
  norm_num [schLifetime_s, schInputRate_bits_per_s, schRawFraction, schNeurons,
    schSynapsesPerNeuron, schBitsPerSynapse]

/-- The paper's neuron figure lies BELOW the Azevedo 2009 interval already in the tree
    (86.1e9 ± 8.1e9): 10^10 < 78e9. -/
theorem schNeurons_below_azevedo_interval :
    (schNeurons : ℝ) < (brain_neuron_count.value : ℝ) - brain_neuron_count.uncertainty := by
  norm_num [schNeurons, brain_neuron_count]

/-- With the in-tree lower edge instead, the affordable rate is more than 7× the paper's. -/
theorem storage_rate_with_azevedo_lower_edge :
    7 * schInputRate_bits_per_s <
      schRawFraction * ((brain_neuron_count.value - brain_neuron_count.uncertainty) *
        schSynapsesPerNeuron * schBitsPerSynapse) / schLifetime_s := by
  norm_num [schInputRate_bits_per_s, schRawFraction, brain_neuron_count,
    schSynapsesPerNeuron, schBitsPerSynapse, schLifetime_s]

#print axioms schmidhuber_storage_exact
#print axioms schNeurons_below_azevedo_interval
#print axioms storage_rate_with_azevedo_lower_edge
end PhysProof.SchmidhuberScope
