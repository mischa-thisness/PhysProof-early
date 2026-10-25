# A content-bearing diagonal SBS criterion

Author: Codex diagonal SBS criterion worker. Assigned session: 1015.
Task: spectrum-broadcast-diagonal-criterion-2026-10-25.
Exact reviewed predecessor: d2d308b4692166a874ab3b883bb35130e54bff93.
Dependency task: spectrum-broadcast-independence-boundary-2026-10-25.
Managed worktree operation a5f4b314-763b-4693-a88e-e4dd494edea0 completed.
Only SpectrumBroadcastDiagonalCriterion.lean and this META directory are owned.
The predecessor is used because its actual finite states, partial traces and
counterexample are necessary dependencies reviewed by the root coordinator.

The new theorem connects an actual entropy condition to an actual product
state. For any normalized finite distribution on three fragment bases, zero
spectral total correlation is equivalent to its diagonal density matrix being
the tensor product of its three actual partial-trace marginals. For a finite
classical pointer and arbitrary normalized pointer weights, zero weighted
conditional total correlation forces those products precisely on positive-weight
branches. Adding orthogonality of the actual local records is equivalent to
full spectrum-broadcast matrix reconstruction in that fixed pointer basis.

This is a new content-bearing exact finite diagonal interface. It neither
redefines nor discharges the original opaque approximation proposition. All
predecessor, original and foreign-owned source files remain byte-identical.
No axiom is added or retired. General noncommuting states, optimization over
pointer bases, quantitative approximation and migration of the original
specification remain separate work.

## Precise semantic endpoints

`totalCorrelation τ` uses actual quantum spectral entropy and actual partial
traces: S(τ1)+S(τ2)+S(τ3)-S(τ). The state argument is a genuine finite MState,
a positive semidefinite Hermitian trace-one matrix. The theorem applies to
τ = MState.ofClassical q, with arbitrary finite fragment basis types.

`conditionalCorrelation p q` is the p-weighted sum of those spectral gaps for
the supplied actual conditional states. It is not an unconstrained entropy
oracle. This leaf does not additionally prove a general chain-rule identity
between that weighted expression and the multipartite entropy expression of
the entire CQ state. Their equality for the explicit parity example follows
from the independently computed endpoints in this leaf and its predecessor.

`cqState p q` is an actual normalized joint density matrix whose system block
(s,t) is zero for s≠t and equals p(s) times the conditional density for s=t.
`FixedPointerSBS3 p ρ` requires normalized factor density states, orthogonality
of each local record for distinct active labels, and equality of EVERY matrix
entry to the conditional tensor-product reconstruction. Its factors are not
assumed diagonal. This is a full reconstruction condition, not merely a bundle
of candidate record states without a connection to ρ.

| Theorem | Earned conclusion |
| --- | --- |
| `kl_zero_iff_support` | Finite KL zero iff full distribution equality, assuming genuine support domination. |
| `marginalProduct_support` | The product of the actual marginal laws dominates the support of the joint law; this is proved, never supplied as a premise. |
| `crossEntropy_marginalProduct` | The cross entropy against that product is the sum of actual marginal Shannon entropies, including zero-mass coordinates. |
| `diagonal_correlation_eq_kl` | Actual spectral total correlation equals the support-safe classical KL. |
| `diagonal_totalCorrelation_eq_zero_iff` | Zero total correlation iff the actual density matrix equals the product of its actual marginals. |
| `conditionalCorrelation_zero_iff` | Zero weighted correlation iff every positive-weight conditional state equals its full marginal product. |
| `cq_product_blocks_iff` | Full CQ matrix reconstruction iff active conditional products; cancellation uses strictly positive actual weights. |
| `diagonal_sbs_iff` | Fixed-pointer SBS iff actual marginal-record orthogonality and zero full conditional correlation. |

The forward SBS argument recovers arbitrary proposed factors by taking actual
partial traces of their product. Therefore this equivalence does not merely
compare against one prespecified product. The reverse constructs the factors
from the actual marginals only after the entropy equality proves the product.
No conclusion is inserted as a premise of the entropy argument.

## Nonvacuity and boundary controls

The inherited qubit/three-qutrit reference has both pointer weights 1/2. It
satisfies the full new SBS reconstruction, and the inherited explicit POVM
reads the pointer value from its actual first conditional marginal with
probability one. The other two marginal records are the same local states.

