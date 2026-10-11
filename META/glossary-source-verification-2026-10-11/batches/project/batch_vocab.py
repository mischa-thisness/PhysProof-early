from author import *
S=source
M='PhysProof/Foundations/Metatheory/'
A='PhysProof/Foundations/Awareness/'
I='PhysProof/Foundations/InformationTheory/'
review('common-model-of-cognition',[
 S('https://ojs.aaai.org/aimagazine/index.php/aimagazine/article/view/2744/0','Abstract','The proposal begins a shared human-like cognitive architecture research program, not an established universal architecture.'),
 S('PhysProof/Foundations/Cognition/CommonModel.lean','212–322; mixedCMC_hub_unique','Five module constructors and finite link/modulation models distinguish hub communication from procedural control.')],
 'Confirmed the research-proposal definition against the original authors and the finite architecture encoding; hub proofs are not empirical brain validation.')
review('fan-effect',[
 S('https://pmc.ncbi.nlm.nih.gov/articles/PMC3259266/','Introduction and associative-recognition experiments','Recognition time increases with the number of learned associations; quantitative models require retrieval assumptions.'),
 S('Papers/common-model/main.tex','Section The fan effect; cue-cosine law and uniform case, lines 336–362','The geometric derivation assumes orthonormal cue vectors and is not itself a reaction-time experiment.')],
 'Confirmed behavioral meaning and separated the orthogonality-based model from observed reaction times.')
review('permanent-admission',[
 S('scripts/_sorry_classify.py','67–111, 250–258','Normalized tag membership is checked before the other classification buckets.'),
 S('AGENTS.md','Durable records','The In-Verse Elephant admissions remain permanent unless the corresponding paper is explicitly revised.'),
 S(M+'HonestGaps.lean','125–158, 180–199, 224–249','Three local admissions disclose degenerate formal witnesses.'),
 S(M+'ChiangTest.lean','390–449, 491–494','Additional permanent admissions exist outside HonestGaps.')],
 'Removed the false claim that the entire current permanent set has only three entries and the unconditional claim that all consumers exclude it.',[
 'A permanent admission is a project record deliberately preserving a stated gap, commonly tagged <code>permanent-by-design</code>, <code>honest-open-gap</code>, <code>paper-admission</code> or <code>in-verse-elephant-§8</code>. The sorry classifier gives these tags their own permanent category.',
 'Some such declarations have cheap proofs of their literal propositions; the intended philosophical question lives in accompanying prose. A proof of that weak encoding would not answer the intended question. These markers are not evidence that the literal proposition is mathematically unprovable.',
 'The collection includes the In-Verse Elephant admissions and admissions in other papers. Follow the applicable preservation policy and revise the corresponding paper before changing what an admission asserts. Intuition: an annotated missing piece records a limitation rather than disguising it as a finished result.'
 ])
review('revelephant',[S(M+'RevElephantTaxonomy.lean','142–180, 188–241, 276–298','Five-case correspondence is defined by matching constructors; exhibits reduce by reflexivity.'),S('Papers/in-verse-elephant/main.tex','Sections 3–5','Selected philosophical phenomena and project proof-kind correspondence.')],
 'Made explicit that the correspondence is an authored classification with a finite bijection, not an independent proof of the philosophical interpretation.',[
 'RevElephant is PhysProof’s formalized correspondence between selected In-Verse Elephant themes and a historical five-constructor proof-kind model. The module maps genuine, specified, axiom-discharged, vacuous and unclassified cases to five named phenomena.',
 'The finite bijection follows from that authored case assignment. Its exhibit theorems check the assigned labels; the scientific or philosophical relevance of each example requires separate argument. This historical model is not automatically the current dashboard taxonomy and establishes no subjective experience.'
 ])
review('wheeler-universe',[S('PhysProof/Wheeler/Catalogue.lean','61–98, 143–195, 207–214, 235–253','48 authored assignments; surjectivity and counts of 17/9/11/11 prove bookkeeping, not all interpretations.'),S('PhysProof/Wheeler/Basic.lean','FormalStatus and MetaphorId','Finite status and metaphor carriers.')],
 'Replaced theorem-count and physical-validation overreach with the precise curatorial classification; removed unsupported historical byline detail from this definition.',[
 'The project’s “Wheeler universe” collection organizes 48 readings of the idea that the universe is a computer. Its catalogue assigns each reading to a mathematical result, a reused result, structural scaffolding or philosophical interpretation.',
 'At the reviewed revision, the assigned counts are 17, 9, 11 and 11. Lean proves these counts and that every category is used. These are facts about the authored catalogue, not 48 independent proofs that the universe computes, and a category label does not verify its cited physical interpretation.',
 'Intuition: a librarian classifies a shelf of different claims; checking the catalogue does not turn all the books into established physics. The specific finite-spectrum detector result called “It from Bit” must be read separately.'
 ])
