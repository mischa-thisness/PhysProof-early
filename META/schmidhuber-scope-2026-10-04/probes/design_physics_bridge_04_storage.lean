import PhysProof.Validation.CognitiveArchitectureTest
import PhysProof.Foundations.Awareness.Thermo

/-! Scoping file (2026-10-04), lens physics_bridge, candidate C3.
Paper S2 principle 1 ("Store everything") storage arithmetic, recomputed against
(a) measured neuroscience and (b) the two physical ceilings the project already
carries (Landauer, Bekenstein). Measurement discipline: a figure printed WITH an
uncertainty is used through its in-tree `Measurement`; a figure printed without one
is a named `ℚ` def whose docstring carries the source (the s763 rule).
Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

open PhysProof PhysProof.Awareness

/-! ### The paper's own figures (Schmidhuber 2009, J. SICE 48(1), S2; no error bars) -/
/-- "A human lifetime rarely lasts much longer than 3 × 10⁹ seconds." -/
def schLifetime_s : ℚ := 3 * 10 ^ 9
/-- "The human brain has roughly 10¹⁰ neurons" -/
def schNeurons : ℚ := 10 ^ 10
/-- "each with 10⁴ synapses on average" -/
def schSynapsesPerNeuron : ℚ := 10 ^ 4
/-- "each synapse can store at most 6 bits" -/
def schBitsPerSynapse : ℚ := 6
/-- "only half of the brain's capacity is used for storing raw data" -/
def schRawFraction : ℚ := 1 / 2
/-- "a rate of roughly 10⁵ bits/s" -/
def schInputRate_bits_per_s : ℚ := 10 ^ 5

/-- Storable lifelong rate (bits/s) from a synapse count, bits per synapse, the
    raw-data fraction and the lifetime. -/
def storableRate (synapses bitsPerSynapse rawFraction lifetime : ℚ) : ℚ :=
  rawFraction * (synapses * bitsPerSynapse) / lifetime

/-- The paper's arithmetic closes EXACTLY at 10⁵ bits/s. -/
theorem schmidhuber_storage_exact :
    storableRate (schNeurons * schSynapsesPerNeuron) schBitsPerSynapse schRawFraction
      schLifetime_s = schInputRate_bits_per_s := by
  norm_num [storableRate, schNeurons, schSynapsesPerNeuron, schBitsPerSynapse,
    schRawFraction, schLifetime_s, schInputRate_bits_per_s]

/-! ### Later figures printed WITHOUT uncertainties (ℚ defs, not Measurements) -/
/-- Bartol et al., eLife 4:e10778 (2015), doi 10.7554/eLife.10778: "a minimum of 26
    distinguishable synaptic strengths, corresponding to storing 4.7 bits of
    information at each synapse" (rat hippocampus; a minimum; no uncertainty). -/
def bartolBitsPerSynapse : ℚ := 47 / 10
/-- Zheng & Meister, arXiv:2408.10234v2: "the number of synapses (∼ 10¹⁴)"
    (order of magnitude; no uncertainty). -/
def zmSynapses : ℚ := 10 ^ 14
/-- Zheng & Meister, arXiv:2408.10234v2: "the information throughput of a human
    being is about 10 bits/s" (order of magnitude). -/
def zmBehaviourRate_bits_per_s : ℚ := 10
/-- Zheng & Meister, arXiv:2408.10234v2: "our sensory systems gather data at
    ∼ 10⁹ bits/s" (order of magnitude). -/
def zmSensoryRate_bits_per_s : ℚ := 10 ^ 9

/-- The paper's TOTAL synapse count agrees with the later order-of-magnitude
    figure: its low neuron count and high per-neuron synapse count cancel. -/
theorem sch_total_synapses_eq_zm : schNeurons * schSynapsesPerNeuron = zmSynapses := by
  norm_num [schNeurons, schSynapsesPerNeuron, zmSynapses]

