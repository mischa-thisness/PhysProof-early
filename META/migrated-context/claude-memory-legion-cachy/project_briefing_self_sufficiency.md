---
name: project_briefing_self_sufficiency
description: "s576 — briefing composer must read source-of-truth files, never trust env/TMPDIR for correctness; freshness + goal-driven overhaul"
metadata: 
  node_type: memory
  type: project
  originSessionId: f2858100-e198-4960-92d5-85d05a3e5e1b
---

**s576 briefing overhaul (the comprehensive re-audit + freshness pass).**
After OTS was uninstalled the briefing is read by interactive/spawned
Claude again. Directive: *fresh, relevant, goal-driven every session
including `make loop`; token cost does not matter.*

**Root cause found & fixed (the big one):** `compose-briefing.py` had been
trusting env vars (`SESSION_ID`, `TOTAL/DONE/...`) and `TMPDIR_SESSION/*.out`
scanner caches that only the full `start-session.sh` harness populates. Any
other compose (direct, warm `--warm`, loop iteration) silently starved ~11
sections to `session 999` / `?`-counts / `0/22 PASS` / `_(empty)_` while the
source-of-truth files (`.sorry-db['stats']`, `.proof-kind-summary.json`,
`.priority-ranking.json`, `.session-number`, …) sat fresh on disk.
**Principle: a briefing section must read its source-of-truth file directly,
with env/TMPDIR only as a fast-path.** Litmus: `env -i python3
scripts/compose-briefing.py` must show no `?`/`999`/`???`/starved-empty.
Helper added: `section_or_generate()` regenerates a scanner's markdown
in-process when its TMPDIR file is missing.

**Other s576 changes:** (2) LLM narrative — removed the `CLAUDECODE`
nested-skip (it deferred forever inside Claude Code); the real bug was
`--max-budget-usd 0.50` being too low for the ~200KB Opus digest (silently
failing since 2026-04-25) — raised to `$3.00`. Nested `claude -p
--dangerously-skip-permissions` DOES work here. Cache is SHA1(digest), self-
throttling. (3) New `s_session_objective()` leads BRIEF tier (one goal +
fallbacks) + `.session-execution-plan.json`. (4) `render_body()` chokepoint →
honest `✓ clean`/`— none` instead of `_(empty)_`; demoted papers-coverage /
axiom-deps / cheat-detectors to lazy REFERENCE. (5) `sync-briefing-doc.py`
AST-walks `compose()` → `.briefing-section-manifest.json` (`--write` from
end-session, `--check` from briefing-self-audit, replacing the brittle
regexes). (6) crash-doctor wired into start-session's fallback briefing.

See [[heartbeats-data-source]] (heartbeat helper already reads heartbeats.md).
Docs: `docs/BRIEFING-SYSTEM.md` "Session 576" section.

## Former index line (preserved verbatim at the s646 trim)

- [project_briefing_self_sufficiency.md](project_briefing_self_sufficiency.md) — **s576** — Briefing composer must read source-of-truth files (`.sorry-db['stats']`, `.priority-ranking.json`, `.session-number`), never trust env/TMPDIR for correctness; freshness + goal-driven overhaul (objective section, narrative un-skipped + budget $3, drift-proof manifest). Litmus: `env -i python3 compose-briefing.py` shows no `?`/`999`.
