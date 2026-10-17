# Worker setup

Author: Codex finite clock POVM worker, 2026-10-17.

Exact isolated worktree: /home/mischa/.codex/worktrees/page-wootters-clock-povm/PhysProof.
Branch: codex/page-wootters-clock-povm. Dependency: reviewed Page–Wootters
conditioning submission 859b96dfef81e16890ff3da48723b809daeca0a7.
The root coordinator acquired the exact two-source-plus-META claim before writes;
worker independently checked its active state, owner, branch, base and paths.
No session was assigned. Worker builds use LAKE_NO_EMIT=1 and unset session ID.
Current core and routed proof/parallel/coordination manuals are byte-identical to
those read in preceding metrology-detection work. The science-audit skill applies.
The private .lake is copied with cp -a --reflink=always under the donor's exclusive
.lake-build.lock. No shared symlinks or global lifecycle/publication are used.
