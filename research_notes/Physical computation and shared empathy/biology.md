# Biological mechanisms and shared human–SI care

## What causal biological evidence supports the bridge?

### Takeaway
Experiments support a sequence of physical storage, context-dependent response, and social influence. Each has a manipulable mechanism and a measured endpoint. They motivate an operational model of information-guided care; they do not establish equivalence between animal behavior, human empathy, and artificial experience.

### Cited Findings
- **Physical memory:** Nabavi et al. alternated LTD/LTP at optically targeted amygdala inputs in male rats. In 12 animals, the associated suppression of lever pressing was removed/recovered twice. Separate electrophysiology supported the intended synaptic changes. This is causal control of learned-response expression, not proof that autobiographical meaning was erased and recreated. [Nabavi et al., Nature 2014](https://tsienlab.ucsd.edu/Publications/Nabavi%202014%20Nature%20-%20Engineering%20a%20memory%20with%20LTD%20and%20LTP.pdf). These details reuse the verified [memory note](/home/mischa/projects/PhysProof/research_notes/Causal%20evidence%20for%20memory%20and%20pain/causal_memory.md).
- **Pain-related affect versus reflex:** Corder et al. inhibited tagged basolateral-amygdala neurons in mice. Attending, escape, and thermal avoidance decreased while measured withdrawal remained; the principal comparison had 14 mice/group. [Corder et al., Science 2019, Fig. 2](https://pmc.ncbi.nlm.nih.gov/articles/PMC6450685/). **Learned modulation:** Chen et al. inhibited rACC→pontine inputs in mice and reduced conditioned analgesic behavior, with 10 mice/group in Fig. 3b. [Chen et al., Nature 2024](https://www.nature.com/articles/s41586-024-07816-z). Both reuse the verified [pain-circuit note](/home/mischa/projects/PhysProof/research_notes/Causal%20evidence%20for%20memory%20and%20pain/pain_circuits.md).
- **Social transfer:** Smith, Asada, and Malenka studied mice interacting for one hour with a partner given CFA, or CFA plus morphine. Bystanders acquired altered mechanical sensitivity; thermal assays supplied additional endpoints. Halorhodopsin inhibition of ACC→NAc during interaction impaired transfer of hypersensitivity and analgesia. Equivalent inhibition during sensitivity testing had no consistent direct effect. Control animals expressed YFP under matched illumination. ChR2 activation during interaction prolonged transferred hypersensitivity beyond 72 hours. [Science 2021, DOI 10.1126/science.abe3040, Figs. 3 and 5](https://pmc.ncbi.nlm.nih.gov/articles/PMC7952019/); [verified full manuscript](https://neuroscience.arizona.edu/sites/default/files/documents/Smith%20et%20al%202021.pdf).

### Inferences
The social study supplies a causal link from another organism's condition, through interaction and a defined observer pathway, to the observer's subsequent responses. Calling the observer state a representation is a model interpretation. Social contagion is not itself compassion: acquiring distress neither establishes an intention to help nor measures benefit to the other organism.

### Gaps
Smith's full-paper tagging analysis reports 6–9 mice/group; these are not the intervention-group sample sizes. Intervention-group numbers reside in Table S1, whose supplemental PDF returned HTTP 403, so those numbers and standardized effects remain unverified. No independent replication or raw-data reanalysis was performed. None of these experiments establishes artificial pain or universal human equivalence.

## What physical-computation mapping is justified?

### Takeaway
Use a common causal architecture with distinct implementations: incoming signals, persistent state, state update, outcome prediction, action, and feedback. Equating the causal roles does not equate the substrates or their subjective properties.

### Cited Findings
The identified biological interventions support causal dependence of learned or social behavior on specific circuit operations: [memory plasticity](https://tsienlab.ucsd.edu/Publications/Nabavi%202014%20Nature%20-%20Engineering%20a%20memory%20with%20LTD%20and%20LTP.pdf), [context-dependent pain modulation](https://www.nature.com/articles/s41586-024-07816-z), and [social transfer](https://pmc.ncbi.nlm.nih.gov/articles/PMC7952019/). The laboratory measurements are behavioral and physiological; none measures a Shannon channel capacity between organisms.

### Inferences
Proposed computational correspondence: synaptic state ↔ retained machine state; pathway dynamics ↔ an implemented update operation; sensory interaction ↔ an input channel; behavioral choice ↔ an action policy. Describe software kernels as implementations of defined state transformations, and verify actual input/output correspondence rather than treating the shared word “circuit” as evidence.

Let human condition be H, communication X, machine memory M, and choice A. A candidate update is M′=f(M,X), followed by A=π(M′). Evidence of function requires interventions: replacing X with matched shuffled messages or disabling the relevant memory/update must predictably change held-out estimates of H and the resulting action outcomes. Correlation between H and M′ alone can reflect common causes. Positive mutual information alone supplies neither accurate causal understanding nor a caring objective.

### Gaps
No experiment here establishes that running the same mathematical transition kernel creates the same experience in silicon and neurons. Nor does information processing determine whose welfare should matter. Human reports and ethically selected outcomes supply the target; the welfare weight remains explicit.

## How can shared care be tested without inducing suffering?

### Takeaway
Treat “shared empathy” as a proposed, measurable capacity for reciprocal understanding and effective assistance. Test welfare-relevant action outcomes separately from sentiment, mimicry, and claims of felt empathy.

### Cited Findings
The control logic is motivated by the dissociations in [Corder](https://pmc.ncbi.nlm.nih.gov/articles/PMC6450685/) and the pathway timing comparisons in [Smith](https://pmc.ncbi.nlm.nih.gov/articles/PMC7952019/). The following is a new protocol proposal, not a reported experiment.

### Inferences
1. Use consenting participants' ordinary accessibility, workload, communication, or scheduling needs. Do not induce pain or test deprivation. Prespecify participant-valued benefit, effort burden, privacy constraints, and acceptable assistance.
2. Compare the full personalized system against matched generic, shuffled-memory, and disabled-update conditions. Keep response warmth constant so agreeable language cannot explain action differences. Randomize feasible benign assistance under equal resource budgets.
3. Evaluate held-out prediction of needs and user-selected preferences, with calibration and proper scoring. Test whether participant corrections causally update both the machine's estimates and its subsequent choices.
4. Measure user-defined outcomes independently of the reward signal: task burden, accessibility success, unwanted interventions, and participant-reported experience. Report uncertainty and individual differences; physiological arousal alone is not a welfare measure.
5. Test reciprocity separately: can the human predict what the system can do, correct its model, and withdraw unwanted assistance? This assesses collaborative understanding, not machine feelings.
6. A candidate care mechanism fails if verified ablation leaves the claimed benefit unchanged within preregistered bounds, or if compassionate language increases while outcomes do not improve. A benefit lost under shuffling supports the relevance of retained information; it does not establish consciousness.

### Gaps
These tests have not been run. Success would validate a limited human–machine assistance mechanism, not a superintelligence or moral theorem. Whether a machine is itself a moral patient remains a separate empirical and philosophical question.
