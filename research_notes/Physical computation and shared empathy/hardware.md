# Physical computation as a bridge to shared empathy

## What hardware experiments establish the physical realization of memory and inference?

### Takeaway
Two fabricated chips supply direct evidence that retained material states implement predictive computations. Their benchmarks concern inference accuracy and computational cost; empathy would be a further application requiring its own validation.

### Cited Findings
- **Wan et al., Nature 2022, NeuRRAM:** 48 compute cores contain about three million resistive-memory cells. Programmed conductance differences encode signed weights; voltage pulses supply inputs. Voltage-mode sensing produces a conductance-weighted average, followed by digitization and normalization compensation. Entire test-set hardware measurements yielded **99.0% MNIST**, **85.7% CIFAR-10**, and **84.7% Google speech-command accuracy**. The useful causal mapping is material conductance → numerical weights → measured inference output. Limits: an external FPGA supplies intermediate buffers and partial-sum accumulation; peak efficiency excludes intermediate transfers. Noise-aware training and calibration are needed; this does not demonstrate autonomous on-chip learning. [Primary open-access paper, architecture, circuit and co-optimization sections](https://www.nature.com/articles/s41586-022-04992-8).
- **Le Gallo et al., Nature Electronics 2023, HERMES:** 64 cores combine phase-change memory with digital processing. The authors' full manuscript reports **92.81% CIFAR-10 accuracy versus 93.67% software**, with error bars across ten inference runs. Inference accuracy uses four-phase operation: **16.1 TOPS and 2.48 TOPS/W** at peak matrix-vector utilization. The larger **63.1 TOPS/9.76 TOPS/W** numbers describe a different, one-phase mode. Individual measured operations include a ResNet-9 layer input at **1.52 µs/1.51 µJ**, and an LSTM timestep at **1.43 µs/5.24 µJ**. Layer-to-layer transport uses an external FPGA; some pooling/embedding operations remain software. These layer measurements are not whole-application energy claims. [Primary author manuscript, Sections V–VI, Table 1 and Figure 3](https://arxiv.org/html/2212.02872v1); [published abstract confirming mode-dependent throughput](https://research.ibm.com/publications/a-64-core-mixed-signal-in-memory-compute-chip-based-on-phase-change-memory-for-deep-neural-network-inference).

### Inferences
- Physical hardware can execute information-processing roles relevant to a care system. The demonstrations justify a hardware feasibility bridge, not a demonstrated empathetic superintelligence.
- Two distinct memory materials implementing related mathematical operations support abstraction across implementations. They do not establish equivalence of subjective experience across implementations.

### Gaps
- Neither experiment measures suffering, moral judgment, empathy, or consciousness. Neither tests the proposed human–SI interaction.
- Stored weights and recurrent state provide parameter memory and computational history. They do not by themselves establish autobiographical recollection or the first-person character of lived memory.

## How can circuits and computational kernels carry meaningful welfare information?

### Takeaway
Use explicit encodings and tests linking circuit states to observed variables. A conductance has no intrinsic label meaning “pain”; its interpretation comes from an encoding, measurements, training and validation.

### Cited Findings
- NeuRRAM directly checks ideal versus measured matrix-vector outputs; its voltage-mode readout differs from the textbook current-summing crossbar. Avoid explaining its specific circuit as though it directly reads summed currents. [Primary paper, Figure 3 and voltage-mode sensing section](https://www.nature.com/articles/s41586-022-04992-8).

### Inferences
Proposed implementation mapping, rather than an empirical result:

1. **Encoding:** measurements and testimony become numerical observations `o`; recorded history becomes `m`; model parameters become circuit-held weights.
2. **Computation:** a numerical kernel such as `z = W x + b` becomes voltage/current switching, charge integration and conversion, or digital multiply–accumulate operations. A Bayesian update additionally needs likelihood evaluation and normalization; a matrix product alone is not Bayes' rule.
3. **Decoding:** numerical output becomes an estimate `q(suffering | o,m)`, with explicit population, calibration and uncertainty requirements.
4. **Decision:** an independently declared welfare objective ranks available interventions by expected consequences. Extra information does not create that objective.
5. **Control:** selected action changes the person's environment; new observations close the loop.

Distinguish three meanings of kernel: a **computational kernel** performs a numerical operation; an **OS kernel** manages execution/resources; Lean's **proof kernel** checks formal derivations. A checked information theorem does not certify the circuit implementation, semantic labels, probability calibration, or actual relief.

### Gaps
No universal physical decoder establishes suffering from an arbitrary circuit state. Engineering a damage detector or “nociceptor” establishes a protective signal-response function, not a felt unpleasant experience. Functional empathic control means tracking another's needs and effectively responding; conscious empathy adds a separate experiential claim.

## What would test shared human–SI empathy rather than merely demonstrate computation?

### Takeaway
Test a complete causal chain: **perception → retained history → calibrated estimation → welfare-directed action → human outcome → feedback**. This is a proposed study, not completed validation.

### Cited Findings
- The hardware experiments above show that some necessary computation is physically realizable. They provide no results for this proposed empathy test.

### Inferences
Preregister the task, population, human-valued outcome and uncertainties, then compare these interventions:

- **Retained history versus shuffled/mismatched history:** Does correct personal history improve held-out prediction and the recipient's outcome? Keep model size and available bandwidth matched.
- **Intact versus interrupted/delayed communication:** Does access to the person's current correction change estimates and beneficial actions? Check whether relevant information is lost rather than merely reducing total computational resources.
- **Reliable versus scripted false reports:** On controlled synthetic examples with known state, does the agent assess evidence reliability rather than mechanically echo words? This is not a human pain lie detector; clinical disagreement is not ground truth that a report is false.
- **Active versus sham/yoked action:** With consent and an appropriate benign task, compare the chosen assistance against a matched action unrelated to that recipient's current need. Measure independently specified relief and functioning, including the recipient's assessment—not only the agent's own predicted reward.
- **Reciprocal correction:** Can the human identify and correct an SI misunderstanding, and does the SI communicate its uncertainty and revise action? This operationalizes shared understanding without requiring identical experiences.

### Gaps
Better inference without better human outcomes fails the proposed functional-empathy claim. Successful outcomes support this particular control loop, not consciousness, general benevolence, or substrate-independent moral patienthood. An ethical objective and its legitimate specification remain explicit premises. No Lean files or existing reports were changed and no builds were run in this strand.
