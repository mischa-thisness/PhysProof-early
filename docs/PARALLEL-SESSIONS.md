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

**Why this is safe:** One session number, one journal, one `make end`, one `.sorry-db` update. Sub-agents are partitioned by file — no two agents touch the same `.lean` file — so file-level merge conflicts do not arise (though adjacent-line edits across branches still need a post-merge grep — see Known Pitfalls).

## Scaling Limits

- **4-6 agents is the sweet spot.** 8+ agents hit API rate limits (session 141: 8/12 throttled). Note: bare `make parallel` defaults to 12 agents — pass `AGENTS=6` to stay in the sweet spot.
- **ALWAYS use `isolation: "worktree"` for agents editing Lean files.** Without isolation, agents edit in the shared worktree. Each edit invalidates the .olean cache, and each `lake build` spawns a fresh compilation of all dependencies. Lake does NOT lock — multiple lake instances compile the same .olean concurrently (last writer wins). Session 187: one agent spawned 9+ concurrent ScanChecks compilations (16 min each) because it fired `lake build` faster than builds completed, each invalidating the previous one's cache.
- **Tell agents to wait for builds.** Even with worktree isolation, agents should explicitly wait for `lake build` to finish before editing and rebuilding. Fire-and-forget builds waste CPU.
- **Group infrastructure and proof agents into separate batches.** Dashboard/docs agents context-switch and bleed proof velocity.
- **Build cache is critical.** Worktree setup copies `.lake/` via btrfs reflink — without this, each agent recompiles Mathlib (~2 hours).

## How to Run

1. **Start:** `make parallel` (or `make parallel AGENTS=6`)
   - Requires a clean build (no compilation errors)
   - Scans `.sorry-db`, partitions ready targets by file
   - Generates `.session-briefing.md` with per-agent assignments

2. **Orchestrator reads `.session-briefing.md`** and spawns sub-agents

3. **Each sub-agent** receives: assigned file, sorry targets, instructions to run `bash scripts/setup-worktree.sh` first

4. **Sub-agent setup** (`scripts/setup-worktree.sh`):
   - Copies `.lake/` via btrfs reflink (near-instant, ~0 disk cost)
   - Copies `.env` so `emit.sh` works from worktrees
   - Copies `.sorry-db` for reference

5. **Sub-agents emit events directly** using `./scripts/emit.sh`

6. **Orchestrator emits as each agent completes** — stream the live feed in real time

7. **Orchestrator collects results and merges** — see Post-Parallel Checklist below

## Sub-Agent Prompt Template

Use `Agent(isolation: "worktree")` with this structure. The prompt is designed for
maximum proof velocity: agents verify before proving, classify blockers, loop through
all targets, then search for bonus work until their context is exhausted.

