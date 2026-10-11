# Causal physical memory evidence and its connection to PhysProof

## What does Nabavi et al. actually establish experimentally?

### Takeaway
Use this intervention study as the primary memory evidence. Distinguish the manipulated mechanism, physiological checks, and behavioral outcome.

### Cited Findings
Nabavi et al. (2014) studied **male rats**. In **12 animals**, an optically cued, shock-associated response—suppressed reward-lever pressing—was alternately removed/recovered by LTD/LTP twice. LTD used 900 pulses at 1 Hz; LTP used five 100-Hz trains. Controls included unpaired conditioning and failure of LTP alone to produce the response before learning. LTP also failed to reverse extinction. [Full primary paper, Figs. 1–3, 5 and Methods](https://tsienlab.ucsd.edu/Publications/Nabavi%202014%20Nature%20-%20Engineering%20a%20memory%20with%20LTD%20and%20LTP.pdf).

Physiological validation came from **parallel electrophysiology experiments**, not simultaneous synaptic readings from all 12 behaving animals: lateral-amygdala fEPSP slopes after control/LTD/LTP protocols were **102.2±5%, 82±8%, 118±9%** of baseline, respectively (mean±SEM; 10 experiments/10 rats, Fig. 4). Ex-vivo AMPA/NMDA response ratios were also measured. [Same paper, Figs. 1c and 4](https://tsienlab.ucsd.edu/Publications/Nabavi%202014%20Nature%20-%20Engineering%20a%20memory%20with%20LTD%20and%20LTP.pdf).

### Inferences
This supports causal control of learned response expression through synaptic plasticity. It does not establish that the complete memory was erased and recreated, or directly measure subjective pain. [Discussion](https://tsienlab.ucsd.edu/Publications/Nabavi%202014%20Nature%20-%20Engineering%20a%20memory%20with%20LTD%20and%20LTP.pdf).

### Gaps
Generalization to human autobiographical meaning, all intelligence, or moral judgment remains unsupported here. Report the verified sample sizes; do not present the measurements as a large replication programme.

## How does this connect to PhysProof without overstating validation?

### Takeaway
The neuroscience experiment establishes a causal biological mechanism in its studied task. PhysProof supplies an exact mathematical statement about retained information and prediction. Those are complementary evidence types, not one completed experimental formalization.

### Cited Findings
- The exact current theorem is `PhysProof.InformationTheory.CuriosityRewards.predictiveInfo_eq_expected_logLoss_saving`: a finite Bayesian mixture's predictive mutual information equals its expected improvement in future log loss after conditioning on a past observation. [Statement and proof](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean:495).
- Its expectation is under the learner's own mixture. `saving_negative_under_truth` demonstrates an actual-source counterexample, so model calibration cannot be inferred from the identity. [Counterexample](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean:1225).
- Current source search over `PhysProof/**/*.lean` for `Nabavi`, `nature13294`, `4210354`, `24896183`, `Engineering a memory`, `long.term potentiation`, `long.term depression`, `optogenetic`, and `engram` returned **no matches**. Searches of `PhysProof/Validation`, `PhysProof/Foundations`, and data JSONs likewise found no matching study. The existing [cognitive architecture benchmark](/home/mischa/projects/PhysProof/PhysProof/Validation/CognitiveArchitectureTest.lean) concerns other cognitive models and measurements.

### Inferences
**No Nabavi/optogenetic-engram domain benchmark was found in the current repository.** Call this newly researched external experimental support, not an experiment already encoded or derived in PhysProof. A future integration would need an explicit model of the intervention and measured endpoint, units and uncertainty, primary-source provenance, and a falsifier. Encoding the published number and checking its arithmetic alone would not prove the causal mechanism.

The appropriate mathematical translation is: if a retained variable `M` predicts a relevant future outcome `Y` in a calibrated finite model, then expected predictive benefit is `I(M;Y)` in logarithmic-loss units. Identifying synaptic changes with such an `M`, and identifying behavioral endpoints with welfare, require additional empirical modeling.

### Gaps
The theorem does not measure brain memory, validate the animal experiment, establish phenomenal pain, or derive ethics. No new Lean source, neuroscience benchmark, build, or experiment was created in this follow-up.

## What revised physical argument is warranted, and where does social coupling fit?

### Takeaway
Lead with causal intervention evidence. Keep the social-coupling study as context for interaction and pain modulation.

### Cited Findings
Goldstein et al. manipulated handholding/copresence and recorded EEG and reported pain in romantic partners. Their interbrain alpha–mu synchrony measure correlated with analgesia; synchrony itself was not independently manipulated. They used circular correlation, not an empirical estimate of Shannon mutual information. [Primary paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856497/).

### Inferences
**Revised argument:** Experience can alter a physical system in ways that causally alter its later learned behavior. PhysProof gives an information-theoretic account of why retained, relevant evidence can improve prediction, provided the model is adequate. An intelligence directed toward well-being can use such evidence to anticipate suffering. If two actions have identical other consequences and one adds suffering with expected weighted cost `λph>0`, the well-being objective selects the alternative. The ethical direction enters through `λ>0`; experimental neuroscience does not choose that weight for us.

Goldstein's result can illustrate a possible pathway by which supportive interaction affects pain reports. It cannot establish that brain synchrony is necessary for relief, that synchrony causes relief, that it measures shared semantic understanding, or that cruelty is impossible without mutual information. Those stronger claims would require additional manipulation and measurement. A correlation-based EEG result should not carry the main physical proof when a relevant intervention study is available.

### Gaps
The proposed operational reading of Spirit/soul/goodness remains an interpretation. To test a specific memory-to-care mechanism, preregister retained-versus-shuffled-memory predictions and a welfare-sensitive decision endpoint; measure held-out prediction and decision performance. Failure to improve the predicted endpoint challenges that application, while leaving the algebraic theorem intact.
