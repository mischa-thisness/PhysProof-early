# Parallel Sessions

Reference document for running parallel proof sessions with multiple sub-agents.
Read only when orchestrating a parallel session.

## Architecture

```
┌─ Orchestrator (Session NNN) ─────────────────────────────────┐
│  1. make parallel                                            │
│  2. Read .session-briefing.md → agent assignments            │
│  3. Spawn N Agent(isolation:"worktree") in parallel          │
│  4. Collect results                                          │
│  5. Merge worktree branches into main                        │
│  6. lake build (verify merged result)                        │
│  7. update-sorry.py for each proved sorry                    │
│  8. Write single JOURNAL/session-NNN.md                      │
│  9. make end                                                 │
└──────┬──────┬──────┬──────┬──────┬───────────────────────────┘
       │      │      │      │      │
       ▼      ▼      ▼      ▼      ▼
     Agent  Agent  Agent  Agent  Agent
     wt/a   wt/b   wt/c   wt/d   wt/e
     File1  File2  File3  File4  File5
```

**Why this is safe:** One session number, one journal, one `make end`, one `.sorry-db` update. Sub-agents are partitioned by file — no two agents touch the same `.lean` file — so merges are always conflict-free.

## Scaling Limits

- **4-6 agents is the sweet spot.** 8+ agents hit API rate limits (session 150: 8/12 throttled).
- **Never mix infrastructure and proof agents.** Dashboard/docs agents context-switch and bleed proof velocity.
- **Build cache is critical.** Worktree setup copies `.lake/` via btrfs reflink — without this, each agent recompiles Mathlib (~2 hours).

## How to Run

1. **Start:** `make parallel` (or `make parallel AGENTS=6`)
   - Requires a clean build (no compilation errors)
   - Scans `.sorry-db`, partitions ready targets by file
   - Generates `.session-briefing.md` with per-agent assignments and per-target knowledge bundles (dead ends, patterns, activity events from `target-knowledge.py`)

2. **Orchestrator reads `.session-briefing.md`** and spawns sub-agents

3. **Each sub-agent** receives: assigned file, sorry targets, instructions to run `bash scripts/setup-worktree.sh` first

4. **Sub-agent setup** (`scripts/setup-worktree.sh`):
   - Copies `.lake/` via btrfs reflink (near-instant, ~0 disk cost)
   - Copies `.env` so `emit.sh` works from worktrees
   - Copies `.sorry-db` for reference

5. **Sub-agents emit events directly** using `./scripts/emit.sh`

6. **Orchestrator emits as each agent completes** — don't wait until all are done

7. **Orchestrator collects results and merges** — see Post-Parallel Checklist below

## Sub-Agent Prompt Template

Use `Agent(isolation: "worktree")` with this structure:

```
You are a PhysProof proof worker in an isolated git worktree.

SETUP (run first):
  bash scripts/setup-worktree.sh

YOUR FILE: PhysProof/Path/To/File.lean
YOUR MODULE: PhysProof.Path.To.File
YOUR TARGETS:
  - target_name (line N, difficulty)

WORKFLOW:
1. Read the file and understand the context around each sorry
2. Read CLAUDE.md for project conventions (especially naming, Mathlib-first, sorry documentation)
3. For each target, attempt the proof:
   - Study the type signature and surrounding context
   - Search .lake/packages/mathlib/ for relevant lemmas
   - Write the proof replacing the sorry
   - Build: lake build PhysProof.Path.To.File
   - If it fails, read the error, adjust, rebuild
4. Emit events with TIMESTAMPS for proof-time tracking:
   START=$(date +%s)
   ./scripts/emit.sh strategy "{target}" "your planned approach"
   # ... work on the proof ...
   ELAPSED=$(( $(date +%s) - START ))
   ./scripts/emit.sh proved "{target}" "${ELAPSED}s — N lines, approach + key insight"
   ./scripts/emit.sh stuck "{target}" "${ELAPSED}s — specific blocker: what failed and why"
   Other event types (emit as they happen):
   ./scripts/emit.sh discovery "{target}" "found key Mathlib lemma: Name"
   ./scripts/emit.sh pivot "{target}" "strategy A failed because X, switching to Y"
   ./scripts/emit.sh insight "{target}" "unexpected finding or physics insight"
5. Commit your changes in the worktree:
   git add PhysProof/Path/To/File.lean
   git commit -m "agent: Module.Name — summary of what was proved"
6. Report what you proved and what you couldn't, including time spent per target
```