/-- **Fragility.** Which factor one updates decides the verdict.
    (i) Update only the neuron count to the Azevedo 2009 lower edge (in-tree
        Measurement, 86.1 ± 8.1 billion) and keep 10⁴ synapses each: the storable
        rate is MORE than 7 × 10⁵ bits/s.
    (ii) Keep the total synapse count (10¹⁴) and update bits per synapse to
        Bartol's 4.7: the storable rate is BELOW the paper's 10⁵ (between 7 and
        8 × 10⁴). -/
theorem storage_rate_fragility :
    7 * schInputRate_bits_per_s <
        storableRate ((brain_neuron_count.value - brain_neuron_count.uncertainty) *
          schSynapsesPerNeuron) schBitsPerSynapse schRawFraction schLifetime_s ∧
    7 * 10 ^ 4 < storableRate zmSynapses bartolBitsPerSynapse schRawFraction schLifetime_s ∧
    storableRate zmSynapses bartolBitsPerSynapse schRawFraction schLifetime_s
      < schInputRate_bits_per_s := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [storableRate, schInputRate_bits_per_s, schRawFraction, brain_neuron_count,
      schSynapsesPerNeuron, schBitsPerSynapse, schLifetime_s, zmSynapses, bartolBitsPerSynapse]

/-- **"Store everything" lives in a window.** The storable rate is 10⁴ times the
    behavioural throughput and 10⁻⁴ times the sensory input: principle 1 holds for
    what a person does, and fails for what the receptors deliver, by four orders of
    magnitude each way (order-of-magnitude inputs; the equalities are between round
    figures and carry no more precision than they do). -/
theorem store_everything_window :
    zmBehaviourRate_bits_per_s * 10 ^ 4 = schInputRate_bits_per_s ∧
    schInputRate_bits_per_s * 10 ^ 4 = zmSensoryRate_bits_per_s := by
  constructor <;>
    norm_num [zmBehaviourRate_bits_per_s, schInputRate_bits_per_s, zmSensoryRate_bits_per_s]

/-! ### The physical ceilings do not bind -/

/-- The paper's lifelong raw history, in bits (3 × 10¹⁴). -/
def schLifetimeHistory_bits : ℚ := schLifetime_s * schInputRate_bits_per_s

/-- **Landauer does not bind.** Erasing the WHOLE lifelong history once at 310 K, at
    the Landauer floor (ln 2 upper bracket), costs under a microjoule — more than 16
    orders of magnitude below the brain's energy over the same lifetime, taken at
    the LOWER edge of the in-tree power Measurement (Herculano-Houzel 2012,
    20 ± 2 W). -/
theorem lifetime_history_landauer_does_not_bind :
    schLifetimeHistory_bits * (kB_J_per_K * 310 * ln2_ub) < 1 / 10 ^ 6 ∧
    10 ^ 16 * (schLifetimeHistory_bits * (kB_J_per_K * 310 * ln2_ub))
      < (brain_power_W.value - brain_power_W.uncertainty) * schLifetime_s := by
  constructor <;>
    norm_num [schLifetimeHistory_bits, schLifetime_s, schInputRate_bits_per_s, kB_J_per_K,
      ln2_ub, brain_power_W]

/-- **Bekenstein does not bind.** For ANY enclosing region of mass at least 1 kg and
    radius at least 5 cm (hypotheses, not measurements), the lifelong history is
    more than 27 orders of magnitude below the conservative Bekenstein bracket. -/
