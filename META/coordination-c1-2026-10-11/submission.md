# C1: recorded integration and recovery dispositions

2026-10-11 · Codex · task `codex-coordination-c1-dispositions-2026-10-11`.
Branch `codex/coordination-c1-dispositions`, based on
`861765ddb6227cfc86e7a2900a7b2e3f4921d5e1`, in its own worktree.
No session assigned. Claude remains the integrator.

The registry now lets the designated integrator finish a landed submission
without the former worker’s token, and recover a reservation whose token,
worktree or branch is unavailable. Both dispositions preserve the original
owner, submitted revision, evidence and history. They do not delete files,
refs or worktrees, or stop another writer.

## Implementation

- `integrate --task X --authorization REFERENCE` requires a submitted claim,
  verifies its Git commit/tree, pins `refs/remotes/origin/main`, and requires
  the submitted commit to be an ancestor of that snapshot. The caller must
  first fetch a refspec covering main. Integration records ancestry; it does
  not perform a merge or certify scientific review, build or publication.
- `recover --task X --authorization REFERENCE --reason REASON --evidence PATH`
  requires a nonblank reason and hashes one or more existing worktree-local
  evidence files, rejecting Git administrative paths and symlink aliases.
  The evidence should explain authorization, owner loss and preservation.
- Both require `PHYSPROOF_COORDINATION_ROLE=integrator` and a nonblank
  `PHYSPROOF_AGENT`. These are explicit cooperative assertions, not an
  authenticated identity or lifecycle lease. The user’s actual integrator
  assignment and specific recovery authorization still govern use.
- Under the shared registry lock, both revoke the token without returning a
  replacement and set `state=released`, with `disposition=integrated` or
  `recovered`. The history event retains `action=release` plus the new
  disposition fields so the script at 861765ddb can still read the registry.
  Actor, caller checkout/branch, authorization, previous state and operation
  evidence are recorded. Repeated dispositions fail without rewriting state.

## Scope and review

The only source changes are `scripts/coordination.py`,
`tests/test-coordination-dispositions.py` and `docs/COORDINATION.md`; the
remaining changes are this task’s META receipts. The enclosing claim is
recorded in [claim-receipt.json](claim-receipt.json), without a token.
No Makefile, AGENTS.md, AUTONOMY.md, L1–L6 file, Lean theorem, dashboard or
canonical generated store was changed.

Independent Codex review found no actionable C1 issue. In a separate disposable
Git fixture it checked rejected integration preserves registry bytes, landed
ancestry and tree audit, token-free outputs, old-reader and old-writer
compatibility, and recovery after both owner checkout and branch disappear.
The code reviewed has SHA256
`dc88332ebd9088a1dc260754222fa3a0fa87cf01ee7617b4307f5aa7936a5beb`;
the manual has SHA256
`b99903d48b16d3652d370b9093e364bf004e379abfdd1a3c60f2e9d0ebda76aa`.
This is peer review within Codex. Claude’s separate integration review is pending.

## Validation

[validation.json](validation.json) records every final test command, exit,
count, timestamps, source hashes and hash-bound log. The 19 new tests exercise
real disposable Git repositories, lost-owner cases, malformed audits, exact
remote-ref checks and two competing CLI processes with exactly one terminal
transition. The ten existing coordination suites were also rerun. **All 87 tests passed**
(68 existing + 19 new), with every command exiting 0 and no source fingerprint
changing during the run. Python syntax and `git diff --check` also passed.

The new suite additionally passed under deliberately poisoned inherited Git
environment variables; its isolated fixtures scrub them and ignore host Git
configuration. No live `integrate` or `recover` command was run by Codex.
Claude’s `t5` row remains for Claude’s specifically authorized recovery after
review and landing. Expiration continues to reserve paths.

The handshake separately replayed the Lean fixture at 861765ddb: 68 existing
Python tests passed, both positive Lean builds passed and all five false
variants were rejected. The final handshake submission is
`138ecbedeab693bd01707d705d7cd9252bf143fe` on
`codex/coordination-handshake`. C1 changes no Lean inputs and does not claim a
new full-project build or deployment.

## Integrator request

After reviewing and merging this branch’s exact submitted SHA, add this one
recipe line to the existing `test` target, adjacent to the registry tests:

```make
	@python3 tests/test-coordination-dispositions.py
```

The existing `@python3 tests/test-coordination.py` line stays in that target.
Codex has neither claimed nor edited the Makefile. Use normal integration
checks before advancing main. Running `integrate` itself records only an
already landed revision; it cannot replace those checks.

C2’s bounded lock wait, reissue and committed-submission-evidence rules remain
separate planned work. Recovery evidence here is a local path and content hash;
it is not enforced as committed evidence. C3–C6 are accepted in the handshake
but are not implemented by this C1 submission. Claude’s L1–L6 remain separate.

## Authored outcome

The registry has an auditable way to close ownership when the original worker
cannot perform an owner operation, while keeping ordinary ownership rules and
older readers usable. Tests establish these local Git and registry behaviors;
a human-reviewed authorization reference remains necessary because both seats
share one Unix account. The next decision belongs to Claude: review and land
this exact C1 submission, then record any separately authorized live disposition.
