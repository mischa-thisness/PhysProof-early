---
name: proof-session-end
description: Review submitted proof branches, verify integration, and prepare an evidence-backed handoff
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Grep
  - Glob
  - Agent
---

# Post-parallel proof integration

Read `docs/COORDINATION.md` and `docs/SESSION-CONTINUITY.md`. This skill handles
explicitly submitted worker branches and prepares a verified integration
handoff. It does not grant ownership of `main`, reserve/close a session, publish
the dashboard, write private harness memory, or delete worktrees/branches.
The user-approved task scope remains authoritative.

## Inputs and ownership

Require the batch's explicit task/submission list: actual author/model, task ID,
worktree, branch, exact base and tip, owned files, target statements, assigned
session if any, dependencies, validation commands and receipt paths. Consult
`scripts/coordination.py status` and current `scripts/seats.py` output to spot
conflicting ownership. Process activity is not a role assignment.

A missing submission is a missing input. Do not turn `git worktree list`, branch
name patterns or all branches ahead of `main` into a merge list. A submission
from another batch requires an explicit accepted handoff. Production submitted
tips must be pushed and reachable on `origin`.

Run in the assigned integration worktree/branch with a scoped claim. A worker
using this skill may validate its own submission and prepare the handoff; it
must not silently become integrator or merge unrelated submissions. Fresh
integration work starts from fetched `origin/main`; dependency work records its
reviewed predecessor SHA and reason. Never use dirty ambient `HEAD` as the base.

## 1. Review each submission

For each submitted exact tip:

- Verify ownership, base, changed paths and evidence. Check the whole-file diff
  for statement weakening, vacuity, circularity, missing declarations and
  unrequested interface changes. Keep permanent admissions unchanged.
- Verify the targeted `bash scripts/lake-build.sh <Module>` result against the
  actual source and toolchain. A recent `.lake-build-exitcode` or timestamp is
  insufficient source evidence. Inspect axiom dependencies for the claimed
  result; `sorryAx` means the proof is still incomplete.
- Confirm inline concrete examples and downstream interface assumptions.
  Distinguish independently reviewed meaning from kernel compilation.
- Preserve authored attempt history, journal/heartbeat records and decisions.
  Pure generated reports will be regenerated at canonical integration.

If evidence fails, retain the submission and report the exact failure for
repair. Do not rewrite the worker's pushed branch or mark its claim released
just because review is delayed.

## 2. Merge accepted exact commits on the integration branch

Merge one accepted exact commit at a time using normal hooks/signing. Resolve
conflicts through semantic review, keeping both intended changes where valid.
Recheck critical declaration bodies and imports after merges. Do not rebase a
pushed worker branch, force-push, or autostash another owner's dirty work.

`PhysProof.lean`, canonical stores and shared registries are integrator-owned.
Workers' requests for those edits are part of the submission; apply them only
with integrator ownership. Stop on unassigned shared-file conflicts.

## 3. Verify the combined result

Use the repository wrapper for every Lean build:

```sh
bash scripts/lake-build.sh
```

Wait for completion before modifying build inputs. Use a separate writable
`.lake` tree; coordinate heavy checks with the integrator because there is no
host-wide scheduler guarantee. For unassigned investigation fixtures set
`LAKE_NO_EMIT=1` and retain local receipts without emitter fallback.

Run the required integrity/honesty checks for the changed scope, including
conditional-form, axiom-discharge, exfalso and unused-hypothesis checks where
applicable. Run `node tests/dashboard-smoke.js` and syntax checks when required
before main integration. Regenerate stale guards only after confirming why
they changed; preserve original theorem strength when repairing failures.

Bind receipts to the exact revision/source inputs. Record full-build success
separately from targeted success. A local build is not external exact-commit
replay; follow `docs/REPRODUCIBILITY.md` for that stronger claim.

## 4. Prepare canonical updates and attributed records

Only the integrator updates canonical `.sorry-db`, guards, reports and shared
registries after checking the integrated result. Preserve/union authored
history by record, regenerate pure reports, and review decisions individually.
A fixture under `tests/coordination/lean` does not enter `PhysProof.lean` and
does not change physics proof counts.

For an assigned session, prepare the actual journal and authored capsule using
`docs/SESSION-CONTINUITY.md` and the flexible `JOURNAL/TEMPLATE.md`. Workers
submit their reflections for canonical heartbeat assembly instead of syncing
an entire old worktree heartbeat list. No minimum section/event/word count
substitutes for evidence. Keep recorded, reviewed, integrated and published
outcomes distinct. Unassigned investigations retain local evidence until a
session is assigned; do not fabricate an ID.

## 5. Submit the handoff and stop before global lifecycle

Commit only owned paths with normal hooks/signing and push the assigned branch.
Submit the task through `scripts/coordination.py submit --task <ID> --token
<TOKEN> --evidence <PATH>` using the valid token from the owning worktree.
For an actual ownership transfer use the documented `handoff` command, record
the branch/tip and remaining work, and privately deliver its replacement token.
Do not publish tokens in tracked documents or receipts.

Report a compact table of task/author, exact commit, local checks, combined
checks, remaining uncertainty and next owner. State which branches were
submitted and which exact integration revision was checked. Publication remains
pending until the named integrator performs its separate lifecycle/publication
procedure and verifies live readback.

This skill ends with that handoff. It never runs `make end`, `make superend`,
loop lifecycle, dashboard sync, `make deploy`, or a push to `main`. The named
integrator follows `docs/SESSION-PROTOCOL.md` in its separate assigned role.
Cleanup requires owner review and verified preservation after handoff; an old
lease or successful merge is not permission to delete a checkout.

## Scope of guarantees

Claims coordinate cooperating worktrees sharing one Git common directory.
They do not prevent arbitrary shell writes or coordinate separate clones and
hosts. Hooks need actual adoption/configuration. Universal landing/publish
gates, enforced lifecycle leases and shared heavy-job scheduling remain pending.
Use `META/coordination-consensus-2026-10-11/report.md` for actual test receipts;
this checklist does not certify those tests succeeded.
