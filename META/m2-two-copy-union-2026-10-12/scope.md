# Actual two-copy union law: scope and dependency

Owner: Codex two-copy union proof worker.
Investigation/task: m2-two-copy-union-2026-10-12.
Worktree: /home/mischa/.codex/worktrees/m2-two-copy-union/PhysProof.
Branch: codex/m2-two-copy-union.
Exact dependency base: 8d6c502e148086adf9e0372124b5324bfee873b6.
Dependency task: m2-u4-domination-2026-10-12.
This deliberately uses the reviewed, build-passed U3/U4 predecessor, rather than
an unrelated snapshot of main. No dependency on the U5 graph comparison unit.

The initial source draft was prepared as an unassigned investigation with no
compiler, cache setup, emitter or lifecycle operation. The integrator explicitly
assigned session 941 on 2026-10-12, before any target build. Cache setup and compiler
use remain subject to the integrator's heavy-job clearance. No session number was
borrowed from the copied .session-number file.

Owned paths are the new WilsonActivatedTwoCopy.lean module and this evidence
directory. Existing statements and the root import file are outside this task's
write scope. The final submission will request the new root import.

## Accepted mathematical scope

- The actual product of two complete activated laws and its measurable union-mark
  pushforward, with probability normalization and exact product Gibbs marginal.
- The exact union fiber density under product Haar: the three nonempty copy
  choices give f + g + f*g at every activated plaquette, normalized by Z squared.
- The undivided prescribed-set bound with q2 = activationBound (2*beta), retaining
  arbitrary measurable events in both configuration copies and outside marks.
- Empty/zero-coupling/zero-conditioning controls, distinct versus repeated marks,
  and genuine finite SU(2) identity, mixed and center-flip density controls.

Independence is only between the complete copies. No independence of integrated
marks, full increasing-event stochastic domination, block-swap invariance,
covariance comparison, correlation decay, infinite-volume law or mass gap is
claimed. Positive pointwise density is not asserted to imply positive Haar mass.

The local weight factorization and finite combinatorial reindexing supply the
estimates; no estimate is taken as a hypothesis. Final compilation and guard
receipts will be recorded separately, including unsuccessful build attempts.
