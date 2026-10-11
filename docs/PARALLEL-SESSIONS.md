# Parallel Sessions

Codex and Claude Code share the [coordination contract](COORDINATION.md).
Read it before dispatch, resuming a worker, reviewing a handoff or integrating.
This manual specializes that contract for theorem proving. Its operational
rules supersede earlier examples that merged every worktree into `main`,
rebased worker branches, copied `.env`, or invoked raw Lake builds.

## Roles and architecture

1. The named integrator reserves the session and assigns investigation IDs.
   A separate coordinator may plan a batch and review submissions without
   gaining ownership of `main`, global lifecycle or publication.
2. Inspect seats, shared registry claims, current declarations and attempt
   history before choosing targets. `make parallel` is a coordinator-owned
   lifecycle operation; do not run it independently from worker worktrees.
3. Dispatch each writing task into its own worktree/branch with exact path
   scopes, a reviewed base commit and an atomic shared registry claim.
4. Workers prove, build, preserve source-bound evidence, commit owned paths,
   push their branches and submit exact revisions for review.
5. The integrator merges only accepted submissions on an integration branch,
   verifies the combined source, and then advances `main` through the required
   build, honesty and smoke checks.
6. Canonical stores, journal assembly, lifecycle and publication belong to
   the integrator. Worker completion does not imply those stages completed.

File-disjoint work reduces conflicts but does not establish semantic
compatibility. Freeze interfaces and review merged whole-file content, critical
declarations and downstream consumers. The integrator owns `PhysProof.lean`,
canonical stores and shared registries; workers request their edits in handoffs.

## Worktree and build setup

- Fresh unrelated work starts at freshly fetched `origin/main`. An explicit
  dependency/handoff may use a reviewed predecessor commit; record its exact
  SHA and reason. A production predecessor must be pushed and reachable on
  `origin`. Never edit another seat's branch or checkout.
- Pass the actual worktree directory to every command/subagent. Use no worktree
  under `/tmp`. Do not treat the harness's default cwd as proof of isolation.
- `bash scripts/setup-worktree.sh` seeds a separate writable `.lake` cache
  using copy-on-write where available. Inspect the cache path; workers must
  not share a writable `.lake` symlink. Setup does not grant deployment rights
  or copy deployment credentials. Reference stores may be stale copies.
- Route every build through `bash scripts/lake-build.sh <Module>` and wait for
  completion before modifying its inputs or starting the next build.
- A per-worktree build lock is not a host-wide capacity scheduler. Coordinate
  expensive full builds and axiom audits with the integrator. The acceptance
  experiment overlaps solver tasks while serializing compiler invocations;
  shared heavy-job scheduling remains pending. Historical fleet sizes are not
  capacity promises.
- Unassigned investigations use local receipts and `LAKE_NO_EMIT=1`; production
  workers emit only with an explicitly assigned session ID.

## Worker prompt template

Fill every placeholder with the actual dispatch values. Have the worker read
core and routed proof/parallel/coordination manuals; a summary is not evidence
of reading them.

```text
You are a PhysProof proof worker in your own isolated worktree.
Worktree: <absolute directory>
Branch and exact base commit: <branch>, <SHA>, <dependency reason if any>
Task and owner: <registry task>, <actual model/harness/role>
Owned paths: <exact module files>
Targets and frozen interfaces: <names and original statements>
Session: <coordinator-assigned ID, or unassigned investigation>
Investigation: <ID>

Before editing, inspect coordination.py status and acquire/validate the task
claim in this worktree. Keep its token in local task state. An expired or
foreign claim blocks work; request an explicit handoff, never overwrite it.
Legacy .proof-claims.json is dispatch state, not cross-seat ownership.
Run setup-worktree.sh when a build cache needs seeding. Keep .lake writable
only by this worktree and use lake-build.sh for every build.

Verify each statement before investing: instantiate hypotheses, check
circularity and conditional form, inspect type constraints, try counterexamples.
Read attempt history and search Mathlib before adding mathematics. If a needed
lemma is absent, identify/build an in-house helper within the agreed scope,
or submit a concrete dependency request. Keep honest sorry for unfinished work.

Preserve signatures and permanent admissions. Use inline #check and concrete
examples; verify axiom dependencies on completed results. Do not mark a proof
complete merely because elaboration succeeded while sorryAx remains.

Stay within claimed files. Ask the coordinator for new scope before writing
additional files; request PhysProof.lean/import/registry edits in the handoff.
Check/renew ownership as you work. Emit meaningful events only under assigned
session attribution; otherwise retain local receipts with LAKE_NO_EMIT=1.

Build the targeted module with bash scripts/lake-build.sh <Module>. Wait for
completion and retain command, source revision/hash, output and axiom evidence.
Stage explicit owned paths, commit with normal hooks/signing, and push this
branch. Do not rebase a pushed branch, run global lifecycle, publish or clean
another worktree. Submit exact commit, scope, verified result, uncertainty,
dependencies and evidence through coordination.py and the coordinator handoff.
```