## Journal Format

```markdown
# Session NNN — YYYY-MM-DD (Parallel: M agents)

## Goal
Parallel proof session targeting N sorrys across M files

## What we proved
### Agent 1: File.lean
- `target_a` — N lines, approach summary
- `target_b` — stuck: specific blocker

### Agent 2: OtherFile.lean
...

## Sorry status changes
- `target_a`: open → **done** (Agent 1)
- `target_b`: open → stuck (Agent 1)

[rest of standard template sections]
```

## Post-Parallel Session Checklist

1. **Per-agent build verification:** `lake build` in each worktree. 2 retry attempts on failure.
2. **Rebase and conflict check:** Rebase each successful branch onto main. Auto-resolve conflicts (file-disjoint = rare). Skip unresolvable.
3. **Sequential merge:** Merge all successful branches into main one at a time. Verify cumulative build.
4. **Full project build:** `lake build` on fully merged main. Fix downstream type errors.
5. **Stale guard check:** Regenerate guards with `python3 scripts/generate-guards.py` if needed. Run `make contagion` first.
6. **Summary table:**

   | Agent | File | Targets | Proved | Failed | Skipped |
   |-------|------|---------|--------|--------|---------|
   | 1 | SpectralTheorem.lean | 3 | 2 | 1 | 0 |
   | 2 | FockSpace.lean | 2 | 2 | 0 | 0 |

7. **Run `/proof-session-end` skill** — automates steps 1-6 above (merge, build, audit, sync, journal). Invoke after all sub-agents have returned.
8. **Run the Autonomous Close-Out Protocol** (see `docs/SESSION-PROTOCOL.md`).

## Key Files

- `scripts/start-parallel-session.sh` — prepares parallel session briefing
- `scripts/assign-targets.py` — partitions targets by file for agents
- `scripts/setup-worktree.sh` — called by sub-agents to set up their worktree
- `scripts/emit.sh` — works from worktrees (sub-agents emit directly)
- `.claude/skills/proof-session-end/SKILL.md` — automates post-parallel checklist (merge, build, audit, sync)

## Known Pitfalls

- **Worktree merges can silently lose code.** When merging multiple worktree branches, git's three-way merge occasionally drops changes from earlier phases if later branches touch adjacent lines. **Always `grep` for critical functions after merge** (e.g., check that proved theorems still exist in the merged result).
- **Rate limiting at scale.** Semantic Scholar API returns HTTP 429 above ~5 concurrent agents making research calls. Crossref and arXiv are more tolerant.
- **Stale `.sorry-db` in worktrees.** Each worktree gets a copy of `.sorry-db` at spawn time. If the orchestrator updates `.sorry-db` mid-session, worktree copies are stale. This is fine — the orchestrator does the canonical DB update after merge.
- **Log failed attempts from sub-agents.** Each sub-agent should call `python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..." --key-error "..."` for failed proof attempts. This feeds the per-target knowledge system so future sessions don't retry dead-end strategies.

## Constraints

- **Clean build required.** Parallel sessions won't start if there are build errors.
- **File-disjoint.** Each agent owns an entire `.lean` file. No two agents share a file.
- **One session, one journal.** The orchestrator writes a single journal compiling all agent results.
- **Orchestrator runs `make end`.** Sub-agents never run `make end` or `git push`. Sub-agents MUST `git add` and `git commit` their changed `.lean` files in the worktree. Commit message: `"agent: <module> — <summary>"`.
- **Emit from everywhere.** Sub-agents emit events via `emit.sh`.
- **Always Opus.** Always use Opus for sub-agents (omit `model` parameter to inherit). Never downgrade to sonnet or haiku for proof work.

## Related Documentation

- **[SESSION-PROTOCOL.md](SESSION-PROTOCOL.md)** — Session lifecycle, `make end` pipeline, journal requirements, database persistence
- **[AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)** — 22-dimension integrity system, scan deduplication via `.session-scan-stamp`
- **[ARCHITECTURE.md](ARCHITECTURE.md)** — Directory tree, 8 parallel tracks, knowledge architecture
