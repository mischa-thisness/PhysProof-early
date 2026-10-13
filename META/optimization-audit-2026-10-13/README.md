# Optimization audit and implementation programme (2026-10-12/13)

**Authorization.** On 2026-10-13 Mischa replied “do all of this” in Claude Code
session `89f58068-50ab-4dc3-9c24-eec17c307bef` to the verified audit summary
whose full record is [report.md](report.md). This directory is the durable
record of that approval, the decisions taken under it, and the worker branches
that implement it. No session was reserved: the work runs as an unassigned
investigation (`PHYSPROOF_INVESTIGATION_ID=optimization-2026-10-13`) under
[docs/COORDINATION.md](../../docs/COORDINATION.md). Workers claim exact paths,
commit and push `claude/opt-*` branches, and submit receipts; the designated
integrator alone merges, regenerates canonical stores and publishes.

## How the audit was produced

A read-only audit of `f965fdf84`: nine dimension investigators (footprint,
records, Lean build, Lean content, tooling, docs, dashboard, process, tests/CI)
produced 101 findings; seven skeptical verifiers re-checked every one
(55 confirmed, 45 corrected, 1 refuted). An effort-allocation investigator and
a completeness critic added 13 findings; the orchestrator spot-checked their
central claims (FOCUS-01, CRITIC-01, CRITIC-04, CRITIC-06). Verified numbers,
corrections and evidence for every finding are in [report.md](report.md).

## Decisions taken under the approval

Where the summary named a recommendation, the approval adopts it; where it
named open options without one, the conservative reversible default below is
used and remains open to revision.

1. **Evidence policy.** Forward-only digest receipts with a content-addressed
   store outside git, a pre-commit size/kind guard, a META convention and an
   amended evidence clause in `docs/COORDINATION.md`. Existing META records
   stay in place; no history rewrite.
2. **Loop shape.** Per-phase timers, no duplicated data sync/backup, a
   detector fast path on an unchanged proof tree, deploys gated on content
   change with a maximum-age fallback, and publication on its own cadence.
   This amends the s615 “always deploy after every iteration” directive in part.
3. **LLM narrative.** At most one fresh briefing narrative per day unless forced.
4. **Instruments.** A declaration/axiom ledger beside the sorry counts; the
   Lean 4.30 sorry-warning pattern; statement findings registered in
   `docs/statement-repairs.json` and labelled in the Ready count; dated,
   status-checked module paper pages.
5. **Agent context.** Briefing deep-dive sections move to the existing
   reference sidecar; `docs/AUDIT-PROTOCOL.md` moves to an audit topic;
   superseded directives move to a history file with stubs (no text deleted).
6. **Lean.** Linter import root-only, deprecations cleared, heartbeat
   overrides documented, `SchurHadamard.lean` retired, copy-paste clusters
   merged, unused helpers removed with the verifier's exclusions (sorry-db
   `done` records, published Measurement data, kernel-trust fixtures), the
   wholesale `import Mathlib` hubs narrowed, and the toolchain retargeted to
   Lean/Mathlib v4.34.1 with Physlib's QuantumInfo evaluated against the fork.
   No statement is weakened and no permanent admission is touched.
7. **Proposal queue.** The s837 blanket is encoded for L2 tooling items and
   proof-gating proposals escalate instead of expiring silently.
8. **All-sets spectral stack.** Freeze: existing consumers stay, new
   consumers of the all-sets grade are refused by the allsets gate. Migration
   remains an open research decision. *(Default chosen; no explicit
   recommendation existed.)*
9. **Public dashboard data.** Absolute paths are scrubbed from public
   payloads, gauge events carry the posting seat, and a key-rotation runbook is
   written. The account-usage gauges stay as an existing feature until Mischa
   decides otherwise. *(Default chosen.)*
10. **Satellite housekeeping (done 2026-10-13, local only).** Redundant
    promisor pack expired with `git multi-pack-index expire` (packs
    1.24 GiB → 741 MiB, `git fsck --connectivity-only` clean); merged Codex
    worktrees `build-vitals-evidence` and `session-replay` removed after
    preserving the latter's three untracked build-log files (checksums in
    `~/projects/PhysProof-alpha-preserved/`); patch-equivalent local branches
    `preserve-offdiag-299cd7a2`, `worktree-wf_794232dc-9d3-1/-2` deleted
    (SHAs recorded beside the preserved files). `stash@{0}` is kept.

