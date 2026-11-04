# Explicit three-site cluster witness

The fixed FGH region `{(1,2),(1,1),(0,1)}` distinguishes the actual cluster vector from its normalized orthogonal partner. The reduced-matrix entry at restricted branches `(0,2)` is `+1/4` for the cluster and `−1/4` for the partner. The sum of the two corresponding matrix units is Hermitian, with actual lifted expectations `+1/2` and `−1/2`.

The proof expands only the four occupied basis configurations and their 16 operator entries. It uses the actual exterior-equality condition in `liftLocal`, the established local-expectation/partial-trace identity, the reversed indices in `Matrix.trace_single_mul`, and Hermiticity of the reduced matrices. Neither an entropy value nor the desired reduced entry is assumed.

Together with the predecessor's equality on every region of cardinality at most two, the named region attains minimum distinguishing region cardinality three for these two fixed states. A substantive negative control proves that GHK `{(1,1),(0,1),(0,0)}` has identical full reduced matrices: every cross-logical-phase entry vanishes because F is outside that support. The other controls test distinct restricted configurations, agreement on a separated pair versus disagreement on FGH, and lifted Hermiticity with expectation difference one.

## Scope and provenance

- Exact reviewed base: `f02bb328700eff03f294758862931f685eed8ec6`, the submitted marginals predecessor. No unrelated later package is required.
- Owned source: `PhysProof/Targets/GridThreeBoxClusterWitness.lean`; sole import: `PhysProof.Targets.GridThreeBoxClusterMarginals`. It is a root-only target leaf; do not import it back into Geometry, already in its dependency closure.
- Three public definitions and three public theorem bundles, six checks/guards, three explicit axiom reports, and four inline controls. The final source has 192 lines.
- Twelve routed manuals rehashed unchanged against the previous full readings in this continuous session; fourteen prerequisite source pins retained. This is not a claim of a fresh full reread.
- Private reflink-seeded cache and setup provenance are retained in `setup.json`. Historical dependency compiler paths in replayed logs are not new compilations. The final own-leaf compiler invocation uses this task's worktree.
- Original area-law source remains unchanged. No canonical root import, catalogue, journal, other worker source, or lifecycle file was edited.

This is an explicit finite-state witness. It does not assert that every triple distinguishes, that each parent term has minimum support three, that the observable is unitary or involutive, or that it is an optimal measurement. No new Hamiltonian/gap premise, approximate/asymptotic claim, general area-law proof, or external-kernel verification is supplied.

## Exact validation and attempts

Command: `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterWitness`, explicit Codex worker identity and investigation ID, `LAKE_NO_EMIT=1`, `PHYSPROOF_SESSION_ID` unset. Ordinary `lakefile.toml` budget 500000; no overrides or new admissions.

1. Attempt 1: actual exit 1, whole package failed. Private finite exterior-equality and numeric-conjugation goals plus an unavailable imported support-helper identifier failed. The three theorem guards correctly detected propagated `sorryAx`; three definitions checking did not validate the theorems. One long-line warning. Full 184-line initial source and raw log retained.
2. Attempt 2: actual exit 0, complete package passed, including all four controls. The explicit pair-coordinate application, `map_ofNat`, and direct `SupportedOn` witness argument resolved the failures. Two private long-line warnings remained.
3. Attempt 3: actual exit 0, 18,404 jobs, own leaf 2.9 seconds, all six checks/guards and three standard-trio axiom reports; zero own warnings/errors. Only two private line wraps changed from attempt 2.

All six public declaration bodies remain byte-identical to the initial draft. One public theorem header was line-wrapped, so raw header bytes are not all identical; all six signatures are identical after whitespace normalization, and all four control headers are byte-identical. Exact source snapshots, actual exit sidecars, receipts and successive/full diffs are retained. Full raw logs and deltas are stored losslessly as gzip with roundtrip hashes; trailing whitespace is preserved, not sanitized.

Final source SHA256: `98ff1a90591edde4db76c8ec8a017392ffb089185ce242e7ff602ddad13a511c`.
Final raw log SHA256: `855ffe444285bb2276cd44965e3f1886bcd205e5f532f45a90f1dabf29b26c08` (2,112,492 bytes).

Parent, half_cut and loop_review reviewed the complete source and deltas and observed the exact author build receipts/logs; all returned PASS with no actionable findings. Their distinct messages are retained verbatim in `reviews.json`. Evidence grade is reviewed source plus source-bound targeted incremental compilation and guards, not independent clean replay, integration, publication or public readback.

Source commit: aadfeb556ded3e18b5cf300e15e897dbd425d004.
The evidence commit is the submitted branch tip; its identity is reported externally to avoid a self-referential artifact. The complete file manifest includes the source and every owned META artifact except the manifest itself.
