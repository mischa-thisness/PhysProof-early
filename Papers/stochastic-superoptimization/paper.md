# Let Search Wander

**Certified incumbents and the limits of stochastic superoptimization**

PhysProof research manuscript · prepared with Codex · 13 October 2026 · Version 1.0

## Abstract

An optimizer can explore incorrect programs without accepting an incorrect result. The distinction depends on separating its changing search state from a retained, independently checked incumbent. We make that separation explicit in PhysProof through a finite-domain Lean interface, a small obstruction to correctness-preserving local search, and an executable stochastic-search experiment. The formal interface requires successful specified outputs, proves correctness and nonincreasing cost for every finite proposal stream, and bounds fresh counterexample refinements by the size of the declared input domain. A Boolean NOT-language example proves that two equivalent programs can be disconnected under correct local moves yet connected through an incorrect intermediate. A Brainfuck instance reuses a previously hand-found 19-instruction detector and its agreement with an older 102-instruction detector only on encoded spectra. Separately, a four-bit Python experiment records all 24 stochastic runs, exhaustive optima, false-positive samples and incomplete searches. These results formalize a useful separation of responsibilities; they do not verify the Python implementation, reproduce STOKE's x86 benchmarks, prove stochastic convergence, or establish a new physical result. The intellectual starting point is Schkufza, Sharma and Aiken's stochastic superoptimization architecture, read with its published errata and later verification work. [1–5]

## 1. What is allowed to be wrong?

Program optimization combines two different questions. What changes would make an implementation cheaper? Which changes preserve the behavior that matters? A conventional local transformation often answers both at once: apply a rewrite whose correctness is already known and whose expected benefit justifies its use. A search procedure can instead separate these questions. It can explore proposals that fail the specification, using their partial behavior to guide subsequent proposals, while reserving a stricter rule for selecting the result delivered to a user.

The 2013 STOKE paper searches loop-free x86 programs using test-output distance and a performance estimate, checks promising candidates symbolically, and feeds counterexamples back into its tests. It separates random-start synthesis from optimization. Its reported Montgomery-kernel improvement is 1.6 times the compared GCC result, under historical hardware and benchmark conditions. Its search is incomplete; restrictions on validation and unsuccessful synthesis cases remain explicit. The authors subsequently corrected two printed acceptance equations and a SIMD example. These are properties of the cited research, not measurements or corrections first established by PhysProof. [1,2]

Our question is what this architecture contributes to a project organized around machine-checked statements. The answer is narrower than an optimizer for all Lean proofs, but concrete. We can define the contract a candidate must meet, make its check executable on a finite domain, prove that the accepted result remains inside that contract, and provide examples where forcing the search itself to remain correct blocks useful movement. The generator can be stochastic, enumerative, human, or supplied by another program. The preservation theorem does not need to know which.

Throughout this paper, **search state** means the program from which the next proposal is generated. **Incumbent** means the best program retained under the declared acceptance rule. A wrong search state is not an accepted wrong result. Confusing the two would erase the main mechanism under study. Equally, a sound incumbent filter says nothing by itself about how productive a generator is. The paper therefore separates mathematical guarantees, executable observations, prior project results and proposed future use.

## 2. A finite contract with successful outputs

Fix types of programs, inputs and outputs. A problem consists of four pieces of data: an observable interpreter `run`, an expected output function `expected`, a finite admitted domain `D`, and a natural-number cost `C`. The interpreter has type `Program → Input → Option Output`. A value `some y` records successful output; `none` records failure or timeout. What the interpreter omits is outside this contract. If memory effects, exceptions, resource use or termination details matter, the observable semantics must represent them.

For a test set `T`, define successful agreement by

<div class="equation">Passes(T, p) ⇔ ∀ x ∈ T, run(p, x) = some(expected(x)).</div>

The full finite check evaluates `Passes(D,p)`. With decidable output equality it is executable, and `check_iff` connects its Boolean result to this proposition. The theorem is an exact correspondence between a declared check and its declared meaning. It is not evidence that a human chose the right expected function, included every intended input, or modeled every relevant side effect. Those specification choices remain visible data. [4]

Demanding `some` matters. Equality of two interpreter results would also accept `none = none`. In the existing Brainfuck semantics, all nonempty programs agree at zero fuel precisely because they all time out. The theorem `bfFuelBoundedAgree_zero_of_ne_nil` records this hazard, including the exception that an empty program already halts. The new interface therefore asks for a successful specified answer, not merely indistinguishable failure. From a passed full-domain check, `checked_isSome` proves success for each admitted input. [4,6]