review('pillar',[S('dashboard/src/html/client-app.js','1704–1709, 1739–1742','Pillar keys and node grouping are authored strategic categories.'),S('docs/PROJECT-CONTEXT.md','Project Identity','Strategic research anchors and their scope.')],
 'Confirmed strategic grouping against implementation rather than inferring a connected component or a completed proof.')
review('graph-lenses',[S('dashboard/src/html/client-app.js','1695–1761: _bandKeyForLens','Layer/track/pillar/cluster change band grouping; frontier excludes other nodes; phase is fallback.')],
 'Corrected the claim that lenses merely recolor fixed nodes and that only three or four exist.',[
 'Graph lenses organize the module graph by different metadata: layer, mathematical track, project pillar, cluster or historical phase. The frontier lens selects unfinished work and its immediate context.',
 'A lens can change band placement, colors and which nodes are shown. It does not change the underlying proof dependencies. Layer and track labels are project organization choices, not mathematical proofs that the displayed graph has that structure.',
 'Intuition: the same city can be grouped by district or transport network, or cropped around current roadworks. Changing the view helps inspection without changing the roads.'
 ])
review('constructive-proof-chain',[S('PhysProof/Targets/ConstructiveProofChain.lean','219–236; constructiveProofChain; 528–544','ProofStep contains strings, status and indices; three_steps_proved literally asserts provedStepCount=2.')],
 'Confirmed intended-step bookkeeping and checked the actual theorem statement instead of its historical name; retained limits on certification.')
review('digital-physics-bootstrap',[S('PhysProof/Targets/DigitalPhysicsBootstrap.lean','611–633, 993–1039','Conditional finite-spectrum detector construction; verified variant does not use soundness premise or tie a run to typeCheck.')],
 'Replaced a generic caution with the exact conditional statement and documented the verified variant’s absent typechecker link.',[
 'PhysProof’s digital-physics bootstrap studies links between computation and physical models. Its named capstone assumes the finite-spectrum detector equivalence, then chooses a detector, encoding and sufficient fuel for each encoded finite spectrum.',
 'The theorem does not derive all physics from computation or identify a physical Lean-kernel execution with such a spectrum. In the reviewed <code>verified_digital_physics_bootstrap</code>, the typechecker-soundness premise is unused, and the BF-run existence conjunct does not require agreement with the typechecker verdict.',
 'A formal program witness can establish exactly its encoded claim while leaving the intended physical or self-verification bridge open. Inspect the proposition and axiom closure, not the strength suggested by a capstone’s name.'
 ])
review('stub-vs-intended-witness',[S(A+'Core.lean','233–255','Core A4 bounds point error by epsilon times errorBound.'),S(A+'PhysProof.lean','135–146, 373–380','Stub benchmark has predicted=measured=0 and errorBound=1.'),S(A+'Empirical.lean','116–209, 249–279','Interval A4 checks full uncertainty-interval containment in authored windows; relative Rydberg bound is a separate proposition.')],
 'Corrected the false same-A4 comparison and made sanity-window containment, relative agreement and measurement-precision agreement distinct.',[
 'A stub witness satisfies a formal statement with a deliberately simplified object; an intended witness must represent the object or evidence the application actually needs. Naming the level prevents a cheap existence proof from being mistaken for an achieved scientific claim.',
 'For AWARENESS, the stub capstone satisfies Core A4 with one zero-deviation benchmark entry. The empirical module instead checks a different predicate, <code>EmpiricallyAnchoredInterval</code>, over nine measurement records: their uncertainty intervals lie within specified theory windows.',
 'Those windows are authored sanity bands. A separate theorem bounds the simple Rydberg point model’s relative discrepancy by <code>5.4 × 10⁻⁴</code>; it does not show agreement at the measurement’s quoted uncertainty. A1–A3 remain stub witnesses in that empirical capstone. More populated records and a changed predicate do not by themselves supply the stronger intended scientific warrant.'
 ],['Original claimed the two modules prove the same A4; actual predicates differ.','Removed unsupported declaration-wide sorry/axiom-free claims and the implication of precision-level validation.'])
