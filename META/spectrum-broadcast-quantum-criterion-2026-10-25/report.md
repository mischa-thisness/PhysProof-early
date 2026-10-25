# Actual finite quantum independence and SBS criterion

Author: Codex quantum SBS criterion worker. Assigned session 1015.
Task: `spectrum-broadcast-quantum-criterion-2026-10-25`.
Exact reviewed base: `de60c25e34281acb40f5e667b2f4cfd3c1b550ea`.
Dependency: `finite-quantum-record-nondisturbance-2026-10-25`.

This leaf proves actual finite quantum relative-entropy faithfulness and the
mutual-information/product criterion, including singular density matrices. It
then proves an exact three-fragment SBS equivalence for arbitrary quantum
conditional blocks at a fixed classical pointer: perfect local Born-rule POVM
readouts together with zero full conditional correlation are equivalent to
actual full SBS matrix reconstruction. No diagonality or full-rank premise is
imposed on the general states. Existing sources and opaque QD specifications
remain unchanged; zero original axioms are retired.

## Load-bearing spectral argument

The actual change-of-eigenbasis unitary supplies squared overlaps `w_ij` with
both row and column sums one. The leaf constructs normalized finite
distributions `p_ij = a_i w_ij` and `q_ij = b_j w_ij`, where `a_i`, `b_j` are the
actual density eigenvalues. Kernel inclusion earns support domination. In
particular, a zero eigenvalue of the second state forces the corresponding
first-state weighted mass to vanish. The pointwise logarithmic cancellation
splits zero eigenvalues and zero overlap weights before any division.

Spectral functional calculus in the original eigenbases proves

```
Tr[rho(log rho - log sigma)] = KL(p || q).
```

The earlier support-safe finite Gibbs theorem gives nonnegativity and equality
of the two distributions at zero. A separately proved weighted formula for
`norm(rho - sigma)^2` then forces equality of the original density operators.
This does not assume commutation, choose distinct eigenvalues, assume the
sought matrix product, or appeal to admitted quantum convexity/DPI.

## Exact upstream definition boundary

A first candidate naming the pinned `qRelativeEnt` elaborated, but its strict
axiom guard failed. Build 6 printed the actual compiled closures of
`qRelativeEnt`, `qRelativeEnt_ker`, and `qRelEntropy_self`; all include `sorryAx`.
The problem is in the existing definition itself, not merely a theorem chosen
for the proof. `qRelativeEnt` is `SandwichedRelRentropy 1`; its `ofNNReal`
constructor embeds the general `sandwichedRelRentropy_nonneg` proof. The
transitive dependency includes the alpha-below-one branch, through
`sandwiched_trace_of_lt_1`, `trace_rpow_conj_le`, `schattenNorm_mul_le`, and
singular-value majorization. The pinned `Majorization.lean` still has admitted
swap cases in `exists_sorting_equiv` (line 499) and
`exists_subset_prod_eq_sorted_prod` (line 590).

The approved construction therefore defines the actual value

```
umegakiEntropy rho sigma =
  if ker(sigma) <= ker(rho)
  then ENNReal.ofReal Tr[rho(log rho - log sigma)]
  else infinity.
```

The preceding independent nonnegativity proof justifies `ofReal`: it does not
truncate an unproved negative quantity. Finiteness is proved equivalent to
support containment; the real projection theorem requires that containment;
full rank gives finiteness. Faithfulness is proved with standard axioms only.
No equality bridge to the admission-bearing upstream definition is exported.
The two definitions have the same explicit supported trace/infinity semantics,
but this report does not relabel that source comparison as a strict compiled
bridge or an original assertion retirement. The unchanged upstream function
and diagnostics are recorded in `legacy-relative-entropy-boundary.json`.

## Singular marginal support and actual independence

For an arbitrary bipartite density state, positivity and zero pairing with
local support complements earn that multiplication by each marginal support
projection leaves the joint state unchanged. Their product gives actual
support containment in the product of the true marginals. This is proved,
not supplied as an extra hypothesis.

The singular logarithm formula retains its support projections. The earned
support identities remove those projections inside the actual trace, and
partial-trace identities yield the exact entropy-defined mutual information.
Consequently `qMutualInfo rho >= 0`, and it is zero exactly when
`rho = rho.traceRight.prod rho.traceLeft`. These are actual `MState`
equalities. The exact marginal-product Umegaki value is also proved.

Full three-party correlation splits into the mutual information between the
first fragment and the other two, plus the mutual information of those other
two. Nonnegativity and the two zero criteria earn the full three-factor product.
Pairwise marginal independence is never substituted for this conclusion.

## Arbitrary quantum conditional blocks and operational records

