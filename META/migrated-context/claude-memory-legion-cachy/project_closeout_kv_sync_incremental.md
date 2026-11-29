---
name: project_closeout_kv_sync_incremental
description: "s690 — the close-out cycle's slowest step (deploy-dashboard.sh re-uploaded ALL 310 .lean files to KV every deploy, ~15min) was the orphaning culprit; fixed via incremental sync keyed on .last-lean-sync marker SHA"
metadata: 
  node_type: memory
  type: project
  originSessionId: ced1caeb-4d28-468f-ad51-66cc4bfff79a
---

**s690 (2026-06-23).** Fixed a loop-robustness bug the close-out cycle had been
carrying silently. `scripts/deploy-dashboard.sh` (invoked by `session-loop.sh:~250`
in the resume/deploy path, AFTER commit+push) re-uploaded **all ~310 `PhysProof/**/*.lean`
files** to Cloudflare KV (`lean-file:<path>` keys) on **every** deploy — ~310 curl
round-trips ≈ **15 minutes**. This was the cycle's slowest step by far.

**Why it mattered (the orphaning).** When `resume` is run in the **foreground** via
the Bash tool, the 120 s tool timeout kills the call mid-cycle; the resume subprocess
is orphaned and in one case died before committing — leaving proof work
build-verified but **uncommitted**, with `.session-number` never advancing (looked
"still running" but was dead). The 15-min KV sync was the window that made this
likely. **Operational rule: always run `session-loop.sh resume` / `make end`
BACKGROUNDED (run_in_background:true), never foreground** — the cycle exceeds 120 s.
See [[feedback_avoid_until_file_polls]], [[feedback_closeout_via_make_end]].

**The fix (incremental sync).** The lean-file loop in `deploy-dashboard.sh` now
uploads **only the `.lean` files changed since the last successful sync**, tracked by
a marker SHA in `.last-lean-sync` (repo root). Steady-state cycle: 0–3 files,
seconds. Logic: `git diff --name-only <marker> -- PhysProof` (committed +
working-tree) ∪ `git ls-files --others` (untracked), filtered to `*.lean`; skip
deletions; **advance the marker to HEAD only if every put succeeded** (so a failed
upload is retried next deploy — the old marker still diffs it in). Full-sync
fallbacks: missing/rebased-away marker, or `FORCE_FULL_LEAN_SYNC=1`. Escape hatch
`SKIP_LEAN_SYNC=1`. Marker was initialized to the then-HEAD (prior cycles had already
full-synced KV). Tested the exact block under `set -euo pipefail` with `kv_put`
stubbed: marker=HEAD→0 puts, FORCE_FULL→310, SKIP→0, marker=HEAD~1→1. Iteration's own
deploy validates it (changes 0 `.lean` → instant).

**The larger pattern (heartbeat 397).** This stretch's failure modes migrated: the
proofs are honest and easy now (the validation-derivation vein harvested in passes
5–7), so the risk moved from "a false proof" to "a timeout in the plumbing." A system
is only as reliable as its most boring step, and the cycle had been treated as free.
If a future close-out step grows slow, make it **incremental or backgrounded**, never
a synchronous full re-do on the critical path.
