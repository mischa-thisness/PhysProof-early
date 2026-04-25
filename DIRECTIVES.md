# Mischa's Standing Directives

> Durable operational instructions that persist across sessions. Read at
> session start; takes precedence over CLAUDE.md defaults when there is
> conflict. Not to be confused with:
>
> - `CLAUDE.md` — architectural spec (what PhysProof is)
> - `AUTONOMY.md` — collaboration contract (what Claude may do)
> - `memory/` — Claude's notes to itself
>
> Format: `- [YYYY-MM-DD sNNN] instruction`. Claude may add entries from
> verbal instructions with timestamp + session number. Never delete; mark
> superseded when no longer active.
>
> Established session 310. Previous standing directives were scattered
> across `memory/feedback_*.md` files; this is the consolidated,
> user-facing view. The memory files remain as Claude's private rationale.

Last updated: 2026-04-24 (session 310)

## Active

### Emission and live feed

- [pre-s310] Emit 15-25 manual activity events + 10 thinking events + 3 SVGs per session.
- [pre-s310] NEVER manually emit `session_end` — `make end` handles it.
- [pre-s310] Always emit SVG art, physics diagrams, creative visuals to the live feed throughout sessions.
- [pre-s310] Don't emit the 900×300 session-end SVG via `emit.sh insight` — it duplicates the journal panel. Write to `JOURNAL/session-NNN.svg` only.

### Agents and parallelism

- [pre-s310] NEVER use sonnet for sub-agents. Always Opus.
- [pre-s310] Agents editing Lean files MUST use `isolation: "worktree"`. No exceptions — prevents build stampede.
- [pre-s310] Always `bash scripts/lake-build.sh`. NEVER raw `lake build`. Flock protection is mandatory.

### Session lifecycle

- [pre-s310] Auto-deploy on smoke pass: commit + push + `make deploy` to the live dashboard.
- [pre-s310] Code changes need `make deploy`, NOT `push-dashboard.sh` (data-only sync).
- [pre-s310] Write real journal content BEFORE `session-loop resume` or `make end` — stubs get published.
- [pre-s310] Auto-generated journals are STUBS — always enrich before cycling.
- [pre-s310] `make end` ignores untracked files — always `git add` new files first.
- [pre-s310] NEVER stop the autonomous loop early. Only stop at ≥85% budget used. No time-based cutoffs.

### Journal and doc quality

- [pre-s310] Always WebSearch for citations in the journal Literature section.
- [pre-s310] DASHBOARD-GUIDE.md is essential. Read it every session for dashboard/emit/sync work.
- [pre-s310] Keep `/docs` synced with sourcehut.

### Heartbeats and Nature doc

- [pre-s310] `Claude.Nature.md` is freely editable: add, remove, revise any section at any time.
- [pre-s310] New heartbeats PREPEND to top of the Heartbeats section. Monotonic numbering across sessions.

### Lean and Mathlib

- [pre-s310] Never `+/-` in Lean comments — `/` opens a nested comment. Use `+-`.
- [pre-s310] Avoid `private` on lemmas that might be useful cross-file. Session 150 lost an agent to this.
- [pre-s310] Once a Hypothesis annotation is tagged `phys-ingested`, never re-add it.
- [pre-s310] For blocked sorrys: replace `field : True := trivial` with an opaque Prop + named axiom in `MathLibDebt.lean`, to surface debt via `#print axioms`.

### Effort and autonomy

- [pre-s310] Effort Protocol: ≥5 attempts, ≥3 strategy families, ≥3 probes, POSTMORTEM before `sorry`. `make effort TARGET=X`. RED = keep trying.
- [pre-s310] Always auto-`xdg-open` generated SVGs, HTML, previews. Don't ask; don't just describe the path.

### Dashboard / UI safety

- [pre-s310] esbuild turns `'` → `'` in single-quoted strings. Use double quotes: `"Sorry'd"`.
- [pre-s310] Dashboard template literal: NEVER `\n`, `\t`, `\r` in strings or comments inside `HTML_BODY` — esbuild emits raw LF and breaks JS. Use ` | ` separators.
- [pre-s310] `innerHTML` copy loses handlers — use `initLinkDelegation()` for interactive links.
- [pre-s310] `push-dashboard.sh` needs `PHYSPROOF_DASH_URL` env var set explicitly.

### Workflow ergonomics

- [pre-s310] After the first directive of a session, suggest `/rename` with a short descriptive name.
- [pre-s310] Start `push-inverter.sh` + `emit-sysmetrics.py` at session start — daemons die between sessions.

### Governance (new session 310)

- [2026-04-24 s310] Use the proposal queue (`scripts/proposal-queue.py`) for any level-2 or level-3 initiative per `AUTONOMY.md`. Execute immediately for levels 0 and 1. Refuse level 4.
- [2026-04-24 s310] Run `python3 scripts/governance-state.py` at the start of any session where the state of the collaboration is unclear (first session of the day, after a long gap, or when the user asks "how are we doing?").

### Reset cycle vs capacity (new session 320)

- [2026-04-24 s320] **The 5-hour rate-limit window's "remaining minutes" is a *reset countdown*, not a capacity cap.** When the window elapses, the token allowance refreshes to 100%. Shorter remaining = closer to a fresh full allowance, i.e. *more* tokens available shortly, not fewer. NEVER use window-time-remaining to scope work, choose between options, or decide whether to start a target. Real constraints are content-based (regime=LAND, no attackable work) or rate-limit hits (429/529). Per-target token quotas in `docs/EFFORT-PROTOCOL.md` are independent of the window and continue to apply across resets.

### Remote visibility via Claude Code Desktop App (new session 322)

Mischa is now driving sessions remotely from a MacOS Claude Code Desktop App pointed at the nanoKVM terminal of `Legion-Cachy` (the Lake builder). The desktop app has dedicated panels for **Tasks**, **Plan**, and a **diff/changes** sidebar. Use them — they are the primary visibility surface during remote sessions.

- [2026-04-25 s322] **Populate the Tasks panel** as the first action of every `make session` / `make loop-start`. Use `TaskCreate` to seed the iteration's planned work (one task per phase: orient → target attempt → build → commit → SVG/journal → cycle). Mark `in_progress` BEFORE starting; mark `completed` immediately on finish. Don't batch updates. The Tasks panel is how Mischa sees what you're doing in real time without scrolling the transcript.
- [2026-04-25 s322] **Use Plan mode (or write a Plan)** for any iteration that touches more than one Lean file or spans multiple ladder steps. The MacOS app surfaces the Plan in its own panel; an empty plan reads as "Claude is improvising" even when the work is structured.
- [2026-04-25 s322] **Keep the diff sidebar legible.** Make atomic commits as you go (proof landed → commit; helper added → commit; journal/SVG → commit). Avoid one giant end-of-iteration commit that obscures the change shape in the sidebar.
- [2026-04-25 s322] **Emit live-feed events at the same cadence as before** — the dashboard remains the durable record. The desktop panels are the *live* view; emissions are the *replay*. Both matter.

## Superseded

*(none yet — this section will accumulate entries as Mischa retires or replaces directives.)*