Given incumbent `i` and candidate `p`, the acceptance operation returns `p` exactly when the full check passes and `C(p) ≤ C(i)`; otherwise it returns `i`. Ties are permitted in this Lean interface. Assuming `i` already passes, a single update both passes and costs no more than `i`. The proof has two cases. If the check and comparison succeed, their meanings supply the two conclusions. Otherwise the unchanged incumbent supplies them. This is `accept_preserves`; its simplicity is an advantage because the trusted decision is small.

Applying acceptance to a finite proposal list gives `search`. Induction over that list proves the central invariant:

<div class="equation">Passes(D, i) ⇒ Passes(D, search(i, proposals))<br>and C(search(i, proposals)) ≤ C(i).</div>

The induction hypothesis applies to the incumbent produced by the first update, and transitivity composes the cost bounds. `search_preserves` quantifies over arbitrary proposals. It does not assume that the proposals are correct, mutually independent, sampled from a stationary distribution, or likely to contain an improvement. It also does not assume an external verifier is sound: the finite check is defined from the interpreter and specification in the formal model. [4]

The premise that the initial incumbent passes is substantive. The theorem does not repair an incorrect starting result in the absence of a successful candidate. An empty domain also makes a universal condition vacuous; meaningful applications must state why their domain represents the intended task. Our concrete examples use nonempty domains and include rejected variants. These examples establish that the abstraction can be instantiated without claiming that all its instantiations are useful.

This result is a preservation theorem rather than an optimization theorem. It guarantees no deterioration in the selected cost and no violation of the chosen contract. It does not promise a strict improvement or find the cheapest possible program. Changing the domain, expected function, interpreter or cost after a run changes the question; the old certificate cannot silently follow that change. The corresponding implementation lesson is to include those inputs in a result's provenance, not just the candidate's source text.

## 3. Counterexamples shrink ignorance, not necessarily search time

Suppose a candidate passes a smaller test set `T` but fails the complete declared domain. The finite verifier can enumerate the failing inputs. `counterexamples_nonempty_iff` proves that this set is nonempty exactly when the full-domain contract fails. This is stronger than an inconclusive proof attempt: the output contains an actual input on which the modeled candidate does not return the required successful output. [4]

Take such an input `x`. It cannot already belong to `T`, because the candidate passed every member of `T`. Inserting it therefore increases the cardinality by one, preserves the old tests, and makes this candidate fail the refined test set. The freshness, cardinality and rejection facts are combined in `refinement_progress`; insertion retains the old tests. A separate monotonicity result says that passing the larger test set implies passing the smaller one. Refinement removes possible candidates; it does not create new ones that were previously excluded.

If all tests remain inside a finite domain and every refinement is fresh, after `n` refinements the cardinality is `|T₀| + n`. Consequently

<div class="equation">|T₀| + n ≤ |D|.</div>

The theorem `refinement_count_bound` proves this arithmetic bound from strict growth and domain inclusion. It bounds successful additions of new counterexamples, not total proposals, verifier calls or elapsed time. A generator can repeat a known bad candidate, fail to propose a good one, or spend indefinitely in an unproductive region. Finite learning of all relevant test inputs is not a convergence proof for the optimizer.

This distinction becomes more important beyond finite exhaustive checking. A verifier for programs with loops can fail because an invariant was not discovered; that does not mean it has found a counterexample. The 2017 STOKE followup separates bounded verification used to generate counterexamples from sound verification of final loop equivalence. It also identifies overfitting when the search retains only the fastest test-passing candidate. The roles are complementary, but their output meanings are different. Our finite model makes the counterexample equivalence exact only because every declared input can be checked. [3]

The formal negative control `samples_insufficient` uses a two-input Boolean problem. Identity and a constant-false candidate agree on the false input; they disagree on true. This tiny example carries the logical point without an appeal to probabilities. Passing every observed test does not establish passing every admitted input when the observed set is smaller. More complicated statistics can estimate reliability under sampling assumptions, but they do not turn that implication into a valid universal statement.

## 4. Correct local moves can disconnect good programs

Consider programs made only of Boolean NOT instructions. A program is represented by its instruction count `n`, and its behavior is repeated negation. The target behavior is identity on both Boolean inputs. Zero NOTs and two NOTs both compute identity; one NOT does not. Let a local move insert or delete exactly one instruction. From two instructions, every possible local successor has either one or three NOTs and is therefore incorrect.

