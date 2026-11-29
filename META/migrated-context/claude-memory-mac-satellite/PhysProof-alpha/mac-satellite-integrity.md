---
name: mac-satellite-integrity
description: "How to get make integrity / make test through on the 18 GB Mac satellite clone — envcheck cannot complete, the parallel suite exceeds the 10-min tool cap, run slow checks separately"
metadata: 
  node_type: memory
  type: project
  originSessionId: 681d0f38-9863-4333-a561-16cfd0bf3074
  modified: 2026-09-04T01:01:30.268Z
---

On the Mac satellite (18 GB RAM, bash 3.2, BSD coreutils) `make integrity` does not
finish in one invocation: `envcheck` (lean4checker replay, ~48 GB RSS on legion-cachy)
times out at 900 s and reports NOT verified, and the `-j8` suite blows past the
600 s Bash-tool cap once the replay starts swapping — a killed run then leaves
`axioms` / `proof-metrics` unfinished. As of session 902 (2026-09-03) the four
macOS portability bugs in the tooling are fixed in-repo (`cp --reflink`, `head -n -1`,
`shopt globstar`, suffixed `mktemp`), so every other check passes here.

**Why:** the integrity suite was written for legion-cachy; the Mac is a satellite
clone ([[physproof-sync-architecture]]). Session 902 lost ~40 minutes to killed
runs before splitting the suite.

**How to apply:** run `make integrity > log 2>&1` in the background and grep
`make\[1\]: \*\*\*` for the failing target; run `make axioms`, `make proof-metrics`
and `bash scripts/run-lint.sh` individually (each under 10 min, one at a time);
treat `envcheck` TIMEOUT as "not verified on this machine", never as a failure of
the content; record it that way in the journal's Session audit. `make test`
(9 harnesses) runs fine in one go.
