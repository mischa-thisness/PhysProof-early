---
name: fable-credits-fallback
description: "s919 — Fable 5.1 workflow agents died mid-run on \"out of usage credits\" (429); always code a session-model retry"
metadata:
  node_type: memory
  type: feedback
  originSessionId: fae2d896-3e92-4d93-8850-cae661f3a80a
  modified: 2026-10-06T22:06:53.733Z
---

In s919 a 10-agent `model: 'fable'` workflow fleet ran ~10 minutes and then every agent
failed with `apiError: model_requires_usage_credits` / 429 ("You're out of usage credits.
Run /usage-credits to keep using Fable 5.1"). Agents that had already written probes to
their META/ directories left partial work there; the retries found it.

**Why:** DIRECTIVES s711 prefers Fable for sub-agents with Opus as the fallback, but Fable
on this account is credit-metered and can exhaust mid-fleet. A bare `model: 'fable'` with
no fallback would have returned `null` for every group.

**How to apply:** in workflow scripts, wrap each Fable `agent()` call with a null-check
retry that omits `model` (inherits the session model); tell agents to write findings
incrementally to disk so a mid-run death keeps its work ([[agent_dispatch_incremental_writes]]).
Check the transcript tail of a failed agent for `apiError` before assuming a logic failure.