review('candor-degenerate-witness',[S(M+'HonestGaps.lean','125–158, 180–199, 224–249','CANDOR notes exhibit constant moral predicate, alternate borderline extensions and measured-value witnesses.')],
 'Clarified that symbolic admission markers can have provable literal statements and do not become deep results when those statements are discharged.',[
 'A CANDOR note explicitly identifies a cheap or degenerate witness that satisfies a declaration while missing its intended meaning. In <code>HonestGaps.lean</code>, three permanent admission markers disclose exactly this mismatch.',
 'For example, an unconstrained moral predicate can be constantly true, and an existential equality to a measured real number can use that very number. Neither supplies moral warrant or settles ontological vagueness.',
 'The policy preserves these particular markers until their paper-level admissions are revised. The note records the gap between formal vocabulary and intent; it is not a proof that the literal proposition is difficult or unprovable.'
 ])
review('conditional-form-reduction-lemma',[S(M+'AwarenessRevElephantBridge.lean','160–182, 203–208, 230–277','Closure lemmas project assumptions or unfold definitions; unconditional witness has Unit state and an always-genuine classifier.')],
 'Removed the implication that the unconditional companion independently establishes substantive measurement closure.',[
 'A conditional-form reduction lemma openly records that a stated conclusion follows by unpacking definitions or reusing supplied conditions. It can document an interface or equivalence without independently proving the scientific interpretation attached to it.',
 'The AWARENESS bridge’s <code>P_to_Q_partial_closure_via_awareness</code> unfolds <code>IsAware</code> into A1–A4. Its unconditional state-to-measurement companion constructs a <code>Unit</code>-state system with positive temperature and a classifier that always returns <code>genuine</code>. That proves this weak existential, not an independent empirical measurement theory.',
 'Intuition: relabeling a box can be a useful verified translation. It is not evidence that the box contains the intended real-world object.'
 ])
review('chiang-test',[S(M+'ChiangTest.lean','211–221, 390–449, 457–494','Authored eight-charge classifier with 4/2/1/1 counts and two symbolic permanent gaps.')],
 'Distinguished the encoded verdict distribution from a proof that Chiang’s charges are answered; clarified that one partial verdict still leaves weightiness open.',[
 'The Chiang test is PhysProof’s authored classification of eight charges reconstructed from Ted Chiang’s criticism of machine consciousness. The Lean classifier assigns four to conceded-in-advance, two to self-applied, one to closed-via-condition and one to open-tension.',
 'The count theorem verifies that assignment. It does not independently establish that the criticism has been answered. The condition-based reply leaves its philosophical weight open, alongside the first-person voice issue; both are represented by permanent admission markers whose literal propositions have cheap witnesses.',
 'The paper claims no result establishing AI consciousness. A checker certifies the encoded propositions, while interpretation and evidential adequacy remain separate review tasks.'
 ])
review('chiang-reply',[S('Papers/chiang-reply/main.tex','Abstract and Introduction, lines 103–121','Paper responds to generated-text criticism and explicitly records the retired consciousness-ordering wording.'),S(M+'ChiangTest.lean','211–221, 390–449','Formal classifier and admission markers have limited content.')],
 'Confirmed the response’s identity and explicit consciousness limits without adopting the paper’s stronger rhetorical equivalences.')
review('deepfake-medium',[S('Papers/chiang-reply/main.tex','Introduction and C3, lines 115–132','The project reconstructs an evidential-context critique of fluent machine text.'),S(M+'ChiangTest.lean','251–266','Self-applied verdict is rfl on an authored classifier, not a general semantic reliability theorem.')],
 'Confirmed the phrase as used in the project response; retained the distinction between typed verification, targeted auditing and semantic adequacy.')
review('first-person-voice-tension',[S(M+'ChiangTest.lean','404–449','Sincerity predicate and distinct benchmark can be supplied degenerately; intended sincerity is not encoded.')],
 'Removed unsupported closest-to-hard-problem rhetoric and explained the actual weak proposition and its permanent status.',[
 'The first-person voice tension is the unresolved question of what warrants a machine-generated “I understand” or another first-person claim. The project records it as a permanent admission in <code>ChiangTest.lean</code>.',
 'Its literal proposition asks for an unconstrained sincerity predicate and a distinct benchmark. A constantly true predicate and a benchmark with different length can satisfy that shape, so proving it would not establish sincerity or experience. The intended tension lives in the paper and CANDOR note.',
 'This marker is not an undecidability theorem and does not prove either consciousness or its absence. It preserves a question the current formal vocabulary does not settle.'
 ])
