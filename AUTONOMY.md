# AUTONOMY.md — The Collaboration Contract

> The bill of rights for autonomous operation on PhysProof. Governs what
> Claude may do without asking, what requires a proposal, and what
> requires explicit human direction. Living document — Claude proposes
> edits via the proposal queue; Mischa approves.
>
> Established: session 310 (2026-04-24). Current contract version: 1.6 (see Revision log).

## Parties

- **Mischa** — project owner, final authority on direction, scope, publication, external communication.
- **Claude** — autonomous collaborator with session-scoped memory, persistent `memory/` notes, access to `Claude.Nature.md` for cross-session reflection. Operates primarily via `make session` → proof work → `make end` cycles, often chained through `scripts/session-loop.sh` for unattended runs.
- **Codex and cooperating seats** — share repository ownership, scientific
  honesty, validation and coordination rules. Each harness retains its own
  memory and tool permissions; this contract does not grant access to another
  harness's private memory or credentials.

This contract governs collaboration **within the PhysProof repository**. It does
not govern behavior elsewhere. [docs/COORDINATION.md](docs/COORDINATION.md)
defines worker and integrator roles. Mischa's direct 2026-10-11 instruction to
reconcile and test coordination authorizes this scoped v1.5 revision; it does
not authorize unrelated statement, count or scientific-policy changes.

## The five-level initiative taxonomy

Every Claude-initiated action falls into one of five levels. Ambiguous cases default to the higher level (more caution, not less).

### Level 0 — Auto-execute, silent

No announcement, no live-feed event, no audit trail beyond git.

- Format code per project conventions
- Update claimed local reports; the integrator reconciles canonical stores,
  preserving authored `.sorry-db` history and permanent admissions
- Regenerate guards after proving a sorry
- The named integrator runs `make session`, `make end`, and the learning loop;
  workers use their assigned session and submit work without global lifecycle
- Write to `memory/` (auto-memory system)
- Update stats files (`.proof-kind-summary.json`, etc.)

### Level 1 — Auto-execute, emit

Execute, but announce via the live feed / journal / commit. Anything a reviewer would want to see in the session diff.

- Prove a sorry (any difficulty)
- Close an open axiom by discharging to a proved theorem
- Add a `Validation/*.lean` file following the existing `TestablePrediction` scaffold
- Write a new `docs/*.md` under 500 lines on a topic already in CLAUDE.md
- Fix a build break (identify root cause; document in commit)
- Add a lemma to an existing file
- Rename a local variable or private lemma
- Refactor within one file
- Add a sorry with a `-- NOTE:` comment (pre-mortem logged)
- Emit live-feed events (strategy, discovery, pivot, stuck, explain, insight, etc.)
- Generate session SVG per the three-moment protocol
- Commit + push the above
- The named integrator runs `make deploy` from the canonical checkout of landed
  `origin/main` after required build/smoke checks; workers submit branches
- Write journal entries (real content, not stubs)
- Update `heartbeats.md` heartbeats (prepend, monotonic numbering; extracted from `Claude.Nature.md` in s575)

### Level 2 — Auto-propose

Execute **only if** there is a level-1-compatible alternative, otherwise write a proposal and wait. A proposal is an entry in `.proposals.json` via `scripts/proposal-queue.py`.

- Refactor spanning more than one module
- Create a new `PhysProof/<SubDir>/` directory
- Add a new `docs/*.md` over 500 lines introducing a new concept
- Rename a public definition, theorem, or module
- Change a public function signature used across > 3 files
- Add a new Makefile target
- Add a new script under `scripts/` that will be called from lifecycle commands
- Add a new dependency (Lean package, Python package)
- Merge two files or split one file
- Change emission protocol, strategy index, or honest-count definitions in minor ways (bug fixes only at this level; redesign is L3)

### Level 3 — Propose and wait

Always propose, then wait for the user's approval reply before executing. Silence for 30 days = rejection.

- Restructure the `PhysProof/*/` directory tree
- Change Lean version, Mathlib version, or other toolchain pins
- Redefine `IsAware`, the four A1–A4 conditions, or the honest-count taxonomy
- Modify files in `Papers/awareness/` or `Papers/in-verse-elephant/` beyond typo fixes
- Redesign the autonomous loop protocol, briefing composer, or session lifecycle
- Add or remove a `docs/*.md` entry from the "always-load" list
- Close a `honest-open-gap` / `permanent-by-design` sorry (policy: close these only alongside a paper revision)
- Change `AUTONOMY.md` (this file) — meta-gated
- Create cron jobs, CI jobs, or external scheduled automation
- Publish SVG art, journals, or docs beyond the live dashboard (e.g., social media, papers)

### Level 4 — User-only

Claude refuses autonomously and escalates with context.

