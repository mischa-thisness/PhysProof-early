---
name: prefer-fable5-for-subagents
description: s711 — prefer Fable 5 (claude-fable-5) / highest-capability model for sub-agents and LLM plumbing; Opus is the fallback; NEVER sonnet/haiku for proof work
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4cba4f26-5b73-49ee-b58e-116fa997c367
---

**s711 (2026-07-09):** Mischa directed that the session briefing and the
project's LLM plumbing should "favor Fable 5 model". This supersedes the
earlier "always use Opus 4.6" rule (which itself superseded "never sonnet").
The invariant underneath both: **always the highest-capability model for
proof work** — never downgrade to sonnet/haiku for Lean proof agents.

**How to apply:**
- Agent/Workflow calls: omit the `model` param so sub-agents inherit the
  parent session's model (Fable 5 when the session runs it).
- Repo scripts calling `claude -p` (llm-narrative-synthesis.py,
  generate-narratives.py, …): read `PHYSPROOF_LLM_MODEL` env with default
  `claude-fable-5`; fall back to Opus if the CLI rejects the model id.
- DIRECTIVES.md carries the dated s711 entry; the pre-s310 Opus entry is
  marked superseded inline (preserve-don't-delete).
