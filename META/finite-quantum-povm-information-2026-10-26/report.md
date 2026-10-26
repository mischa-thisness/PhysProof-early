# Actual finite POVM information

The new leaf constructs the actual Born joint distribution and proves the finite ensemble Holevo measurement bound from an explicit isometric dilation and proved strong subadditivity. It also proves that some finite POVM recovers the full prior entropy exactly when the active density matrices have orthogonal supports. This is new proved infrastructure toward the intended Quantum Darwinism interpretation; no original axiom is removed or redefined.

## Ownership and source boundary

The only writing scopes are `PhysProof/Foundations/QuantumDarwinism/FiniteQuantumPOVMInformation.lean` and this META directory. The isolated branch is `codex/finite-quantum-povm-information-2026-10-26`, based exactly on reviewed signed predecessor `fc054bf3f819eaddb8077d4f1bb4bb4546927f0c` (pointer algebra). Root explicitly authorized the dependent ordinary checkout and assigned worker session 1025. Fresh live seats, registry and exact branch/path absence were checked before creation; no managed creation request was issued or task-specific managed failure invented. An atomic two-path claim preceded source writes.

All 2311 prior tracked Lean files and four configuration/build-wrapper files are rehashed and compared with their exact predecessor Git blobs. The prior sources, including all opaque interfaces, are unchanged. The private `.lake` was reflinked from the matching fixed predecessor after source/config comparisons and distinct-inode checks. This is cache reuse, not a clean replay.

## Mathematical construction

For an arbitrary finite ensemble `p : ProbDistribution ι`, `ρ : ι → MState d`, and arbitrary finite `Λ : POVM X d`, the leaf defines `bornJoint` with genuine probabilities `p i * Λ.measure (ρ i) x`. Normalization, the label marginal, and the actual output marginal `Λ.measure (ensembleMean p ρ)` are proved. The actual cq readout is exactly `MState.ofClassical (bornJoint p ρ Λ)`. Its quantum mutual information is therefore the Shannon expression `H(p) + H(output) - H(joint)`, with natural logarithms.

The measurement bound is earned in these steps:

1. Set `K_x = sqrt(Λ.mats x)` and define the rectangular matrix `V_(x,b,z),a = if z=x then K_x(b,a) else 0`. Positivity, square-root multiplication and the actual POVM normalization prove `V†V = I`.
2. Define the actual density matrix `VρV†`; positivity and trace one are proved. Lift the actual purification of ρ by V on its physical half. The lifted ket is normalized, its physical marginal is `VρV†`, and its opposite marginal is unchanged.
3. Apply the proved pure-state equality of marginal entropies twice. This establishes entropy invariance without a full-rank assumption or an invalid rectangular use of a theorem requiring both isometry and coisometry.
4. Prove linearity of the ensemble mean under V, hence invariance of the actual Holevo information.
5. Trace out the system index and the duplicated outcome. The remaining X-state is exactly the diagonal Born distribution; the duplicated outcome is what removes off-diagonal outcome coherence.
6. Apply the proved `qMutualInfo_strong_subadditivity` once to the actual cq ensemble after V. Together with the existing earned cq Holevo identity and entropy bound, this yields `0 ≤ measuredInformation ≤ holevoInformation ≤ H(p)`.

No generic quantum DPI, contaminated `qRelativeEnt` bridge, admitted trace-norm identity or `POVM.measureForget_eq_kraus` is used. The normal-form `pure_traceRight_matrix` is explicitly disclosed as a definitional matrix identity; the substantive embedding, marginal and entropy proofs follow separately.

For every fixed Λ, full-prior saturation implies active orthogonality. Conversely, the existing actual support-projector construction supplies a POVM with label outcomes, and the leaf proves its active Born laws are deterministic. Thus existence of a full-information POVM is equivalent to active state products being zero. The theorem permits singular states, zero prior weights and zero-probability outcomes without dividing by any of them.

