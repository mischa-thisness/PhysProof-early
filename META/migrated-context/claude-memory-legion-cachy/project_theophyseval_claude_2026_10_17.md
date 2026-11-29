---
name: theophyseval-claude-2026-10-17
description: "TheoPhysEval (arXiv:2610.16733) run through PhysProof by the Claude seat: branch, freeze/grade protocol, open decisions for Mischa"
metadata:
  node_type: memory
  type: project
  originSessionId: 68f529bf-9c8e-43a7-9060-5c9087822b1b
  modified: 2026-10-17T19:31:04.885Z
---

Claude-seat worker task `theophyseval-claude-2026-10-17`, branch `claude/distracted-raman-12109e`, SUBMITTED
to the registry 2026-10-18 16:38 UTC at 662390356 (requests in META/.../INTEGRATION.md). Codex and Gemini seats ran the
same prompt; never read their outputs.

- Formal track: `PhysProof/Validation/TheoPhysEvalClaude/{HiddenZero,SLLOD,ThreeHole,Quivers,PiSeries}.lean` +
  umbrella `TheoPhysEvalClaudeTest.lean`; 88 guarded theorems/lemmas; 6/7 frozen formal answers PASS (§9a verdict fails).
- Agent track: Opus sub-agents on the isolated track, compute in Docker image `theophyseval-claude-env:pinned`
  via `scratchpad/tools/tpe-run`; answers frozen by `META/.../scripts/freeze_agent_answers.py` and committed
  BEFORE `grade_local.py` (masks numbers in grader messages). Result 46/50 isolated (= paper's Opus row), 48/50
  per-problem agreement. 18 runs hit the account rate limit: 17 resumed with SendMessage, 1 re-dispatched.
  Paper reviewed by a 129-agent adversarial workflow; fixes in f2f8b7152.
- Dataset copy: `/home/mischa/projects/theophyseval-data` (gated HF rev 6c6fe63a…).
- Branch history has an UNREDACTED grader message (commits 1141571bb, 62ee16532): integrator should squash.
- **Mischa chose "everything"** (2026-10-18 16:36 UTC) and "loop" as integrator. INTEGRATED by Gemini loop s975 as
  squash 15aaff805 (content identical to 662390356; 1141571bb not in main); main 1ff67e54c on both remotes and live
  (/api/progress source_revision). Import at PhysProof.lean:830. Paper route /theophyseval-claude added by follow-up
  branch claude/theophyseval-claude-paper-route (4d6b6cde8), merged 3aecebab5, LIVE 2026-10-19; both registry
  tasks released. Optional leftovers: papers-index skill entries for all three TheoPhysEval papers; 1.5 GB
  docker image theophyseval-claude-env:pinned kept for reproducibility.

**Why:** later sessions must not re-run, re-grade or re-submit; the integration must be a squash.
**How to apply:** read `META/theophyseval-claude-2026-10-17/` (source-audit.md, agent-track/PROTOCOL.md) first.