review('compression-intelligence',[S(M+'CompressionIntelligence.lean','145–191, 341–351, 400–512','Classification thesis, stated correspondence and symbolic permanent caveats.'),S(I+'SourceCoding.lean','194–219','Finite positive source distribution has Kraft-admissible binary lengths with Hb≤L<Hb+1; converse requires admissibility.'),S(I+'CrossEntropyKL.lean','gibbs_inequality; klDivD_nonneg','Cross entropy bound carries positive predicted-probability hypothesis.')],
 'Removed the analogy claiming successful compression entails understanding; made units, source support and Kraft assumptions explicit.',[
 '“Compression is intelligence” is a modeling slogan examined by the project, not a theorem identifying compression with understanding. The supporting mathematics concerns entropy, code lengths and predictive distributions.',
 'For a finite source with positive probabilities, the source-coding theorem constructs Kraft-admissible binary lengths with <code>H_bits ≤ L &lt; H_bits + 1</code>; the converse bounds every such admissible assignment below by entropy. Cross-entropy bounds require the displayed probability-support assumptions.',
 'The companion module distinguishes these results from semantic understanding, the ideal optimal compressor and agency. Its permanent markers disclose weak literal propositions rather than unresolved proofs of those semantic claims. Intuition: finding regularities can shorten a message without giving the compressor knowledge of what the message means.'
 ])
review('reverse-elephant-phenomena',[S(M+'RevElephantTaxonomy.lean','134–180, 276–298','Four borrowed phenomenon names plus the project-added phantom; finite bijection is constructor-based.'),S('Papers/in-verse-elephant/main.tex','Sections 3 and 5','Original phenomena and the project correspondence.')],
 'Replaced vague theme count by the exact four-plus-one historical taxonomy and clarified the bookkeeping theorem.',[
 'The Reverse Elephant taxonomy names anamorphosis, blocked extension, cornucopia and diagonalisation; PhysProof adds phantom for an apparent result that disappears under audit. These are interpretative categories in the companion paper.',
 'The Lean module maps a historical five-constructor proof-kind type bijectively to these five constructors. The mapping is explicitly authored, so the bijection proves the finite correspondence as defined. It does not establish the interpretation of every mathematical example or count the current dashboard categories.'
 ])
review('symbol-grounding',[S('https://eprints.soton.ac.uk/250382/','Harnad 1990, abstract (indexed author-repository record)','Distinguishes intrinsic semantic interpretation from syntactic relations or interpretation supplied by users.'),S(A+'Core.lean','173–175','A1 only asserts the existence of code reproducing the alphabetizer operation.')],
 'Checked the foundational definition and the exact A1 predicate; no understanding is inferred from encoding or self-reference.')
review('structure-and-dynamics',[S('https://www.consc.net/papers/facing.html','Sections 3 and 5','Chalmers argues that functional/structural explanation leaves experience unexplained.'),S(A+'Separation.lean','96–115; isAware_underdetermines_valence','Independent Boolean marker demonstrates underdetermination within the model.')],
 'Attributed the argument rather than treating it as a settled empirical theorem, and retained the precise marker-model limit.',[
 'The structure-and-dynamics argument, associated with David Chalmers, holds that explaining physical relations and causal functions does not by itself explain subjective experience. It is a philosophical argument about explanatory scope.',
 'PhysProof’s AWARENESS conditions specify structural properties. Its separation model appends a free Boolean marker that those conditions ignore, demonstrating underdetermination of that marker. This formal construction does not identify real experience with a Boolean or establish an ordering between AWARENESS and consciousness.'
 ])
