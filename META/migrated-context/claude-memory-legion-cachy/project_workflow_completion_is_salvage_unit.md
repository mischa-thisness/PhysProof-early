---
name: project_workflow_completion_is_salvage_unit
description: "s704 — Workflow fleets over rate-limit boundaries MUST use per-item agents, not big cluster agents; the resume cache banks only COMPLETED agents"
metadata: 
  node_type: memory
  type: project
  originSessionId: 3abb69bd-b3a2-4352-99ea-26eec29ba69d
---

**2026-07-03 (s704)** — Running a large recon/audit Workflow across the 5h
session-limit boundary: **completion is the unit of salvage.** The
`resumeFromRunId` cache banks a subagent's result ONLY when that agent
*completes*; an agent killed mid-flight by "You've hit your session limit"
banks nothing.

**The failure (twice, ~2.2M tokens lost):** 8 cluster scouts (one per ~9
files) each reading its whole cluster. When the limit hit, every scout was
still mid-read → the run returned `{buildCands:[], confirmedIssues:[]}` with
zero salvage, and resume re-ran everything from scratch.

**The fix:** **one scout per file** (70 small agents, `effort:'medium'`). Small
agents complete fast, so completions bank continuously; three more limit deaths
across the session each salvaged everything via `resumeFromRunId` (the completed
scouts + their downstream verify agents returned cached instantly). The verify
stages (adversarial BUILD/REJECT per candidate, refute-first per issue,
fail-closed synthesis) were unchanged — only the SCOUT granularity changed.

**Corollaries:**
- **Build-as-verified, don't wait for the fleet.** Mine the banked results as
  they land (`grep '"type":"result"' journal.jsonl`), re-derive by hand, land the
  lock. The first locks landed while 60 scouts were still reading.
- **Fail-closed verification is race-safe with concurrent building.** Verifiers
  returned REJECT-as-duplicate on candidates the main loop had already landed
  mid-flight — they discovered the landed theorems by reading the LIVE tree. The
  file system is the coordination layer; no explicit handshake needed.
- **Verifiers do DESIGN work, not just gatekeeping.** The A4-lock's
  monotone-defeat vector (at a stub witness `IsAware ε` holds for any ε≥0, so a
  naive fixer re-proves a flipped literal instead of restoring it) + its
  mitigation (land the bare-equality lemma alongside) came from a verify NOTE.

**How to apply:** for any Workflow that fans out over >~20 items and may cross a
rate-limit window, make the fan-out unit as small as an independent item allows,
launch background, monitor `journal.jsonl` result-count, resume on each limit
death with `resumeFromRunId`. See [[feedback_workflow_synthesis_fail_closed]],
[[project_validation_physics_derivation_2026_06_19]].

**s722 addendum — cache keying (the OTHER half of resumability):** the resume
cache is **longest-unchanged-PREFIX**, not per-call memo — one early divergence
(reordered items, a count/timestamp embedded in a prompt, a script edit above
the tail) re-runs every later call even with unchanged prompts (s711 lost 94
wave-1 verifier results this way). Fleet protocol R1–R5 in
`META/workflow-verify-cache-keying-2026-07-13.md`: freeze the queue in `args`
(stably sorted, identical across resumes); prompts/labels are pure functions of
the item; evolve the script APPEND-ONLY (`if args.wave >= 2`-guard new stages);
verify the prefix is warm (journal shows instant results) before letting a
resumed fleet spend; tranche ~40/window.
