# Actual finite diagonal approximation by an SBS reference

Author: Codex diagonal SBS approximation worker. Assigned session: 1015.
Task: spectrum-broadcast-diagonal-approximation-2026-10-25.
Exact reviewed predecessor: 0a4463967f29d7815846352fa89cfb0565210b5a.
Dependency: spectrum-broadcast-diagonal-criterion-2026-10-25.
Managed worktree operation 34f67b38-b448-470e-9c82-a7c9a3dfef7c completed
at revision 76 after one request; no duplicate or fallback checkout was created.
Only SpectrumBroadcastDiagonalApproximation.lean and this META directory are owned.
The reviewed predecessor provides the content-bearing SBS interface, actual
spectral-entropy/product identity, and support domination of the marginal product.
All predecessor, original, foreign-owned and build-configuration sources are
byte-identical to that exact base, as recorded in preserved-interface-audit.json.

For arbitrary finite pointer and three-fragment bases, the new leaf constructs
the actual CQ product-of-marginals reference and proves

    TrDistance (cqState p q) (productReference p q) <= sqrt(C / 2),

where C is the p-weighted actual spectral total correlation of the supplied
conditional states. All logarithms are natural, and TrDistance is the existing
half-trace-norm matrix distance. The estimate itself has no orthogonality
premise. If the original conditional single-fragment records are orthogonal
for distinct positive-weight pointer values, the explicit reference satisfies
the full fixed-pointer SBS matrix reconstruction condition. Thus this is a
quantitative approximation by a constructed genuine state with earned SBS,
not an existential approximation hypothesis supplied to the proof.

No original axiom is changed, added or retired. The original opaque
StrongQDImpliesApproxSBS remains opaque and its zero-argument axiom remains
unchanged. This proves a precise finite diagonal three-fragment successor;
it does not silently migrate that old specification.

## Proof content and exact constants

| Endpoint | Earned conclusion |
| --- | --- |
| binary_pinsker | Binary KL >= 2(a-b)^2, including endpoint probabilities with explicit support conditions. |
| log_sum_le | The finite log-sum inequality, retaining zero masses rather than cancelling them unsafely. |
| finite_pinsker_sq / finite_pinsker | Half-L1 squared <= KL/2 and its square-root form for normalized finite distributions with support domination. |
| traceNorm_diagonal_real | The actual complex matrix trace norm of a real diagonal matrix equals the sum of absolute diagonal entries. |
| traceDistance_classical | The actual half trace norm of two diagonal density matrices is exactly half their classical L1 distance. |
| cq_product_support | The full CQ marginal-product reference dominates the original CQ support, including zero pointer weights. |
| cq_product_kl | Full joint KL against the explicit reference equals the weighted conditional spectral correlation. |
| productReference_sbs | Actual active record orthogonality makes the constructed marginal-product reference SBS. |
| traceDistance_productReference_le | The actual distance bound sqrt(C/2), with no orthogonality assumption. |
| diagonal_approximation / approximation_of_correlation_le | The SBS reference and the quantitative bound, optionally from C <= delta. |

The binary Pinsker proof subtracts 2(a-b)^2 from binary KL. Its second
derivative is 1/a + 1/(1-a) - 4, nonnegative because multiplication by the
positive a(1-a) gives (2a-1)^2. The resulting convex function has derivative
zero at a=b. Endpoint reference probabilities are resolved using genuine
support domination. Numerator zeros use x log x continuity and multiplication
by zero, never an invalid expansion of log 0.

The finite argument partitions coordinates by p(i)>=q(i), proves that the
half-L1 distance equals the regional mass difference, and applies the log-sum
inequality on both regions before binary Pinsker. Log-sum itself is Jensen for
x log x with reference weights; zero reference weights force zero original
weights before division is cancelled.

The diagonal matrix norm proof explicitly constructs the positive diagonal
square root of A* A and uses Mathlib's CFC square-root uniqueness. It does not
use QuantumInfo's admitted traceNorm_eq_max_tr_U, its dependent generic trace
triangle inequality, or a theorem such as TrDistance.le_one whose proof reaches
those admissions. It also does not use the admitted qMutualInfo_as_qRelativeEnt.
Actual named transitive closures are checked separately from imported warnings.