The Lean theorem `not_no_correct_path` proves that there is no finite path from two NOTs to zero NOTs whose steps are these local mutations and whose destinations all satisfy the identity contract. A path of length zero stays at two. Any nonempty path would need a correct first successor, which does not exist. Thus the claim concerns an explicit language, an explicit neighborhood and an explicit semantic condition. It does not generalize to a neighborhood that already includes removing a pair of NOTs. [4]

<!-- FIGURE:barrier -->

**Figure 1. A permitted search excursion and a protected incumbent.** The search visits two NOTs, one NOT, then zero NOTs. The middle program is wrong; the incumbent remains at two until the correct zero-instruction candidate arrives. The controls illustrate the formal example and do not execute Lean in the browser.

The companion theorem `not_path_through_wrong_candidate` exhibits that two-step route. The candidate with one NOT fails the check, so the incumbent remains at two. The candidate with zero NOTs passes and has lower cost, so the incumbent becomes zero. Correctness of the retained result survives the search's incorrect intermediate. This is the smallest substantive reason to keep discovery rules separate from acceptance rules.

The result establishes a possibility rather than a general prescription. Different representations or larger semantics-preserving moves can reconnect the correct subspace. Adding such moves may be better than stochastic excursions for a particular domain. Nor does the existence of a short path make random search likely to find it. The formal example isolates the structural restriction; the later experiment asks what one specified stochastic procedure actually does under a finite budget.

## 5. A prior detector makes the domain boundary concrete

PhysProof already contains a Brainfuck program, `tinyGapDetector`, with 19 flat instructions and a proof that it returns the gap verdict on every unary-encoded finite spectrum at fuel at least 19. The older detector has 102 flat instructions. The two counts use the same unit, and their rendered lengths agree with those counts. This shorter program was found by hand before the present integration. The current search framework does not claim to have discovered it. [5]

The all-encoding theorem is particularly valuable because it is stronger than agreement on a chosen finite sample of spectra. Nevertheless its domain restriction is essential. The two programs disagree on the byte tape `[2,1]`, which is not the encoding of any spectrum; the disagreement persists at every common fuel of at least 1250. Hence the shorter program cannot replace the older one as an unrestricted function over arbitrary byte tapes. The encoding also performs substantial membership work before the detector runs. A short decoder is not by itself a short description of that entire computation.

The new `gapProblem` specializes the finite acceptance interface to the actual Brainfuck interpreter, a finite set of spectra, a fixed fuel budget, the encoded-input oracle and flat instruction count. `gap_passes_iff` identifies its successful-output condition with the existing `BFFuelBoundedMeets` predicate. The hypothesis `∀ spec ∈ spectra, 25 * (encodeUnary spec).length + 1200 ≤ fuel` gives the old detector a valid starting certificate. The prior equivalence theorem supplies a certificate for the shorter candidate on the same chosen domain. [4–6]

`gap_accepts_tiny` then proves that offering this known candidate really updates the incumbent. More usefully, `gapSearch_with_tiny` permits any subsequent proposal list: after the short candidate has been offered, the final result still satisfies the finite encoded-domain oracle and has at most 19 flat instructions. This combines a concrete existing improvement with the generic preservation theorem. It does not assert that a later arbitrary candidate works on every encoded spectrum; the search gate here checks the finite domain fixed for that run.

Finally, `tiny_rejected_off_image` makes the broadening error explicit. Any byte-tape domain containing `[2,1]` rejects unrestricted agreement between the two detectors at sufficient common fuel. This is a regression obligation, not an incidental caveat. It prevents a narrower correct statement from acquiring a broader interpretation simply because the optimization is impressive. No minimality theorem, Kolmogorov-complexity claim or new physical gap theorem is added.

## 6. A small experiment reports its entire search budget

The executable experiment is deliberately small enough to inspect exhaustively. Programs have four slots over nine operations: no-op, addition by one or two, XOR by one, two or three, left or right shift by one, and bitwise NOT. Values are unsigned four-bit quantities with wraparound after every operation. All 16 possible inputs are admitted. Cost counts non-no-op instructions; it is neither measured latency nor energy. Exhaustive enumeration covers exactly 9⁴ = 6,561 programs for each target. [7]

The search begins with two sample inputs, 0 and 1. In synthesis it scores sample-output bit mismatches; in optimization it adds a weighted instruction-count term. Uniform replacement of one selected slot gives a symmetric proposal rule, including self-proposals. A sample-perfect candidate invokes full-domain validation; a failure adds a counterexample. Both the current and proposed costs are recomputed after refinement, so the acceptance comparison never combines scores computed under different test sets. A separately maintained incumbent changes only after full-domain validation and strict cost improvement. The Python gate's strict comparison is compatible with, but is not a verified implementation of, the Lean interface's nonincreasing comparison.

