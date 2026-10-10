# Formal mapping: computational life, self-reference and awareness

## Which existing declarations can support a precise integration?

### Takeaway

PhysProof contains useful computation, representability, complexity and structural-awareness interfaces, but source inspection found no BFF self-modifying semantics or theorem connecting spontaneous replication to symbiogenesis. The useful integration now is a claim-to-declaration dossier with explicit missing bridges and a reproducible experiment/proof queue, rather than a new theorem called “life.”

Inspection context: session 936, investigation `life-computation-2026-10-09`, coordinator-assigned read-only source review. Root HEAD was `d558cd5f94e2acbc56dc0f920175136fc1f3cda9`; the checkout was already dirty. Hashes below bind the source bytes actually inspected, not a clean-commit build. **No Lean compilation, axiom-closure computation, kernel replay or publication verification was performed by this researcher.** Existing guards were source-inspected only.

### Cited Findings

| Video/research idea | Exact local anchor | What the source actually provides | Missing bridge / safe interpretation |
|---|---|---|---|
| A machine represents its own map-making computation | `PhysProof.Awareness.PhysicalAwareSystem.AlphabetizationClosure` | There exists a code whose interpreter output equals the alphabetizer output on encoded states. | Representability is distinct from reproduction of code, organism reproduction or spontaneous emergence. [Core.lean:173](../../PhysProof/Foundations/Awareness/Core.lean#L173) |
| Fixed point / self-reference | `PhysProof.Awareness.ComputedByCode`, `PhysProof.Awareness.HasKleeneFixedPoint` | Operator computation is an explicit hypothesis; the fixed point is equality of interpreted behavior. | Does not assert that code copies its bytes, nor a time/space cost, ecological success or a probability of emergence. [FixedPoint.lean:107](../../PhysProof/Foundations/Awareness/FixedPoint.lean#L107) |
| PhysProof already proves a Kleene anchor | `PhysProof.Awareness.physproof_alphabetizer_has_kleene_fixed_point_unconditional` | Chooses the empty code and closes by `rfl` for the declared constant interpreter. The docstring explicitly discloses the stub witness. | Cannot cite this as replication by the real BF interpreter. [FixedPoint.lean:166](../../PhysProof/Foundations/Awareness/FixedPoint.lean#L166) |
| Genuine computability-theoretic recursion | `Nat.Partrec.Code.fixed_point₂` | Requires `Partrec₂ f` and concludes `∃ c, eval c = f c`. | Strong mathematical foundation, but transporting it to BFF requires an actual adequate encoding/simulation and partial semantics; a wrapper adds little by itself. [Mathlib PartrecCode.lean:1023](https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Computability/PartrecCode.lean#L1023) |
| Executable, nonconstant self-representation | `PhysProof.Awareness.bfInterp_gapCode_closure`, `PhysProof.Awareness.NonDegenerate`, `PhysProof.Awareness.A1Rich` | A real BF program recovers a finite-spectrum verdict; output and code behavior distinguish concrete cases. | This is execution of an externally supplied code word, not self-construction or self-copy. `bfInterp` uses fuel `25 * input.length + 1200` and returns `[]` after parse failure/exhaustion. [RichWitness.lean:143](../../PhysProof/Foundations/Awareness/RichWitness.lean#L143), [RichWitness.lean:186](../../PhysProof/Foundations/Awareness/RichWitness.lean#L186) |
| BF execution substrate | `PhysProof.BFState`, `PhysProof.BFConfig`, `PhysProof.BFStep`, `PhysProof.bfExecOne`, `PhysProof.bfRun` | BF has an `Int → UInt8` data tape, one data pointer, input/output buffers, and a separate list of AST instructions. | The current interpreter is ordinary BF. Its immutable code list cannot be relabeled as BFF's shared mutable code/data tape. [Brainfuck.lean:260](../../PhysProof/Foundations/ItFromBit/Brainfuck.lean#L260), [Interpreter.lean:138](../../PhysProof/Foundations/ItFromBit/Interpreter.lean#L138) |
| Computational universality | `PhysProof.brainfuck_simulates_register_machine_from_zero` | Simulation of a halting run from zero, subject to instruction-count, valid register, valid final-PC and byte-register trace bounds. | The theorem retains `instructions.length ≤ 256` and `rmTraceSmall`; do not claim it proves unrestricted BFF universality, self-modification or open-ended evolution. [TuringComplete.lean:4433](../../PhysProof/Foundations/ItFromBit/TuringComplete.lean#L4433) |
| Increasing algorithmic complexity | `PhysProof.UniversalInterpreter`, `PhysProof.kolmogorovComplexity`, `PhysProof.CanSimulate`, `PhysProof.invariance_theorem` | The structure contains only `eval : ℕ → Option (List UInt8)`. The complexity is the least numeric index producing a string (or zero off image); the invariance theorem requires supplied simulation bounds. | The name `UniversalInterpreter` supplies no universality proof. This is not automatically prefix-free bit complexity, compression size or an empirical growth metric. [KolmogorovComplexity.lean:158](../../PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean#L158), [KolmogorovComplexity.lean:344](../../PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean#L344) |
| Limits of measuring optimal descriptions | `PhysProof.KolmogorovUncomputable.Kc_not_computable`, `PhysProof.KolmogorovUncomputable.K_not_computable_of_simulates`, `PhysProof.KolmogorovUncomputable.general_interpreter_mutant_false` | Concrete-code least-index uncomputability; a bridge with a computable simulation hypothesis; a counterexample to a universality-free general claim. | Useful caution against treating a compressor's observable output as exact Kolmogorov complexity, not evidence of complexity growth in BFF. [KolmogorovUncomputable.lean:438](../../PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean#L438), [KolmogorovUncomputable.lean:1379](../../PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean#L1379) |
| Constructor / catalytic reproduction | `PhysProof.ConstructorTheory.Constructor`, `PhysProof.ConstructorTheory.ConstructorRetainsAbility.placeholder` | A total transformation maps specified input states to outputs. Repeatability is an opaque proposition furnished by a named axiom; the constructor's own state is not explicitly modeled. | Cannot establish von Neumann construction, catalyst preservation, reproduction or resource sufficiency. A new operational model should not inherit this placeholder as if it were a physical guarantee. [Task.lean:243](../../PhysProof/Foundations/ConstructorTheory/Task.lean#L243), [Task.lean:272](../../PhysProof/Foundations/ConstructorTheory/Task.lean#L272) |
| Functional/behavioral comparison | `PhysProof.Cognition.Bisimilar`, `PhysProof.Cognition.cogarch_bisim_undecidable`, `PhysProof.Cognition.architectural_reduction_no_general_test` | For unrestricted `Nat.Partrec.Code`, equality of partial input/output functions against a fixed target is not computably decidable. | This is extensional functional equivalence, despite the name “Bisimilar”; it is not a timed interactive bisimulation, ToM benchmark result, or impossibility of finite tests. [BisimUndecidable.lean:81](../../PhysProof/Foundations/Cognition/BisimUndecidable.lean#L81), [BisimUndecidable.lean:102](../../PhysProof/Foundations/Cognition/BisimUndecidable.lean#L102) |
| Self-reference vs self-modeling | `PhysProof.Cognition.selfRelated_not_selfRepresenting`, `PhysProof.Cognition.selfRepresenting_not_selfRelated` | Explicit countermodels for two independent relations on abstract contents. | Useful vocabulary separation; provides neither a cognitive implementation nor a theory of consciousness. [AwarenessBridge.lean:358](../../PhysProof/Foundations/Cognition/AwarenessBridge.lean#L358) |
| Consciousness / AGI / awareness | `PhysProof.Awareness.PhysicalAwareSystem.IsAware`, `PhysProof.Awareness.consciousness_underdetermined`, `PhysProof.Awareness.isAwareRich_underdetermines` | A1–A4 structural predicate; arbitrary marker assignments remain possible over the same system at declared and rich grades. | The markers have deliberately free Boolean semantics. This proves logical silence of the specification about the labels, not a scientific theory or a verdict that real AI is conscious/unconscious. [Core.lean:249](../../PhysProof/Foundations/Awareness/Core.lean#L249), [Markers.lean:106](../../PhysProof/Foundations/Awareness/Markers.lean#L106), [Rich.lean:307](../../PhysProof/Foundations/Awareness/Rich.lean#L307) |

The source artifact hashes below are SHA-256, obtained with `sha256sum`. They identify each table entry's inspected bytes. Paths are relative to the repository root.

| Source | SHA-256 |
|---|---|
| `PhysProof/Foundations/Awareness/Core.lean` | `e28e86fa7d2e55be61b336c7f2ab4dcc6eff223354b5280ece90904bf6be06fa` |
| `PhysProof/Foundations/Awareness/FixedPoint.lean` | `bcf7ec02ecbb98ef9313ea956576f4691f91d87459c61b5db770d177ce5df5f5` |
| `PhysProof/Foundations/Awareness/RichWitness.lean` | `0edc4423e6dad7112a8c2d168129b6da971198ba253ada1a631674c2735236b2` |
| `PhysProof/Foundations/Awareness/Markers.lean` | `abebd1630d02060a807f405bc9370434b2a6c9d9e636a7f1b9f695c66a9faa4e` |
| `PhysProof/Foundations/Awareness/Rich.lean` | `fa5ab595fb4ed94862a933c7bbfa22d279fae7b6be5b843dc050fd88d987f632` |
| `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean` | `a33caf6aacea5f663b47c1903788908f1732404d0a52bbad834f67184c5ed61b` |
| `PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean` | `1a39d57a4b852e853358fbbea8103661a7d257fadc33aa949607df955f306517` |
| `PhysProof/Foundations/Cognition/BisimUndecidable.lean` | `9c8cfd4c4e994d21f96b7fd73e2efd3e3321948a7f80bdef1ec592439cd101f8` |
| `PhysProof/Foundations/Cognition/AwarenessBridge.lean` | `db2c13f9b653b7b67ff82954b29395f12b1e728607a71ef33b753d4a746d66ba` |
| `PhysProof/Foundations/ItFromBit/Brainfuck.lean` | `f9eabeb6e2aff244e61d4848fc394e7cf7732f440749065f4ad112149b7f596f` |
| `PhysProof/Foundations/ItFromBit/Interpreter.lean` | `1c3cb4ab584f08dd8fa4b5f1ddf85be25abed801d646d2e1d66c81a748deb7f5` |
| `PhysProof/Foundations/ItFromBit/TuringComplete.lean` | `24b7324258587c2e916fd0053b850e4271cd1078e7ac03ac7567187b658111bd` |
| `PhysProof/Foundations/ConstructorTheory/Task.lean` | `a981ad9c34c2bd5b1288f798c668db381cc3a99e305fb5639b920d4a2bd87883` |
| `.lake/packages/mathlib/Mathlib/Computability/PartrecCode.lean` | `543fdfc34bbc62e0d2bdff524be58e58abdd4ebded0ca25fac7edf791aadb2df` |

### Inferences

- A1 representability, code self-copy, robust reproduction in a population, universal computation, adaptive complexity growth and phenomenal consciousness are six separate predicates. The inspected source supports no chain of implication through all six.
- The best current formal contribution is to make those missing bridges inspectable and to give the next operational theorem a precise substrate and test oracle.
- Symbiogenesis requires a merger that produces an integrated reproducing unit with heritable consequences. Mere function composition, concatenating tapes, or proving `Task.compose` associative does not establish it; that source theorem discards the intermediate boundary definitionally.

### Gaps

- No direct BFF module, replication predicate or symbiogenesis theorem was found by targeted repository searches. This is a search result, not a complete theorem census.
- Existing source guards were not run; source inspection must not be upgraded to current kernel verification.
- The video's exact transcript and all claim timestamps are the coordinator/source-ingestion researcher's responsibility; this note maps the assigned themes without inventing video quotations.

## What minimal future proof would add useful evidence?

### Takeaway

The smallest serious target is **a pinned BFF execution semantics plus one verified replication trace or family**, followed by a finite-substrate capacity result. This would connect the research's actual mutable programs to proof; an SRT wrapper would not.

### Cited Findings

- BFF changes the computational substrate: code and data share a mutable byte tape, two heads copy between cells, and paired programs are executed then split. The original simulation fixes program size and execution budget; the existing PhysProof BF AST semantics differs in precisely those features. [Computational Life, §2–2.1](https://arxiv.org/html/2406.19108v2#S2); [Brainfuck.lean:284](../../PhysProof/Foundations/ItFromBit/Brainfuck.lean#L284)
- SRT only supplies extensional fixed points under a partial-recursive premise. It contains no BFF instruction semantics, fuel budget, resource accounting, evolutionary history or empirical emergence frequency. [Mathlib PartrecCode.lean:1023](https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Computability/PartrecCode.lean#L1023)
- The 2026 BFF study distinguishes first appearance from population takeover and concludes that suitably chosen mutation distributions can discover replicators efficiently without pairwise execution. It also documents dialect variation and an imperfect operational detector. These make semantics and outcome definitions load-bearing choices. [Knierim et al., §§1–2](https://arxiv.org/html/2607.01483v1)

### Inferences

Recommended future target path: `PhysProof/Foundations/ItFromBit/BFF.lean` (a new module within an existing directory; proposed, not created). Do not modify `BFStep`, `IsAware`, A1–A4 or permanent admissions.

Acceptance criteria for the first implementation:

1. Pin one published executable dialect and its source revision, byte-to-op mapping, boundary rule, initial heads, instruction fetch rule and fuel accounting. Original BFF and `bff_selfmove` must not be silently mixed.
2. Represent code and data by the same finite tape; instruction fetch must read the *current* mutated tape. Prove one-step execution matches a separately stated small-step relation.
3. Cover decrement/increment wraparound, head boundaries, nested bracket scanning, unmatched brackets, no-ops, instruction mutation before fetch, termination and fuel exhaustion with discriminating concrete cases.
4. Pin a published candidate tape and define a replication predicate specifying source preservation, offspring location, relevant payload bytes and repeatability. Verify an actual trace, or prove a family over explicit allowed food tapes. A detector's sampled acceptance must remain distinct from a universal replication theorem.
5. Re-run the candidate for several generations and include a negative candidate that copies inert bytes but loses the copying mechanism. Report input bytes, semantics revision, fuel and final bytes; preserve an independent oracle trace.
6. Run the permitted targeted build and pure-kernel/no-sorry checks; then integration build as required. Until then label the target `proposed`, not `proved`.

A second scoped target can prove a **finite capacity ceiling**: a soup with `N` slots of `L` bytes has exactly `256^(N*L)` raw tape configurations. Include control state for in-execution counts. This gives a finite bound on the number of distinct physical tape states and an explicit raw encoding length `8*N*L`; a fixed deterministic update then cannot visit new tape configurations forever. Be precise about randomness: externally supplied unbounded random bits break deterministic recurrence reasoning, though they do not enlarge the instantaneous fixed-size tape space. Unbounded history, supplied clock or growing external records are additional resources and must be counted separately. This result would limit claims of literally unbounded instantaneous complexity in a fixed soup; it would not refute finite-run increases in a chosen metric or biological open-ended evolution.

A third later target could formalize provenance-aware copying and merger depth/width with rollback under a blocking rule, allowing the same executable semantics to support an experiment that distinguishes *discovery* from *takeover*. This is useful only after the semantics and detector contracts are fixed.

### Gaps

- Source revision, example tape and replication detector implementation must be obtained and checked before theorem statements are frozen. This note inspected papers, not their complete executable repositories.
- Exact finite-state counts depend on boundary and control-state conventions; the displayed tape-space count deliberately excludes transient heads, counters and scheduler/PRNG state.
- No proposed target here is implemented or tested.

## What counterexamples and falsifiers should the dossier preserve?

### Takeaway

Use existing counterexamples to police conceptual boundaries, and design new experiments around replicator survival and measurement artifacts. Preserve unresolved biological and consciousness claims as unresolved claims, rather than inventing axioms or silently redefining AWARENESS.

### Cited Findings

- The rich BF source exhibits two different behaviors and explicitly refutes **unrestricted** fixed points via `PhysProof.Awareness.bf_unrestrictedSRT_false`. Arbitrary maps cannot replace the computability premise. [RichWitness.lean:331](../../PhysProof/Foundations/Awareness/RichWitness.lean#L331)
- `PhysProof.Awareness.stub_fails_A1Rich` and `PhysProof.Awareness.thermostat_not_isAwareRich` separate declared and rich grades. Declared AWARENESS satisfaction cannot be treated as a strong intelligence result. [RichWitness.lean:241](../../PhysProof/Foundations/Awareness/RichWitness.lean#L241), [Rich.lean:269](../../PhysProof/Foundations/Awareness/Rich.lean#L269)
- `PhysProof.KolmogorovUncomputable.general_interpreter_mutant_false` refutes a general uncomputability claim over interpreters lacking simulation/universality assumptions. [KolmogorovUncomputable.lean:1455](../../PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean#L1455)
- The 2026 BFF detector study describes a shifting-copy false positive whose copying mechanism eventually destroys itself. It explicitly treats detector thresholds and finite generation checks as operational choices. [Knierim et al., §2, footnote 2](https://arxiv.org/html/2607.01483v1#S2)
- Free markers remain unconstrained even at the rich grade: `PhysProof.Awareness.isAwareRich_any_marking_profile`. This is specification underdetermination, not evidence about phenomenal experience. [Rich.lean:320](../../PhysProof/Foundations/Awareness/Rich.lean#L320)

### Inferences

Concrete falsifiers / controls to put in the integration queue:

- **Replication versus mere byte regularity:** a low-complexity inert string, a transient copier, and the documented destructive shifting copier should not count as robust reproducing lineages after the operational lifetime requirement. Failure of this negative control invalidates the detector, not replication theory.
- **Discovery versus takeover:** measure first robust replicator independently of compressed soup size; compare paired execution against mutation-only controls at matched changed-byte budgets and program evaluations. A change in compression with no independently detected robust lineage falsifies compression-only inference.
- **Composition as a necessary mechanism:** block mergers while keeping the outcome definition fixed. Replicators still appearing falsifies necessity for first appearance; it says less about takeover speed or lineage diversity.
- **Finite benchmark versus general capability:** hold out transformed tasks, paraphrases and task families and report contamination controls. No finite benchmark score logically proves equivalence of arbitrary partial programs; the existing Rice result concerns the unrestricted setting only.
- **Behavior versus consciousness:** give operational behavior evidence its own row. Any bridge from a score to experience requires a separately stated theory and empirical support; AWARENESS markers cannot supply it.
- **Increasing complexity:** state the metric, substrate size, observer/compressor and baseline. Copies can increase abundance while lowering description length of the whole population; a density curve is not automatically a complexity curve.

### Gaps

- The biological evidence, LLM theory-of-mind evidence and exact video functionalist claims are covered by other assigned researchers. This note makes no independent verdict on those empirical questions.
- No empirically justified Lean consciousness predicate was found or introduced. The existing free-marker theorems cannot settle the functionalist dispute.
- Practical benchmark evidence does not instantiate `Bisimilar` without an implementation/encoding bridge, and abstract `Bisimilar` does not model all forms of interactive embodied behavior.
