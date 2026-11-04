# Actual four-site negative tripartite-information control

The new normalized grid vector is `(0000 + 0011 + 1100 - 1111)/2` in party order
F,G,H,K. The active sites are (1,2), (1,1), (0,1), and (0,0), respectively;
all spectator bits are zero. The parties are exactly the existing nonempty,
disjoint F/G/H/K partition from `GridThreeBoxBellControls`. The configuration
map is proved injective and the four signed amplitudes have squared norm one.
The actual state is the matrix action of these four computational columns on
the signed amplitude vector, so the construction fixes the relative phase.

For each required cut, the actual coefficient matrix factors as `U * T * Vᴴ`.
The source proves both outer maps are isometries using their distinct basis
columns, and explicitly computes only the small two- or four-label Gram matrix
`T * Tᴴ`. This earns embedded uniform-qubit marginals for F, G, H, K, and FG,
and embedded uniform-four-dimensional marginals for FH and GH. No conclusion
about entropy or the marginal is assumed. There is no separate numerical
matrix-rank theorem. In particular, the FGH marginal is not claimed to be
computationally diagonal: its entropy follows from its actual complementary
K marginal and pure-state complement entropy equality.

The seven entropies in order F,G,H,FG,FH,GH,FGH are consequently
`(1,1,1,1,2,2,1) * log 2`. The actual tripartite information is `-log 2 < 0`.
Inline controls establish K's entropy `log 2`, empty/full entropy zero, and
contrast the previously earned GHZ positive and two-Bell zero values on the
same regions. This supplies an actual negative control complementary to those
existing actual states, rather than an abstract entropy-vector assignment.
No circuit preparation, Hamiltonian, gap, general bound, or sharpness theorem
is asserted. This newly authored result does not retroactively validate any
earlier journal's unproved negative-state claim.

## Scope, dependency, and validation

The only owned source is `PhysProof/Targets/GridThreeBoxClusterControls.lean`,
with this META directory as evidence. Its fixed reviewed and signed predecessor
is `f0f3430037c21d7e3e1502399fa77a52e6c5981c`, with explicit dependency task
`codex-grid-three-box-ghz-controls-2026-11-03`. No existing source, original
area-law statement, canonical geometry, root import, mailbox, registry, or
lifecycle artifact was edited. The parent arranged the exact task claim and
private reflink cache from the completed GHZ worktree under its shared build
lock; setup and inode checks are recorded in `cache-setup.json`.

All twelve routed manuals have the same hashes as the manuals fully read
earlier in this continuous worker session; `imports-and-reading.json` records
that revalidation, not a claim of a new full reread. Bounded repository and
pinned-library searches found no duplicate actual negative-I3 control. The
proof reuses the actual coefficient-matrix interface, isometry norm theorem,
embedded-state entropy invariance, and uniform-state entropy from the pinned
libraries. The public statement receipt compares the first complete draft
(attempt 3) to final attempt 4; all eight public headers are unchanged.

There are eight guarded exports: two definitions (configuration and state) and
six theorems (normalization, two marginal alternatives, seven entropies, exact
I3, and strict negativity). Four checks and three explicit axiom reports are
in the source. All reports contain only `propext`, `Classical.choice`, and
`Quot.sound`. No admissions, trust extensions, or budget overrides were added.

Every attempt used `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterControls`
in the claimed worktree, explicit codex/task/worker identity, an unset session
ID, and `LAKE_NO_EMIT=1`. Exact source, complete raw log, actual subprocess exit,
and wrapper sidecars are retained for every attempt:

1. Attempt 1 failed during the partial helper stage on finite-product index
   inference, matrix association/delta rewriting, and small scalar arithmetic.
2. Attempt 2 failed during the partial helper stage on explicit finite div/mod
   evaluation and one tactic-layout issue. Attempts 1 and 2 each contain only
   the two public definitions and normalization theorem, no export guards and
   none of the later five public theorems. They are not complete-package tests.
3. Attempt 3 was the first complete package and passed with five style warnings:
   three long lines and two unused simp arguments. It is a success with warnings,
   not a failed attempt.
4. Attempt 4 passed after only those style cleanups: actual exit 0, 18,392 jobs,
   own leaf 5.5 seconds, zero own-file warnings/errors, all eight guards, all four
   controls, and three standard-trio axiom reports at normal default budgets.

Final source SHA-256:
`3b509cce1af60dbc7d27e18b0e94571648a8125616a0f710eb1ba8698dd29c0b`.
Final raw log SHA-256:
`2a1e5d19359e61b7fb9f87761ebec902bc316c13394c329c6f37dc2c0ae5a9c6`.
The final source exactly matches the attempt-4 snapshot. Full logs are retained
losslessly; `log-manifest.json` records their hashes and compression roundtrip
checks. The target excerpt is a convenience, not a substitute for full logs.

The evidence grade is author targeted incremental compilation on a private
seeded cache, complemented by independent source review and observed-author-log
review. Replayed dependency diagnostics can retain seed paths and old warnings;
the final new-leaf compiler command points to this exact worktree. This is not
independent clean replay, full integration, external-kernel acceptance, or
publication. The parent alone handles fixed-tip submission and mailbox handoff;
the named Gemini integrator owns canonical integration and release gates.

## Signed handoff

Source commit `e19f00d334791d225f04e25bfc831c73fc986a45` has signature status `G`. Normal hooks passed.
The catalogue guard warned of scan drift and explicitly did not modify the
working-tree catalogue; no bypass or out-of-scope catalogue edit was used.
The evidence is committed separately with normal signing and hooks. Exact
source/evidence tips and remote confirmation are supplied in the parent handoff.
