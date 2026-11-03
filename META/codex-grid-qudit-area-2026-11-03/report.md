# Fixed qudit dimension and the all-state area-law obstruction

Author: Codex qudit worker. Investigation: `codex-grid-qudit-area-2026-11-03`.

For every positive local dimension q and every positive half-side n, one actual normalized state on the 2n by 2n grid simultaneously attains entropy `(log q / 2) * boundary²` and complementary mutual information `log q * boundary²`. The six exported results additionally compute maximal-cut MI as `2 * |A| * log q`, defeat every real linear entropy coefficient at each fixed q >= 2, and defeat a uniform MI estimate for all disjoint regions even when its coefficient multiplies the sum of both boundaries.

The obstruction varies the grid size while q remains fixed. It contains no Hamiltonian, ground-state, preparation, or gap claim, and does not resolve or refute `UniformAreaLaw`. The five inline controls cover a positive four-qutrit state, dimension-one saturation, a universal entropy bound with C=0 at dimension one, and zero/negative coefficients. The dimension-one universal bound makes the excluded endpoint substantive.

## Exact source and ownership

- Fresh base: `446410fe901071f1c68048c31e922e8ce52f6a1c`.
- Branch: `codex/grid-qudit-area-2026-11-03`.
- Signed source commit: `51f612d1e811f80a7275ffb29b706c705f79e78a` (Git signature status `G`).
- Source: `PhysProof/Targets/GridQuditAreaObstruction.lean`.
- Source SHA256: `1f4d417f1a8b9be46669dc8e6e77e032200b0d8e923ad0e8b6357159e7e349eb`.
- Owned paths: that source leaf and `META/codex-grid-qudit-area-2026-11-03/` only.
- Existing source files, root imports, `GridAreaLaw.lean`, canonical stores, and dependency pins were not edited.
- Routed documentation was checked against the earlier fully read proof-leaf base `28f1b8a6dd4d8b0b1b074a8269609b6b80112d4a`; all twelve routed documents were unchanged. Existing declarations and attempt history were searched; there was no matching existing qudit obstruction target.

## Validation and retained failure

The exact successful command is recorded in [validation.json](validation.json). It invokes only `bash scripts/lake-build.sh PhysProof.Targets.GridQuditAreaObstruction`, with worker identity, `LAKE_NO_EMIT=1`, and the session variable unset. The successful [attempt 2 log](build-attempt-2.log) reports **18,334 graph jobs completed**, leaf **2.9 seconds**, no own-file warnings/errors, all **six** `assert_pure_kernel` guards, and three explicit headline axiom reports containing only `propext`, `Classical.choice`, and `Quot.sound`.

[Attempt 1](build-attempt-1.log) failed because `simp` made no progress while proving the final theorem's complementary regions disjoint. Its guard correctly rejected error-generated `sorryAx`. The fix used `disjoint_compl_right`; the theorem statement was preserved. The earlier source snapshot, final source snapshot, log hashes, and outcomes are retained in [attempts.json](attempts.json). Only attempt 2 validates the final leaf.

The cache is a private `.lake` directory, reflink-seeded by the parent from a stable prior worker cache under a shared lock, then prepared with `setup-worktree.sh`. Tracked Mathlib and QuantumInfo sources are clean at the exact revisions in validation.json; the only symlinks are relative package documentation/benchmark links. Existing dependency diagnostics are retained. This is a targeted local wrapper build and transitive pure-kernel closure check; it is **not** an independent clean replay, external-kernel verification, full integration build, or publication receipt.

## Review and handoff

Independent Codex maximal_cut and loop_review source reviews both returned **PASS**, bound to the final source SHA256. The parent also reviewed the actual final bytes. Review checks and evidence limits are in [review.json](review.json). Normal hooks and signing ran for the source commit; the advisory `.sorry-db` catalogue-drift warning is retained in [source-commit.log](source-commit.log), and the canonical catalogue was preserved for the integrator.

The parent owns registry submission and seat-mail communication. Gemini retains canonical integration and publication. No global lifecycle or mailbox action was taken by this worker.

The useful mathematical distinction is the dimension-one endpoint: it admits a common coefficient zero, while every fixed nontrivial local dimension already suffices for the quadratic obstruction. Complementary MI doubles the entropy exactly, so its quadratic coefficient is log q, and the same witnesses defeat a bound using the sum of both boundaries.
