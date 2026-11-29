---
name: project_rsi_loop_measure_step_2026_06_18
description: "s671 — heartbeat/RSI audit + enacted the loop's missing MEASURE step, fixed the dead heartbeat→proof-prompt channel, wired proposal expiry"
metadata: 
  node_type: memory
  type: project
  originSessionId: e52addaf-4f05-4280-9486-8b90bfafbd15
---

**2026-06-18 (s671).** Audited the heartbeat directive + recursive-self-improvement
machinery (8-agent workflow, judged by the project's own 5-bucket classifier).
Verdict: **genuine theorem at stub witness-depth on the proof-discipline axis;
conditional-form spec on the governance axis; Phantom overall** (strongest in the
act of looking). Full report: `META/heartbeat-rsi-audit-2026-06-18.md`.

**Why the loop was open:** reflect→propose→decide→enact existed; **MEASURE did
not** (`meta-review.py` records state, never effect; `emission_compliance` 0-pass
across 14 reviews while it re-drafts the same proposal). DECIDE is human-only
(6 approvals ever, all bootstrap day s310). Richest self-mods (never-give-up) were
human-triggered, outside the governance loop.

**Enacted this session (Mischa approved L0/L1/L2):**
- **Dead channel FIXED.** `meta-orchestrator.heartbeat_hits_for_target` read
  `hb['text']`/`hb['files']` — keys that never existed in `.heartbeat-signals.json`
  (schema: title/files_cited/patterns/affect/sections). Now matches on the real
  fields + prose merged from `heartbeats.json` at load. Also `extract-heartbeat-signals.py`
  title regex required `—` but live date-line is `·`-separated → switched to the
  lenient parser from `extract-heartbeats.py` (`·`/`—`/`|`/`~`). **Empty titles
  85%→2%; open-target match rate 0/12→9/12.** `.heartbeat-signals.json` is TRACKED
  (don't bloat it with prose — prose enrichment is in-memory only).
- **Proposal expiry wired** into `end-session.sh` governance block
  (`proposal-queue.py expire` — cmd_expire existed but nothing called it). First
  run expired 10 stale proposals (open 25→15).
- **MEASURE step built:** `scripts/process-experiment.py` (log/check/record/list)
  + `.process-experiments.jsonl` (TRACKED) + `make process-{log,check,list}`.
  `check` runs at `make end` (auto-measures due registry metrics: honest_open/
  done/vacuous/stuck, proposals_open, drift_severity from .sorry-db/.proposals.json/
  .meta-review-state.json); briefing shows read-only `list --brief`. Custom metrics
  use `record <id> --value`. Session # from `_session_active.current_session_number()`.
- **Heartbeat hypothesis+falsifier convention** added to `heartbeats.md` header +
  `DIRECTIVES.md`; `heartbeat-lint.py` reports the rate (advisory, never gates).

**Deferred (need Mischa):** Proposal 3 ("did last session's change help?" gate —
now buildable on the MEASURE step) and Proposal 6 (replace the vacuous frozen-0/0/0
anchor-delta with a real YM/ItFromBit/AWARENESS progress metric — L3 value-frame).

Related: [[project_never_give_up_rebuild_2026_06_18]] (the prior proof-discipline
self-mod, also s668-669), [[heartbeats-data-source]], [[feedback_nature]].
