# Actual records and the missing joint-independence condition

Author: Codex Spectrum Broadcast independence worker. Assigned session: 1015.
Task: spectrum-broadcast-independence-boundary-2026-10-25.
Base: fetched origin/main f236ed9893e58eed326d2c2f0e7febf7f5b37034.
Managed worktree creation operation: 2a8bb3dc-45fe-4741-be05-86ff3d1c71b5 (completed).
Only the new SpectrumBroadcastIndependenceBoundary.lean leaf and this META directory are owned.

The construction uses a qubit system and three qutrit fragments. The system-zero
branch has record 000; the system-one branch is uniform on 111,122,212,221.
Both system values have probability 1/2. Each fragment can read the system bit,
and every pair of fragments is independent after conditioning on that bit.
The full conditional state is not a product: its three-fragment parity remains
correlated. A second, genuinely independent conditional reference has the same
local records but a different joint state.

This is a finite-dimensional density-matrix construction. It does not refute the
opaque original axiom, prove a distance to the set of all SBS states, or quantify
over arbitrary pointer bases. All existing source files and interfaces remain
unchanged. The imported packages contain unrelated admitted declarations; each
exported endpoint is checked by its actual transitive standard-axiom closure.

## Original interface audit

Source inspection found `strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS`,
where the latter is an opaque zero-argument Prop. No state, errors, fragments,
independence or approximation appear in the Lean type. Its exact retirement
therefore needs a reviewed meaningful specification, not an opaque redefinition.

`DensityOperator` and its entropy and partial traces are genuine. In contrast,
`QDarwinismSetup` has scalar fragment/joint entropy oracles with no common joint
state or marginal consistency requirement. `StrongQuantumDarwinism.low_discord`
is a second mutual-information lower bound; it never uses quantumDiscord.
The current classicalCorrelation supremum is the full interval from zero to
joint entropy, since the measurement-probability conjunct always holds. Hence
its quantumDiscord difference is mathematically zero for every input. This was
already disclosed in SpectrumBroadcast.lean; this report is a source deduction,
not a new formal theorem about that degeneracy.

`SpectrumBroadcastStructure` has distinguishable conditional records, weights
and pointer vectors, but no supplied joint state or equality to a reconstructed
conditional tensor-product mixture. This leaf proves actual matrix relations,
without silently extending that interface.

The recorded attempt history has one session 82 journal `success` without a
proof of the present opaque proposition. Current source remains the authority.
Foreign migration claims on DensityOperator, QuantumInfoBridge and Redundancy
were inspected and preserved; expired claims were not treated as abandoned.

## Primary source distinction

The main theorem of Le and Olaya-Castro (2019) is an exact equivalence with
strong independence. Its separate geometric-distance discussion does not
establish the repository comment's general C(sqrt(epsilon)+sqrt(delta)) theorem.
The original mathematical pairwise-independence expression was corrected:

- Original: https://arxiv.org/html/1803.08936v2 (main theorem and equations 13–16).
- Feller, Roussel, Frérot and Degiovanni: https://arxiv.org/html/2101.09186
  (equations 1–5, explicit three-qutrit counterexample, corrected condition b').
- Le and Olaya-Castro reply: https://arxiv.org/abs/2101.10756
  (v2 acknowledges the original expression was necessary but insufficient).

Our chosen p = 1/2 model instantiates that finite example. The formal endpoints
are limited to the displayed basis, actual marginals, actual product obstruction
and displayed reference distance. No general optimized discord characterization
or quantitative approximation theorem is imported as an assumption.

## Earned endpoints

Every density state below is an actual `MState`: a positive semidefinite
Hermitian matrix with trace one. The entries come from normalized finite
probability distributions, not supplied entropy values. The system has two
labels, each environment fragment has three, and the full state has dimension 54.
All logarithms use natural units.

| Endpoint | Actual content |
| --- | --- |
| `joint_blocks` | The two normalized conditional states are the actual diagonal system blocks, each with weight 1/2. |
| `conditional_singles`, `local_readout` | All three conditioned single-fragment partial traces give the same local record, and one explicit two-outcome POVM reads the system value with probability one. |
| `records_orthogonal` | The two local conditional density matrices have zero matrix product. |
| `conditional_pair_products` | Every conditioned two-fragment partial trace is the product of its two actual single-fragment records, for both system values. |
| `parity_not_product` | The parity branch is not a product of ANY three density states; their marginals force the factors, and entry 111 disagrees. |
| `reference_product`, `reference_blocks` | The displayed reference has genuinely factorized conditional blocks and the same pointer weights. |
| `joint_pair12`, `joint_pair13`, `joint_pair23` | All actual system-plus-two-fragment reduced states agree with that product reference. |
| `joint_traceDistance_pos` | The actual matrix trace distance to this reference is positive, using the explicit 1/8 versus 1/16 entry. |
| `joint_singles`, `all_single_mutualInfo` | Every system-plus-one-fragment reduced state is the same computed matrix, with quantum mutual information equal to actual system entropy log 2. |
| `parity_entropy`, `record_entropy`, `joint_entropy` | Actual spectral entropies are respectively 2 log 2, log 2, and 2 log 2. |
| `conditional_total_correlation_pos` | The actual multipartite conditional entropy expression is (log 2)/2>0, although all conditioned pair tests pass. |

The zero-record branch and the independent conditional reference are genuine
product controls. The system entropy is positive, so the readable bit is not
vacuously constant. The result establishes the independence gap in the displayed
finite model; it does not equate this model to the original oracle-based
StrongQuantumDarwinism structure. In particular, no conclusion is taken as a
hypothesis and no optimized discord theorem is assumed.

## Validation

The final targeted wrapper passed 8,318 jobs; the new leaf compiled in 26 seconds
with zero new warnings. All 28 standard-only guards and ten actual axiom prints
passed. All nine scoped heuristic scans report zero findings. The nine failed
iterations and four successful checkpoints remain bound to their exact sources
and raw logs.

Exact sources, configuration hashes, preserved failed attempts, raw-log paths,
scoped heuristic scans and actual printed closures are recorded in accompanying
receipts. Private writable reflink reuse is incremental validation, not a clean
independent kernel replay. Root owns full integration and publication. Reading
coverage is not independently certified by the Claude-specific transcript tool.

## Reflection

Perfectly readable records do not imply that all details of the records are
independent. The unexpected correlation can live exclusively in the triple.
The correction papers make this a useful finite control before accepting a
replacement for the old opaque approximation proposition.

In plain language, each of three slips reveals the same headline, while a
parity rule ties together marks on all three slips. Checking any pair misses
that rule. Confidence: 95/100. The analogy describes the finite diagonal model;
it does not describe arbitrary noncommuting quantum states or dynamics.
