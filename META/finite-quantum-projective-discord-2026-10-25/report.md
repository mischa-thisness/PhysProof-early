# Actual optimized projective discord

This leaf constructs measured mutual information and an attained optimization on actual finite density matrices. For rho on A times B and a unitary U on A, it conjugates rho by U tensor identity and applies the previously constructed coordinate projective CPTP channel. The first factor is the measured factor. Applying the same definitions to rho.SWAP measures the other factor.

The actual partial traces satisfy: the unmeasured B marginal is unchanged, while the measured A marginal is conjugated by U. Spectrum invariance proves entropy and mutual-information invariance of the rotation. These identities are earned by finite matrix sums and unitarity, not assumed as channel properties.

The measured information J(U) is the actual mutual information after dephasing. The exact Born formula is

J(U) = S(rho_B) - sum_k p_U(k) S(rho_B_given_k).

The probabilities and conditional density matrices are the actual previously proved principal-block construction. An inactive Born outcome has zero entire principal block and zero weighted conditional entropy. No positivity of every prior, full-rank state, or continuity of normalized conditional states is required. All logarithms are natural.

The proved measurement data-processing theorem comes from an explicit pure-ancilla dilation and strong subadditivity. It yields J(U) <= I(rho); entropy nonnegativity yields J(U) <= S(rho_B), and actual mutual-information nonnegativity yields J(U) >= 0. The loss D(U) = I(rho) - J(U) therefore lies between zero and I(rho).

The unitary carrier is closed and contained in a finite product of compact complex disks. Continuity of conjugation, the dephasing CPTP map, partial traces and von Neumann entropy proves continuity of J on this carrier. The extreme-value theorem supplies an actual maximizing unitary. Thus the supremum defining projectiveClassicalCorrelation is attained, and projectiveDiscord is an attained minimum of actual measurement loss. The proof does not infer continuity from the normalized conditional-state formula, which would be unsafe at zero Born weights.

## Controls

For every product state, all measurement bases give zero information and the optimized discord is zero. Every actual cq state has zero discord when its classical side is measured: the coordinate basis preserves the complete cq state and attains all original information. A concrete cq state with three active, genuinely mixed orthogonal records has optimized correlation log 3 > 0 and zero discord. The record matrices are explicitly non-idempotent.

For the actual Bell density matrix, every unitary basis gives J(U) = log 2 and D(U) = log 2. The conditional Bell records are actual pure states obtained by conjugating basis states with the transpose unitary; their entries are the products of the corresponding row amplitudes. The full dephased Bell density is proved equal to the resulting cq state. The optimized gap is consequently log 2 > 0, independently of any chosen optimizer.

The inactive-label control retains an entangled unused record with a zero actual principal block. It has zero optimized discord; the unused state is not silently required to be classical or separable.

The orientation control pairs equally weighted system states |0> and the rational pure ket (3/5, 4/5) with two classical environment labels, then orders system first and environment second. Environment-measured optimized discord is zero and I = S(system) > 0. Nevertheless, dephasing the system in its coordinate basis removes the actual matrix entry 6/25. This proves the measurement-side distinction for the chosen system basis; it makes no claim about every possible system basis.

## Original assertion and limits

The old StrongQuantumDarwinism structure supplies only two fragment-mutual-information lower bounds: low_discord repeats a lower bound instead of referring to an actual measurement. QDarwinismSetup carries entropy oracles without a joint density matrix or reduction consistency. The original classicalCorrelation is an interval surrogate, with a documented degenerate quantumDiscord. The original strong_qd_implies_approx_sbs is a zero-argument inhabitant of opaque StrongQDImpliesApproxSBS. Its historical attempt ledger has one session-82 success entry; that entry is not a proof of the current opaque assertion.

This construction earns a missing measurement and optimization layer without editing any original definition or axiom. It optimizes over all unitary bases for complete rank-one projective measurements, including bases that disturb the measured marginal. It does not establish optimization over arbitrary POVMs, a zero-discord iff cq classification, an optimizer continuous in the state, a common pointer basis for separate fragments, or an approximation theorem from approximate local saturation. It does not identify the two measurement orientations. The existing fixed-pointer SBS criterion and its conditional-total-correlation hypotheses remain separate.

## Source and validation provenance

The exact reviewed dependency is 2807bc89ad934de238d91a69ba20ad2414268380. Direct ordinary isolated creation was explicitly authorized after seats, registry, branch and path observations. No managed creation request was issued for this task. Only the new leaf and this META directory are claimed, under session 1024. Existing foreign-owned interfaces and prior submissions remain unchanged.

All prior Lean and configuration inputs were hashed and matched against the stable predecessor before copying its cache. The cache is a private reflink copy with distinct artifact inodes. Every build uses taskset affinity 18,19 before the unchanged lake-build wrapper, LAKE_NO_EMIT=1, and LEAN_NUM_THREADS=2. The environment variable alone is not asserted to cap the compiler thread pool. Every attempted source and complete raw output is retained, including unsuccessful attempts; deterministic gzip copies have verified byte-for-byte roundtrips.

Every new declaration has a strict standard-only closure guard. The receipt separately records nine complete printed closures, heuristic source scans, exact input/configuration/artifact hashes, and inherited diagnostics. Imported admission warnings and native CPTP compiler PANIC replays are not counted as own-module success or silently omitted. Validation is a targeted incremental private-cache build, not an independent clean replay, a full integration build, deployment, or public readback. The independent review will be added separately without rewriting the frozen source-bound receipt. Root owns integration and publication.

Eight scoped scans report zero findings. The conjunct-dependence scan retains four weak syntactic-overlap advisories for bundled product, mixed-cq, Bell and orientation controls. Their correlation and discord values are intentionally related; no independence of their conjuncts is advertised. The raw advisory report and semantic assessment are retained.