## Still open for Mischa

- **CI venue:** paid builds.sr.ht, a GitHub Actions mirror, or a self-hosted
  runner on legion. The manifest and a venue-neutral runner are prepared; the
  venue involves money or a new public mirror.
- **91 full Claude transcripts from 2026-03-15..17 in public history** (tree
  `572799f1f`, `.devlog/`). Removing them needs a history rewrite, which would
  invalidate every commit-bound receipt and clone; nothing was rewritten.

## Disclosure

During the audit, an investigator's read-only `git grep` (session 89f58068,
2026-10-13T04:03:09Z) contained the text “lake build”; the then-loose
PostToolUse `auto-emit-build.sh` hook published a spurious
“PASS · full · 0 error(s)” build event, id
`8572b455-e9e1-45f0-8936-18adceaf9b93`, attributed to session 953. The real
full build at `f965fdf84` passed at 05:01Z, so the event is accidentally
consistent but not a genuine build report. A correction annotation on the
public feed is requested from the integrator, since unassigned workers do not
emit.

## Work packages

Branches start at `f965fdf84` unless a predecessor is named. Each task commits
its receipt at `receipts/<task>.json` in this directory.

| Task | Branch | Scope |
|---|---|---|
| opt-audit-record | `claude/opt-audit-record` | This record, the full report, and the `PLAN.md`/`plan.md` case-collision fix (`plan.md` → `plan.progress.md`). |
| opt-evidence-receipts | `claude/opt-evidence-receipts` | Receipt tool and evidence store, pre-commit size/kind guard, `.gitattributes`, META convention, COORDINATION evidence clause. |
| opt-hooks-daemons | `claude/opt-hooks-daemons` | Dead and inert hooks, tracked `auto-emit-build.sh`, macOS portability, per-seat daemon opt-in, telemetry out of the tracked activity log. |
| opt-loop-efficiency | `claude/opt-loop-efficiency` | Phase timers, duplicate-publish removal, detector fast path, change-gated deploy cadence, narrative cadence, declaration ledger, `.devlog/` staging removal, bash 3.2 fixes. |
| opt-instrument-fixes | `claude/opt-instrument-fixes` | Sorry-warning pattern, statement findings, CLAUDE.md state block, module-paper provenance, axiom matrix, Codex journal headings, emission quota scaling, allsets freeze gate. |
| opt-tests-ci | `claude/opt-tests-ci` | Clean-clone `make test`, keep-going umbrella, verify-checkout wiring, CI manifest, tooling requirements, probe and orphan harness triage, unreferenced-script archive. |
| opt-docs-context | `claude/opt-docs-context` | Briefing tiers, doc routing, DIRECTIVES history split and new entry, AUTONOMY v1.7 pointers, README, emission quota text, doc-reference lint, skill parity, security runbook. |
| opt-lean-build-tooling | `claude/opt-lean-build-tooling` | Memory-aware thread default, per-module build timings, sorry pattern in the build wrapper. |
| opt-dashboard | `claude/opt-dashboard` | ETag revalidation, lazy glossary index, incremental journal and paper sync, deterministic bundle stamps, public-payload path scrubbing and seat attribution. |
| opt-governance | `claude/opt-governance` | Proposal escalation, s837 encoding, decisions digest, approval records for this programme. |
| opt-lean-hygiene | `claude/opt-lean-hygiene` | Lean source hygiene listed in decision 6 (first commit chain, built with `scripts/lake-build.sh`). |
| opt-toolchain-v4.34.1 | `claude/opt-toolchain-v4.34.1` | Toolchain and dependency retarget, based on `opt-lean-hygiene`. |
| opt-mathlib-imports | `claude/opt-mathlib-imports` | Wholesale-import narrowing, based on the toolchain branch. |

Integration order requested: `opt-audit-record` first; the nine tooling
branches in any order except that `opt-hooks-daemons` follows
`opt-loop-efficiency` (the loop's budget reader learns the new metrics file
first); then the Lean chain in order. Requested integrator-owned changes are
listed in each receipt.
