---
name: lean436-loop-parameters-2026-11-12
description: Answer to Mischa's "new Lean 4.36 parameters for the loop scripts" question; sorry-count grep bug; what is submitted and what waits
metadata:
  type: project
---

Mischa asked (2026-11-12) whether new Lean 4.36 parameters belong in the session loop scripts. Answer: almost none.
Record: `META/claude-project/lean436-loop-parameters-2026-11-12.md` (branch `claude/magical-einstein-cbcc3a`, commit 798bb7738,
task `claude-loop-sorry-count-2026-11-12`, SUBMITTED, base origin/main 768f3ac68).

- **Bug found:** `lean-oracle.sh`, `lake-build.sh`, `start-session.sh` grep `uses 'sorry'` (straight quotes); Lean prints backticks,
  so the loop's sorry count was always 0. `lean-oracle.sh` fixed on the branch. The other two are reserved by
  `gemini-infra-coordination-and-detectors-2026-11-11` (head 454cc43f9, still has the old pattern), so the integrator applies the
  same one-line pattern after that lands. Related: [[detector_scans_one_filetype]], [[output_scan_fails_open]].
- **Proposed, awaiting Mischa:** `lake build --fail-fast` (new 4.35) as opt-in `LAKE_FAIL_FAST=1` in `lake-build.sh` for pass/fail
  gates only (superend Phase 0, `make quick`, worker pre-submit), never `make session`.
- **Proposed, awaiting Mischa (detector-shaped):** report-only tally of Mathlib's unused Decidable/Fintype binder warnings already
  in the build log ([[instance_binders_are_not_cosmetic]]).
- **Examined, not recommended:** `autoTry.onSorry` (suggested the sorried theorem itself; 10.3 s vs 1.8 s on GridAreaLaw),
  `lake lint --builtin-lint`/`linter.extra.*` (duplicates `mathlibStandardSet`; option change alters module traces, forcing rebuilds),
  `lake check` (fails on any project axiom), `--incr-save/load` (experimental), `LAKE_RESTORE_ARTIFACTS`/artifact cache
  (oleans leave `.lake/build`), no switch for the 5.4 GB of unused `.c` in `.lake/build/ir` without the module system.

**Why:** saves re-deriving the toolchain diff. **How to apply:** to re-check on the next bump, diff the bundled `src/lean` option
registrations and `lake --help` between the two installed toolchains under `~/.elan/toolchains/`; no web needed. A worktree made
from local `main` can sit ahead of `origin/main`; reset to `origin/main` before claiming.