The direct three-fragment corollary states the existing actual fixed-pointer cq SBS property iff each fragment has some such finite POVM and the full conditional correlation is zero. It retains the full joint correlation condition.

## Controls and false converses

- The four-outcome half-Z/half-X POVM is normalized and positive, but not projective and not pairwise commuting. On fair Z records its actual information is exactly `log(2)/2`, while Holevo information and prior entropy are both `log(2)`.
- Three positive-prior, genuinely mixed, singular orthogonal records admit a POVM attaining `log(3)`. A one-outcome measurement on the same family gives zero information. Existence of a good measurement does not imply that every fixed measurement is good.
- Commuting noisy records with diagonals `(3/4,1/4)` and `(1/4,3/4)` carry positive information. Coordinate measurement attains their Holevo information, strictly below prior entropy, and their state product is nonzero. Attaining Holevo information alone does not imply orthogonality.
- Every finite POVM on the existing noncommuting mixed qubit pair has information strictly below `log(2)`.
- An inactive overlapping record is allowed by the exact saturation theorem. A deterministic prior gives zero information for every actual finite measurement.
- The existing parity family has actual perfect local POVMs and positive full conditional correlation, and fails SBS. The theorem does not replace mutual conditional independence with pairwise independence.

## Validation and retained evidence

The final command is `taskset -c 18,19 bash scripts/lake-build.sh PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPOVMInformation`, with explicit worker/session/investigation identity, `LAKE_NO_EMIT=1` and `LEAN_NUM_THREADS=2`. Inherited CPU affinity is the actual two-CPU bound; the environment variable alone is not claimed to bound compiler threads.

Attempt 14 passes 8335 jobs with all 62 declarations covered by strict `assert_pure_kernel` guards and 14 complete printed closures containing only `propext`, `Classical.choice`, and `Quot.sound`. The final leaf has no warnings, errors or PANIC diagnostics. All 14 complete source snapshots, raw logs and attempt receipts are retained under `attempts/` as deterministic gzip with exact round-trip hashes. Eleven attempts failed during proof development; none are discarded. The first passing core, final control pass and comment-only disclosure pass are distinguished in the receipts.

Eight heuristic scans report zero findings. The construction scan retains one disclosed definitional identity (`pure_traceRight_matrix`), with zero undisclosed findings. This is an explicitly explained interface computation, not an axiom discharge or the principal information bound. Named strict closure guards and mathematical review are separate evidence.

The raw dependency replay includes 99 inherited warnings, 19 admitted-declaration diagnostics, and five inherited native compiler PANIC headers in `QuantumInfo.Finite.CPTPMap.CPTP`. These are retained with source sections and line numbers in `imported-diagnostics.json`; the new leaf itself has none. This targeted incremental private-cache build is not an independent clean build, a full-project build, a multi-kernel replay, canonical integration, deployment, or public readback.

## Original statement and remaining boundaries

`SpectrumBroadcast.lean` still declares the opaque `StrongQDImpliesApproxSBS : Prop` and the axiom `strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS`. Its oracle-level `QDarwinismSetup` does not carry an actual globally consistent joint state and reductions. The current `StrongQuantumDarwinism.low_discord` repeats a mutual-information lower bound, and `classicalCorrelation` uses the documented interval surrogate rather than the set of actual measurement outcomes. All these definitions remain unchanged.

This leaf supplies genuine finite-POVM measurement information on actual ensembles, rather than identifying that information with the old surrogate. It does not establish an optimizer over unbounded outcome cardinalities, arbitrary-CPTP mutual-information or relative-entropy DPI, quantitative near-saturation record orthogonalization, or the old approximate SBS assertion. A reviewed specification bridge would still be required to connect the original opaque carrier to an actual joint-state theorem. No such migration is claimed here.

The package is frozen for independent source/API/evidence review before normal signed commit and registry submission. Review, worker submission, integration and publication remain distinct.