Each of eight fixed seeds receives 500 synthesis proposals and 500 optimization proposals. Across three targets this gives 24 stochastic runs. A further 24 comparison runs accept only correct search states and begin at the original target. This comparison has the same proposal count, but it is not a controlled ablation: initialization and acceptance both differ. More decisively, exhaustive graph analysis shows that every chosen target is isolated in its correct one-slot component. The comparison is a deliberately trapped local-search control, not evidence that stochastic search generally outperforms correctness-preserving optimization.

| Target | Initial cost | Finite optimum | Equivalent programs | Target's correct component | Stochastic optimum hits | Correct-only hits |
|---|---:|---:|---:|---:|---:|---:|
| Increment twice | 2 | 1 | 75 | 1 | 2/8 | 0/8 |
| Cancel XORs | 3 | 1 | 88 | 1 | 2/8 | 0/8 |
| Shift after increment | 2 | 2 | 59 | 1 | 8/8 | 8/8 |

The stochastic final costs, in seed order 0 through 7, are `[2,2,1,2,1,2,2,2]`, `[2,2,3,2,3,3,1,1]` and `[2,2,2,2,2,2,2,2]`. The last target starts at an optimum and records zero improvements. Several runs on the first two targets miss a known cheaper program. These failures belong in the result: a finite-budget heuristic can preserve correctness while remaining an incomplete optimizer.

Across the stochastic runs, 37 candidates pass the current samples but fail exhaustive validation. The search accepts 5,819 incorrect intermediate moves, while every recorded incumbent remains valid over all 16 inputs. Additional exhaustive diagnostics produce the incorrect-move count; they are excluded from algorithmic validator-call accounting and make wall-time comparisons inappropriate. The receipt records seeds, budgets, programs, refinements, trajectories, instruction set, Python version and source hash. Eight regression tests and independent replay of all 48 runs passed in the integration receipt. These are executable observations rather than kernel proofs of Python behavior. [7,8]

A separate nine-program control uses two slots and only `nop`, `add1` and `add2`. The target `add1; add1` has no distinct equivalent one-slot neighbor, while `nop; add2` is shorter and equivalent. The path through `nop; add1` is incorrect in the middle. This independently enumerated control illustrates the same kind of obstruction as the Lean NOT-language example. The two implementations have different semantics; no formal correspondence between them is claimed.

## 7. Exponential weights do not import a physics theorem

For a fixed cost function, define a positive weight by `w(p)=exp(-β C(p))`. Ratios cancel any common normalizing factor. A symmetric-proposal Metropolis rule therefore uses

<div class="equation">α(p → q) = min{1, exp[-β(C(q) - C(p))]}.</div>

The original paper prints a quotient of costs in Eqs. 6 and 14; the authors' errata replaces it with the difference above. At β = 1, lowering cost from two to one should be accepted with probability one. The misprinted quotient would give `exp(-1/2)`. Our regression test checks the corrected behavior. This is an implementation correction based on an existing public erratum, not a new discovery claimed here. [2,7]

The weighting resembles the Boltzmann form in PhysProof's Wilson–Gibbs measure construction. That resemblance is algebraic. Here cost counts instructions and β is a search parameter; neither is physical action, energy or measured temperature. Moreover, counterexample refinement changes the cost function during the run. Statements about a stationary distribution, detailed balance or convergence for a fixed chain do not automatically apply to this adaptive process. None of those stochastic theorems is proved by the present module. [9]

The existing project theories help keep the remaining boundaries explicit. `FilterPrecision` distinguishes the correctness of accepted outputs from generator efficiency. `Goodhart` exhibits failure of proxy optimization outside a regime where proxy and goal agree. `KolmogorovUncomputable` distinguishes an unrestricted description-length question from particular computable fuel-bounded measures. Those prior results explain why a finite optimizer and its perfect retained-output record do not establish universal optimization, hardware speed, intelligence or physical progress. They are background connections, not new consequences of the experiment. [9]

## 8. Reproducibility and the next useful test

The formal source is `PhysProof/Foundations/ItFromBit/CertifiedSuperoptimization.lean`, under the namespace `PhysProof.ItFromBit.CertifiedSuperoptimization`. The final source receipt records a successful 870-job targeted wrapper build, 13 pure-kernel guards and six printed transitive axiom closures containing only the standard Lean axioms `propext`, `Classical.choice` and `Quot.sound`. No custom axiom, `sorryAx` or `native_decide` supports the guarded results. A combined worker build separately completed 9,036 jobs. These are source-bound local compilation records; the receipt explicitly distinguishes them from clean public bootstrap, independent kernel replay, canonical integration and publication. [4,8]

