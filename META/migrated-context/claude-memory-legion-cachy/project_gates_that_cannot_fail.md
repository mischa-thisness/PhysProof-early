---
name: gates-that-cannot-fail
description: s852 — 6 of 44 INTEGRITY_CHECKS are unguarded AND have no nonzero-exit path; `make audit-the-audits` measures the population
metadata:
  type: project
---

**s852** — hb 573's missing instrument, built: `scripts/audit-the-audits.py`
(`make audit-the-audits`, `--self-test`, report-form only, deliberately NOT in
`INTEGRITY_CHECKS`).

Measured over the 44 checks: **17 syntactic gates with no positive control**,
and **6 of those provably cannot fail** — zero nonzero-exit paths in any script
they run, so they read as gates in the Makefile and are not:
`contagion`, `sorry-docs`, `csimp`, `lint`, `imports`, `proof-metrics`.
(Negative control: `check-orphans.sh` and `detect-conditional-form.py` have 2
each.) Every close-out has counted them as evidence.

Two things the tool derives rather than curates: a control harness names the
scripts it controls in its own source (`test-honesty-detectors.py` carries a
per-detector manifest; `test-bound-widening.sh` names `check-bound-widening.py`
in its header) — reading them removed 7 false positives.

**CORRECTED s853.** That measured the SCRIPT, not the INVOCATION. Measuring
the invocation gives **13**, of which 9 are advisory by an already-stated
design (now recorded in `.integrity-check-intent.json`, reason-required,
transcribing only what a script's own output or `docs/AUDIT-PROTOCOL.md`
already says). `contagion` and `csimp` gained real sibling gates in s853, each
with a two-sided self-test. **4 remain with no recorded intent anywhere** —
`sorry-docs`, `lint`, `imports`, `proof-metrics` — filed as
`prop-2026-08-19-004`. The real defect was never a count of broken gates: it
is that `INTEGRITY_CHECKS` prints gates, deliberate advisories and accidental
non-gates in the same ink.

Both its proxies bias optimistic (GATE from absence of `|| true`; CONTROL from
a `--self-test` flag), so the headline is a LOWER bound and the tool says so.
Next: per check, give it a nonzero-exit path or move it to an explicitly
advisory list — `INTEGRITY_CHECKS` does not currently distinguish reporting
from gating. See [[feedback_validate_the_control_negated]].

**s859 escalation — the class can destroy, not just misreport.**
`end-session.sh` swept EVERY `.claude/worktrees/` entry while printing
"No stale worktrees": the word *stale* lived only in the message, exactly
the label-without-a-test shape above — but here the unchecked label was
attached to `rm -rf`, and it ate another live seat's work
([[worktree_reaped_on_parent_exit]] carries the incident and the s859
guards). **Rule this sharpens: when an operation is destructive, its label
is not documentation, it is a claim that must be executable.** Audit
destructive operations for label-vs-logic drift first; a misreporting gate
costs a wrong number, a misreporting reaper costs the work.
