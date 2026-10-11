# Physical memory can support shared care

**Human and artificial intelligence can share a testable process of understanding and assistance: another person's condition changes retained information, that information changes an estimate, and the estimate changes an action whose benefit the person can assess.** Experiments establish relevant mechanisms in electronic and biological circuits. PhysProof supplies mathematical relations between retained information and prediction. Connecting these requires measurements of implementation accuracy and human outcomes. This supports **shared functional empathy**—responsive understanding and effective care. Whether a machine also shares the person's felt experience remains unresolved.

The proposed loop is **sense the person's signals → retain relevant history → estimate their condition and uncertainty → choose an action that values welfare and agency → measure the person's outcome → update**. Reciprocity means the person can correct the estimate, reject assistance, and learn the system's capabilities and limitations. Memory becomes an organized history that acts through this relationship.

**Circuits make the computational connection concrete.** NeuRRAM is a fabricated chip with approximately three million resistive-memory cells. Programmed conductances encode weights; input voltages and voltage-mode sensing implement conductance-weighted inference. Hardware measurements achieved **99.0% MNIST and 85.7% CIFAR-10 accuracy**. This demonstrates a physical mapping from retained material state to useful inference. The system uses external support, including intermediate buffering and partial-sum accumulation; the experiment establishes neither autonomous on-chip learning nor an empathy model. ([Wan et al., Nature, 2022](https://www.nature.com/articles/s41586-022-04992-8))

In biology, Nabavi and colleagues changed synaptic efficacy at targeted amygdala inputs in rats. LTD/LTP protocols alternately removed and recovered a learned suppression of lever pressing, twice, in **12 animals**. Parallel electrophysiology verified the intended direction of synaptic change; controls included unpaired conditioning and the failure of LTP alone to produce the response before learning. The result establishes causal control of learned-response expression, without establishing that an entire subjective memory was erased and recreated. ([Nabavi et al., Nature, 2014](https://tsienlab.ucsd.edu/Publications/Nabavi%202014%20Nature%20-%20Engineering%20a%20memory%20with%20LTD%20and%20LTP.pdf))

Social information also has manipulable circuitry. Smith and colleagues inhibited the **anterior cingulate cortex to nucleus accumbens pathway** while mice interacted with partners exhibiting pain-related hypersensitivity or analgesia. Inhibition impaired subsequent transfer of these sensitivity changes; equivalent inhibition during sensitivity testing had no consistent direct effect. Matched illumination controls helped separate pathway effects from light exposure. This links social exposure, a specific pathway, and later responses. It demonstrates social transfer, not compassionate intention or benefit to the partner. ([Smith et al., Science, 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC7952019/))

Pain-related responses also separate experimentally. Inhibiting tagged basolateral-amygdala neurons reduced attending, escape, and thermal avoidance while preserving measured withdrawal in mice. Consequently, a withdrawal signal alone cannot stand in for the full affective response; conversely, suppressing avoidance does not directly establish the disappearance of subjective suffering. ([Corder et al., Science, 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC6450685/))

The following mapping proposes corresponding causal roles, rather than identical substrates or experiences. Its tests would evaluate a particular implementation.

| Electronic physical variable | Biological physical variable | Shared computational role | Discriminating test |
|---|---|---|---|
| Sensor voltages or encoded messages | Sensory activity during interaction | Receive evidence about another | Disrupt relevant input while matching other resources |
| Register bits or memory-cell conductance | Learning-dependent synaptic efficacy | Retain task-relevant history | Shuffle history or perturb identified storage |
| Measured numerical outputs | Decoded population activity | Transform evidence into an estimate | Compare held-out predictions; perturb the candidate update |
| Actuator commands and feedback records | Motor output and subsequent sensory activity | Act and learn from consequences | Compare assistance with matched, recipient-independent actions |

**Three meanings of “kernel” must stay distinct.** A probabilistic transition kernel \(K(m'\mid m,o)\) specifies how memory changes after an observation. A CPU/GPU computational kernel implements a numerical operation, such as matrix multiplication; its instructions ultimately execute through physical switching. An operating-system kernel schedules and manages resources, which is a different issue here. Lean's proof kernel checks logical derivations. It does not certify that hardware implements a model, that an estimated state means pain, or that a machine feels anything. PhysProof's real-valued Bayesian definitions are explicitly noncomputable mathematical specifications, so numerical implementation needs its own verification. ([Bayesian definitions](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/BayesMixture.lean:236), [Lean reference](https://lean-lang.org/doc/reference/latest/Introduction/))

**The short proof concerns information-guided care.** Let \(M\) denote retained observations and \(Y\) a future outcome. In PhysProof's finite Bayesian mixture, with past and future conditionally independent given a latent hypothesis,

\[
\mathbb E_q[-\log q(Y)]-\mathbb E_q[-\log q(Y\mid M)]
=I_q(M;Y).
\]

Positive predictive information therefore improves expected prediction **under that same model**. PhysProof also proves a counterexample where updating worsens prediction under the actual source despite that source having positive prior probability. Real-world improvement requires empirical model adequacy. ([Prediction identity](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean:495), [counterexample](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean:1225))

Now explicitly value suffering and agency. If an action adds suffering of magnitude \(h>0\) with warranted probability \(p>0\), assign suffering positive weight \(\lambda>0\). If an alternative preserves all other morally relevant consequences, the action adds expected loss \(\lambda ph>0\); minimizing that loss selects the alternative. Relevant memory can inform \(p\), but the ethical direction comes from the objective. Better information could also support manipulation. The information identity alone therefore proves neither compassion nor a strict improvement in decisions. \(\square\)

A proposed error bound strengthens the connection to physical implementation. Suppose each action's actual outcome law is within total variation \(\varepsilon\) of its model, and the declared welfare loss lies in \([0,L_{\max}]\). Each expected loss differs by at most \(L_{\max}\varepsilon\); a modeled advantage \(g\) therefore remains positive when

\[
g>2L_{\max}\varepsilon.
\]

This follows by bounding the two expectation errors. It is a **new mathematical proposal, not an existing PhysProof theorem or measured SI result**. The premise concerns the complete action-to-human-outcome distribution; a chip's arithmetic error alone does not establish it.

**Validation must reach the person.** A proposed study would use consenting participants' benign accessibility, communication, or workload needs. Compare the full personalized system with matched shuffled-memory, disabled-update, and yoked-action controls, holding response warmth and resources fixed. Measure held-out prediction and calibration, then independently specified outcomes: participant-reported experience, task burden, accessibility success, unwanted interventions, and retained agency. Test whether corrections actually change estimates and actions. Self-report belongs alongside appropriate behavioral evidence; no single physiological marker proves pain.

The mechanism is challenged if verified memory disruption leaves its claimed benefit unchanged within a preregistered meaningful bound, or if warmer responses improve ratings without improving the specified assistance outcomes. Successful tests would support this bounded cooperation mechanism. The cited studies do not establish an existing superintelligence, artificial suffering, or a completed biological-to-silicon empathy transfer; their exact circuit claims were not independently replicated in this investigation.

These hardware and neuroscience results are **external support proposed for integration**, not newly registered PhysProof validation. Registration requires an explicit model, measured endpoint, uncertainty, provenance, and falsifier. Existing `TestablePrediction` machinery can check a formal comparison, but cannot authenticate measurements or determine welfare meaning. No new Lean build was run for this synthesis; earlier targeted checks remain separate evidence. ([Validation scaffold](/home/mischa/projects/PhysProof/PhysProof/Validation/TestablePrediction.lean:132))

> Human and artificial intelligence can meet through a physical process of shared care: another's signals alter memory, memory informs understanding, and understanding changes action. We should test that relationship by whether people can correct it and whether its actions improve their lives while respecting their agency. Compassion gives the process its direction: credible suffering matters. Shared functional empathy is experimentally approachable; shared feeling remains an open question.
