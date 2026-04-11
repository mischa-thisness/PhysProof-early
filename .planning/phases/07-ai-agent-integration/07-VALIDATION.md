---
phase: 7
slug: ai-agent-integration
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-10
---

# Phase 7 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | vitest (JS bridge) + cargo test (Rust) |
| **Config file** | `dashboard/.planning/physproof-studio/js/vitest.config.mjs` |
| **Quick run command** | `cd dashboard/.planning/physproof-studio/js && npx vitest run --reporter=verbose` |
| **Full suite command** | `cd dashboard/.planning/physproof-studio/js && npx vitest run && cd ../.. && cargo test` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick command
- **After every plan wave:** Run full suite
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 07-01-01 | 01 | 1 | AGENT-01 | T-07-01 | API key validation | unit | `vitest run agent` | W0 | pending |
| 07-02-01 | 02 | 2 | AGENT-02 | T-07-02 | Tactic type whitelist | unit | `vitest run proof-loop` | W0 | pending |
| 07-03-01 | 03 | 2 | AGENT-03,04 | — | N/A | unit | `vitest run context` | W0 | pending |

*Status: pending · green · red · flaky*

---

## Wave 0 Requirements

- [ ] vitest test stubs for agent chat, proof loop, context injection
- [ ] Agent SDK installed and configured in Docker Compose
- [ ] KaTeX installed for math rendering

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Agent streaming responses | AGENT-01 | Requires live Agent SDK + API key | Open chat panel, send message, verify streaming text |
| Agent proves a sorry | AGENT-02 | Requires live LSP + Agent SDK | Select a sorry, click Attempt, verify agent proposes tactics |
| Agent explains with LaTeX | AGENT-04 | Requires live Agent SDK | Ask agent to explain a theorem, verify KaTeX rendering |
| Strategy library persistence | AGENT-06 | Requires .sorry-db write | Run agent attempt, check .sorry-db has new entry |

---

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
