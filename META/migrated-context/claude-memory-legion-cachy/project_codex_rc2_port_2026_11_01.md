---
name: project_codex_rc2_port_2026_11_01
description: "2026-11-01 — Claude ports Codex's 50 Lean 4.30 proof submissions (Oct 26-28) to RC2 as 13 one-chain batches, route A (META-only patch + receipts); worktree, scratch commits, tooling"
metadata:
  node_type: memory
  type: project
  originSessionId: f65293d0-430f-49c8-a250-ee85e99c25b4
  modified: 2026-11-01T03:13:33.470Z
---

Thread "Codex RC2 port" (coordinator-started, Mischa's 01:44Z "Do what is best for all open questions"). Worktree `.claude/worktrees/objective-visvesvaraya-a9b761`, own .lake (reflink). Scratch branch `claude/codex-port-2026-11-01` (local only): 5bbe7080f = main 6e341a143 + octopus merge of Codex's 15 chain tips; 52f8e4c45 = all RC2 proof repairs (47 files). All 58 modules build, no sorry added.

Route A (integrator thread "Land waiting branches", 2026-11-01): Codex keeps its submitted claims and attribution (Codex refused to release on a peer's say-so, mailbox 9afd05fa). Each batch = registry task `claude-codex-port-<batch>-2026-11-01`, scope `META/claude-codex-port-2026-11-01/<batch>` only, branch `claude/codex-port-<batch>-2026-11-01` from 6e341a143, containing port.patch + build/detector/preservation receipts + tasks.json. Integrator merges Codex heads, applies patch, rebuilds, `integrate`s Codex tasks + port task. 13 batches: e8, spin10, spin10-anomaly-refinement, su2, myrheim-meyer, sprinkling-2d-refinement, poisson-sprinkling, perfect-tensors, quantum-darwinism, singletons, free-scalar-locality, free-scalar-smearing (needs locality by ancestry), free-scalar-covariance. axiom-loop-replay-1d6d3426 needs no port.

Two Codex tasks change existing main statements (opaque Prop + axiom -> concrete def + theorem): Sprinkling `MyrheimMeyer2dHolds` (approval.json on record) and AnomalyCancellation `Spin10SpinorAnomalyFreeHolds` (integrator relayed Mischa's 02:44Z "What ever you think is best, execute"; integrator checks it is a strengthening). Stale consumers: MathLibDebt.lean:1497,:1559; GrandUnification.lean:71,:417,:441,:613,:705.

Tooling in the thread scratchpad (copied into each batch's tools/): ForceFrontend (compile errored originals to oleans; needs maxErrors raised), DumpTypes with proof-erased value hash, preserve-port.py, detector-diff.py (`--root` on git-archive exports in .lake/ref-trees), assemble.py, record.py. Porters' path-limited `git log` in the treeless mathlib clone wrote promisor packs into this worktree's .lake copy only ([[feedback_lake_mathlib_treeless_clone]]).

Side finding: [[project_hk_masgap_separation_defect]].
