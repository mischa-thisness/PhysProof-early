---
name: Innovation tooling (session 192)
description: 7 new analysis scripts + 2 Lean modules built in session 192 — triage, sketches, priority, obligations, axiom-debt, parallel-prove, watch-build
type: project
originSessionId: cca5cfb7-ee89-45a5-ab3b-f68fbd258ac9
---
Session 192 built the "proof nervous system" — 7 interlinked analysis tools + 2 Lean modules:

**New Makefile targets:** `make triage`, `make sketches`, `make priority`, `make obligations TARGET=X`, `make axiom-debt`, `make prove TARGET=X`, `make watch F=Module`

**Key data flow:** .sorry-db -> triage-statements.py -> .triage-report.json -> contagion-priority.py -> .priority-ranking.json -> proof-obligations.py (unified view). Sketch DB feeds into priority scoring.

**Why:** At 85% completion, all remaining sorrys are hard. The tooling makes the landscape VISIBLE: which are false (never attempt), which are poisoned (fix upstream first), which are near-complete (cheap wins), which are contagion frontiers (highest leverage).

**How to apply:** Run `make triage && make priority` before choosing targets. Use `make obligations TARGET=X` for full context on any sorry. Check `make sketches --near-complete` for partial proofs to finish.
