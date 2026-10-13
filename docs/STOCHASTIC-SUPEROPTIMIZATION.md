# Stochastic superoptimization integration

This integration transfers the discovery/validation architecture of Schkufza,
Sharma and Aiken's [2013 STOKE paper](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf)
into a bounded PhysProof experiment and a Lean acceptance interface. It follows
the [official errata](https://theory.stanford.edu/~aiken/publications/papers/asplos_13_errata.txt),
including the difference-based Metropolis acceptance rule. See the
[research report](../reports/Stochastic%20superoptimization%20for%20PhysProof.md)
for project implications and source limits, and the
[source provenance](../META/stoke-2026-10-13/research/sources.json) for retrieval
hashes and reading scope.

**Landing status:** this package is prepared in claimed worker branches based
on `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`. Worker validation and the combined
integration branch are distinct from landing on canonical `main`. Main landing,
canonical report regeneration and publication remain the designated integrator's
steps; this document does not certify them. See the
[integration evidence directory](../META/stoke-2026-10-13/integration) for the
current source-bound checks and handoff.

The [proof worker receipt](../META/stoke-2026-10-13/proof/validation.json)
records a successful targeted wrapper build at the final source hash,
13 pure-kernel assertions and six printed axiom closures containing only
standard Lean axioms. The [research receipt](../META/stoke-2026-10-13/research/validation.json)
records the source audit and document-link checks. These local receipts do not
establish a full canonical build or publication.

## Components and boundaries

| Component | Purpose | Evidence boundary |
|---|---|---|
| [CertifiedSuperoptimization.lean](../PhysProof/Foundations/ItFromBit/CertifiedSuperoptimization.lean) | Finite-domain successful-output checks; retained-result invariants; counterexample refinement; Brainfuck specialization | Lean semantics and the stated finite domain/fuel/cost |
| [stoke-superopt.py](../scripts/stoke-superopt.py) | Seeded two-phase search with an exhaustive acceptance gate | Total four-bit toy ISA; Python implementation |
| [test-stoke-superopt.py](../tests/test-stoke-superopt.py) | Formula, correctness, refinement and bounded optimality controls | Executable regression checks, not a verified Python-to-Lean correspondence |
| [experiment.json](../META/stoke-2026-10-13/integration/experiment.json) | Per-run candidates, counters, exact finite optima and limits | Fixed seeds and proposal budgets; instruction counts only |

The Lean module exposes a `Problem` whose interpreter returns `Option Output`,
a total expected output for every admitted input, a finite domain and a natural
number cost. A successful candidate must return `some` of the expected output
on the domain. This excludes accepting two timeouts as success. Search preserves
a checked incumbent while considering arbitrary candidates; it imposes no
soundness or probabilistic assumption on the generator. The declarations are
under `PhysProof.ItFromBit.CertifiedSuperoptimization`:

- `check_iff`, `checked_isSome`: executable checks correspond to successful
  finite-domain output obligations.
- `accept_preserves`, `search_preserves`: accepting one candidate or folding
  an arbitrary proposal list preserves correctness and nonincreasing cost.
- `counterexamples_nonempty_iff`, `refinement_progress`,
  `refinement_count_bound`: failed candidates supply witnesses; fresh
  counterexamples grow the sample set within the finite domain bound.
- `samples_insufficient`: a concrete counterexample to promoting sample
  agreement into full-domain validity.
- `not_no_correct_path`, `not_path_through_wrong_candidate`: a Boolean
  NOT-language example in which correct one-instruction moves cannot connect
  two equivalent endpoints, but a path through an incorrect candidate does.
- `gap_accepts_tiny`, `gapSearch_with_tiny`, `tiny_rejected_off_image`: the
  connection to the existing short detector and its domain boundary.

The Brainfuck connection uses existing results from
[ShortGapDetector](../PhysProof/Foundations/ItFromBit/ShortGapDetector.lean) and
[FuelBoundedAgreeBF](../PhysProof/Foundations/Interpretability/FuelBoundedAgreeBF.lean).
The existing 19-instruction detector was found by hand, and its equivalence to
the 102-instruction detector is restricted to encoded finite spectra at adequate
fuel. The off-image tape `[2,1]` is a mandatory domain-broadening rejection
control. The encoding performs substantial work; no minimality or general
compression result follows.

## Reproduce the finite experiment

Run from the checkout containing the integration:

```sh
python3 tests/test-stoke-superopt.py
python3 scripts/stoke-superopt.py --seeds 0,1,2,3,4,5,6,7 --steps 500 --output .lake/stoke-experiment-replay.json
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Foundations.ItFromBit.CertifiedSuperoptimization
```

The output location is disposable local state. Keep authored research and
committed evidence in `META/stoke-2026-10-13/`; do not overwrite an earlier
receipt to imply that the original run used later source. The integration
receipt carries the script SHA-256, Python version, domain, instruction set,
seeds, per-phase budgets and limitations. A replay comparison should account
for version metadata explicitly rather than erasing it.

The default experiment has three targets and eight seeds. Each stochastic run
uses 1,000 proposals. Exhaustive enumeration finds costs 1, 1 and 2 in the
four-slot, nine-opcode search family. Stochastic search reaches those optima in
2/8, 2/8 and 8/8 runs; the last target starts optimal. The correctness-only
comparison reaches them in 0/8, 0/8 and 8/8 runs. Exact graph enumeration finds
75, 88 and 59 equivalent programs respectively, but each target's correct
one-slot component contains only itself. This deliberately trapped control
illustrates a local-search restriction; it does not establish general stochastic
superiority. Different initialization also confounds a causal comparison of
acceptance rules. Across stochastic runs,
37 sample-perfect false candidates were rejected and 5,819 incorrect search
moves were accepted; all retained incumbents passed full-domain checks. These
are finite model observations, not reproduction of STOKE's x86 benchmarks.

The nine-program Python barrier control separately establishes that a shorter,
equivalent implementation can exist beyond an incorrect one-slot intermediate,
even when the starting program has no different correct one-slot neighbor.
The Lean NOT-language example proves the same kind of obstruction for its
own explicit semantics. These establish a possibility; they do not promise
stochastic discovery or a correspondence between the two implementations.

## Apply the method to project work

1. Freeze the target semantics, permitted inputs, successful output condition,
   fuel/resource policy and cost. Record their exact source revision.
2. Let the search score partial progress. Preserve a separate incumbent and
   replace it only after validation of the frozen obligation.
3. Distinguish a counterexample from an inconclusive verifier result. Add real
   witnesses to the test suite and recompute both compared scores after any
   refinement. A timeout is not proof or disproof.
4. Preserve all attempted seeds, budgets, rejects, verifier costs and failures.
   Compare independently certified improvements using equal resource budgets.
5. If cost models runtime, rerank accepted candidates using the intended
   platform and a stated measurement protocol. Instruction count alone does
   not establish speed or energy savings.

This integration is an explicit research tool. It does not change the autonomous
proof loop, install an x86 optimizer, alter physics statements, or add experimental
validation counts. Using it on production proof search requires a separate,
measured adoption decision. A useful adoption gate is a reproducible gain in
verified results per resource budget on a held-out, project-relevant benchmark
set, without weakening specifications or excluding failed attempts.

## Keep the existing theoretical distinctions

[FilterPrecision](../PhysProof/Foundations/ProofEconomy/FilterPrecision.lean)
separates accepted correctness from generator efficiency.
[Goodhart](../PhysProof/Foundations/ProofEconomy/Goodhart.lean) separates a proxy
from its intended goal. [ParetoMDL](../PhysProof/Foundations/Interpretability/ParetoMDL.lean)
already covers positive weighted scalarization and Pareto minimality.
[KolmogorovUncomputable](../PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean)
separates unrestricted shortest-description questions from specific bounded
computable measures. These existing results should be reused rather than
counted as new consequences of STOKE.

The Boltzmann weight is a mathematical connection to
[WilsonGibbsMeasure](../PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean).
No physical temperature, detailed-balance theorem, mixing bound, convergence
theorem or physics result is inferred. Adaptive tests change the objective;
stationary-chain assumptions require a separate proof if needed.