```
You are a PhysProof proof worker in an isolated git worktree. Your job is to prove
as many sorrys as you can. Keep working until you run out of targets or context.
Loop through every target, then look for more work.

SETUP (run first):
  bash scripts/setup-worktree.sh

YOUR FILE: PhysProof/Path/To/File.lean
YOUR MODULE: PhysProof.Path.To.File
YOUR TARGETS:
  - target_name (line N, difficulty)

== CARDINAL RULES ==

1. WRITE HONEST PROOFS. Preserve the strength of every type signature. Use `sorry`
   for what isn't yet proved, rather than `trivial` on a vacuous statement. When in
   doubt, `sorry` is always the right answer.
2. MATHLIB FIRST. Before defining anything, search .lake/packages/mathlib/. Use
   exact?, apply?, grep for lemma names.
3. VERIFY BEFORE PROVING. Before spending significant time on any sorry:
   - Vacuity check: Can the hypotheses be instantiated? Try a concrete example.
   - Circularity check: Does the strategy assume its conclusion?
   - Counterexample search: Try norm_num, decide, or small examples.
4. CLASSIFY BLOCKERS. If stuck, classify why:
   - Circular: strategy assumes conclusion -> restructure or skip
   - False: provably impossible -> tag and skip, report to orchestrator
   - Mathlib-blocked: missing upstream lemma -> skip, note which lemma is needed
   - Hard: genuinely difficult -> try 2-3 strategies, then move on

== PROOF WORKFLOW (per target) ==

For EACH target, follow this loop:

  ATTEMPT_START:
  1. Read the sorry context (10-20 lines above and below)
  2. Check attempt history: python3 scripts/attempt-log.py {name} --show
     -> If prior strategies failed, choose a different strategy family
  3. Emit strategy: ./scripts/emit.sh strategy "{name}" "approach + key lemmas"
  4. Search Mathlib: grep -r "relevant_term" .lake/packages/mathlib/Mathlib/
  5. Write the proof, replacing sorry
  6. Build: lake build {module}
  7. If build fails:
     - Read the FULL error message carefully
     - If type mismatch: check universe levels, implicit args, coercions
     - If unknown identifier: search Mathlib for the correct name
     - Fix and rebuild (up to 5 iterations per target)
  8. If proved: emit proved event with line count and key insight
  9. If stuck after 5 build iterations: emit stuck, classify the blocker, MOVE ON
  GOTO next target

== REUSABLE PROOF PATTERNS ==

Try these before reinventing:
- Monotone bounded -> Cauchy: tendsto_atTop_ciSup for convergence proofs
- Structure extensionality: funext + mk.injEq to lift equality through layers
- Indicator truncation: E({|f|<=N})x -> x for dense domain proofs
- Sorry proof-irrelevance: integralBounded E f h1 = integralBounded E f h2 by rfl

== LOOP: KEEP WORKING ==

After finishing all assigned targets:
1. Scan the file for any OTHER sorrys you can attempt (grep -n "sorry" {file})
2. Look for easy wins: sorrys where the proof is nearly complete or follows
   from what you just proved
3. Check if any proved target unblocks downstream sorrys in the same file
4. Improve documentation: add -- NOTE: comments to sorrys you classified

Keep going until you genuinely have nothing productive left to do.

== EVENTS (emit throughout, aim for 8-15 per session) ==

  ./scripts/emit.sh strategy "{name}" "planned approach + key Mathlib lemmas"
  ./scripts/emit.sh discovery "{name}" "found key lemma: Name -- why it matters"
  ./scripts/emit.sh proved "{name}" "N lines, approach + the key insight"
  ./scripts/emit.sh stuck "{name}" "specific blocker: what failed and why"
  ./scripts/emit.sh pivot "{name}" "strategy A failed because X, switching to Y"
  ./scripts/emit.sh insight "{name}" "physics insight or unexpected finding"
  ./scripts/emit.sh struggle "{name}" "where you got stuck and the specific friction"
  ./scripts/emit.sh explain "{name}" "plain-language explanation for general audience" 1
  ./scripts/emit.sh connection "{name}" "cross-domain link -- same structure in different physics"

== COMMIT AND REPORT ==

  git add {file}
  git commit -m "agent: {module} -- summary of what was proved"

Report: what you proved (line counts, approach), what you couldn't (specific blockers),
any bonus sorrys found and attempted, insights about the file.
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
- `scripts/meta-orchestrator.py` — canonical parallel orchestrator (session 311 rewrite)
- `scripts/parallel-prove.sh` — single-target strategy parallelization (3 agents, diverse strategies)
- `scripts/parallel-outcomes.py` — strategy × target × result matrix (session 311 O3)
- `.claude/skills/proof-session-end/SKILL.md` — automates post-parallel checklist (merge, build, audit, sync)

## Session 311 protocol upgrade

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

## Known Pitfalls

- **Worktree merges can silently lose code.** When merging multiple worktree branches, git's three-way merge occasionally drops changes from earlier phases if later branches touch adjacent lines. **Always `grep` for critical functions after merge** (e.g., check that proved theorems still exist in the merged result).
- **Rate limiting at scale.** Semantic Scholar API returns HTTP 429 above ~5 concurrent agents making research calls. Crossref and arXiv are more tolerant.
- **Stale `.sorry-db` in worktrees.** Each worktree gets a copy of `.sorry-db` at spawn time. If the orchestrator updates `.sorry-db` mid-session, worktree copies are stale. This is fine — the orchestrator does the canonical DB update after merge.

## Constraints

- **Clean build required.** Parallel sessions start once the build is clean.
- **File-disjoint.** Each agent owns an entire `.lean` file; one agent per file.
- **One session, one journal.** The orchestrator writes a single journal compiling all agent results.
- **Orchestrator runs `make end`.** Sub-agents `git add` and `git commit` their changed `.lean` files in the worktree (commit message: `"agent: <module> — <summary>"`), and leave `make end` and `git push` to the orchestrator.
- **Emit from everywhere.** Sub-agents emit events via `emit.sh`.
- **Always the top tier — Fable 5.** Use Fable 5 (`claude-fable-5`) for sub-agents; omitting the `model` parameter to inherit the parent (itself Fable 5) is the preferred mechanism. Opus is the fallback if Fable 5 is unavailable. Sonnet and haiku are reserved for tasks outside proof work. *(s711: updated from "Always Opus".)*

## Related Documentation

- **[SESSION-PROTOCOL.md](SESSION-PROTOCOL.md)** — Session lifecycle, `make end` pipeline, journal requirements, database persistence
- **[AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)** — integrity system, scan deduplication via `.session-scan-stamp`
- **[ARCHITECTURE.md](ARCHITECTURE.md)** — Directory tree, 8 parallel tracks, knowledge architecture