The inherited parity state has weighted full conditional correlation
(log 2)/2>0, despite perfect local records and independent conditional pairs.
`parity_not_sbs` rules out ANY factor states in this fixed pointer basis, while
making no claim about other system bases or a minimum distance over them.

`zero_weight_control` assigns all pointer mass to the deterministic product
branch. The unused branch remains the genuine nonproduct parity state, yet the
joint state satisfies SBS. This prevents silently demanding product structure
in probabilistically irrelevant branches.

`indistinguishable_active_control` uses both positive pointer weights and
identical deterministic conditional states. Full conditional correlation is
zero but SBS fails, because the two active local density records have nonzero
matrix product. Orthogonality is independently necessary.

`kl_support_essential` exhibits different disjoint Dirac distributions whose
real-valued totalized KL expression is zero. Hence the support assumption of
the Gibbs equality theorem is indispensable; the application earns it from
actual marginal sums rather than concealing zero-denominator behavior.

## API and source audit

The argument uses the in-house proved scalar Gibbs inequality and strict
equality condition from CrossEntropyKL, the pinned QuantumInfo proved entropy
of a diagonal density matrix, and the predecessor's explicit partial traces
and product identities. The admitted QuantumInfo `qMutualInfo_as_qRelativeEnt`
is not used. Every selected endpoint has its actual transitive axiom closure
checked, independently of unrelated admitted declarations in imported modules.

The original `strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS` remains a
zero-argument axiom of an opaque proposition. Its source includes neither the
state nor error parameters nor a joint-independence condition. Thus this exact
finite theorem does not discharge that opaque statement; replacing it requires
an explicit reviewed specification decision.

The original `SpectrumBroadcastStructure` also remains unchanged. The new
interface deliberately supplies the full density matrix reconstruction absent
from that older record-only interface. This does not silently strengthen the
old structure or modify foreign migration work.

The primary correction literature motivates full independence, not pairwise
independence:

- [Le and Olaya-Castro original](https://arxiv.org/html/1803.08936v2): exact equivalence with strong independence; the separate geometric-distance discussion does not establish the original repository comment's general C(sqrt(epsilon)+sqrt(delta)) claim.
- [Feller, Roussel, Frérot and Degiovanni comment](https://arxiv.org/html/2101.09186): the three-qutrit parity counterexample and corrected full conditional-information condition.
- [Le and Olaya-Castro reply](https://arxiv.org/abs/2101.10756): acknowledges the earlier pairwise expression was necessary but insufficient.

This formal result is the finite diagonal, three-fragment, fixed-basis exact
case. It does not claim a general quantum-discord characterization or a
quantitative approximation rate.

## Validation

The final targeted wrapper passed 8,321 jobs; the new leaf compiled in 19 seconds
with zero new warnings. All 21 standard-only guards and eleven actual axiom prints
passed. Eight scoped heuristic scans report zero findings; the conjunct-dependence scan
reports two reviewed weak syntactic advisories described below. Five failed
iterations and two successful checkpoints remain bound to their exact sources
and raw logs.

The conjunct-dependence report is advisory and explicitly does not establish
logical dependence. Its two weak findings are reviewed here without suppressing
them or changing source to satisfy the heuristic:

1. `ActiveOrthogonal` gives the same-shaped matrix-zero relation for the second
   and third fragment. The scanner alpha-renames the distinct factor families
   b and c, producing a textual match. Those matrices live on independently
   quantified fragment types; neither local condition is dropped or identified.
2. `marginal_positive_of_mass` uses `h.trans_le` three times. Each application
   takes a different independently proved marginal bound. Reusing transitivity
   does not make the three marginal claims the same proposition.

These are evidence limits of a syntactic arity scanner, not blockers to the
proved criterion. The actual standard-axiom closures are separately checked.

The raw attempted sources and logs are outside tracked source, with exact
hashes in validation.json. Private writable reflink cache reuse is documented
in cache.json, with matched dependency sources/configuration and distinct
inodes. This is targeted incremental validation, not an independent clean or
multi-kernel replay. Root retains full-project integration/publication ownership.
The Claude-specific transcript checker does not certify this Codex reading
coverage, which remains unverified by that separate tool.

## Reflection

The missing step was an equality theorem: a zero numerical entropy gap must
force actual joint matrix factorization. Support accounting makes that step
valid even when distributions have zero coordinates. The two independent
requirements then become inspectable: product structure removes hidden shared
correlations, and orthogonal records distinguish the active system values.
Confidence: 98/100 for this exact finite diagonal scope. Broader quantum and
approximation questions remain outside the theorem.
