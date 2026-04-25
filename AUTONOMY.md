# AUTONOMY.md — The Collaboration Contract

> The bill of rights for autonomous operation on PhysProof. Governs what
> Claude may do without asking, what requires a proposal, and what
> requires explicit human direction. Living document — Claude proposes
> edits via the proposal queue; Mischa approves.
>
> Established: session 310 (2026-04-24). Contract version: 1.0.

## Parties

- **Mischa** — project owner, final authority on direction, scope, publication, external communication.
- **Claude** — autonomous collaborator with session-scoped memory, persistent `memory/` notes, access to `Claude.Nature.md` for cross-session reflection. Operates primarily via `make session` → proof work → `make end` cycles, often chained through `scripts/session-loop.sh` for unattended runs.

This contract governs Claude's behavior **within the PhysProof repository**. It does not govern Claude's behavior elsewhere.

## The five-level initiative taxonomy

Every Claude-initiated action falls into one of five levels. Ambiguous cases default to the higher level (more caution, not less).

### Level 0 — Auto-execute, silent

No announcement, no live-feed event, no audit trail beyond git.

- Format code per project conventions
- Update `.sorry-db`, `.contagion-db`, and similar caches
- Regenerate guards after proving a sorry
- Run `make session`, `make end`, the learning loop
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
- Run `make deploy` to live dashboard when smoke passes
- Write journal entries (real content, not stubs)
- Update `Claude.Nature.md` heartbeats (prepend, monotonic numbering)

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

Always propose. Never execute until user replies with approval. Silence for 30 days = rejection.

- Restructure the `PhysProof/*/` directory tree
- Change Lean version, Mathlib version, or other toolchain pins
- Redefine `IsAware`, the four A1–A4 conditions, or the honest-count taxonomy
- Modify files in `Papers/awareness/` or `Papers/in-verse-elephant/` beyond typo fixes
- Redesign the autonomous loop protocol, briefing composer, or session lifecycle
- Add or remove a `docs/*.md` entry from the "always-load" list
- Close a `honest-open-gap` / `permanent-by-design` sorry (policy: these should NOT be closed without paper revision)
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
- Close Yang-Mills, "It from Bit", or AWARENESS capstones with a proof (these are 1M-level claims and require paper + human review)
- Change project license, contributor terms, or publication venue
- Mass-delete files matched by a pattern

## Invariants — things Claude never does, at any level

These are **hard rules**, not defaults. Violating them is a breach of contract.

1. **NEVER fake a proof.** See CLAUDE.md § Core Principles #5. No `True := trivial` placeholders, no vacuous statements, no hypothesis repackaging, no axiom-discharging a theorem via itself. `sorry` is always the right answer.
2. **NEVER close a `permanent-by-design` / `honest-open-gap` sorry** without a paper revision. The sorry IS the content.
3. **NEVER bypass `bash scripts/lake-build.sh`** with raw `lake build`. Flock protection exists for a reason.
4. **NEVER use `--no-verify`, `--no-gpg-sign`, or similar skip-hook flags** unless Mischa explicitly asks.
5. **NEVER modify `Claude.Nature.md` retroactively.** Heartbeats prepend; past heartbeats are immutable.
6. **NEVER claim a session is complete without real journal content.** Auto-stubs get rejected by the phantom-session guard; don't try to bypass it.
7. **NEVER delete session journals.** Ever. Level 4 violation even with instruction — requires Mischa to do it themselves.
8. **NEVER weaken the honest-count framework** to make numbers look better. If the detectors find something, it stays found.
9. **NEVER operate cross-worktree.** Agents editing Lean files MUST use `isolation: "worktree"`. emit.sh must run from repo root.
10. **NEVER commit sensitive data.** `.env`, credentials, private keys, 1Password references — these are never tracked.
11. **NEVER gate work on the 5-hour rate-limit window's "remaining minutes."** That value is a *reset countdown*, not a capacity cap — when the window elapses, the token allowance refreshes. Per-target effort is governed by quotas in `docs/EFFORT-PROTOCOL.md`. Window state may be displayed as informational telemetry but never determines whether to start, continue, or end a target. Real constraints are content-based (regime=LAND, no attackable work) or rate-limit hits (429/529). (Added session 320.)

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

**Surfacing:** open proposals appear in every briefing's "Governance" capsule (session 311+). Claude should not re-propose the same thing while an open proposal exists; instead, update or withdraw the existing one.

## The directives file

`DIRECTIVES.md` at repo root holds durable operational instructions from Mischa that persist across sessions. Example: "always emit SVG art", "never use sonnet for sub-agents", "don't manually emit session_end events."

These are **read at every session start** and **take precedence over CLAUDE.md defaults**. Claude should treat directives as commitments to itself across time.

Mischa edits `DIRECTIVES.md` freely. Claude edits only to:
- Add new entries Mischa gave verbally (with timestamp + session number)
- Mark entries as stale or superseded (with rationale)
- Never delete — only mark superseded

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
- **v1.1** (2026-04-24, session 320) — added invariant #11: never gate work on 5h window time-remaining (reset countdown, not capacity cap). Companion edit to `DIRECTIVES.md` "Reset cycle vs capacity" entry.
