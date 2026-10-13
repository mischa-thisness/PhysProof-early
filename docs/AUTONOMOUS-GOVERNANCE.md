# Autonomous Governance — Architecture

> The meta-layer sitting above the session loop. Turns the current
> autonomous machinery into a governed, auditable collaboration between
> Mischa and Claude. Established session 310.

Current authority is `DIRECTIVES.md`, `AUTONOMY.md` and
`docs/COORDINATION.md`. One named integrator owns the global lifecycle;
Claude and Codex workers use isolated, claimed worktrees. The session-837
directive authorizes infrastructure/tooling fixes without waiting on a
level-2 proposal. Statement, public-count and taxonomy changes retain their
gates. Session-916 records use content diagnostics rather than prose quotas.
Historical examples and the implementation roadmap below describe their
original sessions, not current census values or proof of enforcement.

## Motivation

The session-loop infrastructure works: Claude can run unattended for hours, prove sorrys, emit events, write journals, and cycle. But the loop is a worker, not an executive. It doesn't know what day it is, whether the project is drifting from its stated anchors, or whether Claude has been acting within authorized scope. This document describes the layer that does.

## Six awareness gaps the layer closes

| # | Gap | Closure |
|---|-----|---------|
| 1 | Time blindness | `temporal-check.sh` + `.temporal-state.json` |
| 2 | Reset-cycle awareness | `budget-capsule.py` reports the 5h reset countdown (informational telemetry; the work-gating decision stays content-based — reframed session 320) |
| 3 | Long-horizon amnesia | `meta-review.py` writing `META/review-*.md` |
| 4 | Initiative calibration | `AUTONOMY.md` five-level taxonomy |
| 5 | Drift detection | Meta-review loop + contract adherence check |
| 6 | Meta-learning | Meta-review loop examines the learning loop itself |

## Components

### A. Autonomy Contract — `AUTONOMY.md`

At repo root. Defines five initiative levels (auto-execute / auto-emit / auto-propose / propose-wait / user-only) and eleven hard invariants. Living document; modifications are level-3 gated. See the contract itself for the full content.

### B. Proposal Queue — `.proposals.json` + `scripts/proposal-queue.py`

Append-only JSON store. Each proposal has an ID, level, title, rationale, session of origin, status (`open` / `approved` / `rejected` / `expired` / `withdrawn`), expiry date, and resolution notes. Open proposals surface in every briefing. Auto-expire after 30 days (silence = rejection).

**Schema:**
```json
{
  "version": 1,
  "proposals": [
    {
      "id": "prop-2026-04-24-001",
      "created_at": "2026-04-24T12:34:56Z",
      "expires_at": "2026-05-24T12:34:56Z",
      "session": 310,
      "level": 2,
      "title": "…",
      "rationale": "…",
      "status": "open",
      "resolved_at": null,
      "resolution_note": null
    }
  ]
}
```

### C. Temporal Awareness — `scripts/temporal-check.sh` + `.temporal-state.json`

Writes at session start:
- Current date + ISO timestamp + day-of-week
- Last session end timestamp (from `JOURNAL/activity.log`)
- Hours since last session (wall-clock, not session-clock)
- Current 5h reset countdown — % of window elapsed and minutes until refresh
  (informational only; loop and per-target effort gates stay content-based)
- Any cron fires since last session (from `~/.claude/schedules/` log, if present)

The briefing composer reads this and renders a "Temporal" capsule. Claude consumes it to decide:
- "It's been 3 days — do a longer context-rebuild."
- "Less than 1 hour gap — pick up exactly where I left off."
- "Meta-review is due — run it before proof work."

### D. Governance State — `scripts/governance-state.py` + `.governance-state.json`

One-command view of the collaboration state:

```
$ python3 scripts/governance-state.py
PhysProof Governance State — 2026-04-24 14:22 UTC
─────────────────────────────────────────────────
Regime:              PROOF (2 attackable sorrys)
Reset countdown:     4h 23m until refresh (12% of 5h window elapsed)
Session:             310
Last session:        309 ended 2026-04-24 13:47 (35 min ago)
Directives in force: 29
Open proposals:      0
Meta-review due:     session 330 (20 sessions away)
Audit triggers:      all clear

Anchors:
  Yang-Mills        : 10-step DAG intact, no sorry regressions
  It from Bit       : zero sorrys, zero axioms
  AWARENESS         : 4 axioms, capstone unconditional open by design

Honest-count:
  genuine           : 682
  specified         : 20
  axiom-discharged  : 66
  vacuous           : 0
  open              : 5 (2 FockSpace + 3 permanent)
  silent            : 0 ✓
```