Maintain effort according to `EFFORT-PROTOCOL.md`; the task's claim is the
boundary for additional targets. A false statement or substantive blocker
report is a useful outcome when supported by exact evidence.

## Review and integration checklist

1. Collect only explicit submissions from this dispatch or accepted handoffs.
   Record task, owner, branch, base and exact tip; verify the branch is pushed.
   `git worktree list` is an inventory, never a list of branches to merge.
2. Check registry ownership and the scoped diff. Preserve the submitted branch;
   merge its exact commit on the integration branch. Resolve conflicts with
   semantic whole-file review, preserving other submissions. No automatic
   autostash or rebase of pushed worker branches.
3. Validate each proof's statement, targeted wrapper build and axiom receipt.
   Build the combined result through `bash scripts/lake-build.sh`, and run
   relevant honesty detectors plus the required smoke test before main.
4. Reconcile canonical state as integrator: generated reports regenerate;
   authored history is unioned by record; decisions are reviewed individually.
   Inspect that all intended declarations and imports survived integration.
5. Write attributed evidence and a real journal/capsule under the assigned
   session. Use `SESSION-CONTINUITY.md`; no section/word/event count substitutes
   for evidence. Worker logs and model reviews do not substitute for the kernel.
6. Submit/record review, integration and publication separately. The
   `proof-session-end` skill prepares this integration handoff; it does not
   publish, run global closeout, or acquire the integrator role.
7. Only the integrator performs lifecycle and publication from verified landed
   `main`, then verifies live code/data. Cleanup is owner-reviewed after
   preservation and handoff. Expired claims do not authorize deletion.

Use a compact result table with actual author, task, commit, result, validation
and remaining work. Do not use fixed proof counts or label a fixture as new
physics progress. Concurrent acceptance evidence belongs in
`META/coordination-consensus-2026-10-11/report.md`.

## Harness boundaries

`scripts/meta-orchestrator.py` prepares prompts and dispatch/result records;
its locked legacy assignments must preserve in-flight work. Every writer
still acquires its shared `coordination.py` claim. `scripts/seats.py` reports
checkouts, processes and claims; observation does not prove ownership.

Both harness copies of `proof-session-end` use the same scoped checklist.
Hooks take effect only where the relevant code/configuration is adopted.
An already running agent may need to read the revised contract explicitly.
Native automatic task messaging, universal lifecycle/publish fencing,
cross-machine locks and a heavy-job scheduler are not supplied by this manual.

For independent strategies against the same theorem, use separate explicitly
claimed fixture paths/branches and name the integrator that will select and
apply the winner to the canonical module. Do not grant multiple owners the
same source-file claim.

## Session 311 protocol upgrade

The following dated description is retained as historical context. Current
ownership, validation, model selection and integration follow the contract
above and the applicable DIRECTIVES entries.


Summarized in PROTOCOLS.md (Parallel-Agent Protocol); the full mechanism detail lives here.

The `.proof-agents/*.md` prompts generated by `meta-orchestrator.py` now
include per-target context blocks (contagion cascade, knowledge bundle,
filtered heartbeat hits, domain paper index), a **6-stage effort ladder
with mandatory attempt-log checkpoints**, a statement-verification gate
(Stage 0), counterexample-as-positive-outcome rule (Stage 5), and
SVG-on-stuck emit (Stage 6). See `docs/EFFORT-PROTOCOL.md` for the
ladder details.

Hot-target strategy diversity (session 311 C1): when `parallel-prove.sh`
dispatches 3 agents at a sorry with ≥ 2 prior `parallel:*` failures,
each agent is explicitly **assigned** a strategy distinct from the other
two agents'. Counters the "all three converge on Mathlib-search" failure
mode that produced the April-15 dry-dispatch (1/27 proved).

Exhausted-target gate (session 311 O2): targets with ≥ 3 consecutive
empty `parallel:*` dispatches are auto-excluded from
`meta-orchestrator plan`. `make end` surfaces the list via a `note`
event so the operator can reclassify or split before re-admitting.

Integration-agent fallback (session 311 O4): when all agents return
zero proofs and zero counterexamples, `meta-orchestrator integrate`
switches to a dry-dispatch prompt that journals the outcome and
proposes target re-assignment rather than attempting empty-branch merges.

## Related documentation

- [COORDINATION.md](COORDINATION.md) — shared role, registry and handoff contract
- [SESSION-CONTINUITY.md](SESSION-CONTINUITY.md) — identity and immutable evidence
- [SESSION-PROTOCOL.md](SESSION-PROTOCOL.md) — integrator lifecycle
- [AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md) — integrity and axiom checks
- [ARCHITECTURE.md](ARCHITECTURE.md) — shared definitions/import boundaries
