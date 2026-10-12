# U5 combinatorial worker submission

Author: Codex plaquette-path proof worker. Investigation: `m2-u5-plaquette-paths-2026-10-12`. The parent explicitly assigned session 940 before compilation; the initial source-preparation claim was unassigned.

The new module proves the walk count bound from the actual graph degree, counts simple paths separately, preserves their `n+1` distinct plaquettes under the existing injective tuple map, and establishes a weighted geometric tail after proving summability. Its four-dimensional specialization uses the proved degree bound 20 and the scalar doubled weight `q2 = 1-exp(-4*beta) <= 4*beta`, with the explicit sufficient interval `0 <= beta < 1/80`.

This completes a combinatorial U5 subunit. It does not identify a weighted sum with a connection probability or prove an activated-law comparison, covariance bound, correlation decay, continuum limit, mass gap, or the historical area-law statement. The latter statement is unchanged and remains open. A repeated walk is used only for counting; the activation exponent belongs to a simple path's distinct support.

The reviewed dependency is `0588314e7f16b6ea5715821c46eae2223cd4c31b`. The branch is `codex/m2-plaquette-paths`; the exact submitted commit is pinned by the coordination registry. The only new Lean source is `PhysProof/Physics/QFT/Constructive/WilsonPlaquettePaths.lean`; all other owned files are under this META directory. No existing statement, root import, lifecycle record, or generated report was changed.

Validation: `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonPlaquettePaths` exited 0 with 3310 jobs. The new module took 3.7 seconds and produced no warnings. All 13 `assert_pure_kernel` guards passed. Actual nine-plaquette controls compute 16 two-step walks and 12 simple paths; additional controls cover length zero, zero weight, finite-graph empty tails, a repeated-vertex backtrack, and beta=1/160. Source binding and the full compressed build log are recorded in `validation.json` and `source.sha256`. Three earlier failures were local proof/elaboration issues, summarized in the validation receipt; their raw logs are preserved in this worktree's Git-admin build-history directory.

Independent read-only source review by the startup_review subagent passed at the exact source hash in the receipt. The review also checked that the final log targets this worktree's new module. The evidence records local validation only, not an integration full build or independent external replay.

Integrator action: review and merge only the fixed submitted SHA, add `import PhysProof.Physics.QFT.Constructive.WilsonPlaquettePaths` to the root module if accepted, then perform the canonical full build, replay and lifecycle checks. Root import and global publication are deliberately owned by the integrator. The worker has released the heavy build slot.