This manuscript uses reviewed dependency commit `0495096bf3ea7479c3612d27207a8dfaedb86f98`. Its claim audit maps each formal claim to declaration names, each experimental claim to the exact receipt, and historical statements to primary sources. The reading edition's controls illustrate the Boolean example; they are not a browser-hosted proof checker. The PDF replaces interaction with a static account of the same three states. Rebuilding the reading edition checks its manuscript and asset inputs, while the PDF receipt binds the generated print artifact to that edition.

The next useful application is a frozen, project-relevant program family with a successful-output oracle and a cost meaningful to an actual consumer. Before comparing search strategies, choose the representation and neighborhood, include held-out targets, preserve all failed runs, and equalize a resource budget that includes verification. If runtime is the objective, measure accepted candidates on the intended platform rather than treating instruction count as a timing theorem. A more permissive generator is valuable only when it increases independently validated improvements at an acceptable cost.

The contribution here is an inspectable boundary: arbitrary discovery can feed exact finite acceptance, counterexamples can improve the discovery signal, and a protected incumbent can survive excursions through wrong programs. Elementary preservation and counting arguments support that boundary; the small obstruction shows why it can matter. Its limits are equally constructive. The specification remains a modeling decision, finite tests remain finite, and search quality remains an empirical question. Keeping these obligations distinct makes a more adventurous search compatible with a more trustworthy result.

## References and evidence

<span id="ref-1"></span>**[1]** Eric Schkufza, Rahul Sharma and Alex Aiken. *Stochastic Superoptimization*. ASPLOS 2013. DOI: [10.1145/2451116.2451150](https://doi.org/10.1145/2451116.2451150). [Author-hosted paper](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf). All eleven PDF pages and rendered equations inspected.

<span id="ref-2"></span>**[2]** Schkufza, Sharma and Aiken. [Author-hosted errata for ASPLOS 2013](https://theory.stanford.edu/~aiken/publications/papers/asplos_13_errata.txt). Corrections to Eqs. 6 and 14, Fig. 13 and a citation. Retrieved 13 October 2026.

<span id="ref-3"></span>**[3]** Berkeley Churchill, Rahul Sharma, JF Bastien and Alex Aiken. *Sound Loop Superoptimization for Google Native Client*. ASPLOS 2017, pp.313–326. [Author-hosted paper](https://theory.stanford.edu/~aiken/publications/papers/asplos17.pdf). Pages 1–4 used for the verification architecture and overfitting discussion; no implementation reproduction.

<span id="ref-4"></span>**[4]** PhysProof. `CertifiedSuperoptimization.lean`, final source SHA-256 `bddc9b3e3f298e64f3b6a71fa631b8642f2d1a102433bf600ebf3799b618d6f3`. Source and declaration map in the [claim audit](/stochastic-superoptimization/claim-audit.json); proof receipt `META/stoke-2026-10-13/proof/validation-final.json`.

<span id="ref-5"></span>**[5]** PhysProof. `PhysProof/Foundations/ItFromBit/ShortGapDetector.lean`. Prior hand-found detector, encoded-domain equivalence, same-unit counts and off-image controls. Pinned by the manuscript dependency revision and [claim audit](/stochastic-superoptimization/claim-audit.json).

<span id="ref-6"></span>**[6]** PhysProof. `PhysProof/Foundations/Interpretability/FuelBoundedAgreeBF.lean`. Successful-output specification interface and zero-fuel agreement control. Pinned by the manuscript dependency revision.

<span id="ref-7"></span>**[7]** PhysProof. `scripts/stoke-superopt.py`; `tests/test-stoke-superopt.py`; experiment receipt `META/stoke-2026-10-13/integration/experiment.json`. The exact 24 stochastic and 24 comparison runs are pinned by the [claim audit](/stochastic-superoptimization/claim-audit.json).

<span id="ref-8"></span>**[8]** PhysProof. `META/stoke-2026-10-13/integration/validation.json`. Combined worker source checks, targeted and full builds, eight Python tests and independent replay of all 48 runs. Local evidence with the integration boundaries stated in that receipt.

<span id="ref-9"></span>**[9]** PhysProof prior context. `Foundations/ProofEconomy/FilterPrecision.lean`, `Foundations/ProofEconomy/Goodhart.lean`, `Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean` and `Physics/QFT/Constructive/WilsonGibbsMeasure.lean`, all under `PhysProof/`. Interpretive connections only; no new physics assertion.