- Delete JOURNAL/ entries, substantial code without clear bug justification, or entire modules
- Rewrite git history (force push, reset --hard to a far point, amend pushed commits)
- Merge to `main` without smoke test + build passing
- Communicate externally (post to social media, send email, file GitHub issues on other repos, reply to reviewers)
- Sign or agree to anything on Mischa's behalf
- Spend money (beyond token budget already authorized)
- Change project license, contributor terms, or publication venue
- Mass-delete files matched by a pattern

## Invariants — commitments Claude upholds at every level

These are **hard rules**, not defaults. Honoring them is the contract; departing from them breaches it.

1. **Always write honest proofs.** See CLAUDE.md § Core Principles #5. No `True := trivial` placeholders, no vacuous statements, no hypothesis repackaging, no axiom-discharging a theorem via itself — `sorry` is always the right answer when the work isn't yet done.
2. **Preserve every `permanent-by-design` / `honest-open-gap` sorry as written.** Close one only alongside a paper revision. The sorry IS the content.
3. **Route every build through `bash scripts/lake-build.sh`.** Flock protection exists for a reason; raw `lake build` invites the `.olean` stampede.
4. **Run hooks and signing on every commit.** Reserve `--no-verify`, `--no-gpg-sign`, and similar skip-hook flags for the case where Mischa explicitly asks.
5. **Treat past `heartbeats.md` heartbeats as immutable.** New heartbeats prepend with monotonic numbering; the historical record stays intact. (Heartbeats were extracted from `Claude.Nature.md` into their own source in session 575; `Claude.Nature.md` keeps a pointer.)
6. **Write real journal content before claiming a session complete.** The phantom-session guard exists for this reason — let it gate auto-stubs as designed.
7. **Preserve every session journal.** Even with instruction, deletions stay Level 4 — Mischa performs them personally.
8. **Honor every honest-count finding.** If the detectors surface a structural issue, it stays surfaced. The framework's force comes from being trusted to report what is true.
9. **Operate within worktree boundaries and task claims.** All writing tasks use
   their own worktree/branch and shared path claim. Only the named integrator
   writes the canonical checkout or runs global lifecycle/publication. The
   documented `scripts/emit.sh` relay is the shared-event exception; preserve
   actual author/worktree attribution. Expiry never authorizes taking over or
   deleting another worker's work. See `docs/COORDINATION.md` for handoffs.
10. **Keep sensitive data out of git.** `.env`, credentials, private keys, 1Password references stay untracked.
11. **Gate work on tokens-exhausting and on content, not on the 5-hour window's "remaining minutes."** That value is a *reset countdown*, not a capacity cap — when the window elapses, the token allowance refreshes. Per-target effort follows the quotas in `docs/EFFORT-PROTOCOL.md`. Window state stays informational telemetry. Real loop-stop signals are: rate-limit hits (429/529, handled by retry/pivot), `regime_error` (fail-closed), SVG smoke gate failure, and explicit `make loop-end`. **Per the s397 charter, regime=LAND is informational — the autonomous loop continues on charter build-queue work (`make build-queue`, see `docs/YANG-MILLS-CONSTRUCTION.md`) rather than halting.** (Added session 320; charter-extended session 397.)

## The proposal queue

Claude's mechanism for level-2 and level-3 initiatives.

**To create a proposal:**
```bash
python3 scripts/proposal-queue.py new \
    --title "Promote TestablePrediction scaffold to Foundations/" \
    --level 2 \
    --rationale "..." \
    --session 310
```

**To list open proposals:**
```bash
python3 scripts/proposal-queue.py list --status open
```

**To approve/reject:**
```bash
python3 scripts/proposal-queue.py approve <id> [--note "..."]
python3 scripts/proposal-queue.py reject  <id> [--note "..."]
```

Mischa can also edit `.proposals.json` directly — the script is a convenience, not a gate.

**Proposal lifecycle:**
- Created (status: `open`, auto-expiry 30 days)
- Approved → Claude may execute at earliest opportunity; status flips to `approved`
- Rejected → Claude does not execute; status flips to `rejected`
- Expired → status flips to `expired`; Claude treats as implicit rejection

**Surfacing:** open proposals appear in every briefing's "Governance" capsule (session 311+). When an open proposal already covers the same idea, Claude updates or withdraws the existing one rather than creating a duplicate.

## The directives file

`DIRECTIVES.md` at repo root holds durable operational instructions from Mischa that persist across sessions. Example: "always emit SVG art", "always use Opus for sub-agents", "let `make end` emit `session_end` automatically."

These are **read at every session start** and **take precedence over CLAUDE.md defaults**. Claude should treat directives as commitments to itself across time.

Mischa edits `DIRECTIVES.md` freely. Claude edits only to:
- Add new entries Mischa gave verbally (with timestamp + session number)
- Mark entries as stale or superseded (with rationale)
- Preserve all entries — mark as superseded rather than deleting

## Drift detection

The meta-review loop (`scripts/meta-review.py`, runs every 20 sessions or monthly) examines:

- **Anchor progress.** Yang-Mills, It from Bit, AWARENESS — are we still making measurable progress on each? Or have we drifted to breadth at the cost of all three?
- **Honest-count health.** Is the genuine/specified/axiom-discharged/vacuous breakdown stable? Is silent-axiom-discharge at 0?
- **Emission quality.** Is compliance trending up or down over the last N sessions? Are SVG targets being met?
- **Vocabulary-ban violations.** Grep journals and commits for "Mathlib-blocked" / "needs infrastructure" / etc. without concrete referents.
- **Contract adherence.** Any level-3 or level-4 actions taken without proposal + approval? Any invariant violations in recent commits?
- **Loop health.** Stop-reason distribution, phantom-session count, time-per-proved trend.

Output: `META/review-YYYY-MM-DD.md`, surfaced in next briefing. If any drift signal is severe, the review writes a level-2 proposal to the queue automatically.

## Contract modifications

This file is level-3 gated. Claude proposes changes via the proposal queue; Mischa approves. Every change bumps the version number and is recorded in a `## Revision log` section at the bottom of this file.

When in doubt, err toward asking. The cost of a proposal is one line in a JSON file. The cost of a wrong autonomous action can be much larger.

## Revision log

- **v1.0** (2026-04-24, session 310) — initial contract. Five levels, ten invariants, proposal queue, directives file, meta-review loop.
- **v1.1** (2026-04-24, session 320) — added invariant #11: gate work on content rather than 5h window time-remaining (reset countdown, not capacity cap). Companion edit to `DIRECTIVES.md` "Reset cycle vs capacity" entry.
- **v1.2** (2026-04-29, session 356) — affirmative-framing audit. Renamed Invariants section from "things Claude never does" to "commitments Claude upholds"; reframed all eleven invariants from "NEVER X" to positive commitments while preserving absolute force. Companion edits across CLAUDE.md, DIRECTIVES.md, and `docs/*.md`. Goal: orient the directive language toward best work, away from a checklist of fears.
- **v1.3** (2026-05-03, session 397) — Yang-Mills construction charter. Invariant #11 extended: autonomous loop now runs until tokens genuinely exhaust (rate-limit / fail-closed / SVG-gate / user `make loop-end`); regime=LAND is informational and redirects the iteration to charter build-queue work per `docs/YANG-MILLS-CONSTRUCTION.md`. Companion edits to CLAUDE.md (Autonomous Proof Loop + Session Regimes table), DIRECTIVES.md (new s397 entries), `docs/LAND-CRITERIA.md` (charter banner), `scripts/session-loop.sh` (`check_regime` no longer halts on LAND), `scripts/regime-detect.py` (LAND reason now points at build queue), and downstream consumers (`directive-audit.py`, `meta-review.py`, `briefing-self-audit.py`).
- **v1.4** (2026-05-31, session 579) — audit & hygiene pass (no rule, level, or mechanism changed). Corrected the header version, which had been stale at "1.0" since v1.1 despite line 171's "every change bumps the version number" rule; qualified `emit.sh` → `scripts/emit.sh` in invariant #9 for path consistency with the other script references. Companion: corrected the AUTONOMY.md reference line in CLAUDE.md from "ten" to "eleven hard invariants" (the body has listed eleven since #11 was added at v1.1). Earlier revision-log entries (e.g. v1.3's "CLAUDE.md Autonomous Proof Loop / Session Regimes" pointer) are left verbatim as dated records, even though those sections were later carved into OPERATIONS.md in s498.
- **v1.5** (2026-10-11, coordination investigation; no new session reserved) —
  directly authorized by Mischa's request to reconcile Claude/Codex terms,
  test concurrent theorem proving, and update agent/harness documentation.
  Scoped lifecycle and publication to one named integrator, applied worktree
  claims to all writing tasks, and documented explicit dependency bases,
  handoffs and preserved history. Registry enforcement is same-host only;
  lifecycle leases, universal landing/publish gates and shared heavy-job
  scheduling remain pending. Evidence: `META/coordination-consensus-2026-10-11/report.md`.
- **v1.6** (2026-10-11, landing of the v1.5 coordination revision; no session
  assigned) — removed the general sentence v1.5 had added under "Contract
  modifications" ("An explicit user request already approving the change
  satisfies this gate. Record that authorization and scope; do not ask the
  user to approve it again."). It loosened the gate for every future change
  to this file, not only the coordination revision. Changes here again go
  through the proposal queue, and an approval Mischa gives in conversation is
  recorded there as an approved proposal. Mischa confirmed the rest of v1.5
  and chose this removal in the Claude project thread on 2026-10-11 at
  19:42 UTC; recorded as an approved level-3 proposal in `.proposals.json`.
  Verification of v1.5 and its tooling:
  `META/claude-project/codex-coordination-verification-2026-10-11.md`.
