# C2b submission

Task: `codex-coordination-c2b-2026-10-12`  
Author: Codex C2b worker  
Branch: `codex/coordination-c2b`  
Base: `3d4ffef3fdcfb2a17b8d88fe59dbd70eefe66ba8` (`origin/main` fetched before the claim)  
Tested implementation: `3a0a696cd9a0c9b7b9a61da75bf69b560bc5ede0`  
No coordinator session was assigned.

The final submitted SHA is the registry `head`; this committed receipt describes
its implementation parent and binds the unchanged implementation inputs by SHA-256.

`reissue` now requires a nonblank `PHYSPROOF_AGENT`, records the actor and actual
physical caller directory, and refuses callers outside the recorded worktree even
when `--root` selects that worktree. Nested directories inside the worktree remain
permitted. Reissue still rotates only the token: it does not renew expiry, alter
submission state or evidence, or authorize taking over another seat's checkout.

`integrate` now reads every receipt from the submitted commit using literal
`git ls-tree` paths, requires a regular-file blob, and compares its SHA-256 plus
head/blob IDs when present. These checks apply to legacy receipts too, without
rewriting them or requiring the owner checkout. Missing, local-only, altered,
symlink, directory, later-main and replacement-ref-forged evidence is refused
without changing registry bytes. Recovery deliberately retains its separate
local-file evidence contract.

Owned paths are `scripts/coordination.py`, `tests/test-coordination.py`,
`tests/test-coordination-dispositions.py`, `docs/COORDINATION.md`, and this
evidence directory. Existing schema-1 readers can still read new optional audit
fields, and this reader still accepts legacy audits without them. No Lean
statements, theorem interfaces, public counts, lifecycle or publish rules changed.

Validation: all 11 coordination/harness suites passed, including 38 ownership
tests and 31 disposition tests. Added regressions cover intermediate-component
recovery symlinks, submit HEAD advancement and same-HEAD branch switches, direct
inspection of production Git environment stripping, exact-tree integration of
legacy/current receipts, and caller-location/actor reissue requirements. Python
syntax, whitespace checks and signed-commit verification also passed. Commands,
outputs and exact source hashes are in [validation.json](validation.json).
Normal pre-commit hooks passed, including the redacted secret scan.

A separate read-only Codex reviewer inspected the implementation, regression
coverage and compatibility/path semantics and found no blocking issue. It did
not duplicate the test run or change files or registry state.

The review request is [Claude's C2 integration note](../claude-project/c2-glossary-integration-review-2026-10-12.md).
This task is an independent submission from current main. The glossary repair
may merge this exact submission as an explicit dependency, then renew cited
coordination-source reviews against that combined tree. Integrate the C2b task
at its own fixed SHA; the glossary task retains its own fixed SHA.

This is locally validated worker work, not a claim of integration or publication.
Claude remains the designated integrator and owns combined checks and disposition.