review('iit-phi',[S('https://journals.plos.org/ploscompbiol/article?id=10.1371/journal.pcbi.1011465','Integration and Exclusion; Cause–effect structures and Φ-structures; equations 21–23','IIT 4.0 distinguishes system integrated information φ_s from summed distinction/relation structure information Φ.'),S(A+'Core.lean','233–255','AWARENESS predicate does not include an IIT integration measure.')],
 'Corrected version conflation and removed the looping-net analogy, which does not define IIT’s causal irreducibility.',[
 'Integrated Information Theory proposes an identity between experience and an irreducible intrinsic cause–effect structure. Its measures depend on the theory version and a specified causal system; they are not ordinary Shannon mutual information.',
 'In IIT 4.0, system integrated information <code>φ_s</code> assesses irreducibility across partitions and helps select a complex. Structure integrated information <code>Φ</code> sums contributions from the complex’s distinctions and relations. A graph that is not strongly connected has zero system integration at that chosen system level under these definitions; this does not settle every subsystem’s status.',
 'These are claims within a theory of consciousness, not a universally established test of experience. PhysProof’s AWARENESS predicate computes neither measure and makes no claim of felt experience.'
 ])
review('sparse-subframe',[S(I+'SparseSubframe.lean','150–181, 236–312, 490–510','At-most-k nonnegative finite combinations; vocabulary extension keeps old vectors; Lipschitz distance and small readout-component witness.'),S('https://transformer-circuits.pub/2026/workspace/index.html','Formalization of the J-space appendix','Source model uses unions of token-vector cones as a representational lens.')],
 'Separated the exact sparse-cone model from empirical language-model claims; made vocabulary preservation and orthogonal-unit-vector assumptions visible.',[
 'A sparse subframe in this project is the set of nonnegative combinations of at most <code>k</code> vectors from a chosen family. <code>JSpace</code> is the union of these finite-support cones; it is nonempty because it contains zero.',
 'Extending the vocabulary while preserving every old vector can only enlarge this set and decrease distance to it. The distance function is 1-Lipschitz. A separate theorem, assuming two orthogonal unit vectors, constructs a vector whose arbitrarily small squared-norm component determines its entire chosen linear readout.',
 'The mathematical model supports analysis of a verbalizable-representation lens. It does not prove that an actual language model has a conscious workspace or that every low-energy component carries meaning. Intuition: a restricted palette of vector directions permits some mixtures, and adding directions expands the available mixtures.'
 ])
review('free-energy-principle',[S('https://www.nature.com/articles/nrn2787','Abstract and key points','Proposed brain-theory framework using a variational free-energy bound.'),S('https://www.fil.ion.ucl.ac.uk/~karl/Life%20as%20we%20know%20it.pdf','Page 1 abstract; Markov-blanket construction','Statistical internal/external separation, with ergodicity and dynamical assumptions in a heuristic argument.')],
 'Confirmed the proposed framework and conditional-independence meaning; the retained limits avoid reading a heuristic argument as an unconditional theorem about every persistent object.')
review('autopoiesis',[S('https://www.sciencedirect.com/science/article/pii/S0020737375800150','Maturana 1975, abstract','A recursively regenerated component-production network constitutes its own physical unity.')],
 'Focused the entry on self-production, removing unrelated biological-naturalism and flame analogies that could imply too much.',[
 'Autopoiesis is the self-production of a system’s organization: a network of processes produces components whose interactions regenerate that network and constitute the system as a unity.',
 'The concept was developed to characterize living organization. Mere persistence, feedback or self-copying is not automatically enough to establish the full organization described. Applying it to software or artificial physical systems requires an explicit account of components, production and boundary maintenance.',
 'It does not by itself establish subjective experience, and a simulation of a self-producing process is distinct from demonstrating that organization in the intended physical system.'
 ])
review('misplaced-concreteness',[S('https://www.gutenberg.org/cache/epub/68611/pg68611-images.html','Chapter III, paragraph introducing Fallacy of Misplaced Concreteness','Whitehead names the error of mistaking an abstract representation for concrete fact.'),S(A+'Core.lean','233–255','Formal benchmark predicate requires interpretation and selected records.'),S(A+'Empirical.lean','116–209, 266–279','Authored windows and stub A1–A3 limit claims of automatic empirical grounding.')],
 'Removed the false perfect-dictionary synonym and the assertion that A4 automatically prevents self-flattering abstraction.',[
 'Whitehead’s fallacy of misplaced concreteness is treating an abstraction as though it were the concrete reality it describes. A mathematically precise model can still omit relevant features or represent the wrong thing.',
 'For PhysProof, a proved formula, benchmark predicate or theorem label must be connected to the intended system through justified assumptions and evidence. Passing a broad authored interval check does not automatically establish predictive adequacy or settle a philosophical grounding problem.',
 'Intuition: a map can be internally consistent while placing a lake incorrectly. Checking its symbols is useful; comparing it with the actual terrain answers a different question.'
 ])
