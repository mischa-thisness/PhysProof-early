---
name: feedback_integrity_needs_a_quiet_window
description: "s906 — `make integrity` includes the envcheck kernel replay (~360s, 48GB RSS) and fails CLOSED with 'artifacts changed while the replay was running' if anything commits or builds during it; it is designed to run at close-out, not mid-session"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-19T23:02:12.244Z
---

**s906 (2026-09-19).** I ran `make integrity` twice mid-session to check my own
work, and got a verdict neither time:

    !! ...but the artifacts changed while the replay was running, so
       this is NOT a verdict on the tree currently on disk, and it
       was NOT cached. Re-run on a quiet tree: make envcheck-force
    make: *** [Makefile:390: integrity] Error 2

Both times because *I* was the one changing them — committing and building
while it ran. The second time I knew the first had failed that way and did it
again.

**This is documented, and I did not read it first.**
`docs/AUDIT-PROTOCOL.md` §"Environment replay": the replay loads Mathlib's
~7.9k oleans to verify PhysProof's, measured at **~360 s wall, 48 GB RSS +
10 GB swap**, "two thirds of the entire `make loop-start` runtime", and —
in so many words — **"Never let it overlap a `lake build` or a worktree
agent"**. It is wired to run `--async` at session start and **synchronously at
close-out** precisely so it gets a quiet window.

**How to apply.**

- Do not run `make integrity` as a mid-session self-check. The close-out runs
  it, which is the designed path; a mid-session run costs ten minutes and
  returns a warning.
- If you genuinely need it mid-session, stop first: no commits, no builds, no
  agents, for its whole duration. `make envcheck-force` forces a real replay;
  `ENVCHECK_TIMEOUT=` raises the bound.
- The individual detectors are cheap and DO work mid-session — `make
  warrant-empty`, `make axiom-carriers`, `python3 scripts/axiom-stratification.py`,
  `detect-refuted-called-debt.py`. Reach for those; the expensive one is the
  kernel replay, not the scanners.
- Its fail-closed message is good design, not a bug. A replay whose inputs moved
  under it reporting PASS would be worse than one reporting nothing
  ([[a_gate_audits_its_scanner]]).

Related: [[long_builds_must_detach]], [[fleet_shares_one_build_lock]],
[[project_lifecycle_blind_integrity_checks]], [[new_detector_first_run]].
