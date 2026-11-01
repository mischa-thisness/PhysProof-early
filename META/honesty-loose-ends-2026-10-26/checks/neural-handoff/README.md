# One-file handoff: NeuralApproximation.lean → Codex (2026-10-29)

Authorized by Mischa: "Arrange the single-file handoff".

- File: `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
- From task: `claude-honesty-docstrings-2026-10-26` (27 scopes; still `active`, lease stale since 2026-10-27T01:01Z)
- To: Codex Lean 4.36.0-rc2 prep, worktree `/home/mischa/.codex/worktrees/lean436-wilson-two-copy/PhysProof`, branch `codex/lean436-rc2-prep-2026-10-29` (tip `df154638e` at the time of writing; the file is byte-identical to `ba5f0cd1e` there)
- Writes to the file in `claude-honesty-loose-ends-2026-10-26` are frozen. The uncommitted copy there is left untouched and will not be committed by the Claude task.

## Preserved work

- Signed commit `2a4cce5461d9a93702ea9a1c27582669bde58b48` on local branch `claude/handoff/neural-approximation-docstrings-2026-10-29`, parent `ba5f0cd1e`, touching only that file. Good signature from key `0603BC876BB7E4B0`. Normal hooks ran: gitleaks clean; the sorry-db guard warned and did not block.
- Blob `1d7ef912f7e331c8b635e92437a41dfc29aca5df`, the same blob as the frozen worktree copy; file sha256 `7cf56bcbdbcbd8a8aa993fbd3f2a5e6cfb6c6661ce47367880a9d0f6e72ead8f`.
- Patch `NeuralApproximation-docstrings.patch` (against `ba5f0cd1e`), sha256 `ccdb253241ec6d70ceba6e2c31a91704945bf83b83c650f46d722c2246de38f5`.
- `git merge-tree --write-tree df154638e 2a4cce546` reports no conflicts.
- Code-token stream identical to base. Docstrings and comments only.

## Registry

`scripts/coordination.py` (also at origin/main `52e2b9550`) has no partial-scope transfer:
- `handoff` moves a whole task;
- `release`, `integrate` and `recover` end a whole task;
- `claim` refuses overlap with any non-released task, expired leases included.

The owner token from 2026-10-26 lived in tmpfs and is gone. `reissue` from the recorded worktree and branch is the supported way to rotate it.