C uses actual spectral entropies and partial traces, via the reviewed
criterion's diagonal_correlation_eq_kl. This leaf additionally earns the full
joint classical KL identity for arbitrary pointer weights, rather than taking
that identity as a premise. It does not assert a separate general CQ entropy
chain rule or a quantum-discord characterization.

## Exact controls and boundaries

The original parity branch has actual distance 1/2 from its marginal-product
state. With fair pointer weights the complete original 54-dimensional joint
state has exact distance 1/4 from the displayed joint reference. This is not
an optimization over all SBS states or all bases.

For every t in [0,1], the actual pointer weights are (1-t,t). The constructed
reference satisfies SBS; the actual distance is exactly t/2 and full weighted
conditional correlation is exactly t log 2. This includes both endpoints and
makes the scaling experimentally inspectable without an asymptotic placeholder.
The product-reference control has C=0 and actual distance zero.

At t=0, the unused conditional branch is still the genuine nonproduct parity
state. Its zero probability makes both the full joint distance and conditional
correlation zero; no independence condition is imposed on that inactive slot.

The unsupported-distance control uses disjoint Dirac distributions: actual
trace distance is 1 but the real-valued totalized KL expression is 0. It
records why support domination is indispensable for that expression. The
application earns support from the original distribution's actual marginals.

The predecessor's indistinguishable-active control remains applicable: C=0
alone does not make records distinguishable. The distance theorem therefore
needs no orthogonality, while the SBS part retains it explicitly.

## Original interface and literature boundary

The original strong_qd_implies_approx_sbs axiom has type
StrongQDImpliesApproxSBS, an opaque proposition with no state, approximation,
independence or error parameters in its type. The original record-only
SpectrumBroadcastStructure also remains unchanged. These leaves supply
content-bearing finite statements without falsely claiming that the opaque
proposition was proved or refuted.

The primary sources already audited in the predecessor reports are:

- [Le and Olaya-Castro original](https://arxiv.org/html/1803.08936v2): exact equivalence with strong independence; its separate geometric-distance discussion does not establish the repository's general C(sqrt(epsilon)+sqrt(delta)) comment.
- [Feller, Roussel, Frérot and Degiovanni correction](https://arxiv.org/html/2101.09186): pairwise conditional independence is insufficient; the full conditional-information condition and parity counterexample expose the distinction.
- [Le and Olaya-Castro reply](https://arxiv.org/abs/2101.10756): acknowledges that correction.

The present natural-log sqrt(C/2) bound is proved directly in the finite
classical/diagonal model. It is not attributed to a general quantum theorem
in those papers. Arbitrary noncommuting conditional states, approximate record
orthogonality, optimization over bases, different fragment counts and a reviewed
migration of the original specification remain separate mathematical work.

## Validation and evidence limits

The exact final source passed 8,322 targeted wrapper jobs; the new leaf compiled
in 16 seconds with zero leaf warnings. All 23 strict standard-only guards and
12 actual axiom prints passed. Each printed closure contains only propext,
Classical.choice and Quot.sound. Nine scoped heuristic scans report zero
findings. Five failed iterations and three successful checkpoints remain bound
to their exact sources and raw logs. The scans are source-local heuristics;
external symbols skipped by the orphan-premise scanner remain reported in
honesty.json, rather than being treated as a global audit.

Raw attempted sources and logs remain private, with exact hashes and paths in
validation.json. No failed iteration is discarded. Private writable reflink
cache reuse is recorded in cache.json: dependency source/configuration hashes
match and writable files have distinct inodes. This is targeted incremental
validation, not a clean replay, multi-kernel verification, whole-project build,
canonical integration or publication. Root retains all integration/lifecycle
and publication ownership. Imported admitted-declaration warnings remain visible;
no claim is made that the whole imported dependency graph is admission-free.
The Claude-specific reading-transcript verifier does not certify this Codex
reading coverage, which remains unverified by that separate tool.

## Reflection

The missing quantitative step was support-safe finite Pinsker plus an actual
matrix norm computation. Computing a convenient classical expression would
not have sufficed without proving its equality to the existing trace distance.
The resulting theorem keeps the two physical tasks distinct: full conditional
correlation controls distance to a product, while orthogonal local records
make that product reference broadcast the pointer value. Confidence: 98/100
for the stated finite diagonal fixed-basis scope.