The preceding actual normalized `cqState p tau` is used unchanged. A new entrywise
proof shows its blocks are exactly `p_s tau_s`, with zero off-pointer blocks.
Positive weights can therefore be cancelled to recover actual conditional
states. Zero weights vanish explicitly, so inactive states need neither factor
nor have orthogonal supports.

For arbitrary `tau_s : MState (A x B x C)`, the weighted sum of full quantum
correlations is zero iff every positive-weight conditional state equals the
product of its actual marginals. The existing content-bearing `FixedPointerSBS3`
is then equivalent to this equality plus orthogonality of the actual local
records. In the reverse direction of the equivalence, partial traces earn the
identity of arbitrary SBS witness factors with those true marginals.

The earlier weighted perfect-record theorem converts local support
orthogonality into actual positive normalized POVMs whose weighted correct
Born readout is one. The final `quantum_sbs_iff_perfect_readout` consequently
has substantive content on both sides. The earlier opaque
`StrongQDImpliesApproxSBS` predicate is neither redefined nor discharged. This
leaf does not infer full independence merely from local readout or from
nonselective nondisturbance.

## Concrete controls

- The actual qubit matrices `diag(3/4,1/4)` and
  `[[1/2,1/4],[1/4,1/2]]` have positive determinants, do not commute, and have
  strictly positive finite new Umegaki entropy.
- A three-factor product with actual off-diagonal coherence `1/4` has zero
  full correlation. The general theorem is not restricted to diagonal inputs.
- Three positive uniform pointer labels have mixed orthogonal two-dimensional
  records in each of three fragments and satisfy the full SBS property.
- Identical active local records have zero full conditional correlation but
  fail SBS. The distinguishability clause is therefore not decorative.
- The actual pure Bell density matrix is computed entrywise, has uniform qubit
  marginals, is not their product, and comes from an entangled ket. Its mutual
  information is exactly `2 * log 2` with natural logarithms and is positive.
- A zero-weight Bell conditional block has positive full correlation and
  shares its first local support with the active record, while the actual cq
  state still satisfies SBS. Inactive entanglement and overlap remain allowed.
- Orthogonal singular basis states have infinite Umegaki entropy. The same
  pure state paired with itself has zero entropy. Infinity is not treated as a
  finite zero by an unconditional real projection.

## Ownership, validation and limits

Exactly one managed-worktree request was made. It ended with
`Timed out waiting for MCP response to thread/read`, without an operation ID.
The intended directory, branch and attachment were absent after read-only
checks; the parent then explicitly authorized this sole ordinary isolated
fallback. `managed-creation-history.json` preserves that ambiguity. Any late
unused managed duplicate is to be preserved, not deleted or silently reused.

The exact predecessor's private cache was reflinked after 2289 tracked Lean
source/configuration hashes matched. Sampled artifact/source inodes are
separate, and the donor was not modified. This is private incremental cache
reuse, not an independent clean replay. All builds used the required wrapper,
`LAKE_NO_EMIT=1`, and two Lean threads. No canonical lifecycle, global emitter,
full-project build, main integration or publication was run.

Final build 18 passed 8326 jobs; the new 840-line module compiled in 11 seconds
with no new warnings, errors or PANIC diagnostics. All 64 new definitions and
theorems have strict standard-only transitive guards. Thirteen complete printed
closures contain only `propext`, `Classical.choice`, and `Quot.sound`. All 18
source snapshots and raw logs are retained, including 14 failed attempts.
The evidence records exact source, config, dependency, raw-log and receipt
hashes. Five native compiler PANIC messages are inherited replay diagnostics
from `QuantumInfo.Finite.CPTPMap.CPTP`, separately recorded; no clean native
rebuild of that foreign dependency is claimed. Imported admitted-declaration
warnings remain distinct from the guarded new declarations.

Nine scoped honesty scans report zero findings. The conjunct-dependence scan
retains its weak advisory that independence of the three local-readout clauses
has not been established by its syntactic witness search; it reports no
suspicious pair. This is an evidence gap in that heuristic, not a logical
redundancy finding. External type heads remain explicitly outside the
one-file scanner's definition inventory. The inherited 103-row original-axiom
ledger and its 45 source files are rechecked unchanged against the exact base;
this is source preservation, not a new all-axiom mathematical audit.

General joint-state extraction of a cq form, optimization over pointer bases,
quantum discord/Holevo equivalences, quantum Pinsker and approximate arbitrary
quantum SBS bounds remain distinct unfinished work. The compiled theorem is
exact and finite, with an explicit classical pointer and three quantum
fragments. Codex reading coverage remains unverified by the Claude-specific
transcript checker. Submission, independent review, integration, clean replay
and live publication remain separate evidence stages.
