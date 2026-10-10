# The Heritable Whole

A causal framework for computational life

PhysProof research synthesis · prepared with Codex
Version 1.0 · 9 October 2026 · Theory and research proposal

## Abstract

Self-reproducing programs make the origins of organized complexity experimentally accessible, but their interpretation depends on which event an experiment explains. Discovery of a reproducer, its establishment in a population, functional dependence among components, and transmission of that dependence are distinct outcomes. A recent reassessment of BFF computational soups exposes the consequence: interventions that suppress population takeover need not prevent replicators from appearing. We develop an intervention-based framework for **hereditary integration**, defined relative to an explicit environment, resource budget, lineage rule, and transmission bottleneck. Its operational signature combines functional loss under controlled separation, recovery under reassembly, and retention of that signature in descendants, with lineage-ablation controls for the inherited contribution. Four elementary propositions establish limits on common inferences: success probabilities factor only for explicitly nested events; an abundance trajectory need not identify an integration mechanism; cloning need not increase per-genotype complexity; and fixed tape capacity bounds instantaneous configurations. The contribution is a synthesis and proposed experimental contract, rather than a new universal law of life. We connect it to organelle integration and genetic domestication while distinguishing ancestry from present dependence, and specify experiments that could reject its usefulness. The accompanying visual laboratories illustrate assumptions and counterexamples; they contain no new BFF measurements. Existing PhysProof declarations delimit the formalization path but do not yet verify this framework. The central proposal is that a candidate evolutionary whole should be assessed by the causal organization its descendants reconstruct, with the resources enabling that reconstruction counted explicitly.

**Keywords:** artificial life; hereditary integration; symbiogenesis; causal intervention; replication; evolutionary individuality; formal verification.

## 1. When does an association become a whole?

A program can copy itself without solving a new problem. A successful lineage can replace its competitors without acquiring new functional parts. Two components can perform better together without transmitting their association to descendants. These possibilities complicate a compelling question: under what conditions does interaction produce a new, heritable unit of organization?