Runs quickly (< 2 seconds). Safe to call repeatedly. Also writes `.governance-state.json` consumed by the briefing composer.

### E. Meta-Review Loop — `scripts/meta-review.py` + `META/review-*.md`

Triggered every 20 sessions or monthly (whichever comes first). Examines:

**Anchor progress:**
- Yang-Mills: DAG node sorry-count delta since last review
- It from Bit: capstone still zero-sorry zero-axiom
- AWARENESS: capstone axiom count delta

**Honest-count health:**
- genuine count trend
- silent-axiom-discharge count (must be 0)
- specified / axiom-discharged / vacuous ratios

**Emission quality:**
- Compliance rate over last N sessions
- SVG target hit rate
- Creative-event-per-session trend

**Vocabulary ban:**
- Grep journals + commits for banned phrases without concrete referent

**Contract adherence:**
- Any level-3 or level-4 actions taken without proposal approval?
- Any invariant violations in recent commits?

**Loop health:**
- Stop-reason distribution
- Phantom-session count
- Time-per-proved trend

**Output:** `META/review-YYYY-MM-DD.md`. If drift signal severe, auto-writes a level-2 proposal. Surfaces in next briefing.

### F. Directives File — `DIRECTIVES.md`

Durable operational instructions from Mischa. Distinct from CLAUDE.md (architectural) and `memory/` (Claude's notes to self). Read at every session start; takes precedence over CLAUDE.md defaults.

Format:
```markdown
# Mischa's Standing Directives

Last updated: 2026-04-24 (session 310)

## Active

- [2026-04-24 s310] Always use Opus for sub-agents.
- [2026-07-09 s711] Prefer Fable 5 (claude-fable-5) for sub-agents and LLM plumbing; Opus is the fallback. (Supersedes the s310 Opus entry.)
- [2026-04-24 s310] Emit 15-25 events per session; let `make end` emit `session_end` automatically.
- [2026-04-24 s310] Auto-deploy on smoke pass (commit + push + make deploy).
…

## Superseded

- [2026-03-15 s280, superseded s310] Old rule X. Reason: replaced by new rule Y.
```

## How the pieces compose

**At session start** (`start-session.sh` Step 0c):
1. `temporal-check.sh` writes `.temporal-state.json`
2. `proposal-queue.py list` → `$TMPDIR_SESSION/proposal-queue-open.log`
3. `extract-heartbeat-signals.py` → `$TMPDIR_SESSION/heartbeat-signals-open.log`
4. `governance-state.py` (after all three producers) → `$TMPDIR_SESSION/governance-state-open.log`
5. The agent reads `DIRECTIVES.md` as part of the mandatory core
6. Briefing composer injects Governance + Temporal capsules into briefing

Per-run logs are copied to `.state/cache/`; failed commands leave
`.governance-open-incomplete`, which the briefing surfaces. These steps produce
inputs consumed by `compose-briefing.py`. Runtime depends
on the current checkout and tools; the original timing is not a performance
guarantee. The standalone `make governance-full` has explicit dependencies:
directive audit before meta-review, and temporal capture plus meta-review
before the governance snapshot. Valid advisory findings remain report data;
script execution failures make the target fail. `make test-session` exercises
this ordering and its failure paths with local fixtures.

**During proof work**:
- Claude operates per AUTONOMY.md levels
- Infrastructure/tooling work follows the standing s837 authorization;
  other actions follow the applicable proposal/approval level
- Level-1 actions proceed normally; live feed carries the audit trail

**At session end** (`end-session.sh`):

*Truth audit* (before integrity gate):
- `validate-statements.py` — catches vacuous/false/circular statements
- `mathlib-gaps.py --summary` — upstream blocker census
- `check-glossary-semantic.py` — cross-surface link drift
- `check-doc-freshness.py` — doc numeric staleness
- Emits a `stuck` live-feed event on any `LIKELY_BUG` finding

*Governance closing* (after Effort Protocol gate):
- `temporal-check.sh` refreshes temporal evidence
- `directive-audit.py` checks the current directives
- `meta-review.py` consumes the refreshed audit (self-gates on cadence)
- `governance-state.py` captures the final aggregate state
- Command failures stop closeout before commit/publication; findings retain their advisory policy
- Emits `stuck` on directive violations, `insight` on meta-review drift

Learning loop, proposal expirations, and phantom-session guard continue as before.

**Monthly / every-20-sessions**:
- Meta-review runs automatically
- Writes `META/review-*.md`
- Surfaces in next briefing
- May auto-write proposals if drift detected

## Cron-scheduled automation (proposed, level 3)

Needs Mischa's explicit approval before creation. Suggested schedule:

- **Daily 08:00** — governance-state snapshot + health check (no action)
- **Weekly Friday 17:00** — light meta-review + summary to journal
- **Monthly 1st 10:00** — full meta-review + proposal queue audit

Mischa can approve by running a single command or by editing a proposal in the queue.

## Implementation roadmap

**Session 310 (this one):**
- [x] Write `AUTONOMY.md`
- [x] Write this architecture doc
- [x] Build `scripts/temporal-check.sh`
- [x] Build `scripts/proposal-queue.py`
- [x] Build `scripts/governance-state.py`
- [x] Seed `.proposals.json` and `DIRECTIVES.md`
- [x] Update `CLAUDE.md` to reference the new docs

**Session 311:**
- [x] Wire governance capsule into `compose-briefing.py`
- [x] Add `make governance` target to Makefile
- [x] Build `scripts/meta-review.py` skeleton
- [x] First meta-review dry-run
- [x] Auto-wire all 6 governance scripts into `start-session.sh` Step 0c + `end-session.sh` Truth audit + Governance closing blocks
- [x] Add `make governance-full` parallel aggregator
- [x] Wire truth-critical checks (`validate-statements`, `mathlib-gaps`, `check-glossary-semantic`, `check-doc-freshness`) into `end-session.sh`
- [x] Wire session-308/309 structural audits (`audit-scripts`, `audit-state-paths`, `check-orphans`, `export-module-import-graph`) into `superend-session.sh`

**Session 312+ (proposals):**
- [ ] Cron jobs for scheduled meta-reviews (needs Mischa approval)
- [ ] Proposal auto-expiry daemon
- [ ] Drift-detection alert emissions on the live feed

Each step after session 310 lands as a proposal in the queue. Nothing is force-deployed.

## Why this design, not another

**Why not just add more cron jobs?** Cron is an execution mechanism, not a governance one — without the contract + proposal queue + meta-review, more automation just makes more things happen faster, including things that shouldn't.

**Why not just expand CLAUDE.md?** CLAUDE.md is the architectural spec (what PhysProof *is*); AUTONOMY.md is the operational contract (what Claude *may do*). Conflating them would make CLAUDE.md too long and the contract too implicit.

**Why a proposal queue and not slack/email/issue-tracker?** The queue lives in the repo, versions with git, surfaces in briefings, and has a machine-readable schema — external tools break the "everything in one repo" principle.

**Why a meta-review loop and not ad-hoc audits?** Ad-hoc audits only fire when a human notices something; the meta-review fires on schedule regardless, catching drift before it becomes noticeable. The periodic cadence is the point.

**Why not have Claude enforce AUTONOMY.md in code?** Soft enforcement (convention + proposal queue + live feed + meta-review + human review) is resilient to edge cases; hard pre-commit hooks would block legitimate actions.

## What this doesn't do

- Doesn't replace human judgment on scope, direction, or external communication.
- Doesn't establish a distributed lock or authenticate integrator designation;
  concurrent seats follow `docs/COORDINATION.md` and its enforcement limits.
- Doesn't remove the need for CLAUDE.md, docs/*, or Claude.Nature.md.
- Doesn't add external dependencies or network calls.
- Doesn't prevent all mistakes — only surfaces them faster.

The governance layer is a tool for better collaboration, not a substitute for it.