theorem lifetime_history_bekenstein_does_not_bind (mass_kg radius_m : ℚ)
    (hm : 1 ≤ mass_kg) (hr : 1 / 20 ≤ radius_m) :
    10 ^ 27 * schLifetimeHistory_bits
      < bekensteinCoef_lb_bits_per_kg_m * mass_kg * radius_m := by
  have h1 : bekensteinCoef_lb_bits_per_kg_m * 1 * (1 / 20)
      ≤ bekensteinCoef_lb_bits_per_kg_m * mass_kg * radius_m := by
    have hc : (0 : ℚ) ≤ bekensteinCoef_lb_bits_per_kg_m := by
      norm_num [bekensteinCoef_lb_bits_per_kg_m]
    have hm0 : (0 : ℚ) ≤ mass_kg := by linarith
    calc bekensteinCoef_lb_bits_per_kg_m * 1 * (1 / 20)
        ≤ bekensteinCoef_lb_bits_per_kg_m * mass_kg * (1 / 20) := by
          apply mul_le_mul_of_nonneg_right _ (by norm_num)
          exact mul_le_mul_of_nonneg_left hm hc
      _ ≤ bekensteinCoef_lb_bits_per_kg_m * mass_kg * radius_m := by
          apply mul_le_mul_of_nonneg_left hr (mul_nonneg hc hm0)
  have h2 : 10 ^ 27 * schLifetimeHistory_bits < bekensteinCoef_lb_bits_per_kg_m * 1 * (1 / 20) := by
    norm_num [schLifetimeHistory_bits, schLifetime_s, schInputRate_bits_per_s,
      bekensteinCoef_lb_bits_per_kg_m]
  linarith

/-- The dossier form: a brain-scale `ThermoAccounting` holding the paper's lifelong
    history is `WithinBekenstein`. (Mass and radius are DECLARED conservative lower
    values, in the `bfThermo` idiom; they are not measurements.) -/
def schBrainSubstrate : PhysicalSystem := ⟨Unit, id, 310⟩

def schBrainThermo : ThermoAccounting schBrainSubstrate where
  temperature_K := 310
  energyPerErasure_J := 1 / 10 ^ 15
  erasuresPerStep := 1
  storedBits := schLifetimeHistory_bits
  radius_m := 1 / 20
  mass_kg := 1
  temp_matches := by norm_num [schBrainSubstrate]

theorem schBrainThermo_withinBekenstein : WithinBekenstein schBrainThermo := by
  refine ⟨by norm_num [schBrainThermo], by norm_num [schBrainThermo], ?_⟩
  show schLifetimeHistory_bits ≤ bekensteinCoef_lb_bits_per_kg_m * 1 * (1 / 20)
  norm_num [schLifetimeHistory_bits, schLifetime_s, schInputRate_bits_per_s,
    bekensteinCoef_lb_bits_per_kg_m]

/-- **The hierarchy in one line.** anatomical capacity (what binds) ≪ lifetime
    Landauer budget in bits ≪ Bekenstein bracket: the constraint on principle 1 is
    the synapse count, not thermodynamics and not holography.
    `capacity < 10⁻¹⁶ × (energy / floor)` and `capacity < 10⁻²⁷ × Bekenstein`. -/
theorem store_everything_ceiling_hierarchy :
    10 ^ 16 * schLifetimeHistory_bits
        < (brain_power_W.value - brain_power_W.uncertainty) * schLifetime_s
            / (kB_J_per_K * 310 * ln2_ub) ∧
    10 ^ 27 * schLifetimeHistory_bits < bekensteinCoef_lb_bits_per_kg_m * 1 * (1 / 20) := by
  constructor <;>
    norm_num [schLifetimeHistory_bits, schLifetime_s, schInputRate_bits_per_s, kB_J_per_K,
      ln2_ub, brain_power_W, bekensteinCoef_lb_bits_per_kg_m]

#print axioms schmidhuber_storage_exact
#print axioms sch_total_synapses_eq_zm
#print axioms storage_rate_fragility
#print axioms store_everything_window
#print axioms lifetime_history_landauer_does_not_bind
#print axioms lifetime_history_bekenstein_does_not_bind
#print axioms schBrainThermo_withinBekenstein
#print axioms store_everything_ceiling_hierarchy

end PhysProof.SchmidhuberScope.PhysicsBridge