Blaise Agüera y Arcas's Big Think interview motivates the question through computational life, biological integration, and human–AI relationships. Its proposed definition of life and its claims about AGI and consciousness combine scientific, definitional, and philosophical commitments. We treat the interview as an agenda for investigation. The intake identifies thirteen attributed claims, using the publisher's transcript and chapter navigation; it does not supply synchronized captions or audio verification. [1](#ref-1), [2](#ref-2)

Our thesis is narrower and experimentally actionable: **the evidence for a heritable whole should track the transmission of a causal dependency, not merely the transmission of material or an increase in abundance.** The same inherited bytes can be functionally irrelevant; the same functional partnership can be rebuilt from fresh environmental partners; the same population curve can arise through different mechanisms. A useful account must declare which of these it measures.

This question belongs to an established intellectual tradition. Lewontin separated variation, differential reproductive success, and inheritance in analyzing selection. Szathmáry and Maynard Smith emphasized changes in information storage and transmission across major transitions. Queller and Strassmann situated organismality in cooperation and conflict, and argued that several familiar features, including particular forms of cotransmission, need not be essential. Our proposal adopts no universal definition of organismhood. It isolates a deliberately demanding, experimentally testable class of hereditary integration. An organism or ecological association may be important while falling outside that class. [16](#ref-16), [17](#ref-17), [18](#ref-18)

The proposed contribution is an experimental architecture joining these ideas to mutable-program systems and proof-oriented model auditing. The mathematical results below are elementary consequences of their assumptions. Neither those propositions nor the operational definition carry a priority claim. Their value is to identify what would have to be measured, manipulated, and preserved for an ambitious interpretation to survive.

<!-- FIGURE:causal-map -->

**Figure 1. Four questions about computational life.** Discovery asks how a reproducer first appears; establishment asks whether its descendants persist or spread; integration asks what functional dependence is lost under a controlled intervention; heredity asks what descendants reconstruct after transmission. Arrows show possible experimental relations, not a mandatory evolutionary sequence. Integration can be tested in a rare lineage without requiring population takeover.

## 2. The computational evidence changes the question

Agüera y Arcas and colleagues' 2024 study reports the emergence of copying programs in interacting, self-modifying computational soups without an explicit task-fitness score. Baseline BFF programs contain 64 bytes. Pair execution operates on a mutable code/data substrate. The reported results depend on the language: seeded takeover and spontaneous discovery do not coincide across all tested variants. Population structure is summarized partly through an entropy/compression statistic using Brotli, which does not measure exact Kolmogorov complexity. [3](#ref-3)

The interview describes an initially four-byte setting. The intake did not establish an implementation and configuration correspondence between that account and the published 64-byte baseline. We preserve the discrepancy rather than silently constructing one experiment from both descriptions. The official CuBFF repository identifies an executable starting point; no source revision was pinned, compiled, or run in this investigation. [2](#ref-2), [6](#ref-6)

The load-bearing correction comes from Knierim and colleagues' July 2026 preprint. Distributionally tuned mutation finds replicators at least as effectively as pair interaction in the reported candidate and changed-byte comparisons. Ancestry restrictions can suppress takeover while permitting discovery. The authors accordingly withdraw the interpretation of BFF interaction as an effective model of biological crossover or horizontal gene transfer. Their detector challenges descendants with fresh noise, yet has positional limitations and a documented destructive-copy false positive. This is an overlapping team's reassessment, not independent replication. [4](#ref-4)

That result supports a methodological distinction rather than a verdict against interaction generally. Restricting a mechanism can change the retention of discoveries, the distribution of candidate programs, resource access, or all three. If the endpoint records only widespread copying, those effects are mixed. Establishing a causal discovery advantage requires observing discovery itself and comparing the distributions and costs through which candidate programs are produced.

A separate preprint by Cicala and colleagues uses random 32-byte Z80 programs. Correct polynomial evaluation increases interaction opportunity, introducing explicit task-dependent selection. Its September 2026 version reports coevolution of replication and function, while a hard-wired copying control performs better on harder tasks. Ancestral niche labels record inherited material without uniquely identifying where solution code originated. These design choices answer a different question from unscored BFF emergence. [5](#ref-5)

There is also relevant older digital evidence. Lenski and colleagues demonstrated the evolution of complex logical functions in Avida through mutation and selection, with simpler rewarded functions serving as building blocks. Their work supplies a concrete alternative to treating merger as the necessary explanation of every increase in function. It does not resolve the origin of replication in a model that already provides replication machinery. [21](#ref-21)

The resulting research strategy is pluralistic: identify which mechanism changes which outcome under a stated substrate. BFF emergence, Z80 task adaptation, and biological organelle integration need not have a single sufficient cause in order to illuminate one another.

## 3. An intervention-defined integration profile

### 3.1 Specify the experiment before the organism

Let an experimental contract be

<div class="equation">𝒞=(Ω,T,μ,E,B,ℓ,τ,f,g).</div>

Here <span class="math">Ω</span> is the state space; <span class="math">T</span> the transition rule, including interpreter and scheduling semantics; <span class="math">μ</span> the initial-state and randomness law; <span class="math">E</span> the environmental distribution; <span class="math">B</span> the resource budget; <span class="math">ℓ</span> the rule assigning parentage; <span class="math">τ</span> the transmission bottleneck; <span class="math">f</span> a prespecified functional readout; and <span class="math">g</span> a finite descendant horizon. The contract is an experimental specification, not an assertion that these objects fully describe living systems.

In a digital soup, <span class="math">B</span> should distinguish instruction steps, candidate evaluations, changed bytes, memory, and supplied random bits. These are generally not interchangeable currencies. In a biological assay, it may include medium, available metabolites, space, and observation time. The lineage rule must state how copying, modification, recombination, and environmental reacquisition count toward ancestry. If lineage assignment is ambiguous, the ambiguity enters the result.

A copying predicate needs more than agreement between two byte strings. It must specify the inherited payload, the recipient state distribution, whether the parent remains capable of reproduction, and whether offspring reproduce in fresh contexts. A non-destructive parent requirement is appropriate for some models and inappropriate for organisms that divide; neither should be hidden inside the word “replication.” A finite detector accepts candidates under sampled challenges. A universal replication theorem quantifies over all states in a declared class. They answer different questions.

<!-- FIGURE:replication -->

**Figure 2. More copies, the same genotype.** An abstract external copier reads and writes the fixed A–C–G–T payload into three successive recipients. The parent remains, abundance increases only when a complete offspring is committed, and every individual retains the same genotype. Any fixed genotype-only measure therefore remains constant. Play, pause, and step controls expose the read/write/commit sequence. The animation assumes a copying rule and supplied resources; it is not BFF execution, an emergence result, or a robustness test. Proposition 3 gives the corresponding elementary argument.

### 3.2 Loss, rescue, and transmission

Choose a candidate composite <span class="math">W</span> with components <span class="math">A</span> and <span class="math">B</span>, a functional score <span class="math">f ∈ [0,1]</span>, and three operationally specified assay arms. The **intact arm** retains the association. The **separated arm** blocks the nominated exchange or coupling while retaining the components and matching the total resource allocation. Its pooled readout is fixed in advance. The **reassembled arm** restores the nominated coupling after a matched handling procedure. A sham intervention estimates handling damage.

Write <span class="math">Q<sub>a</sub>=𝔼[f | do(a),𝒞]</span> for the average score in arm <span class="math">a</span>, using the same declared environmental distribution. Define

<div class="equation">L=Q<sub>intact</sub>-Q<sub>separated</sub>, 
R=Q<sub>reassembled</sub>-Q<sub>separated</sub>.</div>

Separation loss <span class="math">L</span> asks whether the nominated relation contributes to the measured function. Rescue <span class="math">R</span> tests whether restoring that relation reverses the loss. Rescue is incomplete when <span class="math">Q<sub>reassembled</sub></span> remains below the intact reference; the discrepancy should be reported, not hidden by normalization. A damaged sham, unequal resources, or failure to restore other relevant conditions can invalidate the causal interpretation. Random assignment of matched candidate replicates identifies these arm contrasts only if treatment versions are well specified, assigned arms are implemented consistently, and interference between experimental units is absent or explicitly modeled. Every arm must be feasible for the target population. With ecological interference, randomize entire isolated soups rather than individual members. These assumptions are part of the causal claim; the notation does not supply them.

For thresholds <span class="math">q<sub>*</sub>,ε,δ</span> fixed before analysis, call a candidate assay-positive when <span class="math">Q<sub>intact</sub> ≥  q<sub>*</sub></span>, <span class="math">L ≥ ε</span>, and <span class="math">R ≥ δ</span>. These inequalities define the proposed operational category. They do not prove that any candidate satisfies it. Thresholds require biological or computational justification; sensitivity analyses should show how classifications change nearby.

Apply the declared bottleneck <span class="math">τ</span>, allow descendants to develop under <span class="math">𝒞</span>, and repeat the assay on independently allocated descendant samples. Let

<div class="equation">H<sub>g</sub>=Pr(a transmitted lineage remains assay-positive at generation g).</div>

The probability includes extinction as failure and specifies how one descendant lineage is sampled when several exist. It requires survival through the declared bottlenecks and an assay-positive endpoint; persistence of the phenotype at every intermediate generation is a stronger, separately measurable event. It does not condition silently on survivors. The **hereditary integration profile** is <span class="math">(L,R,H<sub>g</sub>)</span>, accompanied by intact performance, thresholds, uncertainty, and the full contract. A declared reliability threshold <span class="math">H<sub>g</sub> ≥  p<sub>*</sub></span> supplies the persistence criterion for a finite-horizon hereditary-integration claim; the inheritance attribution additionally needs the control below. Estimating it requires replicated lineages and repeated assays; one successful descendant cannot establish a population probability.

A high transmission score alone does not establish hereditary causation: an environment could rebuild the same organization regardless of what a parent supplied. A hereditary interpretation therefore also requires a **transmission-ablation control**. Alter the nominated inherited assembly information, or replace it with a matched unrelated state, while holding environment and available resources fixed; measure the null endpoint probability H<sub>g</sub><sup>null</sup>. Report the contrast H<sub>g</sub> − H<sub>g</sub><sup>null</sup>, its uncertainty, and the matching rule. Require a prespecified positive margin for the claimed inherited contribution.

Resource matching alone is insufficient. Scrambling an entire genome or program may destroy general viability, so a low null score can reflect damaged offspring rather than loss of the particular inherited organization. A dependency-specific interpretation requires a selective perturbation, a sham, and restoration of the nominated transmitted information; matched replacements should preserve baseline reproduction and independent functions wherever feasible. Measure those control outcomes in every assigned arm, retaining extinction in the primary endpoint rather than selecting survivors after treatment. If these specificity controls cannot be satisfied, a positive contrast supports only an inherited-state contribution to the composite endpoint. It does not identify transmission of the nominated dependency. The stronger hereditary-integration attribution then remains unresolved, even when the numerical profile passes.

This profile tracks reconstruction of a dependency, not obligatory transmission of every original part. A host that reliably recruits an environmental partner may transmit an assembly process. Under a bottleneck that preserves the recruiting capacity and supplies the partner population, the profile can register persistence; under a bottleneck that removes that population, it can fail. Both results are informative because the boundary is explicit. A protocol that manually reunites partners every generation measures persistence under assisted reassembly and must be labeled accordingly.

### 3.3 Integration is not the same as statistical synergy

A separate factorial design can measure <span class="math">Q<sub>00</sub>,Q<sub>10</sub>,Q<sub>01</sub>,Q<sub>11</sub></span>, where binary indicators enable or disable two nominated components. Its additive interaction contrast is

<div class="equation">η=Q<sub>11</sub>-Q<sub>10</sub>-Q<sub>01</sub>+Q<sub>00</sub>.</div>

This quantity depends on the measurement scale and intervention semantics. It can be useful, but positive <span class="math">η</span> is not our definition of integration. For example, hypothetical scores <span class="math">(0,0.6,0.6,0.9)</span> yield <span class="math">η=-0.3</span>; if controlled separation reduces a composite's performance from 0.9 to 0.6 and reassembly restores it, the loss and rescue contrasts remain positive. Saturation can therefore coexist with operational dependence. Conversely, positive one-generation interaction need not survive transmission.

The numbers in this example are constructed, not measured. The point is conceptual: one scalar need not rank functional contribution, cooperation, and heredity together. A parasite can contribute to one chosen output while imposing other costs. A reliable composite can retain conflict among its parts. Consequently, the profile should be supplemented with component fitness, conflict, and alternative task readouts whenever those motivate the scientific claim. It is a scoped assay of dependency, not a universal welfare or organismality index.

<!-- FIGURE:integration -->

**Figure 3. The separation–rescue laboratory.** The interactive illustration keeps factorial interaction, separation loss, rescue, and descendant persistence distinct. All numerical settings are hypothetical. Changing a threshold changes an operational classification; it does not manufacture experimental evidence. Controls explain why resource matching, sham handling, and a declared transmission protocol belong to the inference.

## 4. Four elementary limits on inference

The propositions in this section are proved in prose from explicit model assumptions. They are not new empirical findings and have not been formalized or kernel-checked in Lean in this paper.

### Proposition 1. Nested success probabilities factor without independence

For one explicitly staged protocol, let <span class="math">D</span> be discovery by a fixed budget; <span class="math">E ⊆  D</span> discovery followed by establishment; <span class="math">I ⊆  E</span> an established candidate passing the integration assay; and <span class="math">H ⊆  I</span> subsequent retention through the declared transmission test. If <span class="math">Pr(D),Pr(E),Pr(I)>0</span>, then

<div class="equation">Pr(H)=Pr(D)Pr(E |  D)Pr(I |  E)Pr(H |  I).</div>

**Proof.** Nesting gives <span class="math">Pr(E |  D)=Pr(E)/Pr(D)</span>, <span class="math">Pr(I |  E)=Pr(I)/Pr(E)</span>, and <span class="math">Pr(H |  I)=Pr(H)/Pr(I)</span>. Multiplication cancels the three positive denominators. If an intermediate event has probability zero, <span class="math">Pr(H)=0</span> by inclusion, but the corresponding conditional ratio is undefined and should not be reported. No independence assumption is used. ∎

The identity describes a chosen analysis pipeline. It does not imply that integration requires takeover in nature. It explains why improving final yield does not identify the improved factor. A treatment can increase establishment while leaving discovery unchanged, or increase discovery while generating fragile candidates. Report the factors as well as the product. Conditioning on discovered candidates also selects a treatment-dependent subset: establishment comparisons within that subset need either a clearly conditional interpretation or a separate experiment that seeds identical candidates.

### Proposition 2. An abundance path need not identify integration

There exist two systems with identical distributions of every finite observed abundance trajectory, one dependent on a nominated coupling and one independent of it.

**Proof by construction.** Fix an integer <span class="math">N ≥ 2</span>, states n ∈ {0, …, N}, an integer initial abundance <span class="math">0 &lt; n<sub>0</sub> &lt; N</span>, and <span class="math">0 &lt; r ≤ 1</span>. Let the observed process increase from <span class="math">n</span> to <span class="math">n+1</span> with probability <span class="math">q<sub>n</sub>=r n(N-n)/N<sup>2</sup></span> and otherwise remain at <span class="math">n</span>. These are valid probabilities. In system A, an occupied unit is an autonomous copier; a nominated auxiliary coupling is irrelevant. In system B, an occupied unit contains two jointly required components, and the same successful replacement transition requires their coupling. Before intervention, assign both systems exactly the specified transition kernel and initial state. Every path probability is the product of identical initial and transition probabilities, so the finite path distributions coincide. Now intervene on the nominated coupling. Leave system A's kernel unchanged; in system B set its reproduction probability to zero. The intervention responses differ although the observational abundance laws agree. ∎

The construction is an identifiability counterexample, not a fitted biological model. It does not assert that all real mechanisms can match every measurement. It shows why abundance alone cannot rule out alternatives when their hidden organization is unspecified. Recording component state, execution provenance, resource flows, and intervention responses can distinguish the constructed worlds.

<!-- FIGURE:discovery-takeover -->

**Figure 4. Discovery and seeded spread have separate parameters.** A deliberately simplified laboratory lets the reader vary an unseeded discovery hazard and a seeded population’s logistic growth rate independently. Identical seeded growth curves need not reveal how readily a replicator would have been discovered. The two clocks start at different events; the panel does not combine the search waiting time with population growth. These explanatory models are neither the finite Markov construction in Proposition 2 nor reconstructions of published BFF data. Mechanism attribution requires separately recorded discovery events and intervention outcomes.

### Proposition 3. Cloning need not increase per-genotype complexity

Let <span class="math">p</span> be a fixed nonempty genotype and <span class="math">c</span> any real-valued function of genotype alone. Starting with <span class="math">m ≥ 1</span> copies of <span class="math">p</span>, append one exact copy each generation. Then abundance increases strictly, the set of distinct genotypes remains <span class="math">{p}</span>, and mean per-individual complexity remains <span class="math">c(p)</span>.

**Proof.** After <span class="math">t</span> generations there are <span class="math">m+t</span> individuals, each carrying <span class="math">p</span>. The genotype set is therefore the same singleton, and the mean is <span class="math">(m+t)c(p)/(m+t)=c(p)</span>. Appending a further copy increases abundance by one without changing either expression. ∎

The example assumes an ideal copying transition with supplied resources; it is not a claim that a particular BFF tape implements that transition. It is sufficient to refute an unrestricted logical implication from copying to strict growth of every genotype-level metric. Population compressibility, total stored bytes, behavioral diversity, and genotype complexity can change differently. Any proposed complexity law must specify its object, metric, probability quantifier, time horizon, and resource regime.

### Proposition 4. A fixed tape soup has finite instantaneous capacity

For <span class="math">N</span> labeled slots, each holding exactly <span class="math">L</span> bytes, with 256 possible values per byte and no additional constraints, the number of raw tape configurations is

<div class="equation">|Ω<sub>tape</sub>|=256<sup>NL</sup>=2<sup>8NL</sup>.</div>

**Proof.** A configuration assigns one of 256 values independently to each of <span class="math">NL</span> labeled positions, giving the product <span class="math">256<sup>NL</sup></span>. Since <span class="math">256=2<sup>8</sup></span>, the second equality follows. If the entire closed system additionally has a finite control-state set <span class="math">C</span> and a deterministic update, it has at most <span class="math">|C|256<sup>NL</sup></span> states. Any trajectory longer than that number repeats a full state by the pigeonhole principle. Determinism then makes the subsequent trajectory repeat. ∎

The recurrence corollary requires full control state, including heads, fuel, scheduler and pseudorandom generator when relevant. Externally supplied unbounded randomness or an unbounded clock defeats that deterministic premise. The tape count still bounds instantaneous tapes; it does not bound a growing external history or establish a short recurrence time. Finite systems can display scientifically rich adaptation. What they cannot supply is literally unbounded novelty in a fixed, finite instantaneous representation.

## 5. Experiments that could distinguish the explanations

### 5.1 Establish an executable contract

The first proposed result is a pinned BFF semantics and one replication certificate. This requires a byte-to-instruction mapping, current-tape instruction fetch, head initialization and movement, arithmetic wraparound, bracket behavior, stopping rules, and a fuel budget. Mutating a future instruction must affect its later execution. An implementation that reads an immutable instruction list realizes a different machine.

Use an executable interpreter and an independently specified transition relation, with discriminating tests for instruction mutation, unmatched brackets, head boundaries, inert copying, and fuel exhaustion. For a candidate, publish initial and final bytes over several generations and fresh recipient challenges. Include a transient copier and a destructive-copy candidate as negative controls. A detector failing its declared negatives invalidates detector-based classification; it does not refute the possibility of reproduction. Code-level agreement is a prerequisite for scientific comparison, not empirical validation of a life theory.

### 5.2 Separate discovery from seeded establishment

Run two linked experiments. In the discovery experiment, compare interaction with mutation-only controls under a pinned distribution family, using prespecified budgets and all random seeds. Record time to first detector-positive candidate, time to first robust descendant lineage, and false-positive adjudications separately. Report right-censored runs rather than discarding trials that never succeed.

Budget matching requires more than equal wall time. A full-program resample, one changed byte, and one executed interaction have different costs. Report candidate evaluations, changed bytes, executed instructions, memory traffic where available, and the tuning cost of each mutation distribution. Select control distributions on independent pilot seeds and lock them before evaluation. If exact matching of all budgets is impossible, publish performance frontiers rather than claiming one universally fair scalar comparison.

In the establishment experiment, inject the same verified candidates at the same initial frequency into independently randomized environments. Vary ancestry restrictions, scheduling, and partner access while keeping detection fixed. This isolates subsequent survival and spread from the treatment's effect on which candidates were discovered. The main estimands are discovery incidence at budget <span class="math">b</span>, seeded extinction probability, and time to a prespecified population share. A restriction could harm establishment while leaving discovery incidence stable; that pattern is a meaningful outcome.

The intervention itself may remove copying operations or change execution costs. Record those effects. A blocked interaction can be matched to a sham rejection at the same rate, helping distinguish loss of the proposed organization from a generic reduction in opportunities. These controls test particular alternative explanations, not every possible confound.

### 5.3 Challenge hereditary integration directly

Select candidate composites before seeing separation outcomes. Divide replicated descendants among intact, sham, separated, and reassembled arms. The nominated coupling might be a callable subroutine, a copying dependency, or exchange between separately identified programs. Preserve component quantities, execution budgets, and admissible external inputs. State whether separated outputs are summed, averaged, or judged jointly; that choice can determine the apparent gain.

Estimate <span class="math">L</span> and <span class="math">R</span> with uncertainty across independent lineages, then transmit new descendants through bottlenecks of different severity. Hold the environment fixed for the primary estimate and repeat under prespecified environmental shifts. Report extinction-inclusive <span class="math">H<sub>g</sub></span>, its contrast with the transmission-ablation null, and conditional performance among survivors. Measure baseline copying and independent task competence in the transmission-ablation arms, and restore the nominated transmitted information in a separate rescue arm. A positive separation contrast without rescue remains compatible with nonspecific damage. Positive loss and rescue that disappear after a bottleneck indicate a useful transient association under this assay, rather than the claimed persistent hereditary organization.

Our proposed hypothesis is specific: **some candidate associations will retain loss-and-rescue signatures through transmission more reliably than resource-matched accidental associations.** It is rejected in the tested domain if the prespecified advantage fails its uncertainty criterion or disappears under sham and resource controls. This is a proposed hypothesis, not a result hidden inside the definition. A stronger hypothesis that hereditary integration improves task adaptation requires a separate comparison and may fail even when the profile is reproducible.

### 5.4 Test function without rewarding the conclusion

In a distinct Z80 experiment, cross task-dependent interaction gating with emergent versus supplied copying machinery. Match executable memory and runtime budgets, and include a sensitivity analysis charging the storage or external service used by supplied copying. Measure task performance, copying reliability, and lineage diversity separately. An advantage on one outcome cannot be transferred to another.

Tasks and held-out transformations should be chosen before evolutionary runs. If the test rewards exactly the association used to define integration, an integration–performance correlation is partly designed into the experiment. More informative tests measure whether a dependency discovered on one task predicts retained function under new inputs or perturbations. Ancestral material labels are useful provenance observations, but causal attribution of solution code requires edits, reversions, or trace-level dependence tests.

Replication within one soup does not create independent evolutionary trials. Statistical analyses should treat independently initialized soups or lineages as the relevant sampling units, account for repeated measures, and specify multiplicity handling for exploratory tasks. Final reports should include negative results, exclusions, detector revisions, and the complete seed manifest. No such experiments were performed for this paper.

## 6. Biological bridges with distinct evidential roles

### 6.1 Organelle integration joins present organization to history

Mitochondrial phylogenomics addresses ancestry. Martijn and colleagues placed mitochondrial ancestry outside sampled alphaproteobacterial diversity; Fan and colleagues obtained an internal placement with a different sampling strategy. Their disagreement concerns branching detail and methodology, not a demonstration that a modern named species uniquely was the ancestor. These historical studies do not themselves estimate our intervention profile. [7](#ref-7), [8](#ref-8)

Imachi and colleagues' cultivated Asgard archaeon provides a different observation: syntrophic metabolism and protrusions in a living archaeal relative, with no organelle-like structures observed. Their proposed route toward eukaryogenesis remains a hypothesis. Cultivation can constrain possible mechanisms without replaying the ancestral event. [9](#ref-9)

The UCYN-A association with the marine alga *Braarudosphaera bigelowii* offers measurements closer to present integration. Coale and colleagues report coordination with cell architecture and organellar division, and import of proteins encoded by the algal genome. Their Dryad deposition provides protein and tomography resources. Our access comprised the author-deposited description and README plus the indexed article abstract; the Science full article and raw data were not comprehensively audited or reanalyzed. [10](#ref-10), [11](#ref-11)

A reasonable first analysis would pin the dataset version, test host-origin assignments against contamination alternatives, and measure the reported coordination with explicit uncertainty. It would not immediately constitute separation–rescue evidence. Some interventions may be biologically infeasible without destroying the host or changing metabolism broadly. In that case the complete profile is unidentified, and the available evidence should remain component-specific. A demanding proposed assay must not erase strong biological evidence simply because its own preferred manipulation is unavailable.

### 6.2 Genetic domestication is a different kind of integration

Pastuzyn and colleagues link neuronal Arc to retrotransposon-derived Gag-like machinery and report capsid and RNA-transport properties. Their correction adds omitted prior citations. Ashley and colleagues investigate *Drosophila* dArc1 transfer from motor neurons to muscles and find impaired maturation and plasticity when transfer is blocked. These results concern particular molecular systems and organisms. They do not show that a living virus occupies every neuron or establish a universal mechanism of memory or consciousness. The intake's Pastuzyn access was incomplete; Ashley's accessible full paper supported the scoped functional account. [12](#ref-12), [13](#ref-13), [14](#ref-14)

Dupressoir and colleagues supply a stronger present-dependence intervention for a different domesticated element: loss of murine syncytin-A impairs trophoblast fusion, placental function, and embryonic survival. The study distinguishes independently acquired human and mouse envelope genes. A mouse knockout phenotype does not uniquely reconstruct the acquisition history or establish that all mammalian placentas require the same gene. [15](#ref-15)

These examples imply a useful division of evidential labor. Phylogenetic evidence bears on where components came from. Perturbation bears on what they currently do. Developmental and lineage measurements bear on how the association is maintained. Their conjunction may support a rich account of integration, but no single assay substitutes for the others. Genetic domestication also need not preserve a free-living partner capable of reassembly: a transferred gene can become part of a lineage while the ancestral donor disappears. Our separation protocol must then target the acquired function, and its interpretation remains gene-level rather than a literal union of two contemporary organisms.

## 7. Computation, construction, and consciousness

The title's “whole” is relative to a declared boundary. Calling an AI system self-constructing because a surrounding industrial society manufactures its hardware enlarges the unit under discussion. That may be useful for studying a human–technical network, but it changes which resources, agents, and inheritance channels must be counted. Copying software, training another model, maintaining hardware, and reproducing the manufacturing chain are different tasks. A resource ledger can expose this distinction without deciding a universal definition of life.

Physical accounting also requires the correct operation. Landauer analyzed irreversibility and heat generation; Bennett showed how general computation can be arranged reversibly. These results make it inappropriate to assign one erasure cost indiscriminately to every instruction in a digital soup. A thermodynamic extension must specify reset operations, retained correlations, physical encoding, reservoir assumptions, and speed. Runtime penalties in a simulator are model choices until connected to measured physical costs. [19](#ref-19), [20](#ref-20)

The interview's claims about modeling others, task generality, recursive attribution, and skill retention raise separate empirical questions. The particular multi-agent study behind its cooperation claim was not identified in the intake. We therefore draw no measured cooperation conclusion from it. A human–AI collaboration study could instead compare assisted task performance with later unaided retention, under assigned assistance conditions and held-out tasks. Both gain and dependency would matter; metaphorical symbiosis does not guarantee either.

Functional equivalence, likewise, requires an interface. Equality of input/output functions ignores timing, interaction history, and embodiment unless they are encoded explicitly. A substitution argument can preserve a chosen behavioral specification while leaving other properties undecided. Neither hereditary integration nor a finite capability test supplies a bridge to phenomenal experience. Questions of consciousness require additional theory and evidence, and the present paper adopts no verdict about whether contemporary AI systems possess it.

## 8. What PhysProof supplies, and what remains to build

The intake inspected declarations across thirteen ordinary source files and recorded their hashes. That is a source audit, not a new build or kernel replay. It found useful interfaces and several important mismatches. The existing Brainfuck machine separates an instruction syntax tree from a mutable data tape; BFF reads instructions from mutable code/data. A semantic correspondence is required before BF results can support BFF claims.

The fixed-point interface concerns equality of interpreted behavior. Its unconditional stub witness is disclosed as such, while the richer BF witness supplies nonconstant behavior. Neither result, as stated, gives byte reproduction in a changing soup. The constructor interface includes a repeatability placeholder without an explicit maintained constructor state and consumed resources. Reusing it would not establish physical manufacturing.

The algorithmic-information source similarly requires care: the inspected complexity definition uses a least numeric producer index, and stronger uncomputability statements add simulation hypotheses. These results do not make Brotli an optimal-description oracle. Cognition declarations compare partial input/output behavior; free awareness markers show what a structural specification leaves unconstrained. They provide no consciousness measurement. The full declaration and hash mapping is retained in the intake ledger rather than restated as fresh verification.

The implementation sequence is therefore concrete: specify mutable BFF execution; establish agreement of executable and relational steps; verify a nontrivial replication trace; formalize finite-state bounds and the declared detector; then connect experiment outputs to statements whose assumptions match the experiment. For the proposed profile, definitions and algebraic identities would be straightforward first targets. The difficult contribution would be a justified bridge from real interventions and measurement uncertainty to those definitions. A proof assistant can check an implication once specified; it cannot by itself select the scientific meaning of its predicates.

## 9. Discussion and limitations

The most useful synthesis is a change in the unit of evidence. An evolutionary whole is often described through a boundary, a genealogy, or a shared function. The proposed profile asks whether descendants reconstruct a particular experimentally identified dependency. That connects a present causal relation to a transmission process while leaving historical origin, adaptive value, and organismhood open to separate investigation.

This proposal has substantial limits. Separation and reassembly may change more than the nominated coupling. Resource equivalence may be impossible across arms. The chosen readout may privilege an investigator's preferred function. Bottleneck severity changes the category. Environmental reacquisition can mimic inheritance unless provenance is tracked. Finite descendant horizons leave later failure possible. Selection among initially promising composites can exaggerate generality unless the sampling frame is reported.

The framework's usefulness could fail even if its definitions remain coherent. If reproducible profiles add no predictive value for robustness, adaptation, or reconstruction beyond ordinary component measurements, the added assay complexity may be unjustified. If classifications vary arbitrarily across reasonable readouts or resource conventions, a multidimensional descriptive report may be preferable to thresholded labels. These are scientific failure modes for the proposal, not technicalities to be resolved by choosing friendlier thresholds.

The formal claims are modest, and the empirical evidence is inherited from cited studies. No simulation, biological experiment, new Lean theorem, or independent replication is reported here. The 2026 computational papers remain preprints in the versions inspected. Several biological sources were accessible only through indexed abstracts or deposited descriptions. The literature selection is targeted rather than systematic, and the proposed synthesis has not undergone external peer review.

The next decisive result is attainable without solving life in general: an independently checkable reproducer, an intervention that identifies a functional dependency, and a transmission experiment that either retains or loses it under a declared budget. Such a result would locate one causal bridge between interaction and hereditary organization. Its strength would come from the alternatives it excludes and the conditions under which it fails.

## Appendix A. Reproducibility and evidence map

The intake package is anchored by signed commit `52efde1cb` on `codex/life-computation-intake`. Its source audit began from base `d558cd5f94e2acbc56dc0f920175136fc1f3cda9`; per-file hashes distinguish inspected source bytes from that ancestry reference. The earlier ingestion's 16 source records include separate paper versions, source-access failures, and correction records. Bibliographic additions for this manuscript are recorded in `bibliography.json`. `claim-audit.json` assigns claims to cited observation, mathematical derivation, proposal, or limitation.

| Claim or artifact | Evidence supplied here | Evidence still required |
|---|---|---|
| Interview attribution | Publisher transcript and metadata receipt | Audio or synchronized sentence-level verification |
| BFF discovery/takeover distinction | Versioned 2026 primary preprint | Independent executable reproduction |
| Z80 replication/function claims | Versioned primary preprint | Pinned implementation and matched ablations |
| Hereditary integration profile | Explicit operational definition | Valid interventions, repeated assays, lineage estimates |
| Propositions 1–4 | Complete elementary prose proofs | Lean formalization if kernel certification is claimed |
| Biological examples | Primary studies with access grades | Reanalysis and feasible causal extensions |
| Existing PhysProof anchors | Intake source locations and hashes | Exact-commit build and dependency checks for new claims |
| Visual laboratories | Declared explanatory models | No measurements are implied by their controls or curves |

A future computational release should archive interpreter and detector commits; compiler flags; library versions; complete initial states or their deterministic generation rule; every random seed; mutation and scheduling laws; instruction and memory budgets; run termination rules; censored and failed runs; lineage-assignment rules; raw traces; exclusion decisions; and scripts producing every quantitative figure. An independent rerun should verify both accepted positive examples and intentionally failing controls. A source hash identifies bytes; it does not establish scientific validity.

For biological reuse, pin accession and dataset versions, file checksums, annotation pipelines, contamination controls, and uncertainty calculations. Preserve ambiguous protein-origin assignments and failed interventions. Publication diagrams should distinguish reported data, recalculations, schematic models, and proposed experiments at the point of use.

## Appendix B. Disclosure and responsible interpretation

This manuscript was commissioned as a PhysProof research synthesis and prepared with Codex assistance for literature retrieval, argument development, prose, and visual explanation. It assigns no human authorship, affiliation, prize-level status, or external endorsement. Scientific claims and future publication submissions require accountable human review. The paper reports no human-subject, animal, or biological engineering experiments of its own.

The interactive material is educational. Its parameters do not estimate biological facts, AI consciousness, or the probability of life's emergence. Descriptions of cooperation and integration do not establish moral value or justify compulsory human–AI dependency. For proposed human studies, consent, privacy, and retained independent capability are outcomes and constraints to design explicitly; they cannot be inferred from a computational analogy.

## References

<span id="ref-1"></span>**[1]** Big Think; Blaise Agüera y Arcas (2026). [The engines behind 4 billion years of increasing complexity | Blaise Aguera y Arcas: Full Interview](https://www.youtube.com/watch?v=9zJL0l99ejQ). Video, 9 October, 1:24:57.

<span id="ref-2"></span>**[2]** Big Think (2026). [Publisher transcript: AGI, life and consciousness](https://bigthink.com/series/full-interview/agi-life-consciousness/160/). Interview transcript, accessed 9 October.

<span id="ref-3"></span>**[3]** Agüera y Arcas, B.; Alakuijala, J.; Evans, J.; Laurie, B.; Mordvintsev, A.; Niklasson, E.; Randazzo, E.; Versari, L. (2024). [Computational Life: How Well-formed, Self-replicating Programs Emerge from Simple Interaction](https://arxiv.org/html/2406.19108v1). arXiv:2406.19108; v1 results, v2 section 2 semantics.

<span id="ref-4"></span>**[4]** Knierim, C.; Versari, L.; Obryk, R.; Agüera y Arcas, B.; Saurous, R. A. (2026). [BFF: Simple explanations for complex phenomena](https://arxiv.org/html/2607.01483v1). arXiv:2607.01483v1, 1 July; preprint.

<span id="ref-5"></span>**[5]** Cicala, F.; Niklasson, E.; Randazzo, E.; Boukortt, S.; Basti, A.; Etcheverry, M.; Saurous, R. A.; Laurie, B.; Manyika, J.; Aguera-Arcas, B.; Richards, B. (2026). [Coevolution of self-replication and function in a digital primordial soup](https://arxiv.org/html/2607.09211v2). arXiv:2607.09211v2, 2 September; preprint.

<span id="ref-6"></span>**[6]** Paradigms of Intelligence (2026). [CuBFF: author implementation](https://github.com/paradigms-of-intelligence/cubff). GitHub repository, accessed during intake.

<span id="ref-7"></span>**[7]** Martijn, J.; Vosseberg, J.; Guy, L.; Offre, P.; Ettema, T. J. G. (2018). [Deep mitochondrial origin outside the sampled alphaproteobacteria](https://www.nature.com/articles/s41586-018-0059-5). Nature 557, 101–105. doi:10.1038/s41586-018-0059-5.

<span id="ref-8"></span>**[8]** Fan, L.; Wu, D.; Goremykin, V.; Xiao, J.; Xu, Y.; Garg, S.; Zhang, C.; Martin, W. F.; Zhu, R. (2020). [Phylogenetic analyses with systematic taxon sampling show that mitochondria branch within Alphaproteobacteria](https://www.nature.com/articles/s41559-020-1239-x). Nature Ecology & Evolution 4, 1213–1219. doi:10.1038/s41559-020-1239-x.

<span id="ref-9"></span>**[9]** Imachi, H., et al. (2020). [Isolation of an archaeon at the prokaryote–eukaryote interface](https://www.nature.com/articles/s41586-019-1916-6). Nature 577, 519–525. doi:10.1038/s41586-019-1916-6.

<span id="ref-10"></span>**[10]** Coale, T. H., et al. (2024). [Nitrogen-fixing organelle in a marine alga](https://pubmed.ncbi.nlm.nih.gov/38603509/). Science 384, 217–222. doi:10.1126/science.adk1075.

<span id="ref-11"></span>**[11]** Coale, T. H., et al. (2024). [Data: Nitrogen fixing organelle in a marine alga](https://datadryad.org/dataset/doi:10.5061/dryad.2z34tmptf). Dryad. doi:10.5061/dryad.2z34tmptf.

<span id="ref-12"></span>**[12]** Pastuzyn, E. D., et al. (2018). [The Neuronal Gene Arc Encodes a Repurposed Retrotransposon Gag Protein that Mediates Intercellular RNA Transfer](https://pubmed.ncbi.nlm.nih.gov/29328916/). Cell 172, 275–288.e18. doi:10.1016/j.cell.2017.12.024.

<span id="ref-13"></span>**[13]** Pastuzyn, E. D., et al. (2018). [Correction: The Neuronal Gene Arc Encodes a Repurposed Retrotransposon Gag Protein that Mediates Intercellular RNA Transfer](https://pmc.ncbi.nlm.nih.gov/articles/PMC5923900/). Cell 173, 275. doi:10.1016/j.cell.2018.03.024.

<span id="ref-14"></span>**[14]** Ashley, J., et al. (2018). [Retrovirus-like Gag Protein Arc1 Binds RNA and Traffics across Synaptic Boutons](https://pmc.ncbi.nlm.nih.gov/articles/PMC5793882/). Cell 172, 262–274.e11. doi:10.1016/j.cell.2017.12.022.

<span id="ref-15"></span>**[15]** Dupressoir, A., et al. (2009). [Syncytin-A knockout mice demonstrate the critical role in placentation of a fusogenic, endogenous retrovirus-derived, envelope gene](https://www.pnas.org/doi/10.1073/pnas.0902925106). PNAS 106, 12127–12132. doi:10.1073/pnas.0902925106.

<span id="ref-16"></span>**[16]** Lewontin, R. C. (1970). [The Units of Selection](https://www.annualreviews.org/content/journals/10.1146/annurev.es.01.110170.000245). Annual Review of Ecology and Systematics 1, 1–18. doi:10.1146/annurev.es.01.110170.000245.

<span id="ref-17"></span>**[17]** Szathmáry, E.; Maynard Smith, J. (1995). [The major evolutionary transitions](https://pubmed.ncbi.nlm.nih.gov/7885442/). Nature 374, 227–232. doi:10.1038/374227a0.

<span id="ref-18"></span>**[18]** Queller, D. C.; Strassmann, J. E. (2009). [Beyond society: the evolution of organismality](https://pmc.ncbi.nlm.nih.gov/articles/PMC2781869/). Philosophical Transactions of the Royal Society B 364, 3143–3155. doi:10.1098/rstb.2009.0095.

<span id="ref-19"></span>**[19]** Landauer, R. (1961). [Irreversibility and Heat Generation in the Computing Process](https://ieeexplore.ieee.org/abstract/document/5392446/authors). IBM Journal of Research and Development 5, 183–191. doi:10.1147/rd.53.0183.

<span id="ref-20"></span>**[20]** Bennett, C. H. (1973). [Logical Reversibility of Computation](https://doi.org/10.1147/rd.176.0525). IBM Journal of Research and Development 17, 525–532. doi:10.1147/rd.176.0525.

<span id="ref-21"></span>**[21]** Lenski, R. E.; Ofria, C.; Pennock, R. T.; Adami, C. (2003). [The evolutionary origin of complex features](https://www.nature.com/articles/nature01568). Nature 423, 139–144. doi:10.1038/nature01568.
