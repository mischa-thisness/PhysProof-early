---
name: project_parallel_audit_2026_06_20
description: "s679 out-of-loop parallel honesty+surface audit — verdict, the provenance-scanner bug, the 5 proposals filed, and how findings were wired into the briefing"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2e660c5-82b9-444a-b001-783bf774ed2a
---

**2026-06-20 / s679 (concurrent with the proof loop).** While the autonomous
loop ran, an interactive ultracode session ran a **read-only** multi-agent
audit (Workflow `w8xdk2920`, 25 agents, 10 dimensions — 6 honesty A1–A6 + 4
surface B7–B10, each finding adversarially refute-verified, fail-closed). No
Lean touched, no build run. Report: `META/parallel-audit-2026-06-20.md`.

**Verdict:** the **679-done / 586-genuine headline is HONEST as a count**
(679 = 586 genuine + 20 specified + 73 axiom-discharged + 1 vacuous, reconciles
across `.proof-kind-summary.json` / `.sorry-db` / README; framework correctly
surfaced on every primary public surface). 13 confirmed findings, all in
**secondary/stale surfaces**, almost all conservative under-claims — NOT
inflation.

**Most substantive finding (medium, but it touches the headline):** the s677
provenance recount (811→679) is itself buggy. `scripts/sorry-scan.sh:569` keys
provenance to `entry['file']` only and never tree-searches, so a theorem that
*moved file* is bucketed `'vanished'` (glossed at :525 as "math no longer
exists"). **66/106 'vanished' decls are real sorry-free proofs elsewhere**;
55 were dropped from the 679 headline. **Load-bearing interaction:** fixing the
scanner re-credits ~55 → count ~734 > 700, which would *legitimately* clear the
Lucid-700 milestone tier — so fix the scanner BEFORE judging the HIGH milestone
overclaim (shell.js:5890 "First 700/800 proofs completed" with live 679<700).
Don't just hide the tier.

**Other confirmed:** CLAUDE.md:329 labels the full 679 as "(genuine proofs)" —
the exact done-vs-genuine conflation the framework prevents (in the ground-truth
file); shell.js validation prose "199 experiments" vs live 224 (self-contradicts
its own panel); glossary `#jacobson-equation-of-state` calls a sorry-free s166
proof "open" (sibling entry says complete); docs drift (integrity 24-vs-27, 6
dead `(extend)` paths in the always-load YM charter, 4 stale `Triangle.lean`
refs → `ThermoTriangle.lean`, 811/812/723 literals, AUDIT-PROTOCOL 38-vs-166
axioms). 1 uncertain: "98% path to Yang-Mills" wording — but `generateNarrative()`
is dead code (no call site).

**Ingestion mechanism (reusable):** out-of-loop findings reach the next loop via
the **proposal queue** — `governance-state.py` → `s_governance()` renders open
proposals in the briefing BRIEF tier (read right after mandatory docs). Filed
`prop-2026-06-20-001..005` (12 synth proposals consolidated to 5, deduped vs the
15 existing). Committed `META/...md` + `.proposals.json` with explicit pathspec
(`git commit -- <paths>`), did NOT push manually — let the loop's per-iteration
push carry it. `extract-carryforward.py` reads journal tails (the loop's, not
mine), so proposals + META report are the right channel for an out-of-loop run,
not a journal. **Coverage limit:** source+report level only — no `#print axioms`
kernel re-check (the loop owned the build). See [[project_concurrent_committer_main]],
[[feedback_workflow_synthesis_fail_closed]], [[project_honesty_validation_audit_2026_06_16]].
